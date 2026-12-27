# Expensy System Architecture & Data Flow

This document provides a comprehensive blueprint of the **Expensy** architecture, including entity-relationship database schemas, layer-by-layer software structure, state management pipelines, asynchronous notification systems, and end-to-end user workflows.

---

## 1. High-Level System Architecture

Expensy is built with Flutter and Dart targeting Android. It follows a clean local-first reactive architecture powered by `Provider` for state management, `Drift` (backed by SQLite via Dart FFI in a background isolate) for relational persistence, and native Android services (AlarmManager, LocalNotifications, HomeWidget, QuickAdd EventChannels).

```mermaid
flowchart TD
    subgraph UI ["Presentation Layer (Flutter Widgets)"]
        Shell["MainShell (Floating Nav, AnnotatedRegion)"]
        Tabs["Main Tabs: Home | Transactions | Recurring | Accounts | Budgets | More"]
        Modals["Sheets & Dialogs: AddTx | Transfer | Presets | Goal | CardSettlement"]
        Keypad["AppNumericKeypad (Live In-App Expression Evaluator)"]
    end

    subgraph State ["Business Logic & State Layer"]
        AppProv["AppProvider (ChangeNotifier)"]
        Aggregations["Pure Aggregations Engine (aggregations.dart)"]
        Settings["AppSettings (SharedPreferences)"]
        Cache["In-Memory Caches: _splitsByTxId, _historyCache, Rates"]
    end

    subgraph Database ["Persistence Layer (Drift / SQLite Isolate)"]
        AppDB["AppDatabase (Drift NativeDatabase via Dart FFI)"]
        Facade["DBHelper (Static Backward-Compatible Facade)"]
        Tables["20 Drift Relational Tables (Schema v34: recurring_history.transaction_id, categories.exclude_from_totals, recurring_payments.is_paused)"]
    end

    subgraph Background ["Native & Asynchronous Services"]
        Notif["NotificationCore & Reminder Services (single-init plugin)"]
        Lock["AppLockGate (mounted at MaterialApp.builder) & AppLockService"]
        WM["WorkmanagerService (Periodic Background Auto-Pay & Scheduled Auto-Backup)"]
        ERService["ExchangeRateService (HTTP to open.er-api & Fawaz Gold)"]
        Widgets["HomeWidget (Accounts & Budget Glanceables)"]
        QuickAdd["QuickAddService (MethodChannel / EventChannel)"]
        Validator["BackupValidator & Safety Snapshots"]
    end

    UI -->|Reads / Watches| AppProv
    UI -->|User Interactions / Actions| AppProv
    AppProv -->|Pure Math / Exclusions| Aggregations
    AppProv -->|CRUD / Atomic Deltas| Facade
    Facade -->|Delegates directly| AppDB
    AppDB --> Tables
    AppProv -->|Saves settings| Settings
    AppProv -->|Schedules alarms| Notif
    AppProv -->|Fetches rates| ERService
    AppProv -->|Syncs glanceable data| Widgets
    QuickAdd -->|Dispatches route intents| UI
```

---

## 2. Database Entity-Relationship Diagram (ERD)

The database runs on SQLite through Drift (`AppDatabase`, Schema Version 34, 20 registered tables). Operations are executed asynchronously in a background isolate via Dart FFI. `AssetItems` has been removed from `@DriftDatabase`; `LendedPayments` and `Invoices` are formally registered. Schema v34 adds `recurring_history.transaction_id` (nullable `TEXT`) and `categories.exclude_from_totals` (`INTEGER NOT NULL DEFAULT 0`).

```mermaid
erDiagram
    ACCOUNTS ||--o{ TRANSACTIONS : "holds"
    ACCOUNTS ||--o{ CERTIFICATES : "receives payouts into"
    CATEGORIES ||--o{ TRANSACTIONS : "categorizes"
    TRANSACTIONS ||--o{ TRANSACTION_SPLITS : "split into"
    CATEGORIES ||--o{ TRANSACTION_SPLITS : "assigned to"

    ACCOUNTS ||--o{ RECURRING_PAYMENTS : "debits/credits"
    CATEGORIES ||--o{ RECURRING_PAYMENTS : "categorizes"
    RECURRING_PAYMENTS ||--o{ RECURRING_HISTORY : "tracks"

    CATEGORIES ||--o{ BUDGETS : "limits"

    ACCOUNTS ||--o{ TRANSACTION_PRESETS : "defaults to"
    CATEGORIES ||--o{ TRANSACTION_PRESETS : "defaults to"

    LENDED_PEOPLE ||--o{ LENDED_MONEY : "involves"
    ACCOUNTS ||--o{ LENDED_MONEY : "source account"

    SAVINGS_GOALS ||--o{ SAVINGS_CONTRIBUTIONS : "accumulates"
    ACCOUNTS ||--o{ SAVINGS_CONTRIBUTIONS : "funded by"
    WISHLIST ||--o| SAVINGS_GOALS : "bridges (goal_id / wishlist_item_id)"

    ACCOUNTS ||--o{ LOANS : "disbursement account"
    ACCOUNTS ||--o{ LOANS : "repayment account"
    LOANS ||--o{ LOAN_PAYMENTS : "repaid by"
    ACCOUNTS ||--o{ LOAN_PAYMENTS : "paid from"

    ACCOUNTS {
        TEXT id PK
        TEXT name
        TEXT type "cash | bank | credit | savings | investment | wallet"
        REAL balance
        TEXT currency
        INTEGER color_value
        INTEGER exclude_from_total
        INTEGER exclude_from_bank_total
        INTEGER dont_link_to_card
        INTEGER gold_karat "Nullable: 18, 21, 22, 24"
        REAL gold_grams "Nullable: physical weight"
        TEXT card_holder_name "Nullable: Credit card"
        TEXT card_number_last4 "Nullable: Credit card"
        TEXT card_expiry "Nullable: MM/YY"
        INTEGER statement_day "Nullable: 1-31"
        INTEGER due_day "Nullable: 1-31"
        REAL credit_limit "Nullable"
        REAL min_payment_amount "Nullable"
        REAL min_payment_percent "Nullable"
        INTEGER credit_reminder_enabled
        TEXT credit_reminder_time
        INTEGER credit_early_reminder_enabled
        TEXT linked_account_id "FK -> accounts.id (Parent Bank)"
        INTEGER order_index
        TEXT created_at
    }

    CATEGORIES {
        TEXT id PK
        TEXT name
        TEXT type "expense | income"
        INTEGER color_value
        INTEGER icon_code_point
        INTEGER order_index
        INTEGER exclude_from_totals "Schema v34: 0 or 1 (Budgets, Pacing, Forecast & Daily Spendings)"
    }

    TRANSACTIONS {
        TEXT id PK
        TEXT type "expense | income"
        REAL amount
        TEXT description
        TEXT account_id FK
        TEXT category_id FK
        TEXT date "ISO8601"
        TEXT note
        TEXT currency "Empty string = match account"
        TEXT transfer_group_id "Nullable: links paired transfer legs"
    }

    TRANSACTION_SPLITS {
        TEXT id PK
        TEXT transaction_id FK
        TEXT category_id FK
        REAL amount
        TEXT note
    }

    RECURRING_PAYMENTS {
        TEXT id PK
        TEXT name
        TEXT account_id FK
        TEXT to_account_id "Nullable FK -> ACCOUNTS"
        REAL to_amount "Nullable cross-currency override"
        TEXT category_id FK
        REAL amount
        TEXT payment_type "expense | income | transfer"
        INTEGER freq_val
        TEXT freq_unit "days | weeks | months | years"
        TEXT start_date "ISO8601"
        TEXT next_date "ISO8601"
        TEXT end_date "Nullable ISO8601"
        INTEGER paid_payments
        INTEGER reminder_enabled
        TEXT reminder_time "HH:mm"
        INTEGER early_reminder_enabled
        TEXT notes
        TEXT recurring_type "subscription | utility | salary | etc"
        INTEGER auto_pay_enabled
        TEXT auto_pay_time "HH:mm"
        INTEGER is_paused "Schema v33: 0 or 1"
    }

    RECURRING_HISTORY {
        TEXT id PK
        TEXT recurring_id FK
        TEXT action "paid | skipped"
        TEXT date "ISO8601"
        REAL amount
        TEXT currency
        TEXT transaction_id "Nullable Schema v34: linked tx/transfer leg for undo"
    }

    BUDGETS {
        TEXT id PK
        TEXT category_id FK
        REAL amount
        TEXT period "monthly | weekly"
        INTEGER allow_rollover "Envelope roll-over toggle"
        TEXT created_at "ISO8601"
    }

    TRANSACTION_PRESETS {
        TEXT id PK
        TEXT title
        TEXT type "expense | income | transfer"
        REAL amount
        TEXT account_id FK
        TEXT to_account_id "Nullable FK -> ACCOUNTS"
        REAL to_amount "Nullable cross-currency override"
        TEXT category_id FK
        TEXT currency
        TEXT note
        INTEGER color_value
        INTEGER icon_code_point
        INTEGER order_index
        TEXT created_at "ISO8601"
    }

    LENDED_PEOPLE {
        TEXT id PK
        TEXT name
        INTEGER color_value
        TEXT notes
        TEXT created_at "ISO8601"
    }

    LENDED_MONEY {
        TEXT id PK
        TEXT person_id FK
        REAL amount
        TEXT type "lent | borrowed"
        TEXT account_id FK
        INTEGER is_settled
        TEXT date "ISO8601"
        TEXT due_date "Nullable ISO8601"
        TEXT notes
        INTEGER reminder_enabled
        TEXT reminder_time "HH:mm"
    }

    WISHLIST {
        TEXT id PK
        TEXT name
        REAL target_price
        TEXT priority "low | medium | high"
        INTEGER is_purchased
        TEXT notes
        TEXT goal_id FK "Nullable -> savings_goals.id"
        TEXT created_at "ISO8601"
    }

    SAVINGS_GOALS {
        TEXT id PK
        TEXT name
        REAL target_amount
        REAL current_amount
        TEXT currency
        TEXT target_date "Nullable ISO8601"
        INTEGER color_value
        INTEGER is_completed
        TEXT wishlist_item_id FK "Nullable -> wishlist.id"
        TEXT created_at "ISO8601"
        TEXT completed_at "Nullable ISO8601"
    }

    SAVINGS_CONTRIBUTIONS {
        TEXT id PK
        TEXT goal_id FK
        REAL amount
        TEXT account_id FK
        TEXT type "contribution | withdrawal"
        TEXT date "ISO8601"
        TEXT note
    }

    LOANS {
        TEXT id PK
        TEXT name
        REAL principal
        TEXT currency
        TEXT start_date "ISO8601"
        TEXT end_date "ISO8601"
        REAL interest_rate "Nullable"
        TEXT account_id FK "Nullable: liability tracking"
        TEXT transfer_account_id FK "Nullable: funding source"
        INTEGER reminder_enabled
        INTEGER reminder_day
        TEXT reminder_time "HH:mm"
        INTEGER is_settled
        TEXT notes
        TEXT created_at "ISO8601"
    }

    LOAN_PAYMENTS {
        TEXT id PK
        TEXT loan_id FK
        TEXT date "ISO8601"
        REAL amount
        TEXT currency
        TEXT account_id FK "Nullable"
        TEXT notes
    }

    ASSETS {
        TEXT id PK
        TEXT name
        REAL value
        TEXT currency
        TEXT notes
        TEXT created_at "ISO8601"
    }

    CERTIFICATES {
        TEXT id PK
        TEXT name
        REAL amount
        TEXT currency
        TEXT start_date "ISO8601"
        TEXT end_date "ISO8601"
        REAL interest_rate
        TEXT collection_type "daily | monthly | yearly"
        INTEGER collection_day "1-31"
        REAL custom_payout_amount "Nullable"
        TEXT account_id FK "-> accounts.id (Linked Bank Account)"
        INTEGER reminder_enabled
        TEXT reminder_time "HH:mm"
        INTEGER reminder_early_enabled "0 or 1"
        TEXT notes
        INTEGER is_settled
        TEXT created_at "ISO8601"
        TEXT last_collected_date "Nullable ISO8601"
        REAL total_collected_amount
    }

    NET_WORTH_SNAPSHOTS {
        TEXT id PK
        TEXT date "yyyy-MM-dd UNIQUE"
        REAL total_accounts
        REAL total_assets
        REAL net_worth
        TEXT currency
    }
```

---

## 3. Application Lifecycle & Startup Sequence

When the app launches from cold start or receives an intent from a homescreen widget or app shortcut, initialization runs through strict synchronization:

```mermaid
sequenceDiagram
    autonumber
    participant OS as Android OS / Intent
    participant Main as lib/main.dart (main)
    participant Svc as Services (Notif, Reminder, Rate)
    participant Prov as AppProvider
    participant DB as AppDatabase (Drift Isolate)
    participant UI as MaterialApp / MainShell

    OS->>Main: App Launch (Cold Start)
    Main->>Main: WidgetsFlutterBinding.ensureInitialized()
    Main->>Svc: Initialize Notification Channels & Alarms
    Main->>Prov: Create AppProvider() instance
    Main->>Prov: provider.load()
    
    rect rgb(240, 248, 255)
        Note over Prov,DB: Synchronous Pre-Draw Hydration (LaunchTheme stays visible)
        Prov->>DB: Read SharedPreferences (AppSettings)
        Prov->>DB: Read Accounts, Categories, Transactions, Budgets, Loans...
        Prov->>Prov: Rebuild Splits Cache & Load Cached Exchange Rates
        Prov->>Prov: checkAndProcessAutoPay()
        Prov->>Prov: updateHomeWidgets()
        Prov->>Prov: startAutoPayTimer()
    end

    Main->>UI: runApp(ChangeNotifierProvider.value(provider))
    UI->>UI: DynamicColorBuilder -> MaterialApp.builder (AppLockGate) -> MainShell
    
    opt Widget Tap or Shortcut Launch
        OS->>Main: Intent with quick_add / expense / income route
        Main->>UI: rootNavigatorKey.currentState.push(SlideUpRoute)
    end
```

---

## 4. Complete Application Flow & Navigation Architecture

The app uses a 6-tab persistent bottom navigation bar inside `MainShell` wrapped in an edge-to-edge transparent system overlay:

```mermaid
flowchart LR
    Root["App Startup"] --> OnboardingCheck{"settings.onboarded?"}
    OnboardingCheck -->|No| Onboarding["OnboardingScreen (6 Pages)"]
    Onboarding -->|Finish| Shell["MainShell (Floating Nav)"]
    OnboardingCheck -->|Yes| Shell

    subgraph ShellTabs ["Persistent Floating Navigation Tabs"]
        Tab0["0: Home\n(Hero Balance, Pacer, Presets, Recent)"]
        Tab1["1: Transactions\n(Search, Advanced Filter, Multi-Select)"]
        Tab2["2: Recurring\n(Active Subscriptions, Auto-Pay, History)"]
        Tab3["3: Accounts\n(Accounts, Cards, Settlement, Gold Sheet)"]
        Tab4["4: Budgets\n(Pacer, Rollover Envelopes, Progress)"]
        Tab5["5: More\n(Analytics & Financial Tools Hub)"]
    end

    Shell --> ShellTabs

    subgraph MoreHub ["More Screen Hub Destinations"]
        Tools["Tools: Currency Converter, Wishlist, Lent Money, Assets, Loans, Time Deposits & Certificates"]
        Analytics["Analytics: Net Worth Screen, Statistics, Insights, Calendar, Yearly, Wrapped"]
        SettingsDest["Data & Settings: Export/Import, Full/Selective Backup & Restore, App Settings"]
    end

    Tab5 --> MoreHub
```

---

## 5. Core Business Logic & Data Mutation Pipelines

### 5.1 Transaction Creation & Balance Synchronization
When a transaction is created, updated, or deleted, balance deltas are updated across linked accounts and net worth snapshots:

```mermaid
flowchart TD
    A["User Submits Transaction (AddTransactionScreen)"] --> B{"Is Split Transaction?"}
    
    B -->|Yes| C["Persist Transaction with Main Category & Amount"]
    C --> D["Persist All Splits into transaction_splits table"]
    B -->|No| E["Persist Single Transaction"]
    
    D --> F["Calculate Balance Delta: Income = +amt, Expense = -amt"]
    E --> F
    
    F --> G["AppDatabase.updateAccountBalance(accountId, delta)"]
    G --> H["Invalidate & Rebuild In-Memory Splits Cache"]
    H --> I["Evaluate Budget Thresholds & Pacing Status"]
    I --> J["Update Home Screen Glanceable Widgets"]
    J --> K["Record Net Worth Snapshot for Current Date"]
    K --> L["notifyListeners() -> UI updates smoothly"]
```

### 5.2 Auto-Pay on Due Date for Recurring Payments
Recurring items can automatically generate expense transactions on their scheduled due date and time:

```mermaid
flowchart TD
    Start["Periodic Timer / Resume Trigger (checkAndProcessAutoPay)"] --> Filter["Filter recurring where autoPayEnabled == true"]
    Filter --> DueCheck{"isBefore(today) OR\n(isToday AND currentTime >= autoPayTime)?"}
    
    DueCheck -->|No| Wait["Skip until next check"]
    DueCheck -->|Yes| LogTx["Generate AppTransaction(description: name + (recurring))"]
    
    LogTx --> AddTx["addTransaction(t) -> Adjusts Account Balance"]
    AddTx --> RecordHist["Insert into recurring_history (action: 'paid')"]
    RecordHist --> Advance["Calculate nextDate: r.calcNextDate()"]
    Advance --> UpdateRec["AppDatabase.updateRecurring(updated)"]
    UpdateRec --> Resched["Cancel old notification & Schedule for nextDate"]
    Resched --> Notify["notifyListeners() & updateHomeWidgets()"]
```

### 5.3 Rollover (Envelope) Budgeting Engine
Budgets can preserve surpluses or penalize overspending into the subsequent period:

```mermaid
flowchart TD
    In["Compute budgetEffectiveAllowance(budget)"] --> Rollover{"budget.allowRollover == true?"}
    
    Rollover -->|No| BaseOnly["Return budget.amount"]
    Rollover -->|Yes| PrevPeriod["Determine Previous Period Date Range (M-1 or W-1)"]
    
    PrevPeriod --> CalcSpent["Sum expenses for budget.categoryId in previous period\n(including itemized split transactions)"]
    CalcSpent --> Surplus["Rollover = budget.amount - previousPeriodSpent"]
    
    Surplus --> Clamp{"Base + Rollover < 0?"}
    Clamp -->|Yes| Zero["Effective Allowance = 0.0"]
    Clamp -->|No| Effective["Effective Allowance = Base + Rollover"]
```

### 5.4 Net Worth Computation
Net Worth is calculated live across liquid cash, foreign exchange rates, spot gold prices, fixed assets, and liabilities:

```mermaid
flowchart LR
    subgraph Assets ["Total Wealth Assets"]
        A1["Liquid Cash & Bank (> 0, !isGold)"]
        A2["Physical Gold Accounts (grams × karat/24 × spot)"]
        A3["Fixed Assets (Real Estate, Vehicles, Tech)"]
        A4["Unsettled Lent Money (Receivables)"]
    end

    subgraph Liabilities ["Total Wealth Liabilities"]
        L1["Credit Card & Overdraft Debts (Balance < 0)"]
        L2["Outstanding Loan Principals"]
        L3["Unsettled Borrowed Money (Payables)"]
    end

    Assets --> Plus["(+) Sum Converted to Main Currency"]
    Liabilities --> Minus["(-) Sum Converted to Main Currency"]
    Plus --> NetWorth["Live Net Worth = Assets - Liabilities"]
    Minus --> NetWorth
```

### 5.4 Time Deposits Lifecycle & Balance Recovery Cascade
When a certificate / time deposit is created, principal deduction transactions are tagged with `[cert:<id>]`. Yield payouts collected over time are similarly tracked. Upon deletion of a certificate:
1. All linked transactions (both initial principal deduction and collected interest payments) are identified in `AppDatabase.transactions`.
2. Each transaction is deleted using `DBHelper.applyDeleteTransactionWithBalance`, reversing the balance delta on the linked bank account.
3. In-memory accounts are updated via `_patchAccountBalance`, restoring the account balance exactly to its pre-deposit state without leaving orphan transaction logs.
4. Payout reminders are scheduled through `CertificateReminderService` on the collection due date and optionally 2 days early at the designated `reminder_time`.

### 5.5 Account & Card View Partitioning
Accounts and cards are presented cleanly across dedicated views:
- **Home Screen Carousels:** The Home screen features two dedicated horizontal carousels:
  1. **Accounts Carousel:** Displays non-card liquid accounts (`app.accounts.where((a) => !a.isCard)`: Bank, Cash, Savings, Digital Wallet, Gold) with a dedicated "+ Add Account" action tile.
  2. **Cards Carousel:** Displays registered cards (`app.accounts.where((a) => a.isCard)`: Debit, Credit, Prepaid) with card numbers, contactless indicators, effective balances, and a dedicated "+ Add Card" action tile.
  Both carousels link their "Manage →" actions via `AppProvider.accountsTabNotifier` (`0` for Accounts, `1` for Cards) directly into the `AccountsScreen`.
- **Accounts Tab - Accounts & Cards Views:** `AccountsScreen` hosts two synchronized sub-tabs:
  1. **Accounts Tab (`_tabIndex = 0`):** Full dashboard of all asset-holding liquid accounts.
  2. **Cards Tab (`_tabIndex = 1`):** Complete management of Debit, Credit, and Prepaid cards with inline type badges placed beside card names.

### 5.6 Transaction Relogic & Transfer Flow
Modern banking separates store-of-value accounts from payment instruments:
- **Card Balance Display in Transactions:** In `AddTransactionScreen` and `AccountCardPicker`, debit cards dynamically display their linked bank account's live balance (`app.getEffectiveBalance(acc)`). When an expense is paid using a card, the transaction records `accountId = card.id`, and `applyAddTransactionWithBalance` redirects the deduction to the linked bank account (`linkedAccountId`).
- **Transfer Isolation:** `AddTransactionScreen` Transfer mode strictly filters transferable accounts to `!a.isCard && !a.isGold`. Cards and physical commodities are excluded from both source and destination pickers, enforcing transfers to take place solely between liquid accounts (Bank, Cash, Digital Wallet, Savings).
- **Soft Keyboard Collision Prevention:** Transaction and transfer amount fields enforce `keyboardType: TextInputType.none` and trigger `FocusScope.of(context).unfocus()` on tap, ensuring the custom `AppNumericKeypad` is always visible without keyboard popups.

### 5.7 Fault-Tolerant Backup & Restore Architecture
Backup files (`.zip`, or encrypted `.enc` wrapping the `.zip` bytes) bundle `backup.json` alongside raw binary invoice scans/PDFs under `invoices/`, supporting full snapshots or selective backups by domain (while keeping full restore backward compatibility with legacy `.json` and JSON-in-`.enc` files):
- **Direct Byte Stream Parsing:** `AppProvider.pickAndParseBackupFile` parses bytes directly from `PlatformFile.readAsBytes()` (with fallback to `File(path)`), ensuring compatibility across Android scoped storage and files lacking extensions. Auto-detects `EXPENSY_ENC_V1` encryption, `PK\x03\x04` ZIP archives, and legacy UTF-8 JSON payloads.
- **Universal Table Recognition:** The file validation checks against all 20 schema tables and metadata markers (`selective`, `version`, `invoices`, `invoice_files`, `lended_payments`), preventing legitimate backups from being rejected.
- **Selective Routing Guard:** When a backup is identified as selective (`backupData['selective'] == true`), the UI automatically routes to `_SelectiveRestoreSheet`, displaying category toggles and preventing accidental destructive full-database wipes.
- **Notification Service Safe Degradation:** All notification services (`DailyReminderService`, `CertificateReminderService`, `CreditReminderService`, `LoanReminderService`, `LendedNotificationService`, `BudgetNotificationService`) wrap platform calls in defensive `try/catch` handlers. Platform-specific `LateInitializationError` cannot crash database restore routines.

---

## 6. Battery, Background & Resource Management

1. **Lifecycle-Aware Timer Pausing:**
   - `_MainShellState` implements `WidgetsBindingObserver`.
   - On `AppLifecycleState.paused` or `AppLifecycleState.detached`, `AppProvider.pauseAutoPayTimer()` terminates Dart VM timer wakeups.
   - On `AppLifecycleState.resumed`, `AppProvider.startAutoPayTimer()` immediately checks auto-pay and restarts the 1-minute loop.

2. **Network Request Throttling:**
   - `ExchangeRateService.shouldAttemptFetch()` prevents repeated HTTP calls to `open.er-api.com` and metals APIs. If a fetch fails (e.g. offline, timeout), a 15-minute cooldown is enforced before another background attempt is permitted.

3. **In-Isolate Database Execution & Multi-Engine Lock Safety:**
   - All SQLite queries and schema migrations run through `NativeDatabase.createInBackground(file, setup: _configureSqlite)` in Drift, configuring `busy_timeout = 10000`, `journal_mode = WAL`, `synchronous = NORMAL`, and `foreign_keys = ON` before `onCreate`/`onUpgrade` so concurrent main-UI and WorkManager engines never fail with `SqliteException(5): database is locked`. `onCreate` runs inside an atomic transaction, `WorkmanagerService` delays its first periodic run by 30 minutes, and `AppProvider._retryOnDbLock` resets the singleton via `DBHelper.resetInstance()` to clear any cached Drift `_migrationError`.

4. **Memoized Filter Caching & v1.4.0 Features:**
   - `TransactionsScreen` memoizes the unified search and sort pass across transactions, lended items, savings contributions, and loans via `_lastFilterSignature`, eliminating redundant loop evaluations on every widget rebuild or cursor animation.
   - `NotificationCore` (`lib/services/notification_core.dart`) consolidates plugin initialization, timezone setup, deterministic `stableHash`, DST-safe date math (`subtractDaysCalendar`, `toUtcTZDate`), and fallback scheduling while preserving warm deep-link tap callbacks.
   - `AppLockGate` wraps the app at `MaterialApp.builder` so all cold-start routes and deep-links respect PIN/biometric locking (strict digit PIN validation + 5-attempt / 30s lockout cooldown).
   - v1.4.0 (Schema v34) adds recurring pause/resume (`is_paused`), variable-amount pay (`overrideAmount`), undo paid recurring (`MarkPaidResult` + `undoPaidRecurring` using `recurring_history.transaction_id`), offline Arabic OCR (`Tesseract4Android 4.9.0` via JitPack + bundled `ara.traineddata` + `ExifInterface` + background `ExecutorService` + `runOcrMulti` up to 5 pages + hardened `InvoiceOcrParser`), **152 sovereign currencies** (`currencyDecimals` `0/2/3` + Fawaz FX fallback), **87 append-only category icons**, `monthStartDay` `1–30` with `_cycleDate()` clamping, `AppCategory.excludeFromTotals` (filtered strictly in Budgets, `overallMonthlyBudgetPacing`, Insights Spending Forecast, & Daily Spendings while retaining full monthly totals), `confirmRevealBalances` biometric/PIN gate, `FintechSearchBar` / `CollapsibleFintechSearchBar`, `FintechCurrencyField`, `FintechTimeField`, upgraded clearable `FintechDateField` & `AmountInputField`, standardized `AppDropdown`, unified `FintechDialog` & `r=16` fields / `r=14, h=48` buttons across screens/sheets/onboarding/export, Certificates & Credit Cards due-date surfacing, encrypted backups & nudge, **Merge Restore** (`AppDatabase.mergeBackup`, skip-by-ID), **persistent Undo Restore** (surviving restarts & Factory Reset), **hardened `ExpensySafPlugin`/`SecretStore`/UUID auto-backup locking/atomic invoice temp-dir swap**, **hardened CSV/TrackWallet/GreenStash importers (`ImportResult`, duplicate skipping, atomic GreenStash batch)**, `test/fixtures/expensy_v34_full_golden.json` & `test/backup_restore_comprehensive_test.dart`, Wrapped month browser & PNG export, global `formatAmountMasked`, and **`1,740` ARB keys** across all 12 locales.

---

## 7. Onboarding & Navigation Layout Metrics

### 7.1 Modern Fintech Onboarding Architecture
The initial onboarding experience runs as an indexed stack of seven fintech steps with reactive conditional branches:

```mermaid
flowchart TD
    Step0["Step 1: Choose Language\n(Immediate persistence)"] --> Step1["Step 2: Welcome & Restore"]
    
    Step1 -->|Restore Backup Success| Step6["Step 7: Notifications Access\n(Allow / Maybe Later)"]
    Step1 -->|Start Fresh| Step2["Step 3: Name Entry\n(Validation & Haptic feedback)"]
    
    Step2 --> Step3["Step 4: Default Currency\n(Hero card + Popular chips + Full picker)"]
    Step3 --> Step4["Step 5: Account Setup\n(Name, Type, Balance, Color)"]
    
    Step4 -->|Type == 'bank' & Continue| Step5["Step 6: Debit Card Creation\n(Live realistic preview, cardholder, last4, expiry)"]
    Step4 -->|Skip for now| Step6
    Step4 -->|Type != 'bank'| Step6
    
    Step5 -->|Continue / Skip| Step6
    Step6 --> Complete["Finish Setup -> MainShell"]
```

### 7.2 Navigation Metrics & Dynamic Clearance
`NavMetrics` (`lib/utils/nav_metrics.dart`) decouples bottom navigation height and system window insets from individual screens:
- **`NavBarFrame`:** Anchors the floating navigation bar with responsive bottom margins and device window insets.
- **`NavAwareFabLocation`:** Position floating action buttons dynamically above the floating navbar factoring text direction (`LTR`/`RTL`) and `NavMetrics.fabBottomOffset(context)`.
- **`NavMetrics.scrollBottomPadding(context)`:** Injects dynamic bottom scroll padding across all list views to prevent content occlusion.
