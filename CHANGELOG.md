# Changelog

## [1.4.0] - 2026-12-25

### Backup, Restore, Merge Restore, External Importers & SAF Hardening
- **Native Android SAF & KeyStore (`plugins/expensy_saf`, `MainActivity.kt`)**:
  - Fixed delete-before-rename backup loss in `ExpensySafPlugin.writeFile` (writes verified `.part` temp file using neutral `application/octet-stream` MIME and `"w"` mode to avoid `.zip.part.zip` suffixes and cloud SAF `"wt"` failures; cleans up failed `.part` files before touching existing final file).
  - Eliminated executor thread leak (`daemon` + `executor.shutdown()` + `removeActivityResultListener` on detach), moved `checkAccess` / `pickDirectory` post-result / `releaseDirectory` / `SecretStore` off the main thread, stopped swallowing `takePersistableUriPermission` `SecurityException`, caught `ActivityNotFoundException`, and verified read+write permissions.
  - Synchronized `SecretStore.kt` KeyStore access (`synchronized(SecretStore::class.java)`), removed key generation inside `getSecret`, and switched `.apply()` to `.commit()`. Added `isDestroyed || isFinishing` guard in `MainActivity.kt` before `pending.success(...)`.
- **Auto-Backup & WorkManager Reliability (`auto_backup_service.dart`, `workmanager_service.dart`)**:
  - Replaced PID-only lock with cross-isolate UUID run-token lock (`ab_lock_token`, `ab_lock_pid`, `ab_lock_ms`) with post-write verify delay and owner-checked release in `finally` to block same-PID foreground + WorkManager races.
  - Preserved WorkManager `Result.retry()` by only calling `scheduleNext(force: true)` on success, skipped, or permanent errors; added `SqliteException(5)/(6)` retry + `AppDatabase.resetInstance()` in `WorkmanagerService`, and fixed backward/forward `wm_autopay_registered_ms` clock-jump handling.
  - Isolated SAF retention pruning (`_pruneRetentionSafely`) with strict regex `^expensy_auto_\d{8}_\d{6}\.(zip|enc|json)$`, stale `.part` cleanup (`>1h`), `retention` clamping (`1..365`), `ab_enabled` / lock-token re-check before writing `ab_last_*`, SAF URI release in `disableAndClearConfig()`, guarded `jsonDecode(settingsRaw)`, and DST-safe `nextRunAt`.
- **Core Backup Services (`backup_encryption_service.dart`, `invoice_storage_service.dart`, `backup_builder.dart`, `backup_validator.dart`)**:
  - Kept `EXPENSY_ENC_V1` wire format unchanged while rejecting empty passwords on encrypt, using `Random.secure()` for 16-byte salt, raw-byte header comparison, `Uint8List.sublistView`, distinct auth vs corruption/OOM errors, and UTF-8 BOM stripping.
  - Upgraded `InvoiceStorageService` with pre-read `f.length()` check + `ExportedInvoiceFiles` (`exportFilesWithReport`), atomic temp-dir staging & rollback swap on restore (propagating write/decode errors), segment-based `isSafeRelativePath`/`normalizeRelativePath` (`p.isWithin`, allowing `receipt..1.jpg`, blocking `..` segments/Windows drive letters/NUL), and magic-byte `.png`/`.webp`/`.jpg` fallback detection.
  - Upgraded `BackupBuilder` with `BackupArtifact.skippedInvoiceFiles`, compact `jsonEncode`, `.pdf` `noCompress`, single-wrapper-folder ZIP support, ignoring `.json` under `invoices/`, UTF-8 BOM stripping, 64 MB/512 MB decompressed size caps, and direct `decodeInvoiceFilePaths`.
  - Hardened `BackupValidator` to reject invalid/float/`<=0`/future versions, empty/metadata-only non-selective payloads, and non-`List` tables; warn instead of mass-orphaning on missing parent tables in selective backups; and validate all FKs (`loans`, `savings`, `lended_money`, `categories`, `to_account_id`, `budgets`, `recurring`, `certificates`, `recurring_history.transaction_id`, category `parent_id` depth/cycles, missing invoice files).
- **Database Schema v34 Migrations, Merge Restore & Models (`app_database.dart`, `db_helper.dart`, `models.dart`)**:
  - Fixed **critical `< v28` upgrade crash (`no such column: parent_id`)** by guarding `_repairOrphanSubcategories()` behind `_hasColumn('categories', 'parent_id')`, passing `fromVersion: from` in `if (from < 28)`, and adding idempotent column guards (`parent_id`, `is_paused`, `transaction_id`, `exclude_from_totals`).
  - Added idempotent `onUpgrade` index creation (deduplicating `net_worth_snapshots.date` before `UNIQUE INDEX idx_nws_date`).
  - Hardened `importSelective` so missing `categories` never resurrects defaults and D2 orphan `recurring_history` cleanup requires both `recurring_history` and `recurring_payments` present.
  - Hardened `runDataMigrationDataFixes` and backup version parsing (missing/null `version` defaults to `currentSchemaVersion` rather than `1`), tightened D1 transfer pairing with collision-free IDs, verified D5 parent existence & `type != 'gold'`, coerced JSON booleans/lists in `_normaliseBackup`/`insertMap`/`updateMap` (with `validCols` filtering on `updateMap`), delegated `deleteAccount` to `deleteAccountCascade`, and switched all 20 models in `lib/models/models.dart` to safe `DateTime.tryParse`/bool/int readers.
  - Added **`AppDatabase.mergeBackup` / `MergeRestoreResult`** (skip-by-ID conflict policy, parent-before-child `dependencyOrderTables`, preserves existing account balances, applies atomic deltas only for truly new transactions on pre-existing non-gold accounts, returns `insertedInvoiceIds`), **`batchImportSavingsGoalsAndContributions`**, and restored `counterpartTransferGroupIds` / `paidViaParentAccountIds` in `restoreAccountSnapshot`.
- **Provider Restore, Persistent Undo, CSV & External Importers (`app_provider.dart`)**:
  - Added `load({bool skipSideEffects = false})` so restore/undo/merge/import/factory-reset reload DB state cleanly without triggering auto-pay, certificate payouts, reminders, or unawaited auto-backup catch-up.
  - Persisted `lastPreRestoreSnapshotPath` in `SharedPreferences` (`last_prerestore_snapshot_path`) with fallback newest-file scan and `canUndoRestore`; kept pre-reset snapshot on disk during `factoryResetAllData` while cancelling budget/lended notifications and clearing `pending_installment_celebrations`.
  - Added `mergeBackupData`, `pickBackupFileBytes`, `parseBackupBytesWithPassword`, `decodeTextBytes` (UTF-8 → Latin-1), full RFC-4180 multi-line `parseCsvRows`, `countFilteredExportTransactions`, `ImportResult`, async isolate ZIP packing/unpacking, magic-byte sniffing, `_mergeRestoredSettings` (`onboarded` / `lastManualBackupMs` preservation), selective `invoices` wipe guard, `_retryOnDbLock` for `SqliteException(5)/(6)` (snapshot created outside retry), and `runAutoBackupNow` re-entrancy guard.
  - Upgraded **Generic CSV**, **TrackWallet CSV**, and **GreenStash JSON** importers with pre-validation/atomic commits, strict calendar date validation (`auto`/`dmy`/`mdy`/`ymd`), `currencyDecimals` (incl. 3-decimal comma decimals), transfer/subcategory handling, `balanceAccountIdFor` debit redirect, `gold` guards, and best-effort duplicate skipping. Upgraded Expensy CSV export (`currencyDecimals`, transfer semantics, BOM + `Subcategory` template).
  - Fixed `deleteAccountWithUndo` to restore counterpart transfer group IDs, `paid_via_account_id`, pinned widget membership, and credit reminders.
- **Dialogs, UI Flows, 12-Locale Parity (`1,740` Keys) & Tests**:
  - Converted `showBackupPasswordDialog` to a `StatefulWidget` (visibility toggle, inline empty/wrong-password retry, proper controller disposal) and added `showCreateBackupPasswordDialog` (`lib/widgets/shared_widgets.dart`).
  - Added **`+35` new ARB keys** across all 12 locales (**`1,740` keys each**), updated `backup_replaceDataWarning`, regenerated `app_localizations*.dart`, and updated `test/v140_audit_and_features_test.dart`.
  - Added committed 20-table Schema v34 golden fixture `test/fixtures/expensy_v34_full_golden.json`, replaced hardcoded brain-path tests in `subcategories_and_migrations_test.dart` and `database_lock_restore_test.dart`, added `AppDatabase.setInstanceForTesting(null)` in `test/v126_audit_fixes_test.dart`, and added `test/backup_restore_comprehensive_test.dart`.
- **Offline Bundled App Fonts Fix (`assets/fonts/`, `pubspec.yaml`, `app_theme.dart`, `settings_screen.dart`)**:
  - Fixed font switching silently failing on device since v1.2.3 (when `GoogleFonts.config.allowRuntimeFetching = false` was enabled for F-Droid compliance without bundling font assets).
  - Bundled all 9 selectable font families (`Plus Jakarta Sans`, `DM Sans`, `Inter`, `Nunito Sans`, `Space Grotesk`, `Outfit`, `Sora`, `Poppins`, `Nunito` — weights `400`–`800`, `400`–`700` for Space Grotesk; 44 static TTF files, `4.63 MB` raw) under `assets/fonts/` and registered them under `flutter: fonts:` in `pubspec.yaml`.
  - Added `resolveFontFamily()` in `lib/theme/app_theme.dart`, applied the selected font synchronously via `ThemeData(fontFamily: ..., textTheme: baseTextTheme.apply(fontFamily: ...))` (removing the runtime `google_fonts` import from `app_theme.dart` while keeping `GoogleFonts.config.allowRuntimeFetching = false` in `lib/main.dart`), and rendered each font chip in `SettingsScreen` using its own font family.

### Database Concurrency & Backup Restore Lock Fix
- **Fixed `SqliteException(5): database is locked` during first-launch creation & Backup Restore**:
  - Added top-level `_configureSqlite` `setup:` callback on `NativeDatabase.createInBackground` (`lib/database/app_database.dart`) setting `PRAGMA busy_timeout = 10000;`, `PRAGMA journal_mode = WAL;`, `PRAGMA synchronous = NORMAL;`, and `PRAGMA foreign_keys = ON;` **before** `onCreate`/`onUpgrade` run, and wrapped `onCreate` DDL in an atomic `transaction(...)`.
  - Added `initialDelay: const Duration(minutes: 30)` to `expensy_autopay_periodic` in `WorkmanagerService.initialize()` so a fresh-install WorkManager background engine never races `AppProvider.load()` opening `expensy.db` simultaneously.
  - Added `AppDatabase.resetInstance()` / `DBHelper.resetInstance()` and `AppProvider._retryOnDbLock` across `load()`, `restoreBackupData()`, and `restoreSelective()` to recover cleanly from Drift's permanently cached `_migrationError` if a transient lock occurs.
  - Added `test/database_lock_restore_test.dart` verifying concurrent dual-`AppDatabase` startup on the same SQLite file and full restore validation of the reported backup archive (`50` valid `recurring_history` rows; `2` orphaned rows pruned).

### Export Button Unification, Spending Forecast Exclusion & Form Field Standardization
- **Export Screen Button & Card Polish (`lib/screens/export_screen.dart`)**:
  - Unified primary `FilledButton.icon` and PDF Print/Share `OutlinedButton.icon` actions onto `minimumSize: const Size.fromHeight(48)` inheriting the theme `r=14` radius (removed pill `r=28`/`r=24` overrides).
  - Upgraded `_DateCard` from raw `GestureDetector` to `Material` + `InkWell(borderRadius: BorderRadius.circular(16))` with hairline border and ripple feedback.
- **Spending Forecast & Budget Pacing Exclusion (`excludeFromTotals`)**:
  - Updated `InsightsScreen` (`_computeInsights` / `_InsightsData`) with separate `forecastExp`, `forecastDailyAverage`, and `forecastCatMap` excluding whole transactions and split legs belonging to `AppProvider.excludedCategoryIds` (driving `projectedTotal`, `forecastColor`, and top-3 category projections; hidden when a category's forecast value is `0`). Full monthly totals (`thisExp`, `lastExp`, `thisInc`, `pctChange`, `expSpots`, `incSpots`, `biggestTx`, `thisCatMap`, `lastCatMap`, `thisSubcatMap`, `topCats`), Wrapped, Statistics, Yearly Analysis, PDF reports, `accountStats`, and account balances remain 100% unfiltered.
  - Fixed `AppProvider.overallMonthlyBudgetPacing` to skip budgets whose `categoryId` is in `excludedCategoryIds` so an ignored category's budget allowance never inflates overall Safe-to-Spend `totalAllowance`.
- **Shared Form Primitives & App-Wide Unification (`r=16` Fields, `r=14` / `h=48` Buttons)**:
  - Upgraded **`FintechDateField`** (`lib/widgets/fintech_components.dart`) to `r=16`, filled `surfaceContainerHighest`, `contentPadding: (16, 12)`, widened nullable `value`, and added optional `onClear`, `placeholder`, and `enabled`.
  - Added **`FintechTimeField`** (`lib/widgets/fintech_components.dart`) matching `FintechDateField` & `AppDropdownFormField` (`r=16`, filled, `showTimePicker`, optional `onClear`, `placeholder`, `formatOverride`, `enabled`).
  - Added **`FintechCurrencyField`** (`lib/widgets/shared_widgets.dart`) with `InputDecorator` + `InkWell(r=16)`, `minHeight: 56`, trailing dropdown chevron, symbol deduplication, and `showCurrencyPicker`.
  - Upgraded **`AmountInputField`** (`lib/widgets/shared_widgets.dart`) to inherit theme `r=16` with optional `textStyle`, `helperText`, `suffixIcon`, `prefixIcon`, `showKeypadInitially`, `allowNegative`, `errorText`, `onSubmitted`, `focusNode`, `focusedBorderOverride`, `readOnlyDisplay`, `hideBorder`, `showKeypadToggleIcon`, `fillColor`, and `useFormStyle`.
  - Standardized **`AppDropdown`** (`lib/widgets/shared_widgets.dart`) to `r=16` and default `padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8)` (removed all 7 redundant overrides in `SettingsScreen`).
  - Unified all 6 form sheets (`certificate_sheet`, `credit_card_settlement_sheet`, `invoice_sheet`, `preset_sheet`, `savings_goal_sheet`, `split_transaction_sheet`) and 18 screens (`add_transaction_screen`, `accounts_screen`, `budget_screen`, `categories_screen`, `recurring_screen`, `recurring_detail_screen`, `loans_screen`, `loan_detail_screen`, `lended_screen`, `lended_person_screen`, `assets_screen`, `wishlist_screen`, `savings_goal_detail_screen`, `settings_screen`, `backup_screen`, `onboarding_screen`, `wrapped_screen`, `currency_converter_screen`) onto the shared primitives and theme button geometry.
  - Replaced custom `_FintechPrimaryButton` / `_FintechSecondaryButton` in `OnboardingScreen` with standard theme-styled `FilledButton` / `OutlinedButton` (`Size.fromHeight(48)`, `r=14`).
  - Appended regression tests in `test/v140_fixes_17_test.dart` covering `overallMonthlyBudgetPacing` exclusion, `InsightsScreen` Spending Forecast exclusion, `FintechCurrencyField` / `FintechTimeField` / clearable `FintechDateField`, and `ExportScreen` button theme inheritance.
  - Wrapped the `InsightsScreen` Daily Average card `Column` in `Expanded` to prevent horizontal `RenderFlex` overflow (discovered by widget test at `0.25px`). Stayed on **`1.4.0+25`**.

### Database Schema v34 & 17-Item Quality, OCR & Localization Fixes
- **Schema v34 (`AppDatabase.currentSchemaVersion = 34`)**:
  - Added nullable `transaction_id` column to `recurring_history` (`RecurringHistoryEntry.transactionId`) and `exclude_from_totals` integer column (default `0`) to `categories` (`AppCategory.excludeFromTotals`), with idempotent `onUpgrade` guards and `_normaliseBackup` defaults (20 active Drift tables).
- **Recurring Payments, Undo Paid & UI Polish**:
  - Added `MarkPaidResult` (with `undo` closure) and `AppProvider.undoPaidRecurring(r, entry)` supporting regular transactions, paired transfer legs, and final-installment recovery; `RecurringPaymentProcessor` records `transactionId` for auto-paid entries.
  - Enabled Undo on the latest `'paid'` (with `FintechDialog` confirmation) and `'skipped'` history rows in `RecurringDetailScreen`.
  - Fixed `RecurringScreen` action-row trailing alignment in LTR & RTL, added `AppHaptics.tap` on custom-amount Pay, and wired `app.settings.compactLists` across `RecurringScreen` and `TransactionsScreen` (`_ContributionTile`).
- **Offline Arabic OCR & Receipt Parsing Pipeline**:
  - Added `cz.adaptech.tesseract4android:tesseract4android:4.9.0` (via JitPack), `androidx.exifinterface:exifinterface:1.3.7`, ProGuard keep rules, and bundled `tessdata_fast` Arabic model (`android/app/src/main/assets/tessdata/ara.traineddata`, ~1.43 MB).
  - Rebuilt `MainActivity.kt` invoice channel pipeline on a single background `ExecutorService` with 24h cache cleanup, all-8 EXIF orientation normalization, two-pass OOM-safe bitmap decoding, thermal-receipt scaling (`1200/2400`, `q=82`, skipping re-compression on upright `<= 650 KB` files), spatial Y-bucket ML Kit row formatting, multi-page OCR (`runOcrMulti`, up to 5 pages prioritizing page 1 + last), and offline Tesseract `ara` fallback/merge.
  - Hardened `InvoiceOcrParser`: eliminated `PEN` false positives on `S/N:`/`S/A`/`S/O`, added full 152-currency ISO3 & symbol precedence (`R$`, `C$`, `A$`, `E£`, `£E`, Arabic/regional symbols), Tier-1/2/3 total scoring skipping `Subtotal`/`Tax`/`Cash`/`Change`, Arabic-Indic/Persian digit normalization, EU/US/space/3-decimal amounts, vendor boilerplate filtering, 2-digit/named EN+AR/CJK dates, and `preferMonthFirst`.
  - Updated `InvoiceStorageService` & `InvoiceSheet` to pass `langHint`, run multi-page gallery OCR up to 5 pages, auto-fill empty titles from vendor + date, and format amounts with `currencyDecimals`.
- **152 Currencies, FX Fallback & 87 Category Icons**:
  - Expanded `kCurrencies` from 67 to **152 sovereign currencies** (+85 unique codes), added ISO 4217 minor-unit `currencyDecimals()` (`0`/`2`/`3` digits, wired into `CurrencyConverterScreen` and `InvoiceSheet`), added Fawaz `currency-api` fallback when `open.er-api.com` fails, and skipped redundant gold retries after failed refreshes.
  - Appended **30 new icons** to `kCategoryIconOptions` (`57 -> 87`, strictly append-only to preserve 1-based `iconCodePoint` indices).
- **Security, Smart Suggestions, Cycle Days & Excluded Categories**:
  - Fixed `AppLockScreen._recordFailure()` to read `getFailedAttempts()` (`1..4`, locking at `5`) instead of lockout seconds.
  - Removed `autoMaskOnLaunch` setting & ARB keys; added shared `showVerifyPinDialog` and `confirmRevealBalances` (biometric-first with PIN fallback) gating balance reveals in `HomeScreen`, `SettingsScreen`, and `WrappedScreen`.
  - Reorganized **Budget Alerts**, **Budget Alert Threshold**, **Daily Reminder**, and **Daily Reminder Time** under **Reminder Controls** in `SettingsScreen`.
  - Extended `monthStartDay` cycle support from `1–28` to **`1–30`** with `_cycleDate()` clamping across `billingMonthRange` and `getPreviousPeriodStart` (contiguous across Feb 28/29 with zero March drift).
  - Added `AppCategory.excludeFromTotals` (with subcategory inheritance) filtered strictly in **Budgets** (`budgetSpentInPeriod`, `_checkBudgetAlert`) and **Daily Spendings** (`calendarMonthData.dayExpenses`, `zeroSpendDays`, `HomeScreen._dailyExpense`, `TransactionsScreen.dayTotals`), while retained in full monthly totals, Wrapped, Statistics, Insights, Yearly Analysis, PDF reports, `accountStats`, and account balances.
  - Upgraded `suggestCategoryForDescription` with Unicode-aware tokenization (`[^\p{L}\p{N}]+`), category-name fallback (raw + localized), strict type matching, and prefilled/type-switch re-suggestion in `AddTransactionScreen`.
- **UI Unification & 12-Locale ARB Parity (`1,705` Keys)**:
  - Added `FintechSearchBar` & `CollapsibleFintechSearchBar` (`TextAlignVertical.center`, focus highlight, 150ms clear button) across `TransactionsScreen`, `InvoicesScreen`, and `showCurrencyPicker`.
  - Enhanced `FintechDialog` (`body`, `actions`, `contentPadding`), migrated raw `AlertDialog`s across screens/widgets to `FintechDialog`, unified theme `InputDecoration`/`Button`/`Chip` radii (`r=16`/`r=14`/`r=12`), reused `SectionHeader`/`StatusBadge`/`FintechCard`, converted switches to `SwitchListTile.adaptive`, and RTL-flipped trailing chevrons.
  - Wired all 85 `currency_*`, 30 `catIcon_*`, and 8 UI keys (removing 2 `autoMaskOnLaunch` keys) across all 12 ARB locales for **`1,705` exact non-`@` keys per locale** (0 `TODO(l10n)` markers remain).
  - Updated `test/v130_polish_and_settings_test.dart` & `test/v140_audit_and_features_test.dart` and added `test/v140_fixes_17_test.dart`. Stayed on version **`1.4.0+25`**.

### Database Schema v33 & New Features
- **Schema v33 (`AppDatabase.currentSchemaVersion = 33`)**:
  - Added `is_paused` column to `recurring_payments` (`RecurringPayment.isPaused`, round-tripped via `toMap`/`fromMap`/`copyWith`, with backup normalization).
  - Formally registered `LendedPayments` and `Invoices` in `@DriftDatabase(tables: [...])` and removed the legacy inert `AssetItems` table definition (20 active Drift tables).
- **Recurring Payments Pause & Variable-Amount Pay**:
  - Added `AppProvider.toggleRecurringPaused(id)` (cancels pending alarms while paused, reschedules on resume, skips auto-pay while paused) and `markRecurringPaid(overrideAmount:)` for variable bills.
  - Added plural/singular-safe `RecurringPayment.monthlyEquivalent()` (guards `freqVal <= 0`).
- **Financial Calendar & Yearly Analysis Upgrades**:
  - Surfaced active **Certificates** (`certificatesDueOnDay`) and **Credit Cards** (`creditCardsDueOnDay`) due dates across Calendar and Yearly forecast views.
- **Encrypted Manual Backups & Smart Backup Nudge**:
  - Added password-protected manual backup support and `AppProvider.shouldShowBackupNudge` (triggers when `>= 20` transactions, auto-backup disabled, no backup in 30 days, and not snoozed).
- **Expensy Wrapped Month Browser & PNG Export**:
  - Added month-by-month browsing in `WrappedScreen` and shareable PNG image export.
- **Invoices Search/Sort, Transactions Date/Sort & Export Filters**:
  - Added search and sort controls to `InvoicesScreen`, date/sort filters to `TransactionsScreen`, and expanded filter options in `ExportScreen`.

### Security, Notifications & Core Audit Fixes
- **`AppLockGate` & `AppLockService` Hardening**:
  - Mounted `AppLockGate` globally at `MaterialApp.builder` so cold-start routes, shortcuts, and deep-links cannot bypass the lock screen.
  - Enforced strict digit-only PIN validation (`^\d{4,6}$`, rejecting `'-123'`, `'+123'`, `'0x12'`), persisted failed-attempt counter (`maxFailedAttempts = 5`), and clock-skew-safe 30s lockout cooldown.
- **`NotificationCore` Single-Init Consolidation**:
  - Introduced `lib/services/notification_core.dart` as the single shared `FlutterLocalNotificationsPlugin` initializer, timezone guard, deterministic 28-bit `stableHash`, DST-safe `subtractDaysCalendar` / `toUtcTZDate`, `scheduleWithFallback`, and `purgeRange`/`cancelByPayloads` helper.
  - Preserves warm `onNotificationTap` callbacks across repeated `ensureInitialized()` calls.
- **Financial, DST & Backup/Restore Bugfixes**:
  - Fixed `Certificate.nextUncollectedPeriodDate` DST fall-back handling using pure calendar dates (eliminates 23:00 loops).
  - Hardened `AppProvider.updateTransfer` to reject same effective balance-holding accounts (`effFromId == effToId`) and missing exchange rates before deleting existing legs.
  - Fixed `AppProvider.purchaseWishlistItem(useLinkedGoal: true)` to avoid double-charging the linked bank account and refund excess goal funds when `goal.currentAmount > txAmount`.
  - Updated `AppProvider.budgetPacing` / `_computeBudgetPacing` to respect custom `AppSettings.monthStartDay` (`1–28`).
  - Verified `AppDatabase.importSelective` from `< v28` backups never corrupts untouched live `accounts`, while `importAll` unconditionally clears tables missing from legacy backups (including `invoices`).

### UI/UX, AMOLED, RTL, Global Masking & Performance
- **Shared Fintech Design Primitives & Brightness-Aware Palette**:
  - Added `FintechCard`, `PeriodNavigatorBar`, `FilterPill`, and `ActionPill` in `lib/widgets/fintech_components.dart`, and `AmountInputField` in `lib/widgets/shared_widgets.dart`.
  - Added brightness-aware semantic color helpers (`successColor`, `dangerColor`, `warningColor`, `assetsColor`, `lendedAccentColor`, `wishlistAccentColor`, `wrappedAccentColor`, `tabAccentColor`, `loanAccentColor`, `skipWarningColor`, `invoiceAccentColor`) and contrast helper `onColorFor(Color bg)` in `lib/theme/app_theme.dart`.
- **Global Balance Masking & Safe Dropdowns**:
  - Standardized privacy masking through `formatAmountMasked(..., overrideMask:)` and `kMaskedBalance` (`'• • • • • •'`).
  - Hardened `AppDropdownFormField` with `effectiveValue` guard and `ValueKey` so switching items/values never triggers an `AssertionError`.
- **AMOLED, RTL & Power Optimizations**:
  - Completed AMOLED surface/border alignment, RTL layout polish, and caching/perf refinements across list views and providers.

### 100% 12-Locale ARB Overhaul & Regression Tests
- Completed full 12-locale localization overhaul (`ar, bn, de, en, es, fr, hi, it, ja, pt, ru, zh`) at **`1,584` keys per locale** with exact key parity, zero empty values, and zero dropped `{placeholders}`.
- Added `test/v140_audit_and_features_test.dart` covering Schema v33, recurring pause/override pay, DST safety, `AppLockService`, `NotificationCore`, transfer/wishlist/budget-pacing/backup regressions, balance masking, `AppDropdownFormField`, and 12-locale ARB parity.
- Bumped `pubspec.yaml` version to **`1.4.0+25`**.

## [1.3.0] - 2026-12-20

### ZIP Backup Archives, Auto Backup Reliability & Clock-Skew Hardening
- **Self-Contained `.zip` Backup Archives (and ZIP-in-`.enc`)**:
  - Promoted `archive: ^3.6.1` to a direct dependency in `pubspec.yaml` and updated `BackupBuilder`, `BackupEncryptionService`, `InvoiceStorageService`, and `AppProvider` to package Full, Selective, Auto Backup, and pre-restore safety snapshots as `.zip` archives containing `backup.json` plus raw binary `invoices/<id>/<file>` images and PDFs (encrypted `.enc` files now wrap raw `.zip` bytes with PBKDF2 + AES-GCM-256).
  - Maintained 100% backward compatibility on Restore (and Onboarding Restore) for legacy `.json` and legacy JSON-in-`.enc` backups, including base64 `invoice_files`.
  - Updated `AppDatabase.importAll` to clear `invoices` and `lended_payments` unconditionally alongside `net_worth_snapshots`, and wiped local `<appDocs>/invoices/` cleanly on Full Restore, Selective `invoices` Restore, and `factoryResetAllData`.
  - Updated all 4 JSON-specific backup copy strings across all 12 ARB locales (`backup_saveAsJson`, `backup_loadFromJson`, `backup_selectiveBackupDesc`, `onboarding_loadAPreviouslySaved`).
- **Auto Backup Fixes (`already_running`, Cold-Start Crash & Clock-Skew Drift)**:
  - Fixed `AutoBackupService` `already_running` collisions and stuck locks with in-process Future coalescing, PID-tagged 2-minute cross-process stale locks, backward clock-skew lower bounds (`runningSince <= nowMs`, `lastSuccessMs <= nowMs`, `storedNextMs - nowMs <= 25h`), calendar-cycle skip checks (afternoon manual backup no longer skips tonight's 2:00 AM run), `requiresStorageNotLow: false`, and `.part` temp file exclusion during retention pruning.
  - Enabled immediate backup when toggling Daily Auto Backup ON, wired `AppProvider.autoBackupRunning` to the Backup screen spinner, and routed `MainShell` resume catch-up through `AppProvider.runAutoBackupCatchUp()`.
  - Fixed Flutter 3.x cold-start crash in `plugins/workmanager/.../BackgroundWorker.kt` (`flutterLoader.startInitialization` before `FlutterEngine`), loaded `languageCode` in `WorkmanagerService` before auto-backup failure alerts, added clock-skew recovery for `expensy_autopay_periodic`, hardened `ExpensySafPlugin.kt` `writeFile` for lazy SAF providers, and added ProGuard keep rules for `dev.fluttercommunity.workmanager.**` and `com.ma.expensy.saf.**`.
- **Additional Stability Fixes**:
  - Fixed backward clock-skew freeze in `ExchangeRateService._isFresh()` / `shouldAttemptFetch()`.
  - Fixed backward clock-skew lock bypass and async PBKDF2 race in `AppLockGate` / `_autoCheckPin()` (`lib/screens/app_lock_screen.dart`), plus cleaned up lint warning.
  - Fixed false orphan recurring history warning in `BackupValidator` (separated `orphanHistory` from cumulative `orphanCount`).
  - Added `inexactAllowWhileIdle` fallback in `InvoiceWarrantyReminderService` when exact alarm permission is unavailable.

### Currencies & LATAM Support (Issue #39)
- Added **Peruvian Sol (`PEN`, symbol `S/`)** requested in [Issue #39](https://github.com/mina-android/Expensy/issues/39) along with major Latin American currencies (**`MXN`** `MX$`, **`COP`** `COL$`, **`CLP`** `CLP$`, **`ARS`** `AR$`) in `kCurrencies` (`lib/theme/app_theme.dart`), supporting 2-decimal standard formatting and live exchange rate conversion via `open.er-api.com`.
- Added `PEN` / `S/` / `S/.` detection to `InvoiceOcrParser._currencyPatterns` (avoiding false positives on `S$`).
- Verified existing **Spanish (`es`)** localization is complete (`1,158 / 1,158` keys, 0 missing) and wired into Onboarding & Settings for Spain and Peru users.

### Invoices Vault Polish, Scanner Fallback, Privacy Curtain, Recurring Sort/Undo, CSV Sheet & 11 New Settings
- **Invoices Vault UI & Yellow Theme**:
  - Removed the search bar on `InvoicesScreen`, replaced raw `ChoiceChip` filters with `FintechSegmentedControl` (`All` / `Active` / `Expired` with live counts), and switched the FAB to an icon-only `ExpandableFab` (`showLabel: false`) matching `FintechFab`.
  - Added `invoiceAccentColor(Brightness)` in `app_theme.dart` and applied it across `MoreScreen`, `InvoicesScreen`, and `InvoiceSheet`.
- **ML Kit Document Scanner & Camera Fallback**:
  - Replaced deprecated `startIntentSenderForResult` / `onActivityResult` with `ActivityResultLauncher` (`docScannerLauncher` + `cameraFallbackLauncher`) in `MainActivity.kt`, automatically falling back to native camera capture (`MediaStore.ACTION_IMAGE_CAPTURE` via `FileProvider`) with offline OCR whenever Play Services ML Kit Document Scanner is unavailable.
  - Added `CAMERA` permission (optional hardware feature) + `IMAGE_CAPTURE` `<queries>` in `AndroidManifest.xml`, ML Kit ProGuard keep rules in `proguard-rules.pro`, and typed `ScanDocumentResult` (`ScanStatus.ok | cancelled | error`) in `InvoiceStorageService` so cancellations no longer trigger an "unavailable" error.
- **Hide in Recent Apps Privacy Fix**:
  - Persisted `privacy_screen_enabled` in native Android `SharedPreferences`, applied both `FLAG_SECURE` and Android 13+ `setRecentsScreenshotEnabled(false)` in `MainActivity.onCreate()` before Flutter renders its first frame, and added an in-app `_showPrivacyCurtain` overlay in `AppLockGate` on `inactive`/`hidden`/`paused`.
- **Recurring Payments Sort & Undo Skip**:
  - Added a top-right Sort circle button and Fintech `SheetShell` sort popup (`due_asc`, `due_desc`, `amount_desc`, `amount_asc`, `frequency`, `name_asc`) persisted in `AppSettings.recurringSortBy`.
  - Added `AppDatabase.deleteRecurringHistoryEntry` / `DBHelper.deleteRecurringHistoryEntry`, `SkipRecurringResult`, and `AppProvider.undoSkippedRecurring`, wiring Undo both in the Skip snackbar (including final-installment deletion recovery) and on the latest skipped row in `RecurringDetailScreen`.
- **Backup Sync, Direct Generic CSV Import & Template**:
  - Added **Invoices Vault** and **Lent Repayments** counts to `BackupScreen`, added `'invoices'` to Selective Backup & Selective Restore, embedded `invoice_files` in `_createSafetySnapshot()` / `undoLastRestore()`, added an App Lock no-PIN restore lockout guard, and added orphan `lended_payments` detection + `invoice_files` count in `BackupValidator`.
  - Replaced standalone `CsvImportScreen` with direct native file picking + `_CsvColumnMapSheet` (`SheetShell`) over `BackupScreen` (`AppProvider.importGenericCsv` with pre-import safety snapshot) and added **Download CSV Template** (`AppProvider.saveGenericCsvTemplate`).
- **Exact Category Colors in Statistics & Insights**:
  - Added `exactCategoryChartColors` in `app_theme.dart` and updated `StatisticsScreen` and `InsightsScreen` to render each category's exact configured `Color(cat.colorValue)` with contrast-safe percentage labels.
- **11 New Settings & Preferences**:
  - Fixed per-module **Reminder Controls** (`recurringRemindersEnabled`, `creditRemindersEnabled`, `loanRemindersEnabled`, `certificateRemindersEnabled`, `lendedRemindersEnabled`, `invoiceRemindersEnabled`) being bypassed when adding, updating, paying, reopening, or undoing items in `AppProvider`; all 18 scheduling callsites now respect the global module toggles and cancel pending reminders when disabled.
  - Made the **What's included** section in `BackupScreen` collapsible (collapsed by default with animated chevron).
  - Moved **Expensy Wrapped** from `MoreScreen` to the top-right header of `HomeScreen` next to the hide-balance eye button, shown only on the last 3 days of the month.
  - Replaced raw `SegmentedButton` in `ExportScreen` with `FintechSegmentedControl` (`Excel` / `PDF` / `CSV`) and matched the CSV summary icon.
  - Fixed **Default Start Tab** in `MainShell.initState()` by syncing `app.tabIndexNotifier.value` before `didChangeDependencies()` runs (which previously reset `_index` back to `0`).
  - Removed **Date Format** control from `SettingsScreen`.
  - Fixed `AppProvider._loadRates()` gold-rate network leak when `rateSyncPolicy` is `manual` or `wifi_only` on cellular (also ensuring `ratesFetching` resets to `false` when no fetch runs).
  - Removed **Reminder Lead Time** control from `SettingsScreen` (defaulting to each module's standard advance reminder).
  - Updated `AppLockGate` to show `_showPrivacyCurtain` only on `hidden`/`paused` (not `inactive`) so pulling down the status bar or partial gesture swipes no longer flash the privacy screen, while OS `FLAG_SECURE` / `setRecentsScreenshotEnabled(false)` continue protecting Recent Apps.
  - Fixed `RecurringScreen` passing unsorted lists (`_filteredExpenses`, `_incomes`, `_transfers`) instead of the sorted `_shown` list.
  - Moved **Download CSV Template** into its own dedicated card section in `BackupScreen`.
  - Removed duplicate **Auto-Mask Balances on Launch** toggle from Security & App Lock (kept once under Preferences) and increased padding on all `AppDropdown` containers in `SettingsScreen`.
  - Fixed `BudgetNotificationService.showBudgetExceeded` silently dropping `75%`, `80%`, and `90%` budget warning alerts (previously returned early when `spent <= allowance`) and keyed `_alertedBudgetPeriods` per threshold tier so a warning does not suppress a later `100%` over-budget alert.
  - Wired `AppSettings.reminderLeadDays` through `NotificationService`, `CreditReminderService`, `CertificateReminderService`, and `InvoiceWarrantyReminderService` (replacing hardcoded 2-day / 7-day offsets).
  - Upgraded `AppProvider.suggestCategoryForDescription` with bidirectional substring matching, `note` fallback, and word/token overlap scoring weighted by frequency and recency (supports English and Arabic tokens).
  - Added backward-compatible `AppSettings` fields and `SettingsScreen` controls for **Monthly Cycle Start Day (`1–28`)**, **Number Formatting** (`standard` / `whole` / `compact`), **Date Format** (`system` / `DD/MM/YYYY` / `MM/DD/YYYY` / `YYYY-MM-DD`), **Default Start Tab**, **Budget Alert Threshold** (`75% / 80% / 90% / 100%`), **Rate Sync Policy** (`app_open` / `daily` / `wifi_only` / `manual` via native `isOnWifi`), **Granular Reminder Controls & Lead Time**, **Auto-Mask Balances on Launch**, **Smart Category Suggestions** (`AddTransactionScreen`), **Compact List Density** (`TransactionsScreen`), and **Danger Zone: Reset All Data** (`AppProvider.factoryResetAllData`).

### Toolchain, Framework & Dependency Upgrades
- **Flutter & Dart SDK**: Upgraded Flutter `3.47.6` → **`3.50.3`** (stable) and Dart `3.13.5` → **`3.14.3`** (DevTools `2.60.0` → `2.61.0`).
- **Android Build Toolchain & Native Dependencies**:
  - Upgraded Gradle `9.3.1` → **`9.6.0`** (`android/gradle/wrapper/gradle-wrapper.properties`), AGP `9.1.0` → **`9.5.0`**, Kotlin `2.4.0` → **`2.5.0`** (`android/settings.gradle`), and `compileSdk` `36` → **`37`** (`android/app/build.gradle`, `android/build.gradle`) to satisfy `androidx.biometric:1.4.0` and `androidx.core:1.19.0`.
  - Upgraded `androidx.biometric:biometric` `1.1.0` → **`1.4.0`** and `com.google.android.gms:play-services-mlkit-document-scanner` `16.0.0-beta1` → **`16.0.0`** (`android/app/build.gradle`). Kept `com.google.mlkit:text-recognition:16.0.1` (bundled offline model) and `desugar_jdk_libs:2.1.5` (already latest stable).
- **`material_ui` Migration & Pub Upgrades (72 Packages)**:
  - Added direct dependency `material_ui: ^1.14.0` and migrated all 70 `package:flutter/material.dart` imports across `lib/` and `test/` to `package:material_ui/material_ui.dart` for Flutter 3.50.3, `dynamic_color 2.1.0`, `google_fonts 9.0.0`, and `gen-l10n` compatibility.
  - Upgraded major constraints in `pubspec.yaml`: `flutter_local_notifications` `^22.3.1` → **`^23.2.0`**, `google_fonts` `>=8.2.1 <9.0.0` → **`^9.0.0`**, `dynamic_color` `>=1.9.0 <2.0.0` → **`^2.1.0`**.
  - Upgraded compatible packages including `drift`/`drift_dev` `2.36.0`, `file_picker` `13.6.3`, `fl_chart` `1.3.2`, `http` `1.7.0`, `path_provider` `2.1.7`, `provider` `6.1.6`, `shared_preferences` `2.5.6`, `sqflite` `2.4.8`, `sqlite3` `3.9.3`, `timezone` `0.11.2`, `url_launcher` `6.3.3`, `uuid` `4.7.0`, `build_runner` `2.17.2`, and `analyzer` `14.8.0` (removed deprecated `allowMultiple: true` from `file_picker` `pickFiles()` calls in `InvoicesScreen` and `InvoiceSheet`).
  - Kept `home_widget` (`0.10.0`) and `workmanager` (`0.5.2`) local `plugins/` overrides, and left `pdf` (`3.12.0`) / `printing` (`5.14.3`) pinned pending upstream `archive` compatibility.
- **Pre-Existing v1.3.0 Compile Error Repairs**:
  - Fixed `AppProvider.purchaseWishlistItem` to default omitted `currency` to the balance-holding account's currency (via `balanceAccountIdFor`) before `settings.currency`, avoiding spurious `RatesUnavailableException` on single-currency purchases; updated `audit_p1_backup_concurrency_test.dart` for Schema v32's 20 backup tables (`lended_payments`, `invoices`).
  - Added optional `detailMessage` parameter to `showDeleteConfirm` (`shared_widgets.dart`); replaced undefined `FintechDialog.show` with `AlertDialog` (`LendedPersonScreen`); removed duplicate `app_theme.dart` import and switched `openAccountsTab(1)` to `accountsTabNotifier.value = 1` (`MainShell`); defined missing `app` in `_buildHistoryList` (`NetWorthScreen`) and `acc` in `_LendedTile` (`TransactionsScreen`); added missing `snackbar.dart` import (`SettingsScreen`); passed named `current: _currency` to `showCurrencyPicker` (`InvoiceSheet`); replaced undefined `l10n.recurring_completed` (`RecurringDetailScreen`, `RecurringScreen`).

### Biometric & PIN App Lock, Invoices Vault (Schema v32), Partial Repayments, CSV Import/Export, Installment Celebrations & Notification Deep-Linking
- **Biometric & PIN App Lock + Privacy Screen**:
  - Added `AppLockService` (`lib/services/app_lock_service.dart`) and `AppLockGate` / `showSetupPinDialog` (`lib/screens/app_lock_screen.dart`), wrapping `MainShell` with PBKDF2-HMAC-SHA256 (`50,000` iterations) 4–6 digit PIN storage backed by Android KeyStore (via `ExpensySaf`).
  - Switched `MainActivity.kt` from `FlutterActivity` to `FlutterFragmentActivity`, added `androidx.biometric:biometric:1.1.0` in `android/app/build.gradle`, and introduced the `com.ma.expensy/security` MethodChannel (`canUseBiometrics`, `authenticateBiometric`, `setSecureFlag` / `FLAG_SECURE`).
  - Added `appLockEnabled`, `biometricUnlockEnabled`, `appLockTimeoutSeconds` (`0`, `60`, `300`, `900`), and `privacyScreenEnabled` to `AppSettings` (`AppProvider`) with full configuration controls in `SettingsScreen`.
- **Standalone Invoices Vault & Warranty Tracking (Schema v32)**:
  - Upgraded Drift database to **Schema v32** (`AppDatabase.currentSchemaVersion = 32`), adding the `invoices` table (`tables.dart`, `app_database.dart`, `db_helper.dart`) and `Invoice` model (`models.dart`) with warranty remaining/expiry/progress helpers.
  - Added native Android ML Kit Document Scanner, offline on-device Latin OCR, and JPEG image compression via the `com.ma.expensy/invoices` MethodChannel (`play-services-mlkit-document-scanner:16.0.0-beta1`, `text-recognition:16.0.1` in `android/app/build.gradle`).
  - Added `InvoicesScreen` (search + All/Active Warranty/Expired filters + scan/import), `InvoiceDetailScreen` (pinch-to-zoom multi-page viewer & printing), `InvoiceSheet` (add/edit), `InvoiceStorageService`, `InvoiceOcrParser` (pure Dart heuristic extractor for vendor, amount, currency, and purchase date with English/Arabic keywords), and `InvoiceWarrantyReminderService` (channel `expensy_invoices`, disjoint ID ranges `4,500,000..4,899,999` and `4,900,000..5,299,999`).
  - Linked **Invoices** from `MoreScreen` and embedded compressed scans into backups as base64 `invoice_files` in `BackupBuilder` (`addInvoice`, `updateInvoice`, `deleteInvoice`, `deleteInvoiceWithUndo` in `AppProvider`).
- **Partial Repayments for Lent / Borrowed Money (Schema v32)**:
  - Added the `lended_payments` table (`tables.dart`, `app_database.dart`, `db_helper.dart`) and `LendedPayment` model (`models.dart`), plus `addLendedPayment`, `deleteLendedPaymentWithUndo`, `lendedPaidAmount`, and `lendedRemainingAmount` in `AppProvider`.
  - Updated `LendedPersonScreen` with a **Pay Part** action, paid/remaining progress bar on entry cards, and confirmation dialogs for settling and deleting records.
- **Generic CSV Import & CSV Export**:
  - Added `CsvImportScreen` (`lib/screens/csv_import_screen.dart`), a 3-step column-mapped CSV importer with automatic delimiter and column detection, linked from `BackupScreen`.
  - Added `ExportFormat.csv` to `ExportScreen` and `AppProvider.exportTransactionsCsv`.
- **Completed Installment Celebration Flow**:
  - Added `CompletedInstallmentCelebration` (`models.dart`) and `InstallmentCompletedDialog` (`lib/widgets/installment_completed_dialog.dart`).
  - Updated `markRecurringPaid` / `skipNextRecurring`, `RecurringPaymentProcessor.processDuePaymentsBatch`, and `WorkmanagerService` to queue celebrations in `SharedPreferences` (`pending_installment_celebrations`), displaying them on resume/open in `MainShell`.
- **Notification Deep-Linking & Deterministic IDs**:
  - Wired tap and cold-start notification payload routing in `NotificationBootstrap` and `MainShell` for `recurring:`, `credit:`, `loan:`, `cert:`, `lended:`, and `invoice:` targets.
  - Replaced Dart's non-deterministic `String.hashCode` with polynomial `stableHash` and added pending-range purge during `rescheduleAll` across `NotificationService`, `BudgetNotificationService`, `CertificateReminderService`, `CreditReminderService`, `LoanReminderService`, and `LendedNotificationService`.
  - Updated `WorkmanagerService` to load `languageCode` into `ServiceLocalizations` and resync OS alarms after background auto-pay.
- **Recurring Schedules, Multi-Currency, Backup & PDF Hardening**:
  - Added `RecurringPayment.isEnded`, date-only clamping, and `anchorDay` preservation in `advanceDateFrom` (preventing Jan 31 → Feb 28 → Mar 31 drift); added a Pay/Skip bar for ongoing subscriptions, delete Undo snackbar, and calendar-day overdue checks in `RecurringDetailScreen`; shifted `endDate` proportionally when editing `nextDate` on finite schedules in `RecurringScreen`.
  - Added cross-currency conversion preview, `RatesUnavailableException` handling, and inline error banner in `CreditCardSettlementSheet`.
  - Converted historical `netWorthSnapshots` to main currency in `NetWorthScreen` and `InsightsScreen`; capped loan projections to remaining balance and used `AppProvider.lendedCurrency` in `YearlyAnalysisScreen` and `TransactionsScreen`.
  - Added `lended_payments` and `invoices` to `AppDatabase.backupTables`, `_normaliseBackup`, and `BackupValidator.knownTables`; added selective restore dependencies (`certificates`, `loans`, `lent_money`, `wishlist_goals`) in `BackupScreen`; updated `AppDatabase.deleteAccountCascade` to clear dangling `transfer_group_id` and `paid_via_account_id` references.
  - Added Google Noto font loading/fallbacks (Arabic, Devanagari, Bengali, Japanese, Simplified Chinese) and RTL `TextDirection` support for Arabic in `PdfReportService`.
- **UI/UX, Privacy & Stability Fixes**:
  - Added `loanAccentColor` and `skipWarningColor` in `app_theme.dart`; fixed `_ThemeCard` active text/icon contrast (`cs.onPrimary`) in `SettingsScreen`.
  - Applied `hideBalance` masking in `AccountsScreen` and `MoreScreen`.
  - Added usage-aware category deletion confirmations (`AppProvider.getCategoryDeletionUsage`) in `CategoriesScreen` and delete confirmation in `AssetsScreen`.
  - Enabled `ExpressionEvaluator` parsing in `AssetsScreen`, `PresetSheet`, and `SavingsGoalSheet`.
  - Fixed date picker `firstDate` crashes on past dates (`LendedPersonScreen`, `SavingsGoalSheet`), conversion preview overflow (`AddTransactionScreen`), `thisExp > 0` pie-chart guard / empty biggest-tx description fallback / `ExpensyRoute` navigation (`InsightsScreen`), 6-month bar-chart anchor (`StatisticsScreen`), pop-after-delete ordering (`CertificateDetailScreen`, `LoanDetailScreen`), `SheetShell` default drag handle & safe bottom inset padding (`shared_widgets.dart`), `isAmoledSurface` check (`AppNumericKeypad`), and lifecycle catch-up (`checkAndProcessCertificates`, `recordNetWorthSnapshot`) on resume in `MainShell`.
  - Bumped `pubspec.yaml` version to **`1.3.0+24`** (updating `android/local.properties` on build).

## [1.2.6] - 2026-11-22

### Documentation & Release Notes
- **README & GitHub Releases**: Removed the Frequently Asked Questions section and navigation link from `README.md` to match `README_TEMPLATE.md`, and reformatted all GitHub release notes (`v1.0.0`–`v1.2.6`) to match the `IT-Box` structured release note format.

### Full-Codebase Audit: Backup & Restore Hardening, Dead Code Removal, UI/UX Standardization, Financial Logic & Notification Fixes
- **Backup & Restore Completeness & Backward Compatibility**:
  - Version-gated `AppDatabase.runDataMigrationDataFixes({int? fromVersion})` so destructive/legacy fixes (D1 credit-card sign flip, D3 negative balance migration, D5 split backfill) run strictly for `< v28` backups, while `_syncRecurringProgressFromHistory()` runs for `< v30` and structural self-heals remain idempotent.
  - Hardened `_normaliseBackup` with null-safe `_ensureDefault` across all 18 tables, falling back to `settings['currency']` and linked account currency for `lended_money`.
  - Added `net_worth_snapshots` and `settings` to selective backup/restore (`AppProvider.entityGroupTables`, `createSelectiveBackup`, `restoreSelective`, `BackupScreen` selective sheets) and added `settings` to pre-restore safety snapshots (`_createSafetySnapshot` & `undoLastRestore`), plus an **Undo Restore** action directly in `BackupScreen`'s status banner.
  - Added `transaction_splits` and `net_worth_snapshots` counts to `BackupScreen` and `settings` count + orphan `transaction_splits` check to `BackupValidator`.
  - Tracked `_restoredFromBackup` in `OnboardingScreen` to skip duplicate `'Main Bank'` / `'Debit Card'` creation after restoring during onboarding.
- **Dead Code Removal & Sheet Unification**:
  - Removed dead `onDone` / `showDoneButton` parameters and unreachable `''` branches from `AppNumericKeypad` and all 15 call sites.
  - Pruned ~430 lines of dead card/credit/debit branches in `_AccountSheet` and dead gold branches in `_CardSheet` (`AccountsScreen`), unified `_EditPersonInlineSheet` into `LendedPersonSheet` (`LendedScreen`), replaced `_DetailStat` with `DetailStatCell` (`LoanDetailScreen`), and removed unused `dayTotals` (`aggregations.dart`), `rebuildSplitsCache`? (retained test-covered helpers while removing dead `deleteLoanPaymentsFor`, `deleteSplitsForTransaction`, `applyUpdateTransactionWithBalance`, `RecurringPayment.frequencyLabel`, `Certificate.isMatured`, and unused `BuildContext` on `savePdfReport`).
- **UI/UX Consistency & Localization**:
  - Standardized custom modal bottom sheets onto `SheetShell` (`BackupScreen`, `SplitTransactionSheet`, `CertificateSheet`, `TransactionsScreen`, `AccountsScreen`, `BudgetScreen`, `SavingsGoalDetailScreen`, `WishlistScreen`, `RecurringScreen`, `LoansScreen`, `LoanDetailScreen`, `LendedScreen`, `AssetsScreen`, `CategoriesScreen`), fixing keyboard overlap on `SavingsGoalDetailScreen._ContributionSheet`.
  - Replaced hardcoded hex colors and inline borders with semantic theme tokens (`kSuccessColor`, `kDangerColor`, `kWarningColor`, `kGoldColor`, `hairlineBorderColor`) and localized category names, priority badges, PDF report labels, and form validators across `HomeScreen`, `InsightsScreen`, `StatisticsScreen`, `WrappedScreen`, `YearlyAnalysisScreen`, `CategoriesScreen`, `WishlistScreen`, `LoansScreen`, `LoanDetailScreen`, `CertificateSheet`, and `PdfReportService`.
- **Financial Logic, Concurrency & Notifications**:
  - Wrapped remaining `AppProvider` mutations (`Category`, `Preset`, `Recurring`, `Wishlist`, `LendedPerson`, `Asset`, `Budget`) in `_serializeMutation`, replaced `splits.removeWhere` in-place mutations with immutable reassignment, and fixed `logPreset` transfer failures to throw `FormatException` instead of falling through.
  - Fixed Debit Card redirection gaps in `AppProvider._executeWidgetUpdate()` (`getEffectiveBalance`), `HomeScreen`, `TransactionsScreen` (filter, search, `_TxTile`, bulk recategorize guard), `AddTransactionScreen` (edit preservation + `sys_investment` guard), and `FinancialCalendarScreen`.
  - Fixed multi-currency display & conversions via `AppProvider.lendedCurrency` (`LendedPersonScreen`, `FinancialCalendarScreen`), `HomeScreen`, `WishlistScreen` goal progress, `NetWorthScreen` (converted snapshots + Certificates breakdown), `InsightsScreen` (`nonOverlappingBudgets`, normalized weekly budgets, expanded cache key), `BudgetScreen` (duplicate check on edit, excluding transfers/ended installments), and `RecurringScreen` / `RecurringDetailScreen` (calendar-day `daysLeft`, editable `notes`, native currency).
  - Partitioned all notification IDs into disjoint 32-bit-safe ranges across all notification services, aligned `NotificationBootstrap` budget channel (`expensy_budget`) & `CertificateReminderService` initialization, fixed `CertificateReminderService` `endDate`/frequency scheduling and `DailyReminderService` calendar-day advance, removed conflicting `WorkmanagerService` periodic backup task, and wired `NotificationPermissions.ensure` across `AccountsScreen`, `LoansScreen`, and `SettingsScreen`.
- **Documentation & Metadata**:
  - Updated `pubspec.yaml`, `README.md`, `CLAUDE.md`, and `STRUCTURE.md` to describe Expensy accurately as **local-first** (clarifying that network access is used for public exchange and gold rates, with zero outbound telemetry) rather than advertising "fully offline".

## [1.2.5] - 2026-11-22

### Unified Enter Transaction & Transfer, Home Quick Actions, Issues #32 & #33, Sheet Cleanup & Lent Money Expandable FAB
- **Issues #32 & #33, Bottom Sheet Container Fixes & Lent Money Expandable FAB**:
  - **Issue #32 (Compact Horizontal Subcategories)**: Updated `CategoryChipPicker` (`lib/widgets/shared_widgets.dart`) to render subcategories in a single horizontally scrollable `Row` (`SingleChildScrollView(scrollDirection: Axis.horizontal)`) instead of a multi-row `Wrap`, updated `TransactionsScreen._bulkChangeCategory` to expand subcategories before applying, and standardized `AddTransactionScreen._pickCategoryForSplit` onto `SheetShell`.
  - **Issue #33 (Unlinked Bank Accounts in Expense/Income)**: Added `AppProvider.spendableAccounts` and updated `AppProvider.nonBankAccounts` to automatically include Bank accounts that have no linked **Debit Card** (`a.isDebit`) or have `dontLinkToCard == true` — linking a Credit Card no longer hides the Bank account (and Credit Card creation now defaults its optional linked account to `None`, auto-selecting the first bank only when switching to Debit Card). Wired `app.spendableAccounts` across `AddTransactionScreen`, `RecurringScreen`, `PresetSheet`, `LendedPersonScreen`, `LoansScreen`, and `LoanDetailScreen`.
  - **Bottom Sheet Container Cleanup**: Replaced nested transparent/floating containers with `SheetShell` in `TransactionsScreen._showAddActionSheet`, `TransactionsScreen._bulkChangeCategory`, `BackupScreen._showRestoreModeSheet`, and `LendedPersonScreen._EditPersonInlineSheet`.
  - **Lent Money Expandable FAB**: Replaced `FintechFab` in `LendedPersonScreen` with `ExpandableFab` (**Lent** / **Borrowed**), opening `_EntrySheet` pre-selected to the chosen direction while keeping `TypeToggleChips` editable.
  - **Add Account Default Type Fix**: Fixed `_AccountSheetState.initState()` in `AccountsScreen` overwriting `_type` to `'credit'` instead of `'bank'` when adding a new non-card account.
  - **Available Credit in Form Card Pickers**: Added `Account.availableCredit` and `AppProvider.getPickerDisplayBalance(acc)` so Credit Cards with `creditLimit > 0` display their Available Credit (`creditLimit - debt`) inside `AccountCardPicker` across all forms (`AddTransactionScreen`, `RecurringScreen`, `PresetSheet`, `LoansScreen`, `LoanDetailScreen`, `LendedPersonScreen`) and `WishlistScreen`'s purchase dialog.
- **Unified Add Transaction & Transfer Screen + Home Quick Actions**:
  - Merged standalone `TransferScreen` into `AddTransactionScreen` with a unified 3-way `TypeToggleChips` (**Expense** | **Income** | **Transfer**), identical AppBar (`Add Transaction`), unified 3:2 Amount + Currency row (read-only locked currency box in Transfer mode), shared Description field (`title:` on `AppProvider.addTransfer`), From/To `AccountCardPicker` with quick swap button and balance preview, locked Transfer category card in the Category slot, shared Date & Note fields, and pinned `AppNumericKeypad` + submit button. Removed Quick Presets strip from all 3 modes of `AddTransactionScreen` (keeping Quick Log on `HomeScreen`).
  - Removed `lib/screens/transfer_screen.dart` and routed `HomeScreen` `ExpandableFab`, `TransactionsScreen` add sheet, and Android app shortcut (`QuickAddService.routeTransfer`) to `AddTransactionScreen(initialType: 'transfer')`.
  - Updated `HomeScreen` Quick Actions under Total Balance to **Converter** (`CurrencyConverterScreen`, localized `home_converterAction` across all 12 `.arb` locales), **Lent Money** (`LendedScreen`), **Calendar**, and **Forecast** (replacing Transfer and Insights).

## [1.2.4] - 2026-11-17

### Recurring Transfers, 1-Tap Transfer Presets, App-Wide Localization & UI/Performance Polish
- **Recurring Transfers & Transfer Presets (#29)**:
  - Upgraded Drift database to **Schema v31** (`recurring_payments.to_account_id`, `recurring_payments.to_amount`, `transaction_presets.to_account_id`, `transaction_presets.to_amount`), updated `_normaliseBackup` defaults, and updated `_repairTransferCategories` to match `%(Transfer out)` / `%(Transfer in)` descriptions.
  - Updated `AppTransaction.isTransfer`, `RecurringPayment` (`isTransfer`, `toAccountId`, `toAmount`, `localizedFrequencyLabel(l10n)`), and `TransactionPreset` (`isTransfer`, `toAccountId`, `toAmount`).
  - Added full transfer support to `AppProvider.addTransfer` (custom `title`/`date`), `AppProvider.logPreset`, `AppProvider.markRecurringPaid`, `AppProvider.getAccountDeletionBlockReason` (checking `toAccountId`), `RecurringPaymentProcessor.processDuePayments`, `NotificationService.scheduleReminder`, and `BackupValidator` (`to_account_id` orphan check).
  - Updated `RecurringScreen` with a 3rd **Transfers** segment, 3-way `ExpandableFab` (**Transfer** action), 3-way `TypeToggleChips` in `_RecurringSheet` (From/To `AccountCardPicker`, optional cross-currency target amount, optional end date, locked `sys_transfer` category), multi-currency monthly normalization (`convertToMain`), native account currency display, and fixed `(progress * 100)` calculation.
  - Added `AppProvider.transferableAccounts` (`!a.isCard && !a.isGold`) as the single source of truth across `TransferScreen`, `PresetSheet`, and `RecurringScreen`, ensuring transfer From/To pickers exclude Debit/Credit/Prepaid cards and Gold accounts, auto-switch to valid accounts when toggling to Transfer, and surface `RatesUnavailableException` snackbars on 1-tap preset and recurring pay execution.
  - Updated `TransactionsScreen` (new **Transfers** filter pill, excluded `t.isTransfer` from **Income**/**Expenses** pills, **Transfer** option in `+` sheet), `HomeScreen` (`NavAwareFabLocation`, **Transfer** in `ExpandableFab`), `FinancialCalendarScreen` (recurring transfers due + locale-aware weekday headers), `YearlyAnalysisScreen` (excluded `r.isTransfer`), `RecurringDetailScreen` (From/To + target amount + native currency), and `BackupScreen` (Presets count row + updated selective backup/restore entity labels).
- **App-Wide Localization (All 12 `.arb` Locales — 100% Translated)**:
  - Translated all remaining English fallback keys across all 11 non-English `.arb` files (`ar`, `bn`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`), bringing `untranslated.json` to `{}` with zero missing keys across all 1,157 `.arb` entries.
  - Added `ServiceLocalizations` (`lib/utils/service_localizations.dart`) and synchronized `Intl.defaultLocale` in `ExpensyApp.build` and `AppProvider` (`load()` / `updateSetting('languageCode', ...)`), while pinning internal SQL, backup filename, and notification-deduplication `DateFormat` patterns to `'en_US'`.
  - Localized seeded default category and subcategory display names via `AppProvider.localizeCategoryName` / `localizedCategoryName` across `AppProvider`, `CategoryChipPicker`, `CategoriesScreen`, and `BudgetNotificationService`, and localized `RatesUnavailableException` and Excel export sheet/column headers in `AppProvider.exportToExcel`.
  - Localized remaining UI, Onboarding (`'Main Bank'`, `'Debit Card'`, `'EXPENSY MEMBER'`, `'User'`, `'DEBIT'`, `showBackupPasswordDialog`), backup/accounts/transactions/loans/certificates/budget/home/split/credit-card/calendar strings and `NotificationPermissions.ensure`, plus all 8 background notification services (`AutoBackupService`, `BudgetNotificationService`, `CertificateReminderService`, `CreditReminderService`, `DailyReminderService`, `LendedNotificationService`, `LoanReminderService`, and `NotificationService`).
- **UI Consistency, Shared Widgets & Performance**:
  - Added `AccountCardPicker.disabledId`, 3-option `TypeToggleChips`, N-item `ExpandableFab` (with RTL-aware `AlignmentDirectional` menu alignment so popup items align directly above the FAB in Arabic/RTL), `DetailStatCell`, `showTransferTransactionDialog`, `showCertificateTransactionDialog`, and `showBackupPasswordDialog` in `lib/widgets/shared_widgets.dart`.
  - Fixed dark/AMOLED pastel badge backgrounds in `RecurringScreen`, wrapped `_bulkChangeCategory` in `SheetShell`, replaced `ListView.separated(shrinkWrap: true)` in `FintechContainedLedger` with `Column`, added $O(1)$ `_accountsById` / `_categoriesById` maps and parallel `Future.wait` in `AppProvider.load()`, fixed remaining in-place list mutations in `AppProvider`, unified startup notification setup into `NotificationBootstrap.init()`, and removed dead code (`restoreSay`, `budgetRemaining`, `showAddTransactionTypeSheet`) and duplicate header comments.

## [1.2.3] - 2026-11-16

### Subcategories, Transfer Category Enforcement, Chart Color Harmonization, TrackWallet Migration, Bangla & F-Droid Readiness
- **Subcategories (#26)**:
  - Upgraded Drift database to Schema v30 (`categories.parent_id` + `idx_cat_parent` index, plus `_syncRecurringProgressFromHistory` syncing `paid_payments` from `paid` + `skipped` history) supporting single-level `Parent › Subcategory` hierarchies.
  - Updated `CategoriesScreen` with nested subcategory display, `+ Subcategory` quick creation, and a **Parent Category** selector in `_CategorySheet`.
  - Updated `skipNextRecurring` to increment `paidPayments` so skipping a recurring installment advances its progress bar and remaining count.
  - Updated `LoansScreen` and `CertificatesScreen` empty-state prompts to use `EmptyState` matching `WishlistScreen`, `LendedScreen`, and `AssetsScreen`.
  - Updated `CategoryChipPicker` to a two-tier progressive parent → subcategory picker across `AddTransactionScreen` (including Split Transaction picker `_pickCategoryForSplit`), `BudgetScreen`, `RecurringScreen`, `PresetSheet`, `WishlistScreen`, and `TransactionsScreen` filters & bulk recategorization.
  - Rolled up subcategory and split-transaction spending into parent budgets (`budgetSpentInPeriod`, `_checkBudgetAlert`) with `nonOverlappingBudgets` double-count prevention, `FinancialAggregations.categoryTotals`, `InsightsScreen` (with expandable subcategory breakdown), `StatisticsScreen` (`By Category` / `By Subcategory` toggle), `WrappedScreen` (`getWrappedData`), `PdfReportService` (parent roll-up + indented subcategory rows), and `ExportScreen` Excel export (`Category` + `Subcategory` columns).
  - Updated `BackupValidator`, `AppDatabase._repairOrphanSubcategories`, and `_SelectiveRestoreSheet` (`recurring -> categories` dependency).
- **Transfer Category Enforcement & Leak Fix (#26 comment)**:
  - Enforced `'sys_transfer'` (`Transfer`) as the default and sole category for transfers across `TransferScreen`, `AddTransactionScreen`, `FinancialCalendarScreen`, `TransactionsScreen._bulkChangeCategory`, and `AppProvider.updateTransaction`, and added Schema v29 self-healing (`_repairTransferCategories`).
- **Chart Colour Palette Harmonization (#24)**:
  - Added `resolveCategoryChartColors` in `lib/theme/app_theme.dart` so `InsightsScreen` and `StatisticsScreen` pie charts, progress bars, and legends match each category's configured `colorValue` with dark/AMOLED contrast tuning and collision separation.
- **TrackWallet CSV Migration (#27)**:
  - Added `AppProvider.restoreTrackWallet` with RFC-4180 CSV parsing, smart parent category & subcategory mapping, paired/single-leg transfer handling (`sys_transfer`), atomic batch persistence, and pre-import safety snapshots.
  - Surfaced **Import from TrackWallet (.csv)** in both `BackupScreen` and `OnboardingScreen` (`_PageWelcome`).
- **Bangla (`bn`) Localization (#26 comment)**:
  - Added `lib/l10n/app_bn.arb` (`বাংলা`) and registered `বাংলা` in `SettingsScreen` and `OnboardingScreen`.
- **F-Droid & IzzyOnDroid Readiness (#6)**:
  - Disabled `dependenciesInfo` in `android/app/build.gradle`, allowed unsigned release builds when `key.properties` is absent, disabled runtime Google Fonts network fetching (`GoogleFonts.config.allowRuntimeFetching = false`), and added `fastlane/metadata/android/en-US/` store metadata.

## [1.2.2-hotfix] - 2026-10-24

### Full 7-Phase Audit Remediation (Financial Correctness, Concurrency, Backup Hardening, Theme & Reuse)
- **Phase 1 — P0 Money Correctness (`A1`–`A6`)**:
  - **Multi-Cycle Certificate Interest Catch-Up (`A1`)**: Fixed `Certificate.nextCollectionDateAt` date-only comparison (`today`), uncapped yearly collection days (`29`–`31`), and added `nextUncollectedPeriodDate` with a `while` loop in `_checkAndProcessCertificates` to process every elapsed payout period with its historical occurrence date.
  - **Loan Installment Settlement & Reversal (`A2`, `A2b`)**: Fixed `payLoanInstallment` so the newly inserted `LoanPayment` is not double-counted when checking `totalPaid >= principal`; added un-settlement (`isSettled = false`, reschedule reminder) when `deleteLoanPayment` drops total paid below principal.
  - **Transaction Currency Resolution (`A3`)**: Added `AppProvider.txCurrency(AppTransaction)` and `TransactionCurrencyResolver` to `periodTotals`, `categoryTotals`, and `dayTotals` so transactions with empty `currency` resolve via their account's currency instead of defaulting to main currency.
  - **Debit Card Currency Normalization (`A4`)**: Resolved debit card parent bank currency in `_txDelta`, normalized `t.currency` on debit-card redirect in `addTransaction`/`updateTransaction`, and resolved parent currency in `RecurringPaymentProcessor`.
  - **Cross-Currency Rate Guard (`A5`)**: Added `RatesUnavailableException` when `exchangeRates` are empty during cross-currency mutations, blocked cross-currency transfer submission in `TransferScreen` when rates are unavailable, and passed explicit `toAmount` into `AppProvider.transfer`.
  - **Paired Transfer Deletion Undo (`A6`)**: Updated `deleteTransactionWithUndo` to snapshot and restore all legs sharing `transferGroupId` along with their atomic balance deltas and transaction splits.
- **Phase 2 — P1 Concurrency & Integrity (`B1`–`B4`, `B10`)**:
  - **Serialized Account & Split Mutations (`B1`, `B3`, `B4`)**: Wrapped `addAccount`, `updateAccount` (using atomic `balanceDelta`), `deleteAccount`, `deleteAccountWithUndo` (and its undo callback), `saveTransactionSplits`, `_executeRecordNetWorthSnapshot`, `undoLastRestore`, `restoreBackupData`, `restoreSelective`, `_restoreGreenStash`, and `restoreSay` (with RFC-4180 CSV parsing) inside `_serializeMutation`.
  - **Atomic Transaction + Splits Persistence (`B3`)**: Added optional `splits` parameter to `addTransaction` and `updateTransaction`, and preserved `paidViaAccountId` and `certificateId` when editing transactions in `AddTransactionScreen`.
  - **Idempotent Manual Recurring Actions (`B10`)**: Guarded `markRecurringPaid` and `skipNextRecurring` with `RecurringPaymentProcessor.hasHistoryForDate` to prevent duplicate charges when racing with background auto-pay.
- **Phase 3 — P1 Backup & Restore Hardening (`B5`–`B9`, `B13`)**:
  - **Encrypted `.enc` Backup Restore (`B5`)**: Added `parseBackupBytes` and `onPasswordRequired` decryption flow across `AppProvider`, `BackupScreen`, and `OnboardingScreen`.
  - **Post-Import Legacy Data Repair (`B6`)**: Extracted idempotent `AppDatabase.runDataMigrationDataFixes()` (repairing `D1` paired/single-leg transfers, `D2` orphan recurring history, `D3` positive credit card balances, and `D5` debit card balances/transactions) and invoked it automatically when restoring `< v28` backups.
  - **Selective Restore Validation & Dependencies (`B7`)**: Routed `restoreSelective` through `BackupValidator.validate`, re-seeded system categories after category imports, and auto-selected `accounts` + `categories` when `transactions` is checked in `_SelectiveRestoreSheet`.
  - **`net_worth_snapshots` Backup Table (`B8`, `B13`)**: Unified `AppDatabase.currentSchemaVersion = 28` and added `net_worth_snapshots` as the 18th backup table in `AppDatabase.backupTables` and `BackupValidator.knownTables`.
  - **Pre-Restore Safety Snapshot Abort Guard (`B9`)**: Validated settings payload before database wipe and aborted restore with `StateError` if both primary and fallback safety snapshots fail.
- **Phase 4 — P1/P2 Calculation Polish (`B11`, `B12`, `C1`–`C13`)**:
  - **Credit Card Statement Carry-Over & Minimum Floor (`B11`)**: Carried unpaid prior-cycle debt into `statementBalance` and enforced a `25.0` minimum payment floor (capped at statement balance).
  - **Certificate Transaction Guard (`B12`)**: Narrowed legacy certificate transaction deletion matching in `deleteCertificate` and guarded certificate-linked (`isInvestment`) transactions in `TransactionsScreen` and `HomeScreen` with a dialog linking to `CertificateDetailScreen`.
  - **Analytics & Budget Accuracy (`C1`–`C13`)**: Made `InsightsScreen` category anomalies split-aware (`C1`), included `paidViaAccountId` in `StatisticsScreen` account filter (`C2`), converted lent/borrowed totals via `convertToMain` in `YearlyAnalysisScreen` (`C3`), normalized weekly budgets (`* 52 / 12`) with `budgetEffectiveAllowance` in `InsightsScreen` (`C4`), used elapsed days for current-month daily average in `FinancialCalendarScreen` (`C5`), guarded brand-new budget rollover against synthetic prior-period deficits (`C6`), keyed budget alerts to `getCurrentPeriodStart` (`C7`), passed user's `defaultCurrency` into `RecurringPaymentProcessor` (`C8`), normalized singular `freqUnit` values and leap-year Feb 29 dates (`C9`, `C10`), and surfaced `periodLoanPaymentsTotal` in `InsightsScreen` (`C11`).
- **Phases 5–7 — Code Hygiene, Shared Theme Constants, Reusable Widgets & Documentation (`D1`–`D8`, `E`)**:
  - Centralized semantic colors (`kSuccessColor`, `kDangerColor`, `kCertificateColor`, `kWarningColor`, `kAssetsColor`, `kGoldColor`), `paceTierColor`, `hairlineBorderColor`, and `isAmoledSurface` in `lib/theme/app_theme.dart` (`D1`, `D3`, `D4`).
  - Added reusable `SheetShell`, `StatusBadge`, and `TypeToggleChips` (with dark/AMOLED-safe unselected tints) in `lib/widgets/shared_widgets.dart` (`D2`, `D5`), and centralized `nextMonthlyReminderOccurrence` in `lib/services/date_scheduling.dart` (`D5.4`).
  - Removed dead code (`seedColor`, `TransactionSkeleton`, `shimmer` dependency, unused SQL aggregation methods in `DBHelper`/`AppDatabase`) and moved `DataCheckService` to `test/helpers/data_check_service.dart` (`D6`).
  - Fixed WorkManager disabled auto-backup return status (`result.success || result.skipped`) to prevent retry storms (`D8`) and documented all 19 low-comment files to `>= 5.3%` comment density (`E`).

### Transfer Origin Fix, Credit Card Available Limit, Pure AMOLED Theming & Upcoming Recurring Installments
- **Transfer Accounts Normalization**:
  - Removed internal account filtering from `AccountCardPicker`, ensuring it transparently displays whatever accounts are passed to it.
  - Standardized transfer accounts in `TransferScreen` to filter strictly against cards and physical gold (`!a.isCard && !a.isGold`), making all liquid bank accounts, cash, digital wallets, and savings accounts normally selectable as both origin and destination without restrictions.
- **Credit Card Available Limit on Home Screen**:
  - Added an `"Available: <amount>"` limit indicator directly below card balances in the Home Screen cards carousel for credit accounts with configured credit limits.
  - Automatically respects balance privacy obfuscation (`hideBalance`), displaying `"Available: • • •"` when hidden.
  - Enlarged card carousel container height to `124` to prevent vertical layout overflows.
- **Pitch-Black AMOLED Theming for Popups, Dialogs & Menus**:
  - Centralized popup surface rendering via `popupSurfaceColor(cs)` and `popupBorderSide(cs)` in `AppTheme`.
  - In AMOLED black mode (`brightness == dark` and `surface == black`), all dialogs, bottom sheets, date pickers, time pickers, popup menus, and dropdowns adapt to pitch black (`#000000`) with a subtle `outlineVariant` border (`alpha: 0.45`).
  - Configured global Material 3 theme properties (`dialogTheme`, `bottomSheetTheme`, `datePickerTheme`, `timePickerTheme`, `popupMenuTheme`, `dropdownMenuTheme`, `menuTheme`) to ensure uniform theme adaptation without manual per-widget overrides.
  - Harmonized custom sheets and dropdowns (`PresetSheet`, `CertificateSheet`, `CreditCardSettlementSheet`, `SelectiveBackupSheet`, `SelectiveRestoreSheet`, `LoanSheet`, `LogPaymentSheet`, `_AddTypeSheet`, `AppDropdownFormField`, `AppDropdown`).
- **Recurring Installment Schedule & Upcoming Payments**:
  - Added `upcomingPaymentDates` calculation getter to `RecurringPayment` returning chronological dates up to `endDate` constrained by `remainingPayments`.
  - Transformed `RecurringDetailScreen` body into a cohesive scrollable view preventing overflow.
  - Displayed an **Upcoming Payments** schedule section above **Payment History** for installment payments, featuring installment sequence numbers (`#i of N`), formatted dates, and amount.
  - Embedded quick actions on the next due installment: **Pay** (executes immediate payment and refreshes history) and **Skip** (prompts confirmation dialog and advances next due date).

### Enterprise Data Integrity, Financial Aggregations & Safety Architecture
- **Reactive Cross-Screen Transaction & Account State Synchronization**:
  - **Immutable Collection Publication**: Replaced in-place mutations of `transactions` and `accounts` in `AppProvider` with fresh immutable list allocations on `addTransaction`, `updateTransaction`, `deleteTransaction`, `deleteTransactionWithUndo`, `deleteAccountCascade`, `deleteCertificate`, and `_patchAccountBalance`.
  - **Cross-Screen Deletion & Edit Reactivity**: Resolved cross-screen synchronization stale caches where transactions added or deleted in `HomeScreen` remained visible in `TransactionsScreen` until app restart (and vice-versa).
  - **Defensive Memoization Invalidation**: Hardened `HomeScreen`, `TransactionsScreen`, and `StatisticsScreen` cache signatures with collection length and revision markers, guaranteeing instant recalculation across all tabs.
  - **Material Splash Conformity**: Wrapped recent transaction dismissible list items in `Material(type: MaterialType.transparency)` in `HomeScreen`, resolving framework debug assertion warnings for decorated list containers.
- **Enterprise Financial Data Integrity & Mutex System**:
  - **Zone-Based Mutex**: Implemented a re-entrant-safe async mutation mutex in `AppProvider` (`runZoned` with `#expMutex`) replacing race-prone counter locks and serializing all financial mutations without deadlocks.
  - **Complete Mutation Coverage**: Wrapped all financial mutations across savings goals, loans, and installments inside `_serializeMutation`.
  - **Atomic Balance Updates**: Transitioned transaction, transfer, lent money, loan, and savings goal balance adjustments to direct SQL atomic updates (`AppDatabase.applyBalanceDelta`, `applyTransactionEdit`), eliminating read-modify-write race conditions.
  - **Schema v28 Migration & Transfer Pairing**: Upgraded Drift database schema to version 28, adding `paid_via_account_id` and `certificate_id` to `transactions`, and `currency` to `lended_money`. Hardened legacy transfer migration to pair only transactions with matching opposite counterparts, retaining unpaired legacy records for user review.
- **Pure Financial Aggregations Engine (`lib/providers/aggregations.dart`)**:
  - **Centralized Cash Flow Logic**: Isolated financial aggregation calculations (`periodTotals`, `categoryTotals`, `dayTotals`, `isExcludedFromTotals`) into a standalone, pure Dart module.
  - **Strict Cash Flow Isolation**: Enforced strict exclusion of internal transfers (`isTransfer`), certificates/investments (`isInvestment`), and excluded accounts from income/expense statistics, cash flow summaries, and budget consumption.
  - **Global Consumer Integration**: Re-routed `AppProvider`, `HomeScreen`, `StatisticsScreen`, `TransactionsScreen`, `InsightsScreen`, and `PdfReportService` through the unified aggregation engine.
- **Idempotent Recurring Payments & Battery-Efficient Background Processing**:
  - **Transactional Processing**: Created `RecurringPaymentProcessor` guaranteeing transactional idempotency by recording history and updating occurrences inside atomic database transactions.
  - **Next-Due Auto-Pay Timer**: Replaced battery-draining continuous 1-minute periodic timer with a scheduled one-shot next-due timer.
  - **History Recovery on Undo**: Enabled full restoration of recurring payment history entries when undoing a deletion.
  - **Payment Redirection**: Automatically redirects debit-card recurring payments to linked bank accounts.
  - **Workmanager Background Dispatch**: Integrated `RecurringPaymentProcessor` and daily scheduled auto-backup tasks into `WorkmanagerService` (running daily at 02:00).
- **Credit Card Liability Semantics & Field Sanitization**:
  - **Liability Storage**: Credit card balances are consistently stored as negative liabilities, presenting owed amounts clearly to users and preventing positive balances from inflating cash totals.
  - **Stale Field Clearing**: Ensured credit-specific fields are cleared when account types change away from credit.
  - **Statement Refinement**: Removed hardcoded 25.0 USD minimum payment fallback and excluded transfers from statement billing cycles.
- **Budget Alert Throttling & Net Worth Debounce**:
  - **Throttled Budget Alerts**: Throttled budget exceeded notifications to fire once per period (monthly/weekly), eliminating repetitive alert spam on edits.
  - **Net Worth Component Sum**: Added active certificate assets to `NetWorthSnapshot.totalAssets` ensuring sum consistency (`totalAccounts + totalAssets == netWorth`), and debounced snapshot evaluations.
- **Pre-Restore Safety Snapshots & Validation Engine**:
  - **Pre-Flight Validation**: Implemented `BackupValidator` generating `RestorePreview` to detect schema version mismatches, table counts, and potential orphan references before restoration.
  - **Selective Restore Protection**: Enforced strict refusal of selective backup files in Full Restore mode to prevent unintended table truncation.
  - **Safety Snapshots & Undo**: Automatically creates rolling local pre-restore snapshots (`expensy_prerestore_<ts>.json`, keeping the 3 most recent) allowing one-tap undo of restored backups.
- **Strict UI/Database Decoupling & Hygiene**:
  - Removed direct `DBHelper` and `AppDatabase` calls from all UI screens (`insights_screen.dart`, `backup_screen.dart`, `recurring_detail_screen.dart`).
  - Achieved 0 direct DB imports in UI verified by CI guard script (`tool/ci_guard.dart --enforce`).
  - Removed unused dependencies (`archive`, `cupertino_icons`).
  - Zero analyzer errors, warnings, or deprecations (`dart analyze`).

### Transaction Relogic, Transfer Hardening & Robust Backup/Restore Engine
- **Transaction & Transfer Relogic (Account vs. Card Responsibilities)**:
  - **Cards Reflect Linked Bank Balance**: In accordance with modern banking architecture where bank accounts hold the liquid balance and cards act as payment instruments, cards in `AddTransactionScreen` and `AccountCardPicker` now display their linked bank account's effective balance (`app.getEffectiveBalance(acc)`).
  - **Transfers Show Accounts Only**: Transfers in `TransferScreen` now filter exclusively to non-card liquid accounts (`!a.isCard && !a.isGold`), preventing cards from being selected as transfer origins or destinations and ensuring transfers occur directly between bank accounts, cash, digital wallets, or savings accounts.
  - **Spendable Account Selection**: In `AddTransactionScreen`, account selection defaults to spendable instruments (cards, cash, wallet, savings) or all accounts if no cards are registered, preventing invalid `_accountId = null` submissions.
  - **Numeric Keypad & Soft Keyboard Conflict Fix**: Added `keyboardType: TextInputType.none` and `FocusScope.of(context).unfocus()` on amount tap across `AddTransactionScreen` and `TransferScreen` to prevent Android soft keyboards from obscuring the custom `AppNumericKeypad`.
- **Fault-Tolerant Backup & Restore System**:
  - **Notification Service Safe Degradation**: Wrapped notification initialization, scheduling, and cancellation in defensive `try/catch` handlers across all reminder services (`DailyReminderService`, `CertificateReminderService`, `CreditReminderService`, `LoanReminderService`, `LendedNotificationService`, `BudgetNotificationService`). This prevents platform-specific `LateInitializationError` from aborting full database restore routines.
  - **File Parsing & UTF-8 Fallback**: Refactored `pickAndParseBackupFile` in `AppProvider` to read bytes directly from `PlatformFile.readAsBytes()` (with fallback to `File(path)`), accommodating scoped storage and paths without `.json` extensions. Added safe UTF-8 decoding fallback.
  - **Universal Backup Structure Detection**: Expanded known backup key recognition to all 17 schema tables (`loans`, `savings_goals`, `certificate_records`, etc.) and metadata flags (`selective`, `version`), preventing valid backups from being misidentified as foreign or corrupted.
  - **Selective Backup Sheet Routing**: Restoring a selective backup file now automatically routes directly to `_SelectiveRestoreSheet`, displaying category checkboxes and preventing accidental execution of full `importAll()` that would delete unselected tables.
  - **Accurate Error Messaging**: Replaced generic "corrupted file" error toast with specific localized error messages showing underlying exceptions.

### Comprehensive Fintech UI/UX Polish, Core Reusability & Functional Hardening
- **Account Carousel Ordering Persistence**:
  - Implemented asynchronous batch account order persistence in SQLite (`AppDatabase.updateAccountOrder`) and `DBHelper.updateAccountOrder`.
  - Updated `AppProvider.reorderAccounts` to persist user-arranged carousel order to `order_index` in SQLite, ensuring custom carousel layouts remain intact across app closes and restarts.
- **Category Sheet Status Bar Safe Padding**:
  - Added `SafeArea(top: true)` and top clearance inside `_CategorySheet` along with `useSafeArea: true` to prevent top header elements, drag handles, and titles from sliding behind the Android device status bar icons and clock.
- **Reusable Fintech Component Suite (`fintech_components.dart`)**:
  - `FintechReminderToggle`: Standardized reusable container for reminder toggles with leading icon, title, subtitle, adaptive switch, and collapsible custom content.
  - `FintechDateField`: Unified date selection field styled with `InputDecorator`, calendar icon, and date picker modal.
  - `FintechSummaryChip`: Reusable metric chip with tinted background, border styling, and uppercase labels.
  - `CardExpiryInputFormatter`: Automatic slash formatter for card expiry dates (`MM/YY`) automatically inserting `/` after 2 digits.
  - `FintechDialog`: Standardized modern dialog with 24px border radii, tinted icon containers, high-contrast typography, and adaptive primary/destructive buttons.
- **Add Button Accent Color Synchronization**:
  - Matched `FintechFab` action buttons across all sub-tools to their respective page icon colors:
    - Wishlist: `Color(0xFF7D5260)`
    - Lent Money: `Color(0xFFE65140)`
    - Assets: `Color(0xFF1565C0)`
    - Loans: `Color(0xFF4A148C)`
- **Unified Info Cards in Lent Money & Assets**:
  - Aligned summary statistics rows in `LendedScreen` and `AssetsScreen` with the modern `FintechSummaryChip` layout from `LoansScreen`.
- **Time Deposits (Certificates) Form Polish & Empty State**:
  - Upgraded date selectors in `CertificateSheet` to `FintechDateField` matching Loans.
  - Integrated `FintechReminderToggle` in Time Deposits form.
  - Removed central piggy bank icon from `CertificatesScreen` and modernized empty state copy to match Loans.
- **Card Expiry Auto-Formatting**:
  - Attached `CardExpiryInputFormatter` to card expiry date fields in `AccountsScreen`.
- **Backup & What's Included Synchronization**:
  - Added live counts for Time Deposits & Certificates to the "What's included" section in `BackupScreen`.
- **Default App Theme on Fresh Install**:
  - Updated `AppSettings.themeMode` default to `'system'` (Follow System) on fresh installations.

## [1.2.2] - 2026-10-22

### Fintech UI Overhaul, Cards Separation & Time Deposits Restructure
- **Onboarding Fintech Aesthetics & Localization**:
  - Replaced generic Material buttons across all onboarding pages with custom `_FintechPrimaryButton` and `_FintechSecondaryButton` components featuring gradient fills, translucent glowing borders, tactile `AppHaptics` feedback, and prominent typography.
  - Redesigned Notification Permission step with localized copy across all 11 supported languages (English, Arabic, German, Spanish, French, Hindi, Italian, Japanese, Portuguese, Russian, Chinese) replacing hardcoded strings.
  - Ensured fluid responsive centering and spacing across mobile viewports.
- **Home & Accounts Cards Separation**:
  - Separated cards and accounts views on Home: The Home screen now features two distinct horizontal carousels:
    1. **Accounts Carousel**: Exclusively displays non-card liquid accounts (`!a.isCard`: Bank, Cash, Savings, Digital Wallet, Gold) with "+ Add Account" action tile.
    2. **Cards Carousel**: Exclusively displays all registered cards (`a.isCard`: Debit, Credit, Prepaid) with card numbers, contactless indicators, effective balances, and "+ Add Card" action tile.
  - Linked carousel "Manage →" actions with `accountsTabNotifier` to jump directly into the respective Accounts or Cards tab on `AccountsScreen`.
  - In `_RealWorldCard`, repositioned the card type indicator badge (Debit, Credit, Prepaid) immediately adjacent to the card name for clean visual grouping.
- **Time Deposits (Certificates) Financial Balance Restoral & UI**:
  - **Deletion Balance Recovery**: Deleting a time deposit now identifies and deletes all associated transactions (initial principal deduction expense tagged `[cert:id]` and collected yield income payouts), cleanly reversing account balance deltas via `applyDeleteTransactionWithBalance` and restoring the linked bank account to its pre-deposit balance.
  - **Redesigned Detail Page**: Completely revamped `CertificateDetailScreen` to match the structured layout of `LoanDetailScreen`, featuring a prominent balance summary card, visual maturity progress bar, 2-column key statistics grid with dividers, and early redemption / settled status indicators.
  - **UI Cleanups**: Removed "track your high-yield" header text and central add button from `CertificatesScreen`. Replaced bottom-right action button with a unified `FintechFab`.
  - **Rounded Dropdowns**: Added 16px corner radius and modern border styling to the "interest collection" frequency dropdown menu.
  - **Payout Reminders**: Added customizable reminder time selection and a "Reminder 2 days before" toggle with Drift schema bump to v27 (`reminder_early_enabled`). Registered background notification delivery through `CertificateReminderService`.
- **Settings & Category Layout Polishing**:
  - Compacted the "Week starts on" dropdown menu button in Settings with dense padding and scaled font sizing, preventing overlap with the adjacent auto-backup toggle and outer borders.
  - Added safe status-bar top padding to the category creation and editing modal sheet to eliminate clipping under the device status bar.
- **App-Wide Fintech Dialog Modernization**:
  - Updated global `DialogThemeData` with 24px border radii, elevated container shapes, and subtle borders.
  - Modernized confirmation and delete dialogs across Accounts, Categories, Loans, Recurring, and Settings tabs with fintech warning badges and standardized primary/cancel action buttons.

### Migration & Upgrade Data Integrity Fixes (1.2.1 to 1.2.2)
- **Resolved Upgrade Data Loss & Crash Traps**:
  - Maintained complete backwards compatibility across Drift schema versions v1 through v26 with robust transactional `onUpgrade` migrations.
  - Placed legacy card balance migration (`migrateLegacyCardBalances`) securely within schema `onUpgrade` (`from < 27` / `from < 26`), guarded by exception-safe boundaries to guarantee data is preserved when upgrading from version 1.2.1 to 1.2.2.
  - Aligned database versioning and isolated initialization so `load()` never clears or overwrites existing user tables.
  - Ensured all background initializers (`NotificationBootstrap.init()`, `WorkmanagerService.initialize()`) have resilient error boundaries so the app launches instantly on upgrade without splash screen hangs.

### Bank Accounts & Cards Architecture Restructure (Issue #21)
- **Bank Accounts as Primary Asset Holders**:
  - Restored full configuration and asset balance fields directly to Bank Accounts (including initial balance, currency, and total balance exclusion toggle); eliminated obsolete `dontLinkToCard` toggle.
- **Dynamic Debit Card Balance Inheritance**:
  - Debit cards dynamically mirror and inherit their balance from the parent linked Bank Account (`app.getEffectiveBalance(a)`). Setting an independent initial balance on a debit card is prohibited and hidden.
  - Transactions performed on debit cards redirect their balance adjustments in SQLite (`AppDatabase._resolveTargetAccountId`) and in-memory cache directly to the linked Bank Account.
  - Excluded debit cards from `totalBalance` and `totalLiquidAccountsValue` aggregations to eliminate double-counting of bank funds.
- **Explicit Card Types Classification**:
  - Added dedicated card types: **Debit Card** (mirrors linked bank account), **Credit Card** (standalone revolving account with credit limit, debt balance, statement/due dates, payment reminders, and optional settlement bank account), and **Prepaid Card** (standalone card holding its own independent balance).
  - Card sheets and lists render distinct badges and visual indicators for Debit, Credit, and Prepaid types.
- **Dependency Guard on Account & Card Deletion**:
  - Guarded account and card deletion against active dependencies (recurring payments, loans, presets, linked debit cards), presenting actionable conflict warnings to prevent orphaned relational records.

### Time Deposits & Certificates Tool (Financial Tools)
- **New Financial Management Screen**:
  - Introduced "Time Deposits and Certificates" under Financial Tools in the More tab ([`CertificatesScreen`](lib/screens/certificates_screen.dart), [`CertificateDetailScreen`](lib/screens/certificate_detail_screen.dart), [`CertificateSheet`](lib/widgets/certificate_sheet.dart)).
- **Financial Certificate Model & Lifecycle**:
  - Drift schema v26 table `Certificates` tracking Certificate Name, Principal Amount, Currency, Start & End Dates, Annual Interest Rate (%), Collection Frequency (`daily`, `monthly`, `yearly`), Collection Day (1–31), Linked Bank Account for payouts, Payment Reminder toggle, Notes, settled status, and custom payout overrides.
  - Periodic payout calculation and maturity progression tracking.
- **Automated Payout Collection & Maturity Settlement**:
  - Evaluates due collection dates and auto-deposits yield payouts into the linked bank account as income transactions (`checkAndProcessCertificates()`).
  - Automatically matures certificates upon reaching end date, returning principal to the linked bank account, with full support for early redemption/breaking.
  - Factors active certificate principals into `totalWealthAssets` and `liveNetWorth`.

### Selective Backup & Granular Entity Restore
- **Targeted Domain Export & Restore**:
  - Added "Selective Backup..." and "Selective Restore..." features in [`BackupScreen`](lib/screens/backup_screen.dart) supporting 10 distinct domain categories: Accounts, Recurring Payments (with occurrence history), Loans, Assets, Certificates, Budgets, Wishlist, Lent Money, Categories, and Transactions.
  - Granular restore replaces only the selected entity tables in an isolated transaction without resetting the whole database or wiping existing accounts and transactions.
  - Full backward compatibility with complete `.expensy.json` backups and GreenStash imports.

### Navigation Metrics & Dynamic FAB Clearance (FAB_FIX_PLAN)
- **`NavMetrics` Architecture**:
  - Centralized responsive bottom navigation metrics in [`NavMetrics`](lib/utils/nav_metrics.dart) (`navBarHeight`, `navBarBottomMargin`, `fabBottomOffset`, `scrollBottomPadding`).
- **`NavBarFrame` Component**:
  - Floating navigation bar with dynamic inset handling that adapts automatically to 3-button navigation, gesture navigation, and Android edge-to-edge layouts.
  - Removed frozen outer `MediaQuery` from `main.dart` that previously prevented live inset updates.
- **`NavAwareFabLocation`**:
  - Custom FAB location dynamically floating above the floating navigation bar based on `NavMetrics.fabBottomOffset(context)` and locale text direction (LTR / RTL).
- **Dynamic Scroll Padding**:
  - Replaced hardcoded scroll padding with `NavMetrics.scrollBottomPadding(context)` across Home, Recurring, Accounts, and Budget tabs.

### Fintech Onboarding Redesign & Branching Workflow
- **7-Step Fintech Onboarding Wizard**:
  - Refactored onboarding into a modern, tactile sequence: Language Selection, Welcome Hero & Backup Restore, Name Input, Currency Selection, Account Setup, Debit Card Creation, and Notification Permission Request.
- **Dynamic Branching**:
  - Restoring a backup on Step 2 skips directly to Step 7 (Notification Permission Request).
  - Selecting "Bank" account navigates to Step 6.4 (Debit Card creation with live interactive realistic card preview); other account types or skipping routes directly to Step 7.
- **Validation & Fintech Aesthetics**:
  - Instant red validation error on empty name submission, clearing immediately upon typing.
  - Popular currency quick-select chips (`USD`, `EUR`, `EGP`, `GBP`, `SAR`, `AED`) plus searchable currency sheet.
  - 52px high-contrast pill action buttons with 16px corner radius and glassmorphic elevated cards.

### Unified Fintech Dropdown Styling
- Unified dropdown menus and selection pickers across the app with consistent fintech styling, rounded corners (16px/20px border radius), subtle surface elevation, and tactile haptic feedback.

### Financial Correctness & Core Engine Hardening
- **Signed Balance Aggregations**: Fixed balance totals to sum signed values rather than absolute values, properly treating credit balances and overdrafts as liabilities.
- **Mutex Write Serialization**: Protected state mutations with an async mutex queue (`_serializeMutation`) to prevent concurrent write race conditions.
- **Atomic Balance Mutations**: Added atomic SQL-level transaction and transfer methods (`applyTransactionWithBalance`, `applyTransferWithBalances`) in [`AppDatabase`](lib/database/app_database.dart).
- **Auto-Pay Catchup Loop**: Fixed multi-cycle auto-pay evaluation with proper historical occurrence dates and end-date boundary guards.
- **Encrypted Backups**: PBKDF2 (100,000 rounds) + AES-GCM-256 authenticated encryption with password prompt.

### 11-Locale Localization Parity
- Full string parity across all 11 supported locales (`en`, `ar`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`) with 0 untranslated strings.

### Financial Correctness, Power, Architecture & Security Hardening
- **Core Financial Correctness & Atomicity (Phase 1)**:
  - Fixed total balance calculation across [`AppProvider`](lib/providers/app_provider.dart) (`totalBalance` and `totalBalanceAll`) to sum signed balances (`convertToMain(a.balance, a.currency)`) rather than unsigned `balance.abs()`, correctly factoring credit card balances and overdrafts as liabilities.
  - Added async mutation queue (`_serializeMutation`) to serialize write transactions and eliminate concurrent read-modify-write race conditions.
  - Implemented atomic multi-row database operations in [`AppDatabase`](lib/database/app_database.dart) and [`DBHelper`](lib/database/db_helper.dart): `applyTransactionWithBalance`, `applyTransactionUpdateWithBalance`, `applyTransactionDeleteWithBalance`, and `applyTransferWithBalances`.
  - Added in-memory cache patching (`_insertTransactionInMemory`, `_updateTransactionInMemory`, `_deleteTransactionInMemory`, `_patchAccountBalanceInMemory`) to eliminate redundant full DB reload sweeps (`load()`) on transaction CRUD.
  - Updated `markRecurringPaid` to accept `occurrenceDate` and fixed `checkAndProcessAutoPay()` with multi-cycle catchup loop and `endDate` boundary guard.
  - Added deletion blocking validation (`getAccountDeletionBlockReason`) and atomic account snapshot & undo restoration (`deleteAccountCascade` / `restoreAccountSnapshot`) preventing orphan recurring rules and transactions.

- **Notifications & Battery Power Optimization (Phase 2)**:
  - Created [`NotificationBootstrap`](lib/services/notification_bootstrap.dart) to consolidate notification channel setup and timezone initialization into a single unified pass during app startup.
  - Integrated `workmanager: ^0.5.2` with [`WorkmanagerService`](lib/services/workmanager_service.dart) for background periodic auto-pay checks (12-hour periodic cadence with battery constraint).
  - Replaced continuous 1-minute periodic timer with dynamic one-shot `scheduleNextAutoPayTimer()` waking only when the earliest scheduled auto-pay task is due.
  - Debounced home widget updates with 750ms trailing window in `updateHomeWidgets()` and masked widget balances with `'••••••'` when `hideBalance` is active.
  - Throttled budget alerts in `_checkBudgetAlert` to alert only once per budget period.
  - Standardized notification permission requests with floating snackbar alerts via [`NotificationPermissions.ensure`](lib/utils/notification_permissions.dart).

- **Performance & Screen Architecture (Phase 3)**:
  - Implemented lazy tab instantiation in [`MainShell`](lib/screens/main_shell.dart): non-initial tabs are held as lightweight placeholders until their tab is visited.
  - Cleaned up `tabIndexNotifier` listener in `MainShell.dispose()` to prevent memory leaks across hot reloads and shell disposal.

- **Schema v26 Transfers Model (Phase 4)**:
  - Added `transfer_group_id` column to `transactions` table in [`tables.dart`](lib/database/tables.dart) and updated [`models.dart`](lib/models/models.dart).
  - Bumped schema version to `26` with migration adding indexes (`idx_tx_date`, `idx_tx_account`, `idx_tx_category`, `idx_tx_transfer_group`) and backfilling legacy transfer pairs.
  - Updated aggregations across `budgetSpentInPeriod`, `monthTotalExpense`, `monthTotalIncome`, `getWrappedData`, and analytics screens to exclude transfer pairs.
  - Implemented paired transfer edits and atomic paired deletion in [`AppProvider`](lib/providers/app_provider.dart).

- **Accessibility & i18n (Phase 5)**:
  - Removed restrictive `accessibleNavigation: false` MediaQuery override from [`main.dart`](lib/main.dart).
  - Wrapped navigation bar destinations in `Semantics` with labels, tooltips, and button traits for screen readers.

- **Encrypted Backups (Phase 6)**:
  - Added `cryptography: ^2.7.0` and created [`BackupEncryptionService`](lib/services/backup_encryption_service.dart) implementing PBKDF2 (100,000 rounds) + AES-GCM-256 authenticated encryption.
  - Added password prompt modal to [`BackupScreen`](lib/screens/backup_screen.dart) for optional encrypted backup creation and password entry on encrypted restore.
  - Implemented pre-restore database snapshot with automatic rollback if restore encounters format or corruption errors.

- **Android Toolchain & Packaging**:
  - Migrated `plugins/workmanager` to Android Gradle Plugin 9.1.0 Built-in Kotlin DSL and removed deprecated Flutter v1 embedding APIs (`ShimPluginRegistry`, `PluginRegistrantCallback`, `Registrar`).
  - Compiled and verified production split APKs (`arm64-v8a`, `armeabi-v7a`, `x86_64`) signed with release keystore.

- **Hygiene & Build Hardening (Phase 0)**:
  - Removed machine-specific `org.gradle.java.home` from `android/gradle.properties`.
  - Enforced fail-closed release signing in `android/app/build.gradle` requiring `key.properties`.
  - Removed unused permissions `USE_EXACT_ALARM` and `READ_MEDIA_IMAGES` from `AndroidManifest.xml`.
  - Fixed 32-bit integer notification ID overflow in `CreditReminderService`.
  - Removed dead `showAddTransactionTypeSheet` and obsolete packages (`archive`, `cupertino_icons`).

## [1.2.1] - 2026-10-03

### Performance, Battery & Code Cleanups
- **Dead Code & Legacy Database Boilerplate Removal**:
  - Pruned ~700 lines of obsolete `sqflite` raw SQL database opening and migration logic from [`DBHelper`](lib/database/db_helper.dart), solidifying it as a lightweight static facade delegating exclusively to Drift's isolate-backed [`AppDatabase.instance`](lib/database/app_database.dart).
  - Streamlined undo handlers in [`AppProvider`](lib/providers/app_provider.dart) (`deleteLendedPersonWithUndo`, `deleteRecurringWithUndo`, `deleteWishlistWithUndo`) to perform targeted in-memory updates and precise mutations rather than redundant full database reload sweeps (`await load()`).
- **Battery & Background Execution Optimizations**:
  - Added lifecycle-aware timer pausing via `WidgetsBindingObserver` in [`MainShell`](lib/screens/main_shell.dart). When the app is in `paused` or `detached` states (in the background or screen off), [`AppProvider._autoPayTimer`](lib/providers/app_provider.dart) is cancelled. Upon returning to the foreground (`resumed`), auto-pay checks execute immediately and the timer resumes, preventing CPU wakeups while the app is idle.
  - Implemented request attempt tracking and retry throttling cooldown in [`ExchangeRateService`](lib/services/exchange_rate_service.dart). Stale cache refreshes now enforce a minimum 15-minute retry interval on connection errors, conserving network radio power and battery on unstable connections.
- **Rendering & Screen Performance Optimizations**:
  - Implemented memoized filtering cache (`_getFilteredItems`) in [`TransactionsScreen`](lib/screens/transactions_screen.dart). Prevents running multi-table sequential filter passes over thousands of transactions, lended items, savings contributions, and loan payments on ephemeral widget rebuilds.
- **Architecture & System Documentation**:
  - Added [`STRUCTURE.md`](STRUCTURE.md) containing comprehensive database ERD diagrams (Drift schema v25), high-level system layers, cold/warm start sequences, complete application navigation flows, core business mutation pipelines, and resource management strategies.
  - Established a mandatory project rule across [`AI_INSTRUCTIONS.md`](AI_INSTRUCTIONS.md) and [`CLAUDE.md`](CLAUDE.md) requiring automatic updates to all 5 core documentation files (`README.md`, `CHANGELOG.md`, `CLAUDE.md`, `AI_INSTRUCTIONS.md`, and `STRUCTURE.md`) after every message execution / code update.

- **Unlinked Bank Account Selection in Transactions & Transfers**:
  - Fixed an issue in [`AccountCardPicker`](lib/widgets/shared_widgets.dart) where bank accounts with "Don't link to card" (`dontLinkToCard: true`) were excluded due to an unconditional `a.type != 'bank'` filter. Updated the filter to `a.type != 'bank' || a.dontLinkToCard`, enabling unlinked bank accounts to appear in account selectors across Add Transaction (`AddTransactionScreen`), Transfers (`TransferScreen`), Recurring Payments (`RecurringScreen`), Presets (`PresetSheet`), and Loans (`LoansScreen`, `LoanDetailScreen`).
- **Floating Action Button (FAB) Navigation Bar Clearance & Spacing**:
  - Increased the gap between the Add (`+`) Expandable FAB and the floating navigation bar by 3 pixels (offset increased from `bottom: 72` to `bottom: 75`, with `right: 4`) across the Home (`HomeScreen`), Recurring (`RecurringScreen`), Budget (`BudgetScreen`), and Accounts (`AccountsScreen`) screens for improved visual clearance.
- **Keyboard Avoidance in Modal Bottom Sheets (Wishlist, Lent Money, Assets)**:
  - Fixed soft keyboard occlusion in the Wishlist item sheet (`_WishSheet` in `lib/screens/wishlist_screen.dart`), Lent Money Person sheets (`_PersonSheet` in `lib/screens/lended_screen.dart` and `_EditPersonInlineSheet` in `lib/screens/lended_person_screen.dart`), and Lended entry sheet (`_EntrySheet` in `lib/screens/lended_person_screen.dart`) by replacing static bottom padding with dynamic keyboard insets (`MediaQuery.viewInsetsOf(context).bottom + 16`).
  - Fixed Assets bottom sheet (`_AssetSheet` in `lib/screens/assets_screen.dart`) by removing the conflicting static `ConstrainedBox(maxHeight: size.height * 0.85)` constraint that previously forced the sheet title and name fields off-screen when the keyboard expanded. The sheet now lifts smoothly above the keyboard and scrolls comfortably.
- **Git Ignore Rules**:
  - Added `.metadata`, `artifacts/`, `analysis_options.yaml`, `devtools_options.yaml`, and `untranslated.json` to `.gitignore`, keeping development and local analysis metadata untracked.
- **Home Screen FAB Accent Color**:
  - Matched the Home screen Expandable FAB color to the Home navbar tab color (`tabBlue`: `#1972E8` light mode, `#64B5F6` dark mode), creating visual parity with the Recurring (`tabPurple`), Accounts (`tabOrange`), and Budgets tabs.

### Changed & Updated
- **Flutter, Gradle, AGP & Kotlin Toolchain Modernization**:
  - Upgraded Flutter SDK to `3.47.6` (Dart `3.13.5`).
  - Upgraded Gradle distribution wrapper to `9.3.1` (from `8.11.1`).
  - Upgraded Android Gradle Plugin (AGP) to `9.1.0` (from `8.9.1`).
  - Upgraded Kotlin Gradle Plugin (KGP) to `2.4.0` (from `2.1.0`).
  - Configured Gradle daemon to use JDK 21 LTS (`jdk-21.0.12`).
  - Migrated app to AGP 9.0+ **Built-in Kotlin**: removed legacy `kotlin-android` plugin and deprecated `kotlinOptions` block from `app/build.gradle`, and enabled `android.builtInKotlin=true` in `gradle.properties`.
  - Resolved AGP 9 deprecation warnings for `app`, `dynamic_color`, and `home_widget` (migrated `home_widget` to Built-in Kotlin build script via local override in `plugins/home_widget`).
  - Removed deprecated `synthetic-package: false` from `l10n.yaml`.
  - Upgraded Android `desugar_jdk_libs` to `2.1.5` in `android/app/build.gradle` for optimized Java 8+ API desugaring on Android 5.0–7.1.
  - Added native R8/Proguard rules in `android/app/proguard-rules.pro` for `drift` and `sqlite3_flutter_libs` to safeguard native FFI reflection in minified release builds.
  - Disabled legacy Jetifier (`android.enableJetifier=false` in `android/gradle.properties`), reducing Android Gradle build and compilation times.
  - Hardened `google_fonts` (`>=8.2.1 <9.0.0`) and `dynamic_color` (`>=1.9.0 <2.0.0`) version ranges to prevent type collisions with experimental `material_ui` decoupled packages while allowing non-breaking patches.
  - Maintained 100% build health with zero analyzer issues, all 79 tests passing, and verified debug, release, and split-per-ABI APK compilation (`app-arm64-v8a-release.apk`, `app-armeabi-v7a-release.apk`, `app-x86_64-release.apk`).

### Added
- **Auto Pay on Due Date for Recurring Payments & Incomes**:
  - Added `autoPayEnabled` and configurable `autoPayTime` (defaults to 09:00) to `RecurringPayment` model, SQLite schema v25, and Drift tables.
  - Added interactive "Auto pay on Due date" toggle with custom time picker in `_RecurringSheet` and status indicators in `RecurringDetailScreen`.
  - Added real-time auto-pay execution in `AppProvider` triggered upon adding or updating recurring payments, startup `load()`, and via a continuous 1-minute periodic timer so recurring payments due today at the chosen time are processed immediately without delay.
- **Enhanced Fintech Floating Navigation Bar**:
  - Upgraded floating nav bar shell with elevated glassmorphic container border (`1.2px`), outer shadow blur, and clean geometry matching rounded-square indicators.
- **Right-Aligned Purpose-Built Floating Action Buttons (FABs)**:
  - Re-aligned FABs across Home, Recurring, Accounts, and Budgets to `endFloat` (`padding: EdgeInsets.only(bottom: 84, right: 4)`).
  - Fixed expandable action buttons popup alignment to animate directly above the FAB button anchored to the right rather than popping up from the center.

### Changed & Fixed
- **Home Page**:
  - Removed emoji next to user greeting.
  - Made the "Good morning, user" header (with hide eye icon) and Total Balance card a static top bar rather than scrolling with the rest of the page.
  - Fixed excessive whitespace below the status bar in Home and More tabs by removing redundant sliver app bars and nested status bar insets.
  - Updated Total Balance card gradient in Home to dynamically follow the Home navbar tab color (`Color(0xFF64B5F6)` in dark mode, `Color(0xFF1972E8)` in light mode).
  - Added `clipBehavior: Clip.antiAlias` to Recent Transactions container so swipe-to-delete slides stay cleanly clipped within the rounded card boundaries.
- **More Tab**:
  - Made "More" header and settings button a static top bar anchored to the top of the screen with smooth non-overlapping scrolling for cards below.
- **Yearly Analysis Screen**:
  - Removed full-screen loading spinner blocker so the screen renders immediately without flash.
- **Transactions Screen**:
  - Fixed long-press item selection layout jump by rendering selection controls directly inside `FintechHeader` instead of toggling an Android `AppBar`.
  - Styled selection mode with Fintech circular tactile action buttons matching the app theme.
  - Rounded item selection highlights (`BorderRadius.circular(14)`) across `_TxTile`, `_LendedTile`, and `_LoanPaymentTile`.
- **More Tab**:
  - Removed duplicate Settings card from "Preferences & Data", keeping Settings exclusively in the top right Fintech header.
  - Fixed content scrolling behind transparent status bar using pinned background barrier.
- **Yearly Analysis Screen**:
  - Deferred heavy multi-year projection loops until after route transition finishes, eliminating screen opening animation stutter.
- **Recurring Screen**:
  - Wrapped sub-filters in `AnimatedSize` with smooth curves to eliminate layout stutter when switching between Expenses and Income tabs.
- **Wishlist**:
  - Added delete with undo snackbar inside `_WishSheet` modal in addition to item card actions.
- **Unified App-Wide Add Button Redesign & Purpose-Built Positioning Rules**:
  - **Home Screen (`HomeScreen`)**:
    - Relocated Add FAB to **Center Bottom** (`floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat`) with dedicated vertical clearance (`padding: EdgeInsets.only(bottom: 84)`) and expanded scroll viewport bottom spacing (`150px`) so no cards are obscured.
    - Updated `ExpandableFab` to support centered alignment, frosted glass capsules, hairline borders, and glowing multi-stop shadows.
  - **Transactions Screen (`TransactionsScreen`)**:
    - Repositioned Add action into the **Top App Header** as a circular frosted tactile button (`FintechCircleButton`), located on the right adjacent to the advanced filters button on its left.
    - Removed bottom FAB from Transactions to provide completely unobstructed ledger scrolling.
    - Added bottom action sheet with rounded category avatars for swift selection between Expense and Income entries.
  - **Recurring, Accounts & Budgets Tabs (`RecurringScreen`, `AccountsScreen`, `BudgetScreen`)**:
    - Retained bottom positioning while upgrading FAB to the Modern Premium Fintech capsule aesthetic with tab-specific glowing accent colors (Royal Purple for Recurring, Amber/Orange for Accounts, Rose/Pink for Budgets).
    - Adjusted vertical clearance to `bottom: 84` to float cleanly above the floating navbar.
  - **Sub-Pages & Satellite Views (`AssetsScreen`, `CategoriesScreen`, `WishlistScreen`, `LoansScreen`, `LendedScreen`, `LendedPersonScreen`, `LoanDetailScreen`)**:
    - Replaced raw Material 3 FABs with `FintechFab` (squircle container with multi-stop gradient, glassmorphic hairline border, and soft glowing shadow) and `FintechExtendedFab`.
    - Increased list bottom clearance across all sub-screens to `110px-140px` for consistent viewport accessibility.
- **Complete App-Wide Modern Premium Fintech Visual Redesign (All 6 Tabs & Status Bar)**:
  - **Guaranteed High-Contrast Edge-to-Edge Status Bar (`AppTheme`, `MainShell`):**
    - Wrapped root application shell in `AnnotatedRegion<SystemUiOverlayStyle>` and configured `ThemeData.appBarTheme.systemOverlayStyle` with `statusBarColor: Colors.transparent`, ensuring system status bar indicators (clock, battery, Wi-Fi, notifications) maintain 100% visible, high-contrast brightness (`Brightness.dark` icons in light mode, `Brightness.light` icons in dark mode) edge-to-edge across all screens without solid AppBars cutting off the viewport.
  - **Modern Reusable Fintech UI Primitives (`lib/widgets/fintech_components.dart`):**
    - `FintechHeader`: Edge-to-edge transparent top header with status-bar safe padding, bold typography, contextual metadata subtitles, and frosted circular tactile action buttons (`FintechCircleButton`).
    - `FintechHeroCard`: Elevated multi-stop gradient cards with glassmorphic hairline borders, dynamic theme-adaptive backgrounds, and tap interactions.
    - `FintechSegmentedControl<T>`: Pill-shaped segmented control replacing legacy underlined TabBars with tactile haptic feedback.
    - `FintechContainedLedger`: Rounded group containers eliminating individual card visual clutter and grouping activity with sleek inset dividers.
  - **Transactions Tab Redesign (`TransactionsScreen`):**
    - Edge-to-edge transparent header with dynamic entry count and filter button.
    - Pill-shaped soft-fill search bar (`BorderRadius.circular(22)`).
    - Modern filter pills with Emerald Green glowing active state.
    - Date-grouped contained ledgers displaying humanized day headings (Today, Yesterday, Date) paired with daily net cash flow (`+/- amount`), enclosing transaction tiles with subtle inset dividers.
    - Elevated category icons (`BorderRadius.circular(14)`) across transactions, lent money, loan repayments, and goal contributions.
  - **Accounts & Cards Tab Redesign (`AccountsScreen`):**
    - Converted to stateful view with `FintechSegmentedControl<int>` (Accounts vs Cards).
    - Amber/Orange Net Liquidity Hero Card showing aggregated balance and live multi-currency metadata.
    - Transparent fintech header with account count and live exchange rate synchronization trigger.
    - Contained account cards and credit card settlement tiles with glassmorphic borders.
  - **Recurring Cash Flow Tab Redesign (`RecurringScreen`):**
    - Converted to `FintechSegmentedControl<int>` (Expenses vs Income) with Royal Purple accent.
    - Elevated Committed Cash Flow Hero Card showing monthly burn rate, weekly rate, and real-time monthly income vs expenses breakdown.
    - Modernized subscription vs installment filter cards and rounded recurring payment containers (`BorderRadius.circular(20)`).
  - **Budgets & Savings Goals Tab Redesign (`BudgetScreen`):**
    - Rose/Pink fintech header with active budget and goal counts.
    - Elevated Safe-to-Spend Allowance Hero Card displaying daily pacing, monthly remaining allowance, dynamic pacing indicator badges, and monthly progress bar.
    - Replaced legacy TabBar with `FintechSegmentedControl<int>` for Budgets vs Savings Goals.
    - Modernized budget and savings goal cards with rounded containers (`BorderRadius.circular(20)`), subtle glass borders, and pacing indicator rows.
  - **More Hub Redesign (`MoreScreen`):**
    - Modernized header to transparent `FintechHeader` with Ocean Teal accent and live tool count metadata.
    - Elevated Total Wealth & Net Worth Hero Card (`FintechHeroCard`) with live aggregated net worth, asset vs liability breakdown, and direct 1-tap shortcut to Net Worth screen.
    - Redesigned 2-column grid cards with rounded containers (`BorderRadius.circular(20)`), subtle surface fill, hairline borders, and 38px rounded category badge icons.
  - **More Tab Sub-Screens Redesign (All 14 Screens & Satellite Flows):**
    - **Analytics & Insights Suite:**
      - `NetWorthScreen`: Replaced legacy material cards with `FintechHeroCard`, rounded trend chart container, quick nav shortcuts container, snapshot history container, and `_SectionBreakdownCard` rounded fintech container.
      - `StatisticsScreen`: Transparent AppBar, rounded month nav pill container, modern `_StatCard` rounded containers, 6-month bar chart container, and expense pie breakdown container.
      - `InsightsScreen`: Transparent AppBars, Expensy Wrapped banner container, This vs Last Month comparison container, Daily Average container, Spending Forecast container, Expense-to-Income Ratio container, Top Categories container, Biggest Expense container, Category Trends container, 12-Month Trend Chart container, and Net Worth + Loans containers modernized to Fintech containers.
      - `FinancialCalendarScreen`: Transparent AppBar, modernized month navigation header, calendar grid heatmap container, and selected day ledger & breakdown container with smooth ink splash support.
      - `YearlyAnalysisScreen`: Transparent AppBar, modernized year selector container, metric summary cards, and `_MonthCard` modernized to rounded Fintech container with dynamic net flow indicator colors.
    - **Financial Tools Suite:**
      - `LoansScreen`: Transparent AppBar, modernized summary chips, and `_LoanCard` rounded Fintech container with transparent Material InkWell.
      - `LoanDetailScreen`: Transparent AppBar, replaced solid primary header with Fintech rounded hero container, modernized metadata stats grid, and payment history items in rounded containers.
      - `LendedScreen`: Transparent AppBar, modernized summary row container, updated `_SumCol`, and `_PersonCard` rounded Fintech container.
      - `LendedPersonScreen`: Transparent AppBar, replaced solid primary header with Fintech rounded hero container, and modernized `_EntryCard` with rounded container.
      - `WishlistScreen`: Transparent AppBar, modernized `_WishCard` with rounded container and subtle celebration border.
      - `AssetsScreen`: Transparent AppBar, modernized summary row container, updated `_SumCol`, and `_AssetCard` rounded container.
      - `CurrencyConverterScreen`: Transparent AppBar, modernized swap button, converted result container, rate info container, and `_CurrencyPill`.
    - **Preferences & System Suite:**
      - `CategoriesScreen`: Transparent AppBar, modernized `_CatTile` into rounded container.
      - `ExportScreen`: Transparent AppBar, modernized summary box container, `_DateCard`, and `_Banner`.
      - `BackupScreen`: Transparent AppBar, modernized Create backup container, Restore backup container, Import from other apps container, and What's included container.
      - `SettingsScreen`: Transparent AppBar, modernized Appearance Card, App Font Card, Currency Card, Language Card, Preferences Card, Profile Card, About Card, and `_ThemeCard` into rounded containers (`BorderRadius.circular(20)`).
    - **Satellite Detail Screens & Modals:**
      - `RecurringDetailScreen`: Transparent AppBar, replaced solid primary header with Fintech rounded hero container, modernized metadata stats grid, and payment history items in rounded containers.
      - `SavingsGoalDetailScreen`: Transparent AppBar, replaced solid top banner with Fintech rounded hero card, modernized contribution tiles in rounded containers.
      - `TransferScreen` & `AddTransactionScreen`: Transparent AppBars guaranteeing edge-to-edge status bar visibility.
- **Vibrant Multi-Color Floating Navigation Bar (`MainShell`)**:
  - Replaced monochrome solid white icons in the bottom navigation bar with dedicated, theme-adaptive semantic colors for each tab destination:
    - **Home (Tab 0):** Vibrant Blue (`#1972E8` in light mode, `#64B5F6` in dark mode).
    - **Transactions (Tab 1):** Emerald Green (`#2E7D32` in light mode, `#81C784` in dark mode).
    - **Recurring (Tab 2):** Royal Violet/Purple (`#8E24AA` in light mode, `#BA68C8` in dark mode).
    - **Accounts (Tab 3):** Amber/Gold/Orange (`#F57C00` in light mode, `#FFB74D` in dark mode).
    - **Budgets (Tab 4):** Rose/Pink (`#D81B60` in light mode, `#F06292` in dark mode).
    - **More (Tab 5):** Teal/Cyan (`#00897B` in light mode, `#4DB6AC` in dark mode).
  - **Dynamic Tab Highlight & Soft Unselected State:** Unselected icons render with a soft 60% opacity tint of their respective tab color for immediate distinction without visual clutter, while the selected icon renders with 100% opacity inside a matching softly tinted rounded-corner square indicator (`indicatorColor` adapts dynamically to `tabColor.withValues(alpha: 0.16–0.22)`).
- **Modern Premium Fintech Home Screen Redesign (`HomeScreen`)**:
  - **Dynamic Time-of-Day Greeting & Native Localized Date:** Replaced the static header with a contextual time-of-day greeting ("Good morning / afternoon / evening, [Name]") accompanied by dynamic time emojis (, , , ) and locale-native formatted dates (`DateFormat.MMMMEEEEd`).
  - **Elevated Hero Balance Card:** Transformed the top section into an elevated fintech hero card with dark/light adaptive gradients, subtle glassmorphic borders, currency pill badge, and high-impact balance typography (`hideBalance` masking supported).
  - **Accessible Labeled Quick Actions Row:** Replaced the overcrowded top-right icon cluster with a clean 4-button quick action row featuring circular tactile buttons with text labels for Transfer, Insights, Calendar, and Forecast (Yearly Analysis).
  - **Unified Monthly Cash Flow Card:** Replaced the 3 squished chips with a modern overview card featuring distinct Inflow and Outflow columns, real-time Net indicator badges, and a dynamic savings rate progress bar.
  - **Realistic Account Cards:** Redesigned the horizontal account carousel with realistic debit/credit card styling, card network and contactless antenna badges, cardholder last 4 digits (`•••• 1234`), gold weight stats, and converted currency amounts, alongside a dedicated "+ Add Account" card.
  - **Contained Activity Ledger:** Grouped recent transactions within an elegant rounded card container featuring category avatars, split transaction pill badges, clean item dividers, and a direct "See All →" shortcut.
  - **100% Comprehensive 11-Locale Localization:** Added all 12 new home keys (`home_goodMorning`, `home_goodAfternoon`, `home_goodEvening`, `home_transferAction`, `home_insightsAction`, `home_calendarAction`, `home_forecastAction`, `home_manage`, `home_seeAll`, `home_addAccount`, `home_monthlyOverview`, `home_savingsRate`) across all 11 languages (`en`, `ar`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`) with 0 untranslated strings.
- **Standalone Bank Accounts ("Don't link to Card", Schema v24)**:
  - Added a dedicated "Don't link to Card" toggle (`dontLinkToCard`) in Bank account creation/editing and Onboarding:
    - **Initial Balance & Exclude from Total:** When enabled, restores the starting/current balance field and the "Exclude from Total Balance" toggle for bank accounts (which are otherwise hidden under the assumption that card-linked bank balances are synthesized).
    - **Card Link Prevention:** Automatically excludes bank accounts with `dontLinkToCard == true` from card-linking selectors (`_AccountSheet` and `_CardSheet`), ensuring cards can only link to card-enabled bank accounts.
    - **Automatic Card Unlinking:** Editing an existing bank account and toggling "Don't link to Card" ON automatically unlinks any previously attached credit/debit cards in `AppProvider.updateAccount`.
    - **Onboarding Flow Integration:** Synchronized `_PageThree` (First Account) and `_finish()` in `OnboardingScreen` so users can create unlinked bank accounts with a custom starting balance and exclude preference, preventing subsequent cards in `_PageFour` from auto-linking to it.
    - **Database Migration:** Bumped schema version to `24` in `AppDatabase` (Drift) and `DBHelper` (SQLite) with an automated `dont_link_to_card` column migration and complete backup/restore serialization.
    - **Complete 11-Locale Localization:** Added `accounts_dontLinkToCard` and `accounts_dontLinkToCardDesc` across all 11 supported languages (`en`, `ar`, `de`, `es`, `fr`, `hi`, `it`, `ja`, `pt`, `ru`, `zh`).
- **100% Comprehensive App-Wide Localization Across All 11 Supported Languages**:
  - Full synchronization and coverage of 772 translation keys across all 11 supported languages: `en` (English), `ar` (Arabic), `de` (German), `es` (Spanish), `fr` (French), `hi` (Hindi), `it` (Italian), `ja` (Japanese), `pt` (Portuguese), `ru` (Russian), `zh` (Chinese).
  - Validated with `flutter gen-l10n` producing 0 missing/untranslated keys (`untranslated.json` evaluated to `{}`).
  - Extracted and localized remaining hardcoded strings across `AccountsScreen`, `TransactionsScreen`, `BudgetScreen`, `ExportScreen`, `LoansScreen`, `AddTransactionScreen`, `AssetsScreen`, `CategoriesScreen`, `HomeScreen`, `LendedPersonScreen`, `WishlistScreen`, `OnboardingScreen`, `PresetsCarousel`, `PresetSheet`, `SavingsGoalSheet`, `SavingsGoalDetailScreen`, `CreditCardSettlementSheet`, `NetWorthScreen`, `BackupScreen`, and `PdfReportService`.
  - Added new localized strings for confirmation dialogues, snackbar notifications with undo actions, card preview headers, settlement actions, statement cycle labels, and split-transaction validation errors.
- **Global Dedicated In-App Numeric Keypad & Calculator (`AppNumericKeypad`)**: Applied across every single numeric and monetary amount input in the entire application, eliminating Android system keyboard popups, lag, layout jumping, and viewport obstruction:
  - **In-App Calculator Engine with Percentage Calculation (`ExpressionEvaluator`):** Added a dedicated `%` key on the bottom-right of the keypad to calculate percentages seamlessly: direct percentages (`50%` $\rightarrow$ `0.5`), portion multiplication (`200 × 15%` $\rightarrow$ `30`), percentage markups and taxes (`100 + 15%` $\rightarrow$ `115`), and discount calculations (`100 − 20%` $\rightarrow$ `80`). Built-in real-time arithmetic operations (`+`, `−`, `×`, `÷`, `=`, `%`) with operator precedence parsing, evaluation preview, and haptic feedback.
  - **Compact Responsive Design:** Equipped `AppNumericKeypad` with a `compact: bool` mode (~200px height with 36px tactile button rows) specifically engineered for Material 3 modal bottom sheets and compact viewports.
- **Streamlined Quick Presets Carousel (`PresetsCarousel`)**: When presets exist, removed the duplicate "+ New" chip from the left of the horizontal scroll view, preserving a clean preset row alongside the header's "+ Add" button on the right.
  - **Complete 100% App-Wide Coverage:**
    - `AddTransactionScreen`: Main amount and multi-category split amounts.
    - `CurrencyConverterScreen`: Converted amount input with permanently docked keypad.
    - `PresetSheet`: Preset creation amount.
    - `SavingsGoalSheet`: Target savings goal amount.
    - `SavingsGoalDetailScreen` (`_ContributionSheet`): Contribution and withdrawal amounts.
    - `CreditCardSettlementSheet`: Custom settlement payment amount.
    - `BudgetScreen` (`_BudgetSheet`): Monthly budget allowance.
    - `LendedPersonScreen` (`_EntrySheet`): Lent and borrowed amounts.
    - `WishlistScreen`: Target price in `_WishSheet` and deduction amount in purchase dialog.
    - `AssetsScreen` (`_AssetSheet`): Asset valuation amount.
    - `TransactionsScreen` (`_AdvancedFilterSheet`): Minimum and maximum filter amounts.
    - `OnboardingScreen` (`_PageThree` & `_PageFour`): Initial account balance, card credit limit, and card amount used.
  - **Seamless Text/Keypad Focus Coordination:** Setting `readOnly: true` and `showCursor: true` eliminates system soft-keyboard popups on numeric fields, while tapping text fields (Title, Notes, Name) cleanly dismisses the numeric pad and restores the soft-keyboard smoothly.
- **Professional PDF Financial Report Generator (`PdfReportService`)**: Multi-page vector PDF financial statement generation built 100% offline with zero cloud tracking:
  - **Comprehensive Report Layout:** Features Expensy branding header, date range filter, base currency indicator, Executive Summary table (Total Inflow, Total Outflow, Net Savings, Savings Rate, Transaction count), Assets & Liabilities snapshot, Category Breakdown table with expense percentage allocations, and an Itemized Transaction Ledger with color-coded badges.
  - **ExportScreen Format Switcher:** Added a modern SegmentedButton to `ExportScreen` allowing users to toggle between Excel (.xlsx) and PDF Report (.pdf).
  - **Print, Preview & Share:** Integrated direct 1-tap print/preview sheets (`Printing.layoutPdf`), system share sheets (`Printing.sharePdf`), and local storage saving via platform file picker (`FilePicker.platform.saveFile`).
  - **Complete 11-Locale Localization:** Added `export_pdf*` keys across all 11 supported languages (`en, ar, de, es, fr, hi, it, ja, pt, ru, zh`).
- **Android App Shortcuts & Quick Settings Tile (`QuickAddTileService`, `shortcuts.xml`)**: Instant entry points directly from the Android operating system without navigating the full app first:
  - **Static App Shortcuts (`shortcuts.xml`):** Long-pressing the Expensy app launcher icon provides 1-tap shortcuts for Add Expense (`com.ma.expensy.ACTION_ADD_EXPENSE`), Add Income (`com.ma.expensy.ACTION_ADD_INCOME`), Transfer (`com.ma.expensy.ACTION_TRANSFER`), and Quick Presets (`com.ma.expensy.ACTION_PRESETS`).
  - **Theme-Adaptive Shortcut Icons:** Converted shortcut icons to Android Adaptive Icons (`ic_shortcut_expense`, `ic_shortcut_income`, `ic_shortcut_transfer`, `ic_shortcut_presets` in `res/drawable-anydpi-v26/` and fallback vectors in `res/drawable/`). The circular container background dynamically adapts to the device theme (`@color/shortcut_background` — light surface in light mode, dark surface in dark mode), while the refined line drawings adapt to pure black in light mode and pure white in dark mode (`@color/shortcut_icon_color`).
  - **"Quick Add" Quick Settings Tile (`QuickAddTileService`, `ic_qs_quick_add.xml`):** Dedicated quick tile in Android's notification shade for 1-tap quick expense logging titled "Quick Add" with Android 14+ (API 34) `PendingIntent` compatibility, featuring a theme-adaptive vector plus icon that dynamically adapts to pure black in light mode and pure white in dark mode (`@color/quick_tile_icon_color`).
  - **Dynamic Routing in `main.dart` & `MainActivity.kt`:** Automatically extracts intents on both cold starts and warm background resumes, seamlessly pushing slide-up routes to `AddTransactionScreen` (pre-configured for expense or income), `TransferScreen`, or opening `PresetSheet`.
- **"Expensy Wrapped" Monthly Story Digest (`WrappedScreen`)**: Spotify-Wrapped-style interactive monthly financial recap computed 100% locally from the on-device database:
  - **5 Interactive Story Slides:** The Big Picture (Inflows, Outflows, Net Saved, Savings Rate), Where Did It Go (dominant spending category and percentage share), Biggest Splurge (single largest expense highlight card), Hero Habit (Zero-Spend days count and discipline streak), and Shareable Monthly Receipt Card.
  - **Story Controls & Gestures:** 5-segment animated top progress indicators, left/right tap navigation, long-press to pause, and a 1-tap Replay button.
  - **Privacy-First Obscure Amounts Toggle:** A prominent "Hide amounts for sharing" action on the final receipt card replaces monetary figures with `***` while preserving percentages and streak stats for safe sharing on social media.
  - **Navigation Integration:** Prominently featured via an Expensy Wrapped banner card in `InsightsScreen` and as a permanent tool in `MoreScreen`.
  - **Full 11-Locale Localization:** Added all 22 `wrapped_*` keys across all 11 supported languages (`en, ar, de, es, fr, hi, it, ja, pt, ru, zh`).
- **Smart "Safe-to-Spend" Daily Budget Pacer (`BudgetPacingInfo`, `BudgetPacingStatus`)**: Replaces passive budget progress bars with actionable daily spending guidance:
  - **Mathematical Pacing Engine:** Computes real-time Safe Daily Allowance ($\frac{\max(0, \text{Allowance} - \text{Spent})}{\text{Days Remaining}}$) and Pacing Ratio ($\frac{\text{Spent} / \text{Allowance}}{\text{Elapsed} / \text{Total Days}}$) across monthly and 7-day weekly budget cycles.
  - **Dynamic Pacing Classification (`BudgetPacingStatus`):** Classifies spending into `onTrack` ($\le 1.0$, emerald), `caution` ($1.01 - 1.25$, amber), `overPaced` ($> 1.25$, coral/red), and `exceeded` (budget exhausted).
  - **BudgetCard Pacing Indicator (`_BudgetPacingRow`):** In `BudgetScreen`, category cards feature a dedicated pacing badge with status icon, safe daily spending rate, and remaining days.
  - **Budget Screen Summary Strip:** Top horizontal strip includes a live Safe-to-Spend aggregate chip alongside total budgeted, spent, and left-to-spend.
  - **HomeScreen Smart Pacer Integration:** Revamped the home Daily Pace card into an interactive Safe-to-Spend Daily Pacer card with visual status tinting, status badges, daily allowance, countdown, and 1-tap haptic navigation to the Budgets tab.
  - **Full 11-Locale Localization:** Added all necessary strings across all 11 supported languages.
- **Wishlist-to-Savings Goal Bridge ("Dream & Fund", Schema v23)**: Connects desires in the Wishlist directly to structured Savings Goals:
  - **Database Expansion:** Added `goal_id` to `wishlist` and `wishlist_item_id` to `savings_goals` tables with automatic migrations and backup interoperability.
  - **"Fund Item" 1-Tap Bridge:** Wishlist cards for unpurchased items feature a 1-tap "Fund Item" action that opens the goal creation sheet prefilled with the item's name and target price.
  - **Live Savings Progress & Quick Navigation:** Linked wishlist cards display real-time savings progress bars with itemized amounts and percentages, linking directly to `SavingsGoalDetailScreen`.
  - **Celebration State & "Buy Now":** When linked savings reach 100% or the goal completes, wishlist cards highlight with an emerald celebration border, celebration badge, and a prominent "Buy Now" button.
  - **Lifecycle Purchase & Account Deduction Flow:** Marking an item as purchased offers an interactive dialog to record an expense transaction, choose the funding account and category, deduct the balance, and complete the linked savings goal.
  - **Bidirectional Cascade Handling:** Deleting a savings goal safely unlinks its wishlist item, and deleting a wishlist item safely unlinks its savings goal.
  - **SavingsGoalDetailScreen Indicator:** Shows an emerald banner when a savings goal is linked to a wishlist item with current status.
  - **Full 11-Locale Localization:** Localized across all 11 languages.
- **Rollover (Envelope) Budgeting (Schema v22)**: Carries over unspent surplus or overspending deficits into subsequent budget periods:
  - **Calculation Engine:** Computes previous period's unspent surplus or deficit and adjusts current period allowance: $\text{EffectiveAllowance} = \max(0.0, \text{BaseBudget} + \text{Rollover})$.
  - **Visual Breakdown:** Budget cards display "Rollover" badges and itemized strips: *"Base: \$300.00 • Rollover (Aug): +\$45.00 • Total Available: \$345.00"*.
  - **Envelope Toggle:** Material 3 SwitchListTile in budget sheet allows enabling rollover per category.
  - **Notifications & Home Widget:** Budget alert thresholds and widget sync track dynamic effective allowances.
- **Credit Card Statement & Settlement Workflow (`CreditCardSettlementSheet`)**: Fully integrated statement billing cycle tracker and 1-tap bill payment workflow:
  - **Statement Billing Cycle Engine (`getCreditCardStatement`):** Calculates statement date, statement period expenses vs. unbilled charges, available credit, and credit utilization percentage ($\text{Current Outstanding Debt} / \text{Credit Limit}$).
  - **AccountsScreen Credit Card UI Overhaul:** Rendered cards in the "Cards" tab feature a multi-tier color-coded utilization progress bar (Green: $< 30\%$, Amber: $30\% - 70\%$, Red: $> 70\%$), statement cycle vs. unbilled breakdown, due date countdown with overdue/due-soon alerts, and an "All caught up" banner when debt-free.
  - **1-Tap Settlement Modal (`CreditCardSettlementSheet`):** Seamless bill payment sheet auto-selecting the user's linked/primary funding account, offering 1-tap choices (Full Statement Balance, Total Balance, Minimum Payment, or Custom Amount), performing an instant bank-to-card transfer, and rescheduling reminders.
  - **Credit Card Setup Parity:** Added Statement Day and Minimum Payment Amount fields to `_CardSheet` and `_AccountSheet`.
  - **Notification Synchronization:** Updated `CreditReminderService` to automatically cancel due reminders when a credit card's outstanding balance is paid in full.
  - **Full 11-Locale Localization:** Added `creditCard_*` keys across all 11 supported languages.
- **Wealth Management Engine & Net Worth Reactivation (`NetWorthScreen`, `NetWorthSnapshot`)**: Fully implemented accurate Assets vs. Liabilities financial mathematics in `AppProvider`:
  - **Assets Breakdown:** Liquid bank/cash/wallet balances (`totalLiquidAccountsValue`), physical gold spot valuation (`totalGoldValue`), fixed and financial assets (`totalAssetsValue`), and unsettled money lent to others (`totalLentMoneyValue`).
  - **Liabilities Breakdown:** Negative account balances / credit card debts (`totalDebtAccounts`), outstanding loan balances payable (`totalOutstandingLoanDebt`), and unsettled money borrowed from others (`totalBorrowedMoneyValue`).
  - **Live Net Worth:** Dynamically computed as $\text{Total Assets} - \text{Total Liabilities}$.
  - **Automated Daily Snapshots (`recordNetWorthSnapshot`):** Automatically captures and updates daily net worth snapshots in `net_worth_snapshots` on startup and on any balance-affecting transaction, transfer, account, loan, loan payment, asset, or debt change.
  - **Modernized Net Worth Screen (`NetWorthScreen`):** Revamped standalone view featuring a hero card with debt-to-asset ratio badges, interactive trend chart with multi-timeframe filter chips (`7D, 30D, 90D, 1Y, ALL`), touch tooltips, proportional visual distribution bars, itemized asset/liability cards with direct drill-down navigation, quick action shortcuts, and historical snapshot ledger with day-over-day deltas.
  - **Navigation Integration:** Prominently exposed `NetWorthScreen` in `MoreScreen` and updated the `InsightsScreen` Net Worth card with live assets/liabilities breakdown and 1-tap routing.
  - **Complete 11-Locale Localization:** Added `netWorth_*` keys across all 11 supported languages.
- **Split Transactions (Multi-Category Splitting, `SplitTransactionSheet`)**:
  - Distributed expense logging across multiple categories in `AddTransactionScreen` with live validation header (`Total | Allocated | Remaining`), 1-tap "Fill Remaining" balance auto-fill, individual split category selectors and note fields, and full integration with the docked `AppNumericKeypad`.
  - **Split Breakdown Bottom Sheet (`SplitTransactionSheet`):** Interactive inspection modal showing itemized breakdown with category dots, percentage allocation pills, item notes, and 1-tap edit navigation.
  - **Split-Aware Financial Aggregations:** `AppProvider.budgetSpent`, budget alert notifications, and `StatisticsScreen` category breakdown charts now itemize split transactions into their respective category amounts rather than lumping into a single category.
  - **Complete 11-Locale Localization:** Added localized translations for split transactions across all 11 languages.
- **Quick Presets & 1-Tap Transaction Logging (Schema v21, `PresetsCarousel`, `PresetSheet`)**: Added `transaction_presets` and `transaction_splits` tables with automated Drift schema migration from v20 to v21. Users can create reusable presets for frequent expenses (e.g., daily coffee, commute fare, lunch), log them with 1-tap directly from `HomeScreen` via `PresetsCarousel` (with instant Undo snackbar), and quick-fill `AddTransactionScreen` via preset chips. Includes full management modal `PresetSheet`.
- **Database Engine Upgrade to Drift (`AppDatabase`)**: Migrated database layer from legacy Sqflite to Drift (`drift: ^2.35.0` + `sqlite3_flutter_libs`) running asynchronously via Dart FFI in a background isolate, delivering type-safe queries, isolate multi-threading, and robust compile-time schema validation.
  - **Zero-Downtime Database Bridge:** `DBHelper` now seamlessly routes all CRUD queries, aggregations, transactions, and JSON backup/restore methods through `AppDatabase.instance`, preserving 100% backward compatibility with all providers and UI screens.
  - **Comprehensive Drift In-Memory Unit Test Suite:** Added tests covering table schema generation, category seeding, account and transaction CRUD, and JSON backup/restore integrity.
- **More Tab 2-Column Sectioned Grid (`MoreScreen`)**: Reorganized the entire More screen into an intuitive, responsive 2-column grid categorized into three distinct functional sections with standard 140px bottom spacing:
  - **Financial Tools:** Currency Converter, Wishlist, Lent Money, Assets, and Loans.
  - **Analytics & Insights:** Net Worth, Statistics, Insights, Yearly Analysis, Financial Calendar, and Expensy Wrapped.
  - **Preferences & Data:** Categories, Export Transactions, Backup & Restore, and Settings.
  - Features compact card tiles with semantic icon badges, chevron indicators, and haptic feedback.
- **Floating Rounded-Corners Navigation Bar**: Redesigned floating navigation bar (`extendBody: true`) to a floating rounded corners rectangle (`BorderRadius.circular(22)`), enlarged height (64px) and comfortable width (20px horizontal margins), with the active tab selection highlight redesigned to a rounded corner square (`RoundedSquareBorder(borderRadius: 14, size: 40)`), 24px icon-only destinations (`alwaysHide` labels), and elevation shadow.
- **Expanded `ExpandableFab` (`ExpandableFabItem` list model)**: Added to the Transactions screen (Income/Expense actions) and the Budgets & Goals screen (Add Budget / Add Savings Goal actions, with matching green `0xFF2E7D32` buttons).
- **Redesigned Yearly Analysis Monthly Cards (`YearlyAnalysisScreen`)**: Month-by-month planned cash flow forecast for a 24-month horizon, featuring visually readable summary grid cards for inflows and outflows, net cash flow balance pills, custom section icons, larger typography, and smooth expand animations.
- **Loan Transfer Account Feature**: Setting up a loan automatically deposits the principal into a selected account, and deleting the loan (or undoing it) reverses the deposit.
- **Redesigned Recurring Payment UI (`RecurringDetailScreen`)**: Payment history and recurring payment details are now shown in a dedicated `RecurringDetailScreen` with stats grids and card-based payment history lists. Restored progress bars inside installment recurring cards.

### Changed
- **Transaction Form Save Button Repositioned Under Keypad (`AddTransactionScreen`)**: Moved the primary submit / Save action ("Save Changes" / "Add Transaction") out of the scrollable form body and docked it directly underneath the permanently docked `AppNumericKeypad` (and floating above the soft-keyboard when editing text fields), providing effortless 1-tap accessibility without requiring users to scroll through the form.
- **Backup & Restore Action Hierarchy Optimization (`BackupScreen`)**: Moved actionable cards ("Create Backup", "Restore Backup", and "Import from Other Apps") to the very top of the screen, placing the informational "What's Included" breakdown and count indicators underneath them for a significantly faster user workflow.
- **Floating Navigation Bar Layout Clearances**: Shifted all Floating Action Buttons (FABs) down to a 76px bottom padding offset to float cleanly right above the new floating navigation bar, and updated main screen scroll view bottom paddings to 140px to ensure full scrolling space above the bar.
- **Loan Management**: Moved the delete button in the loan sheet form from the sheet header to a dedicated AppBar action in `LoanDetailScreen`.
- **Budget Metrics**: Restored the "Left to Spend" calculation on the budgets tab to show the subtraction between total monthly recurring income and total monthly budgeted amount.
- **Card Styling Parity**: Restyled the budgets and goals cards to match the exact card style used in recurring payments, and changed summary strip backgrounds to transparent to cleanly blend with the black AMOLED theme.
- **Savings Goal Date Selection**: Updated the Savings Goal sheet target date text field to open a native calendar date picker dialog instead of manual text input.

### Fixed
- **Navigation Bar Tab Press Highlight Artifact (`MainShell`, `AppTheme`)**: Fixed a visual glitch where tapping or pressing any navigation destination rendered an unshaped rectangular Material ink splash/highlight overlay inside the rounded-corner square indicator. Configured `overlayColor: WidgetStateProperty.all(Colors.transparent)` on `NavigationBarThemeData` and wrapped the navigation bar with `splashFactory: NoSplash.splashFactory`, ensuring only the clean rounded-square selection indicator (`RoundedSquareBorder(borderRadius: 14, size: 40)`) displays without rectangular state layer clipping artifacts.
- **Onboarding Skip for Now Button (`OnboardingScreen`)**: Fixed a page index mismatch in the onboarding wizard where the "Skip for now" button was improperly displayed on the Currency selection screen and missing from the "Add a Card" screen. Corrected step index routing (`_page == 4` for Account, `_page == 5` for Card) so users can skip card creation cleanly, and localized the button across all 11 supported languages (`onboarding_skipForNow`).
- **Gold Purity Percentage Above 100% (`AccountsScreen`)**: Fixed a calculation typo where gold karat purity was multiplied by 140 instead of 100 (`karat / 24 * 100`), which caused 24k gold to erroneously show as 140% and inflated all karat chips, account cards, and live breakdown percentages. Karat chips and cards now properly show 100% (24k), 92% (22k), 88% (21k), 75% (18k), 58% (14k), 42% (10k), and 38% (9k).
- **Gold Sheet Character Encoding Artifact (`_GoldPreviewCard`)**: Fixed an encoding issue where the multiplication sign in the live gold breakdown was displaying as a corrupted `Ã—` (`Weight Ã— purity` and `${grams} g Ã— ${purity}%`), replacing it with a clean Unicode multiplication sign (`×`).
- **Transaction Form Amount Field Highlight Alignment (`AddTransactionScreen`)**: Resolved an issue where tapping the amount input caused an ink highlight to appear underneath the input container in the helper text area rather than surrounding the field. Replaced the outer `InkWell` and `IgnorePointer` wrapper with direct `TextField` focus management and a focused primary border outline cleanly surrounding the field boundaries.
- **Transactions Screen Multi-Selection Back Gesture**: Pressing/swiping back while in multi-selection mode on the Transactions screen now gracefully exits the selection mode instead of popping back to the home page.
- **Budget & Savings Goal Deletion Undo**: Added Undo snackbar support when deleting budgets and savings goals, aligning them with the rest of the application's delete-undo pattern.
- **Home Screen Stale Record on Edit**: Fixed an issue where editing a transaction without changing its amount caused the home screen to display the stale record until app restart or adding a new record.
- **Recurring Payments Installment Reset**: Fixed an issue where clicking Pay or Skip on an installment recurring payment reset its type to subscription and incorrectly moved it to the Subscriptions tab.
- **ProGuard / R8 Hardening**: Resolved app crashes and black-screen issues in Release builds by configuring `proguard-rules.pro` to keep GSON type parameters (resolving alarm manager trigger crash) and protecting `home_widget` communications from obfuscation.
- **Resource Shrinking Protection**: Prevented background service crashes by creating `keep.xml` to protect custom notification icons (`ic_notification`) from resource shrinking, and updating reminder services to use proper resource paths.
- **Savings Goal Detail Screen Cast Exception**: Fixed a white screen rendering crash caused by an invalid runtime cast of `DateTime` targetDate to `String?`.
- **UI Spacing Adjustments**: Optimized layout item spacing on the Transactions list screen to clean up empty spaces around date headers.
- **Codebase Cleanups**: Resolved 30+ compiler warnings and linting issues.

## [1.0.9] - 2026-08-07
### Added
- Linked Accounts feature: Cards can now be linked directly to Bank accounts.
- Bank accounts now compute their total balance, income, expense, and transaction history dynamically by summing up all their linked debit and credit cards.
- Added option to write card expiration dates (MM/YY) and display it on the real-world card UI.
- Added a toggle to exclude a specific linked card's balance from the bank account's total.
- Added an Advanced Filter sheet in the Transactions Screen to allow granular transaction searching by Amount Range (Min/Max) and Category.
- Added Bulk Selection mode in the Transactions Screen: Long-press to select multiple transactions and perform bulk category changes or bulk deletions.
- Global Form Keyboard Navigation: Added `TextInputAction.next` and `onSubmitted` handlers to text fields across the app (Add Transaction, Accounts, Categories, etc.) allowing users to smoothly advance to the next field using the soft keyboard's "Next/Enter" button.
- Drag-and-drop account and category reordering with strong/light haptic feedback globally synced across the app.
- Advanced reminder scheduling for Credit Cards (2 days early + specific time).
- Insights Screen: Added a new "Spending Forecast" card to project monthly expenses against the total budget.
- Insights Screen: Added projected spending amounts and budget percentage usage to the "Top Spending Categories" list.
- Insights Screen: Added a new "Net Worth" section displaying live totals for Accounts and Assets, alongside a historical trend graph.

- Unified all snackbars (including undo actions) across the app to force auto-hide strictly after 3 seconds.
- Fixed Home Page top bar alignment to sit cleanly behind the summary cards and properly spaced above the accounts text.

- Added left-to-right swipe-to-delete gesture and click-to-edit for recent transactions in the Home Screen.
- Home page account cards now retain beautifully rounded corners during the drag-and-drop reordering animation.
- Modified the bottom navigation bar to have circular top edges for a modern, softer look.
- Standardized haptics globally using a custom AppHaptics utility to ensure consistency.
- Fine-tuned the trash icon position on the Real Card UI.
- Fixed an issue where the Excel export screen showed a false "Export Complete" message when the system file picker was cancelled.
- Fixed an issue in the Transactions screen where long-pressing a transaction to select it would falsely prompt to delete it. Long-press now properly only selects the transaction.
- Fixed a rendering issue where bottom sheets pop-ups remained visible after switching navigation tabs.
- Onboarding updated: the 'Add a Credit Card' step is now 'Add a Card' with options for both Credit and Debit cards.
- Added a 'Skip for now' button to the Add Account and Add Card steps during onboarding.
- Replaced buggy automatic form slide-up effects with robust dynamic padding across all major forms (Budgets, Assets, Wishlists, Lent Money, Accounts) to ensure forms smoothly glide above the keyboard without layout stability issues.
- Tweaked home screen spacing by reducing the padding of the top header and tightening the space above the Accounts section.
- Replaced the two-tap delete confirmation dialog with a seamless one-tap delete action featuring an undo AppSnackbar across all major entities app-wide (Transactions, Assets, Budgets, Savings Goals, Wishlists, Lended Money, Accounts, Categories).
- Transactions Screen: Selection mode can now be exited cleanly using the system back swipe gesture or back button.
- Transactions Screen: The 'Change Category' button is dynamically hidden when the bulk selection contains Lent/Borrowed entries, preventing invalid category assignments.

### Changed
- Re-architected Accounts ordering: Accounts now accurately restore their user-defined layout ordering after an app restart instead of falling back to creation date.
- Redesigned Card Details UI: Swapped the generic wallet icon for a streamlined inline Delete icon for better accessibility, and made card corners smoothly rounded.
- Refined Card UI: Replaced the large central balance on Credit Cards with the credit limit elegantly displayed directly above the small bottom-right balance.
- Perfectly aligned the trash icon on the Card UI to be perfectly centered inside the top-right circular element.
- Improved the 'Linked Bank Account' chips in the Add Card form to be larger and more tactile.
- Decoupled the Add Card form from the Add Account form to ensure cleaner UI logic scaling and independent updates.
- Increased the speed of the Expandable FAB pop-up animations for a snappier, more responsive feel.
- Categories filter redesigned: Moved from a horizontal slider to scrollable chips integrated directly inside the Advanced Filter bottom sheet.
- Tabbed Account layout: Cleanly separated Cards from regular Accounts.
- Bank accounts now function strictly as containers and do not appear in transaction forms.
- Updated Onboarding: Now supports adding cards directly on the first launch instead of generic accounts.
- Simplified Net Worth Insights layout by removing redundant trend lines.
- **Architectural Overhaul**: Converted major screens to use `context.select` instead of `context.watch` to prevent full-app rebuilds.
- **Optimized Rendering**: Memoized heavy calculations and flattened nested lists in Transactions and Home screens to guarantee 120Hz smooth scrolling.

### Fixed
- Fixed an edge-case bug where users couldn't deselect a Linked Account once one was set (selecting "None" wouldn't save).
- Fixed an issue where the global Total Balance would double-count linked cards.
- Fixed Expandable FAB alignment by letting it naturally align to the ambient RTL/LTR layout instead of forcing LTR, keeping the popups perfectly stacked over the FAB across all languages.
- Fixed Credit Card 'Due Day' text fields across the app by capping length at 2 characters to prevent accidental long inputs.
- Fixed an issue where paying an installment erroneously converted it into a subscription.
- Fixed persistent Snackbars remaining on screen indefinitely; all Snackbars are now strictly enforced to vanish after 3 seconds by bypassing system accessibility overrides.
- Fixed background silent crashes caused by unhandled async and database exceptions by fully revamping `models.dart` to be 100% null-safe during database initialization.
- **Database I/O Spikes**: Fixed severe lag when saving transactions by implementing optimistic in-memory list updates instead of fully re-querying SQLite tables on every CRUD operation.
- Fixed backup normalisation to support new fields like `linked_account_id` and `order_index`.
- Cleaned up the codebase by removing numerous unused variables (e.g., `l10n`).
- Fixed an issue where the keyboard "Next"/"Done" button was not correctly adapting to the dynamic number of fields in the Account creation sheet, ensuring a smooth keyboard navigation experience across all account types (Bank, Cash, Gold, etc.).

## [1.0.8] — 2026-07-28

### Fixed
- **Android Builds** — Fixed issues related to invalid APK builds.

### Removed
- **Auto Backup** — Completely removed the automatic backup feature, background workers, and associated dependencies to streamline the application architecture.

### Added
- **Spanish Language (Español)** — Fully translated the app into Spanish with 100% string coverage (512 strings), bringing the total supported languages to 6.
- **Brazilian Real (BRL)** — Added BRL (R$) to the built-in currency list and promoted it to the popular currencies row in the Currency Converter.

### Changed
- **Recurring Page UI** — Added a combined "Income / Expenses" summary label at the top of the Recurring page to match the visual styling of the Accounts page total balance.

---

## [1.0.8] — 2026-07-26

### Added
- **Savings Goals** — Create and track savings goals alongside your budgets, with visual progress bars and goal completion alerts.
- **Budget Alerts** — Receive instant push notifications the moment an expense pushes a category over its budgeted limit.
- **Daily Reminders** — Added a 10:00 PM daily reminder to log transactions, which can be toggled via Settings.
- **Haptic Feedback** — Implemented system haptic feedback for major navigation actions, button taps, and destructive confirmations.
- **Contributions & Withdrawals** — Goal contributions and withdrawals are natively recorded and interleaved seamlessly into the main Transactions list.
- **Global Validation** — Implemented global validation across all app forms to ensure mandatory fields are filled before saving.
- **Recurring Payment UI Improvements** — The Recurring Expenses tab has been split into 'Subscriptions' (ongoing) and 'Installments' (finite payments) for better categorization, featuring larger, more colorful toggle cards. The Add Recurring screen now also uses card selectors instead of a dropdown.
- **Import from Other Apps** — Added a dedicated "Import from Other Apps" section in the Backup & Restore screen to easily pull in GreenStash backups.

### Fixed
- **GreenStash Balance & File Picker** — Fixed an issue where the file picker menu was shown twice, and GreenStash imports now correctly calculate the goal balance based on contributions and withdrawals.
- **Recurring Filter UI** — The 'Subscriptions' and 'Installments' toggle buttons have been refined to be smaller, keeping text and icons neatly aligned on one line.
- **Predictive Back** — Enabled Android 15+ predictive back animations app-wide for a smoother navigation experience.
- **Haptic Feedback** — Expanded haptic feedback to plus icons and all 'Save' button actions across the app.
- **Fade Transitions** — Smooth fade animations are now used when switching between the main bottom navigation tabs.
- Fixed the Daily Reminder scheduling logic to fire reliably at the selected time.
- Fixed the Savings Goal sheet to dynamically follow the app's selected theme color instead of defaulting to purple.
- Fixed the 'Transactions' label text wrapping in the NavigationBar by slightly reducing the global navigation bar label font size.
- Added support for migrating and restoring backups from external apps like GreenStash (.json) directly from the Onboarding Screen.
- Introduced a new minimalist Android Homescreen Widget ("Quick Add - Nothing Style") to instantly launch the Add Transaction screen directly from your launcher. Features a 1x1 default size that is fully resizable, a custom sleek vector icon, and an accurate layout preview in the widget picker.
- Extended the global mandatory fields validation feature to the Assets screen.
- Fixed a visual jumping bug in the Add Transaction and Add Asset screens where the currency card would shift out of alignment when the mandatory field error text appeared, fixing it with a robust layout calculation.
- **GreenStash Restore Cancellation** — Fixed an issue where cancelling the file picker during GreenStash backup import would falsely show a "data restored successfully" message.
- **Android File Picker Glitch Fixed** — Removed `withData: true` from the `file_picker` config on the Onboarding screen to bypass a known Android intent bug that popped up the "Open With..." app chooser menu before the document picker.
- **Say App Support Removed** — Cleanly deprecated and removed all data import routes for the "Say" app per user preference.
- **GreenStash Withdrawals & Balance** — GreenStash imports now correctly parse 'Withdraw' and 'Deposit' type strings to accurately calculate the goal balance.
- **Dynamic Color Toggle** — Decoupled Dynamic Color from the System theme mode. A new independent toggle in Settings allows Material You wallpaper colors to be applied regardless of light/dark/system selection, and hides the accent color picker when enabled.
- **Haptic Feedback (VIBRATE Permission)** — Added the missing VIBRATE permission in AndroidManifest to ensure new tactile feedback works across all Android devices.
- **Predictive Back & Page Transitions** — Replaced the heavy Android Zoom transition with the smooth, iOS-style left-to-right `CupertinoPageTransitionsBuilder` across the app. This provides a clean, fluid swipe-to-go-back gesture that scales perfectly with the system's animation speed settings, natively tracking your finger's exact drag speed linearly.
- **Add Transaction Animation** — Restored the vertical slide-up animation for the Add Transaction and Transfer screens using a dedicated `ExpensySlideUpRoute`, keeping form screens visually distinct from regular page navigations.
- **Tab Switching** — Removed the tab switching fade animations in favor of a standard, instant `IndexedStack` switch for a snappier, more native feel without any stutter.
- **Recurring Income End Date** — Removed the unnecessary end date field from the Add Recurring Income form; income entries are now always ongoing.
- **Recurring Tab Switching** — Animated the monthly/weekly summary cards and subscriptions/installments filter cards with crossfade transitions for instant visual feedback when swiping between Expenses and Income tabs.
- **Currency Picker Autofocus** — Disabled the automatic keyboard popup when opening the currency picker to allow users to smoothly scroll the list without interruption.


## [1.0.7] — 2026-07-21

### Added
- **Localization Support** — Fully localized the app into 4 new languages: Arabic (ar), French (fr), German (de), and Hindi (hi). Translated over 450 UI strings and configured dynamic language switching.
- **Onboarding Language Selector** — Added a new Language Selection page to the start of the onboarding flow to immediately adapt the app to the user's preferred language.
- **Developer Links Dialog** — The "Developer" tile in Settings now opens a dialog offering links to both the GitHub Profile and the Developer Website (portfolio.minaashraf285.workers.dev).

### Changed
- **Bottom Navigation Bar** — Localized the `NavigationBar` labels (`Home`, `Transactions`, `Recurring`, etc.) which were previously hardcoded.
- **Refined English Text** — Polished English headers across several creation screens ("Enter Transaction", "Add a Recurring Payment", "Add New Account", "Add New Budget") for better clarity.
- **Back Navigation** — Pressing the back button from any tab now returns to the Home tab (Dashboard) instead of immediately exiting the app.

---

## [1.0.6] — 2026-07-14

### Fixed

- **Lent/borrowed reminders not firing.** `scheduleLendedReminder()` had drifted from `scheduleReminder()` (the recurring-payment reminder function it was modeled on) in a way that made a boot-time reschedule pass actively cancel legitimate lent/borrowed reminders without reliably re-adding them. Rewrote `scheduleLendedReminder()`, `rescheduleAll()`, and the lended notification-details builder to be a structural mirror of the recurring-payment path: identical guard clauses, identical `_toUtcTZDate()` skip-if-in-the-past behaviour, identical `zonedSchedule()` call shape, and reminders scheduled only from the same event-driven call sites (add/edit/restore) that recurring uses — no extra boot-time re-registration pass that recurring doesn't also have. If a lent/borrowed reminder still doesn't fire, the record's due date, reminder time, or the OS-level exact-alarm/notification permission is the next thing to check, since the two reminder types now share identical scheduling code.
- **"Add Record" silently failing for lent/borrowed people after updating from a pre-1.0.6 install.** The `lended_money` table upgrade path left the old `person_name TEXT NOT NULL` column physically in place; new rows never wrote a value for it (the model was rewritten to use `person_id`), so every insert failed a NOT NULL constraint and was swallowed by the app with no error shown. The v9→v10 migration now rebuilds `lended_money` to match the fresh-install schema (no `person_name` column) inside a single transaction, so upgraded installs behave identically to a fresh install. Hardened with proper error logging instead of a silent catch, in case a future device ever hits an edge case.
- **Backup screen out of date with the actual backup format.** The "what's included" counts only covered 8 of the (already) 10 backed-up tables and never mentioned Budgets, Recurring History, or the per-person lending structure, even though `exportAll()` always correctly included them. The screen is now fully data-driven off the live provider state, includes every table, and the stale hardcoded schema-version constant was replaced with a single source of truth (`DBHelper.schemaVersion`). Also removed the "Backup format · JSON · Generated on …" footer text.

### Added

- **Unified Transactions & Lent/Borrowed Money integration.** Surfaced `LendedMoney` ledger entries directly in the main `TransactionsScreen` list view alongside standard `AppTransaction` objects using a lightweight wrapper, preserving chronological date ordering and grouping.
- **Lent & Borrowed filters.** Added "Lent" (deep blue) and "Borrowed" (deep orange) filter pills to the top selection bar, allowing users to isolate personal debt ledger entries.
- **Interactive `_LendedTile` UI.** Built a custom list tile displaying custom colored avatar containers, direction-coded arrows (Upward/outflow for Lent, Downward/inflow for Borrowed), settlement badges with visual fading, and support for quick actions: `onTap` (opens `LendedPersonScreen` detail ledger) and `onLongPress` (delete confirmation dialog).
- **Search & Account Filter compatibility.** Extended search queries to match notes, person names, and type strings on lended items, and allowed account-filtering based on the lended record's source/target funding account.
- **"Restore a Backup" step at the very start of onboarding.** New users (or anyone reinstalling/switching devices) can now restore an existing Expensy backup file immediately, before filling in a name/currency/first account, instead of clicking through the whole setup wizard with throwaway data first.

### Changed

- **Stripped release APK build optimization.** Removed the debug symbol retention workaround (`keepDebugSymbols`) in `build.gradle` to re-enable native `llvm-strip`. This successfully reduced production signed split-per-ABI APK sizes back to `~23-26 MB` (down from `~154 MB`) and the universal APK size to `~62 MB` (down from `~440 MB`).

### Architectural Rework & Build Improvements (v1.0.6)

- **Standalone `LendedNotificationService` (`lib/services/lended_notification_service.dart`).** Decoupled all lent/borrowed money reminder logic out of the combined `NotificationService`. The new service is a dedicated singleton that manages its own `expensy_lended` channel (`Lent & Borrowed Reminders`), initializes eagerly at startup (`main.dart`), and exposes direct permission methods (`hasPermission()`, `requestPermissions()`) invoked by `LendedPersonScreen`. `NotificationService` (`notification_service.dart`) is now 100% focused on recurring payment reminders without cross-concern interference.
- **Dynamic Production Release Signing Setup.** Configured `android/app/build.gradle` and `android/key.properties` to dynamically enable production signing (`signingConfigs.release`) with `expensy.jks` when available, gracefully falling back to debug signing if key files are omitted (`signingConfig = keystorePropertiesFile.exists() ? signingConfigs.release : signingConfigs.debug`).

---

## [1.0.5] — 2026-06-20

### Added

#### Budgets (new bottom-nav tab)
- **Per-category spending limits** — set a Monthly or Weekly amount against any expense category from a new **Budgets** tab in the bottom navigation bar
- **Progress bar per budget** — colour-coded green → orange (≥75%) → red (≥100% / exceeded), with "X left" or "X over" label
- **Summary strip** — total Budgeted, total Spent, and a live "Over limit" count across all budgets
- **Live preview while creating a budget** — shows current spend against the entered amount before saving
- **Budgets surfaced on the Statistics pie chart** — each category's legend row shows "% of budget" and a mini progress bar when a budget exists for that category

#### Insights (More tab)
- **New Insights screen** — month-over-month spending comparison with an up/down trend badge
- **Daily average spend** — this month's expense total divided by days elapsed
- **Biggest single transaction** this month, with description and date
- **Top 3 spending categories** with amount and share of total
- **Category trends vs last month** — per-category up/down comparison rows
- **12-month trend line chart** — income vs expense over the last year

#### Currency Converter (More tab)
- **New Currency Converter screen** — instant conversion between any two supported currencies using live exchange rates
- **Swap button** to flip the From/To currencies instantly
- **Offline banner** shown when rates have not loaded yet


#### Category Icons
- **57 selectable icons** (Finance, Food & Home, Transport, Shopping, Health, Entertainment & Education, Work & Business, Misc groups) plus an **"Auto" mode** that picks an icon from the category name, shown in a 7-column grid in the Add/Edit Category sheet with a live preview chip
- Stored as a **1-based index** (`icon_code_point`) into a constant icon list rather than a raw `IconData` — keeps Flutter's release-mode icon tree-shaking intact
- **Category colour palette expanded from 12 to 40 colours**, grouped into Purples, Blues, Teals, Greens, Reds/Pinks, Oranges/Ambers, Browns, and Slates

#### Recurring Payment History
- Every **Pay** or **Skip** action on a recurring payment is now logged with its date, amount, and currency
- Each recurring card has an expandable **"Payment history"** panel listing every past Pay/Skip entry, loaded on demand and cached in memory
- History entries for a payment are deleted automatically when the payment itself is deleted

#### Lent / Borrowed Due-Date Reminders
- **Optional reminder notification** on a lent/borrowed record's due date, with a time picker (same permission flow as recurring reminders)
- **"Overdue!" badge** replaces the due-date label once the date has passed without being settled
- Dedicated **`expensy_lended`** notification channel, separate from recurring payment reminders
- Reminder is automatically cancelled on settle or delete, and re-scheduled on edit or backup restore

#### Material You Dynamic Colour
- When theme mode is **"System"** on Android 12+, Expensy now extracts its colour scheme from the device wallpaper (Material You) instead of the chosen accent seed
- Falls back to the selected seed colour automatically on older devices, or whenever System mode is not active

#### App Fonts
- **10 font options** in Settings: System Default plus 9 Google Fonts — Plus Jakarta Sans, DM Sans, Inter, Nunito Sans, Space Grotesk, Outfit, Sora, Poppins, Nunito

#### Statistics
- **Per-account filter pills** above the month navigator — restrict the summary cards, 6-month bar chart, and expense pie chart to a single account

#### Other
- **AUD (Australian Dollar)** added to the currency list
- **Custom page transitions** — a new `ExpensyRoute` (220 ms push / 160 ms pop, upward 8 px slide + fade, `easeOutCubic` / `easeIn`) replaces `MaterialPageRoute` for every screen-to-screen navigation in the app

### Changed
- **AMOLED decoupled from theme mode** — "Black AMOLED" is now an independent `amoledSurfaces` toggle layered on top of System / Light / Dark, instead of being its own theme-mode value. Settings now shows a single row of 3 cards (**System / Light / Dark**) instead of a 2×2 grid of 4; the AMOLED switch appears below it and is hidden while Light mode is selected
- **Themed filter pills** — the Transactions screen's type/account filters and the new Statistics account filter now use coloured pill buttons matching each item's own colour, replacing the default Material `FilterChip`
- **Snappier micro-interactions** — most pill/chip/colour-swatch tap animations were shortened (typically 140 ms → 100 ms, 80 ms → 60 ms) for a more responsive feel
- **Assets screen header simplified** — removed the redundant "Currency" summary column; now shows only Total Value and Item count
- **Bottom navigation** — now 6 tabs: Home · Transactions · Recurring · Accounts · **Budgets** · More
- **Backup format** — exported JSON now includes `budgets` and `recurring_history`; `_normaliseBackup()` patches both new tables (and the new `categories.icon_code_point` / `lended_money.reminder_enabled`/`reminder_time` columns) for every older backup version
- **`AppSettings`** gained `appFont` and `amoledSurfaces`; legacy `themeMode: 'amoled'` values are migrated automatically to `themeMode: 'dark'` + `amoledSurfaces: true` on load
- **Version** — bumped to `1.0.5+6`
- **DB schema** — version bumped from 7 to **9**, adding the `budgets` and `recurring_history` tables, `categories.icon_code_point`, and `lended_money.reminder_enabled` / `reminder_time`

### Fixed
- **Exchange rates lagging one refresh cycle behind** — `ExchangeRateService.getRates()` previously kicked off a stale-cache background refresh and returned immediately without ever surfacing the result, so the freshly fetched rates only appeared on the *next* app launch. Rate loading was rewritten in `AppProvider._loadRates()` as an explicit two-phase stale-while-revalidate: cached rates are served and rendered immediately, then a background `forceRefresh()` runs when the cache is stale and the UI is notified a second time when it completes. `ExchangeRateService` gained `getCached()` and `isFresh()` so the provider can drive this without triggering an implicit fetch

### Known Issues
- The **Backup screen**'s "what's included" live-count list was not updated for this release — it still shows the original categories (Accounts, Transactions, Recurring, Wishlist, Lent & Borrowed, Assets, Categories, Settings) and does not yet display a row for Budgets or Recurring History, even though both are now included in the exported JSON and fully restored

### Technical
- **New screens** — `budget_screen.dart`, `currency_converter_screen.dart`, `insights_screen.dart`
- **New models** — `Budget`, `RecurringHistoryEntry`; `AppCategory` gained `iconCodePoint`; `LendedMoney` gained `reminderEnabled` / `reminderTime`
- **New provider state** — `budgets` list, recurring-history cache + `getHistoryFor()`, budget CRUD (`addBudget`/`updateBudget`/`deleteBudget`) and `budgetSpent()` / `budgetRemaining()` / `budgetProgress()` / `budgetExceeded()`
- **New widget catalogue** — `kCategoryIconOptions` (57 entries) and `CategoryIconOption` in `shared_widgets.dart`
- **New theme additions** — `kFonts` map + `_applyFont()`, `dynamicScheme` parameter on `buildTheme()`, `ExpensyRoute` and `_FadeUpTransitionBuilder` in `app_theme.dart`
- **`main.dart`** wrapped in `DynamicColorBuilder` to source the Material You palette on supported devices
- **New packages** — `google_fonts ^6.2.1`, `dynamic_color ^1.7.0`

---

## [1.0.4] — 2026-05-27

### Added

#### Gold Accounts
- **Gold account type** — New account type alongside Bank / Cash / Savings / Credit Card / E-Wallet. Gold accounts track a physical gold holding by karat and grams rather than a manual balance
- **Karat picker** — Pill cards for 24 / 22 / 21 / 18 / 14 / 10 / 9 karat, each labelled with its purity percentage
- **Live gold value preview** — A preview card in the add/edit sheet shows the current market value as you enter grams and karat, sourced from live XAU rates
- **Auto-calculated balance** — Gold account balance is computed from `grams × (karat/24) / 31.1035 × XAU_rate` and refreshed every time exchange rates load or refresh; the balance can never be set manually
- **Gold badge on cards** — Account cards show a `"Xk · Y.YY g"` pill badge (e.g. `21k · 10.00 g`). Home screen account scroll and Accounts screen both display this sub-label in place of a converted amount
- **Dedicated stats row** — Gold account cards in the Accounts screen show Value / Karat / Weight / Per-gram stats instead of the standard Income / Expense / Txs row
- **Gold filtered from pickers** — Gold accounts are excluded from the account picker in Add Transaction, Transfer, Recurring Payments, and Lent Money, since their balance is always synthetic

#### Live Exchange Rates
- **Daily exchange rates** — Rates fetched from `open.er-api.com/v6/latest/USD` (free tier, no API key, USD pivot). Results cached in `SharedPreferences` for 24 hours; stale cache is served immediately while a background refresh runs
- **XAU / Gold price** — Gold price fetched separately from the fawaz currency API (`cdn.jsdelivr.net/npm/@fawazahmed0/currency-api`) with an automatic fallback URL. Injected into the rates map and persisted alongside the other rates
- **Multi-currency total balance** — `totalBalance` (Home) and `totalBalanceAll` (Accounts tab) now convert each account's balance to the main currency before summing, using live rates. When rates are unavailable, native amounts are summed directly
- **`totalBalanceAll`** — New computed property that always includes every account regardless of the "Exclude from Total" toggle. The Accounts tab AppBar shows this value; the Home screen continues to use the filtered `totalBalance`
- **Accounts rates banner** — A thin strip below the Accounts AppBar shows the rates status: fetching spinner, last-updated timestamp, or an offline warning when rates could not be loaded
- **Sync button in Accounts AppBar** — A `↺` icon appears whenever at least one account uses a currency different from the main currency. Tapping it triggers a forced network refresh; the icon is replaced by a spinner while fetching
- **Transfer cross-currency preview** — When FROM and TO accounts have different currencies, the Transfer screen shows a live conversion preview card below the amount field
- **GEL (Georgian Lari ₾) added** — Currencies list grows from 64 to 65

#### Recurring Payment Reminders (Notifications)
- **On-day reminder** — Each recurring payment can have a daily notification at a chosen time on its due date. The reminder shows the payment name and amount
- **2-day advance reminder** — An optional second notification fires at the same time 2 days before the due date, giving early notice for bills and subscriptions
- **Time picker** — Tapping the reminder time in the add/edit sheet opens a system time picker
- **Reminder badges on cards** — Active reminders are indicated by a bell icon + time label on the recurring payment card. Advance reminders show an additional `2d` badge
- **Permission flow** — Enabling a reminder checks for `POST_NOTIFICATIONS` and `SCHEDULE_EXACT_ALARM` permissions at runtime and prompts if missing. The toggle stays off if the user denies
- **Reschedule on restore** — After a backup restore, all active reminders are rescheduled automatically
- **Boot persistence** — A boot receiver in the manifest reschedules all reminders after device reboot

#### Assets Tracker
- **New Assets screen** — Track physical and financial assets (property, equipment, investments, collectibles) with a name, value, currency, and optional notes
- **Currency-aware total** — The Assets summary bar shows total value converted to the main currency using live exchange rates
- **Assets in More tab** — Assets is listed between Lent Money and Categories in the More tab menu
- **Assets in backup** — The full backup JSON includes all asset records; restoring a backup fully restores assets

#### Multi-currency Transactions
- **Per-transaction currency** — The Add Transaction screen includes a currency picker. The selected currency is stored on the transaction; if it differs from the account currency, the balance delta is converted via live exchange rates before being applied
- **Currency column in export** — The Excel export now includes a `Currency` column showing the effective currency of each transaction

#### Settings → About
- **Developer link** — New tile below the GitHub row: "Discover more projects by Mina Android" opens `https://github.com/mina-android` in the browser

### Changed
- **Startup flow** — `main()` is now `async`. It awaits `NotificationService().initialize()` then `provider.load()` (DB reads) before calling `runApp()`. The native launch background stays visible during startup; Flutter draws the real app as its very first frame — no intermediate loading screen
- **Loading screen removed** — The `_LoadingScreen` widget and its `!app.loaded` guard are gone. `ChangeNotifierProvider.value` is used instead of `create` so the already-loaded provider is passed directly
- **`restoreBackup()` returns `int`** — Previously returned `bool`. Now returns `0` if the user cancelled the file picker (no message shown), or the source backup's version number on success. Throws `FormatException` with a human-readable message for invalid files
- **Backup screen live counts** — The "what's included" section now shows live item counts for all 8 categories: Accounts, Transactions, Recurring, Wishlist, Lent & Borrowed, Assets, Categories, Settings
- **Backup upgrade label** — When restoring from an older backup version, the success message includes `"upgraded from vX → vY"`
- **Accounts tab shows `totalBalanceAll`** — The Accounts tab AppBar total now always includes every account, matching the account cards listed below it
- **`_AccountCard` watches provider** — Changed from `context.read` to `context.watch` so each card rebuilds automatically when exchange rates arrive after the initial load
- **Version** — Bumped to `1.0.4+5`
- **DB schema** — Version bumped from 2 (old zip) to 7, adding: `reminder_time` on recurring, `currency` on transactions, `assets` table, `gold_karat`/`gold_grams` on accounts, `early_reminder_enabled` on recurring

### Fixed
- **Notification icon too small** — `ic_notification` PNG assets had 32 px of transparent padding on all sides, making the graphic fill only 36 % of the canvas. All five density variants (mdpi → xxxhdpi) plus the `drawable/` fallback have been regenerated with content scaled to fill the full canvas (94–100 % fill)
- **Themed icon oversized after notification icon fix** — The adaptive icon `<monochrome>` layer was pointing at `@drawable/ic_notification`. After the notification icon was made full-canvas, the themed icon on Android 13+ appeared too large. The `<monochrome>` attribute now references `@drawable/ic_launcher_monochrome` (the correct ~29 % fill inset asset). `@drawable/ic_notification` is now used exclusively by `NotificationService`
- **Backup restore validation** — `restoreBackup()` now validates that the decoded JSON is a `Map` and contains at least one recognisable Expensy key before touching the database. Previously any valid JSON would pass
- **Backup normalisation** — `_normaliseBackup()` patches every table in every old backup so missing columns (from any version) are filled with safe defaults before the DB insert. This prevents `NOT NULL` constraint failures when restoring v1 or v2 backups into the current v7 schema
- **Transfer multi-currency** — `addTransfer()` now accepts separate `fromAmount` / `toAmount`. When currencies differ, the credit amount is independently converted rather than assuming a 1:1 rate
- **Transaction balance conversion** — `addTransaction` and `deleteTransaction` convert the transaction currency to the account's currency via exchange rates before applying or reversing the balance delta

### Technical
- **New packages** — `http ^1.2.0`, `url_launcher ^6.3.0`, `flutter_local_notifications ^18.0.0`, `timezone ^0.9.4`
- **New services** — `ExchangeRateService` (singleton, rate fetch + gold price + cache) and `NotificationService` (singleton, schedule/cancel/reschedule, exact alarms, timezone via `DateTime.now().timeZoneOffset`)
- **New screen** — `assets_screen.dart`
- **Android permissions added** — `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`
- **Boot receiver registered** — `ScheduledNotificationBootReceiver` declared in `AndroidManifest.xml`
- **AGP** — bumped to 8.9.1 (required by `url_launcher_android` which pulls in `androidx.browser:1.9.0` and `androidx.core:1.17.0`)
- **`coreLibraryDesugaringEnabled: true`** — added to `app/build.gradle` for `flutter_local_notifications` compatibility on API < 26

## [1.0.3] — 2026-05-11

### Added
- **Recurring Income** — Recurring Payments now supports both `expense` and `income` payment types. A type toggle (Expense / Income) is shown in the add/edit sheet
- **Tabbed Recurring screen** — The Recurring tab is split into two pages: **Expenses** and **Income**, each with its own count badge in the tab label. Summary cards (Monthly / Weekly) update per active tab. The FAB label changes to "Add Expense" or "Add Income" accordingly
- **64 currencies** — Currency list expanded from 8 to 64, covering Global, Middle East & North Africa, Sub-Saharan Africa, Asia, and Europe. All currencies are searchable by code or name
- **Searchable currency dialog** — Default currency in Settings now opens a searchable popup dialog instead of a dropdown. Account currency picker also uses this dialog
- **Account type as cards** — Account type selection (Bank / Cash / Savings / Credit Card / E-Wallet) in Add Account and Onboarding uses pill cards instead of a dropdown
- **Exclude Account from Total Balance** — New toggle in Add/Edit Account. Excluded accounts are hidden from the home screen and accounts screen total, and are labelled with an "Excluded" badge on their card
- **Excel export (.xlsx)** — Export Transactions now generates a proper Excel file instead of CSV, with bold header row. Exported via the **file picker** so you choose the save location
- **Date range filter for export** — Export screen now has **From → To** date pickers. Only transactions in the chosen range are included; a live count is shown before exporting
- **File picker for backup** — Create Backup now uses the file picker so you choose exactly where the `.json` is saved, instead of the system share sheet
- **4-mode theme selector** — Settings now shows a 2×2 grid of pill cards: **Follow System**, **Light Mode**, **Dark Mode**, **Black AMOLED**
- **Black AMOLED theme** — Pure `#000000` surfaces for OLED displays. Still uses your chosen accent colour for interactive elements
- **29 accent colours** — Added 8 new colours: Forest, Mint, Olive, Sage (greens) + Sky Blue, Navy, Cobalt, Ocean (blues). Removed Pitch Black (replaced by AMOLED mode)
- **AMOLED accent colour support** — Black AMOLED mode now inherits the selected accent colour for primary/secondary elements; it only forces surfaces to pure black
- **Lent money accent bar** — The "They Owe Me / I Owe Them / Net" summary bar now uses the app's primary accent colour as its background
- **`CLAUDE.md`** — Developer reference file added at the project root, covering architecture, models, DB schema, theme system, screen-by-screen notes, and coding conventions

### Changed
- **Home screen header** — Reduced from a large `SliverAppBar` with `expandedHeight: 200` to a compact `SliverToBoxAdapter` that wraps tightly around the greeting and balance text. No empty scroll space above content
- **Transfer icon colour** — Now uses `cs.onPrimary` (adapts to theme) instead of hardcoded `Colors.white`
- **Total balance** — Now sums `balance.abs()` for all non-excluded accounts, so stored negative balances (from overspending past initial balance) no longer subtract from the displayed total
- **`formatAmount()`** — Now correctly prepends a `−` sign for negative amounts rather than always using `abs()`
- **Onboarding** — Redesigned as a clean 3-step `PageView` (Name → Currency → First Account) with a progress bar at the top. Account type selector uses pill cards. Colour picker horizontally scrollable with all 24 colours visible
- **Backup false positive fixed** — "Backup created" message is only shown when the user confirms a save location. Cancelling the file picker shows no message
- **Model names** — `Category` renamed to `AppCategory` and `Transaction` renamed to `AppTransaction` to eliminate ambiguous import conflicts with `sqflite` and `flutter/foundation.dart`
- **Version** — Bumped to `1.0.3+4`
- **Gradle** — Downgraded from 9.5.0 to **8.11.1** to fix `BuildOperationDescriptor.metadata()` crash with Kotlin 2.1.0 + AGP 8.7.3

### Fixed
- **Multiple heroes error** — `heroTag: null` added to every `FloatingActionButton` and `FloatingActionButton.extended` across all screens, eliminating the "multiple heroes share the same tag" warning that appeared on navigation
- **Account / Recurring / Lent submit buttons not working** — All bottom sheet `_submit()` methods now use `context.read<AppProvider>()` instead of the stale `widget.app` snapshot
- **Currency display showing raw code** — Fixed Python string-escaping corruption that caused currency picker to show `$_currency ${currencyInfo(_currency).symbol}` literally as text instead of interpolating the values
- **`ambiguous_import` for `Border`** — `excel` package imports now use `hide Border` to prevent collision with Flutter's `Border` class
- **`ambiguous_import` for `Transaction`** — `sqflite` imported with `hide Transaction`; model class renamed to `AppTransaction`
- **`deprecated 'value:'` in DropdownButtonFormField** — Replaced with `initialValue:` in Recurring sheet frequency dropdown
- **Curly braces in bare `if` statements** — Recurring card action buttons now wrap bodies in `{}`
- **Backup restore** — `importAll()` wraps all table operations in a single SQLite transaction; settings are correctly reloaded after restore
- **Unused import warnings** — Removed `dart:convert` from `db_helper.dart`, `path_provider` and `app_theme` from `app_provider.dart`, `typed_data`/`file_picker`/`excel`/`app_theme` from the old `export_screen.dart`, `shared_widgets` from `statistics_screen.dart`
- **Unnecessary casts** — `_kTypeOptions` in accounts screen changed from `List<Object>` to `List<String>`, removing the need for `as String` casts

---

## [1.0.2] — 2026-05-06

### Added
- **Themed monochrome icon (Android 13+)** — `ic_launcher_monochrome` layer using a clean wallet outline silhouette. On Android 13+ with Themed Icons enabled, the launcher recolours the icon to match your wallpaper palette
- **Adaptive icon — all density buckets** — Monochrome layer generated at all 5 density sizes (mdpi → xxxhdpi) at 32/108dp fill ratio
- **Account cards in Recurring Payments** — Account selection in the add/edit sheet replaced with horizontal scrollable coloured cards
- **Account cards in Lent Money** — Card-based account picker (includes a "None" card for optional linking)
- **Account cards in Transfer** — FROM and TO each have their own horizontal card row; same-as-FROM account is dimmed and non-tappable
- **Category chips in Recurring Payments** — Coloured pill chips in a wrapping layout replace the category dropdown
- **24 account colours** — Colour picker expanded from 8 to 24 colours

### Changed
- **App icon** — New 3D wallet PNG with white background, 45/108dp fill ratio, +1px right / −1px up offset
- **Splash screen** — Icon shown directly on app surface, no background container
- **Navigation restructured** — Bottom bar: Home · Transactions · **Recurring** · Accounts · More. Statistics moved to the More tab
- **Recurring — Monthly/Weekly** — Moved from inside the AppBar into two separate summary cards below the title bar
- **Skip button** — Now increments `paidPayments` (advances progress bar) without touching the account balance or recording a transaction
- **Description field** — No longer required when adding a transaction
- **Colour picker scrollable** — All 24 account colours now horizontally scrollable; no longer clipped on small screens
- **Version** — Bumped to `1.0.2+3`

### Fixed
- Account colour picker clipped on narrow screens — wrapped in `SingleChildScrollView`
- Monthly/Weekly estimates were inside the AppBar rectangle; now below it

---

## [1.0.1] — 2026-05-05

### Added
- **Account currency** — each account has its own independent currency setting
- **10 new theme colours** — total 25: Sky Blue, Forest, Coral, Gold, Slate, Magenta, Turquoise, Brown, Olive, Lavender
- **Account cards in Add Transaction** — horizontal scrollable cards replace the account dropdown

### Changed
- **Dark mode on by default** — new installs start in dark mode
- **"Hi, [name]" greeting** — font size 14 → 22px, weight w500 → w800
- **Recurring payment cards** — padding 16 → 20px, icon 44 → 50px, fonts larger
- **App icon** — updated to new 3D wallet PNG with white background
- **Version** — bumped to `1.0.1+2`

### Fixed
- Monthly/Weekly estimates in Recurring header slightly top-aligned; now centred

---

## [1.0.0] — 2026-05-03

### Initial Release

#### Core features
- Multi-account management (Bank, Cash, Savings, Credit Card, E-Wallet; custom colours)
- Transactions — add, edit, delete, search, filter by type/account, grouped by date
- Account transfers — live balance preview, auto debit + credit records
- Statistics — 6-month bar chart, expense pie chart, month navigation
- Recurring payments — First/Last payment dates, inclusive count, skip, pay, edit, delete
- Wishlist — target price, priority, mark purchased
- Lent Money — lent/borrowed, link account, due dates, settle
- Categories — custom income/expense categories, colour picker, default categories editable
- Export — CSV via share sheet
- Backup & Restore — full JSON backup

#### Settings
- Dark mode, 15 theme colours, 8 currencies, per-account currency, week start day, hide balance, display name

#### Technical
- 100% offline, SQLite, Material You, Provider state management
- Adaptive launcher icon, `com.ma.expensy`, min Android 5.0 (API 21)

