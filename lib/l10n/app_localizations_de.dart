// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get settings_title => 'Einstellungen';

  @override
  String get settings_appearance => 'Erscheinungsbild';

  @override
  String get settings_theme => 'Thema';

  @override
  String get settings_system => 'System';

  @override
  String get settings_light => 'Hell';

  @override
  String get settings_dark => 'Dunkel';

  @override
  String get settings_amoledTitle => 'Reines Schwarz (AMOLED)';

  @override
  String get settings_amoledSubtitle =>
      'Erzwingt schwarze Hintergründe im dunklen Modus';

  @override
  String get settings_systemDefault => 'Systemstandard';

  @override
  String get settings_dynamicColor => 'Dynamische Farbe';

  @override
  String get settings_dynamicColorSubtitle =>
      'Verwenden Sie Systemhintergrundfarben';

  @override
  String get settings_accentColor => 'Akzentfarbe';

  @override
  String get settings_appFont => 'App-Schriftart';

  @override
  String get settings_currency => 'Währung';

  @override
  String get settings_defaultCurrency => 'Standardwährung';

  @override
  String get settings_preferences => 'Präferenzen';

  @override
  String get settings_weekStartsOn => 'Woche beginnt am';

  @override
  String get settings_monday => 'Montag';

  @override
  String get settings_sunday => 'Sonntag';

  @override
  String get settings_hideBalance => 'Guthaben ausblenden';

  @override
  String get settings_hideBalanceSubtitle =>
      'Zeige ••••• anstelle von Beträgen';

  @override
  String get settings_language => 'Sprache';

  @override
  String get settings_profile => 'Profil';

  @override
  String get settings_displayName => 'Anzeigename';

  @override
  String get settings_notSet => 'Nicht festgelegt';

  @override
  String get settings_about => 'Über';

  @override
  String get settings_version => 'Version';

  @override
  String get settings_privacy => 'Datenschutz';

  @override
  String get settings_privacySubtitle =>
      'Alle Daten werden lokal gespeichert — 100% offline';

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => 'Quellcode anzeigen';

  @override
  String get settings_developer => 'Entwickler';

  @override
  String get settings_developerSubtitle =>
      'Entdecken Sie weitere Projekte von Mina Android';

  @override
  String get settings_githubProfile => 'GitHub-Profil';

  @override
  String get settings_developerWebsite => 'Entwickler-Website';

  @override
  String get settings_close => 'Schließen';

  @override
  String get settings_yourName => 'Dein Name';

  @override
  String get settings_cancel => 'Abbrechen';

  @override
  String get settings_save => 'Speichern';

  @override
  String recurring_expenses(Object count) {
    return 'Ausgaben ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Einnahmen ($count)';
  }

  @override
  String get recurring_monthly => 'Monatlich';

  @override
  String get recurring_weekly => 'Wöchentlich';

  @override
  String get recurring_noRecurringExpenses => 'Keine wiederkehrenden Ausgaben';

  @override
  String get recurring_noRecurringIncome => 'Keine wiederkehrenden Einnahmen';

  @override
  String get recurring_tapPlusToAddOne => 'Tippe auf +, um eine hinzuzufügen';

  @override
  String recurring_fromOngoing(Object date) {
    return 'Ab $date · Laufend';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid/$total bezahlt';
  }

  @override
  String get recurring_overdue => 'Überfällig!';

  @override
  String get recurring_dueToday => 'Heute fällig';

  @override
  String recurring_dueInDays(Object days) {
    return 'Fällig in $days T';
  }

  @override
  String get recurring_edit => 'Bearbeiten';

  @override
  String get recurring_skipBtn => 'Überspringen';

  @override
  String recurring_nextDate(Object date) {
    return 'Nächste: $date';
  }

  @override
  String get recurring_pay => 'Bezahlen';

  @override
  String get recurring_paymentHistory => 'Zahlungsverlauf';

  @override
  String get recurring_notificationPermissionDenied =>
      'Benachrichtigungsberechtigung verweigert. Aktiviere sie unter Einstellungen → Apps → Expensy → Benachrichtigungen.';

  @override
  String get recurring_remindMeAt => 'Erinnere mich um';

  @override
  String get recurring_editRecurring => 'Wiederkehrende bearbeiten';

  @override
  String get recurring_addRecurring => 'Wiederkehrende Zahlung';

  @override
  String get recurring_name => 'Name';

  @override
  String get recurring_amountPerPayment => 'Betrag pro Zahlung';

  @override
  String recurring_firstDate(Object date) {
    return 'Erste: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Letzte: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'Keine letzte Zahlung (laufend)';

  @override
  String get accounts_refreshExchangeRates => 'Wechselkurse aktualisieren';

  @override
  String get accounts_noAccounts => 'Keine Konten';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Tippe auf +, um dein erstes Konto hinzuzufügen';

  @override
  String get accounts_fetchingExchangeRates => 'Wechselkurse werden abgerufen…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Wechselkurse nicht verfügbar (offline). Guthaben in Landeswährung angezeigt.';

  @override
  String get accounts_unknown => 'Unbekannt';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Kurse aktualisiert $timeStr · Tippe auf ↺ zum Aktualisieren';
  }

  @override
  String get accounts_goldCaps => 'GOLD';

  @override
  String get accounts_balance => 'Guthaben';

  @override
  String get accounts_income => 'Einnahmen';

  @override
  String get accounts_expense => 'Ausgaben';

  @override
  String get accounts_txs => 'Transaktionen';

  @override
  String get accounts_value => 'Wert';

  @override
  String get accounts_karat => 'Karat';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage% rein';
  }

  @override
  String get accounts_weightLabel => 'Gewicht';

  @override
  String get accounts_perGram => 'Pro Gramm';

  @override
  String get accounts_bank => 'Bank';

  @override
  String get accounts_cash => 'Bargeld';

  @override
  String get accounts_savings => 'Ersparnisse';

  @override
  String get accounts_creditCard => 'Kreditkarte';

  @override
  String get accounts_eWallet => 'E-Wallet';

  @override
  String get accounts_gold => 'Gold';

  @override
  String get accounts_editAccount => 'Konto bearbeiten';

  @override
  String get accounts_addAccount => 'Neues Konto hinzufügen';

  @override
  String get accounts_accountName => 'Kontoname';

  @override
  String get accounts_weightInGrams => 'Gewicht in Gramm';

  @override
  String get accounts_initialBalance => 'Anfangssaldo';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Zählt nicht zur Startbildschirm-Gesamtsumme';

  @override
  String get accounts_saveChanges => 'Änderungen speichern';

  @override
  String get accounts_fetchingGoldPrice => 'Goldpreis wird abgerufen…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Goldpreis nicht verfügbar — überprüfe deine Verbindung';

  @override
  String lended_person_owesYou(Object name) {
    return '$name schuldet dir';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Du schuldest $name';
  }

  @override
  String get lended_person_allSettledUp => 'Alles beglichen';

  @override
  String get lended_person_noRecordsYet => 'Noch keine Einträge';

  @override
  String get lended_person_tapPlusToLog =>
      'Tippe auf +, um verliehenes oder geliehenes Geld zu protokollieren';

  @override
  String get lended_person_notesOptional => 'Notizen (optional)';

  @override
  String get lended_person_lent => 'Verliehen';

  @override
  String get lended_person_borrowed => 'Geliehen';

  @override
  String get lended_person_overdue => 'Überfällig!';

  @override
  String lended_person_due(Object date) {
    return 'Fällig am $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Erinnerung um $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Benachrichtigungsberechtigung verweigert. Aktiviere sie unter Einstellungen → Apps → Expensy → Benachrichtigungen.';

  @override
  String get lended_person_remindMeAtPrompt => 'Erinnere mich um';

  @override
  String get lended_person_editRecord => 'Eintrag bearbeiten';

  @override
  String get lended_person_addRecord => 'Eintrag hinzufügen';

  @override
  String get lended_person_amount => 'Betrag';

  @override
  String lended_person_dueColon(Object date) {
    return 'Fällig: $date';
  }

  @override
  String get lended_person_noDueDate => 'Kein Fälligkeitsdatum';

  @override
  String get lended_person_setDueFirst =>
      'Lege zuerst ein Fälligkeitsdatum fest';

  @override
  String get lended_person_notifiedOnDue =>
      'Du wirst am Fälligkeitsdatum benachrichtigt';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Werde benachrichtigt, wenn dies fällig ist';

  @override
  String get lended_person_thatTimePassed =>
      'Diese Zeit ist heute bereits vergangen — du wirst stattdessen in Kürze benachrichtigt.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'Benachrichtigung wird am $date um $time ausgelöst.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Änderungen speichern';

  @override
  String get lended_person_addRecordBtn => 'Eintrag hinzufügen';

  @override
  String get transactions_searchTransactions => 'Transaktionen suchen...';

  @override
  String get transactions_all => 'Alle';

  @override
  String get transactions_income => 'Einnahmen';

  @override
  String get transactions_expenses => 'Ausgaben';

  @override
  String get transactions_lent => 'Verliehen';

  @override
  String get transactions_borrowed => 'Geliehen';

  @override
  String get transactions_noTransactions => 'Keine Transaktionen';

  @override
  String get transactions_tapPlusToAddOne =>
      'Tippe auf +, um eine hinzuzufügen';

  @override
  String get transactions_today => 'Heute';

  @override
  String get transactions_yesterday => 'Gestern';

  @override
  String transactions_lentTo(Object name) {
    return 'Verliehen an $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Geliehen von $name';
  }

  @override
  String get transactions_unknown => 'Unbekannt';

  @override
  String transactions_due(Object date) {
    return 'Fällig am $date';
  }

  @override
  String get transactions_unsettled => 'Offen';

  @override
  String get onboarding_restoreFailed =>
      'Wiederherstellung fehlgeschlagen: Die Datei ist möglicherweise beschädigt oder kein Expensy-Backup.';

  @override
  String get onboarding_continue => 'Weiter';

  @override
  String get onboarding_yourPersonalTracker =>
      'Dein persönlicher, 100% Offline-Finanztracker.\nHast du bereits ein Backup von einem anderen Gerät oder einer vorherigen Installation?';

  @override
  String get onboarding_restoring => 'Wird wiederhergestellt...';

  @override
  String get onboarding_chooseBackupFile => 'Backup-Datei auswählen';

  @override
  String get onboarding_letsGetYouSetUp => 'Lass uns dich einrichten';

  @override
  String get onboarding_yourName => 'Dein Name';

  @override
  String get onboarding_accountName => 'Kontoname';

  @override
  String get onboarding_bank => 'Bank';

  @override
  String get onboarding_cash => 'Bargeld';

  @override
  String get onboarding_savings => 'Ersparnisse';

  @override
  String get onboarding_wallet => 'Geldbörse';

  @override
  String get onboarding_startingBalance => 'Anfangssaldo';

  @override
  String get backup_replaceDataWarning =>
      'Dies wird ALLE deine aktuellen Daten durch das Backup ersetzen.\nEin Sicherheits-Snapshot wird gespeichert, damit du dies rückgängig machen kannst.';

  @override
  String get backup_whatsIncluded => 'Was enthalten ist';

  @override
  String get backup_backupDescription =>
      'Jedes Backup enthält all deine Daten — Konten, Transaktionen, wiederkehrende Zahlungen und deren Zahlungs-/Überspringungsverlauf, Budgets, Wunschlisten-Artikel, verliehene & geliehene Personen und Einträge, Vermögenswerte, Kategorien und App-Einstellungen.';

  @override
  String get backup_saving => 'Wird gespeichert...';

  @override
  String get backup_saveBackup => 'Backup speichern';

  @override
  String get backup_restoring => 'Wird wiederhergestellt...';

  @override
  String get backup_restoreBackupBtn => 'Backup wiederherstellen';

  @override
  String get backup_restoreWarningText =>
      'Kompatibel mit Backups von jeder App-Version. Fehlende Felder werden mit sicheren Standardwerten gefüllt.';

  @override
  String get backup_included => 'enthalten';

  @override
  String get backup_accounts => 'Konten';

  @override
  String get backup_transactions => 'Transaktionen';

  @override
  String get backup_recurringPayments => 'Wiederkehrende Zahlungen';

  @override
  String get backup_recurringHistory => 'Verlauf der wiederkehrenden Zahlungen';

  @override
  String get backup_budgets => 'Budgets';

  @override
  String get backup_wishlist => 'Wunschliste';

  @override
  String get backup_lentPeople => 'Verliehen/Geliehen — Personen';

  @override
  String get backup_lentRecords => 'Verliehen/Geliehen — Einträge';

  @override
  String get backup_assets => 'Vermögenswerte';

  @override
  String get backup_categories => 'Kategorien';

  @override
  String get backup_settings => 'Einstellungen';

  @override
  String backup_backupSavedSuccessfully(String savedPath) {
    return 'Backup erfolgreich gespeichert:\n$savedPath';
  }

  @override
  String backup_backupFailed(String error) {
    return 'Backup fehlgeschlagen: $error';
  }

  @override
  String backup_upgradedFrom(String originalVersion, String schemaVersion) {
    return ' (aktualisiert von v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(String vLabel) {
    return 'Daten erfolgreich wiederhergestellt!$vLabel';
  }

  @override
  String backup_restoreFailed(String error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Wiederherstellung fehlgeschlagen: Die Datei ist möglicherweise beschädigt oder kein Expensy-Backup.';

  @override
  String get budget_noBudgetsYet => 'Noch keine Budgets';

  @override
  String get budget_tapToAddBudget =>
      'Tippe auf +, um ein Ausgabenlimit pro Kategorie festzulegen';

  @override
  String get budget_budgeted => 'Budgetiert';

  @override
  String get budget_leftToSpend => 'Noch verfügbar';

  @override
  String get budget_spent => 'Ausgegeben';

  @override
  String get budget_overLimit => 'Über dem Limit';

  @override
  String get budget_unknown => 'Unbekannt';

  @override
  String get budget_weeklyLabel => 'Wöchentlich';

  @override
  String get budget_monthlyLabel => 'Monatlich';

  @override
  String budget_overAmount(String amount) {
    return '$amount darüber';
  }

  @override
  String budget_leftAmount(String amount) {
    return '$amount übrig';
  }

  @override
  String budget_percentUsed(String percent) {
    return '$percent% verbraucht';
  }

  @override
  String get budget_editBudget => 'Budget bearbeiten';

  @override
  String get budget_setBudget => 'Neues Budget hinzufügen';

  @override
  String get budget_budgetAmount => 'Budgetbetrag';

  @override
  String budget_previewFor(String catName) {
    return 'Vorschau für \"$catName\"';
  }

  @override
  String budget_spentAmount(String amount) {
    return 'Ausgegeben: $amount';
  }

  @override
  String budget_ofAmount(String amount) {
    return 'von $amount';
  }

  @override
  String get budget_saveChanges => 'Änderungen speichern';

  @override
  String get budget_budget => 'Budget';

  @override
  String get budget_rollover => 'Übertrag (Umschlag)';

  @override
  String get budget_rolloverDesc =>
      'Ungenutzte Überschüsse oder Fehlbeträge in die nächste Periode übertragen';

  @override
  String get budget_rolloverBadge => 'Übertrag';

  @override
  String budget_base(Object amount) {
    return 'Basis: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Übertrag ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Gesamt verfügbar: $amount';
  }

  @override
  String get budget_lastWeek => 'Letzte Woche';

  @override
  String get pacing_dailyBudget => 'Sicher ausgeben';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Sicher ausgeben: $amount/Tag (noch $days Tage)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Erhöhtes Tempo — begrenzen auf $amount/Tag';
  }

  @override
  String get pacing_overPaced => 'Tempo-Warnung — Ausgaben drosseln';

  @override
  String get pacing_budgetExhausted =>
      'Budget erreicht — kein Tageslimit mehr übrig';

  @override
  String get pacing_onTrack => 'Im Plan';

  @override
  String get pacing_fast => 'Zu schnell';

  @override
  String get pacing_alert => 'Tempo-Warnung';

  @override
  String pacing_daysLeft(Object days) {
    return 'Noch $days Tage';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Tippen zum Festlegen von Budgetgrenzen →';

  @override
  String get pacing_dailyAvgPace => 'Tagesdurchschnitt';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / Tag';
  }

  @override
  String get calendar_title => 'Finanzkalender';

  @override
  String get calendar_subtitle => 'Ausgaben-Heatmap & Fälligkeitstermine';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count No-Spend-Tage';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'Kein-Ausgaben-Tag! 🎉';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Großartige Finanzdisziplin ohne Ausgaben an diesem Tag.';

  @override
  String get calendar_billsDue => 'Fällige Rechnungen & Abos';

  @override
  String get calendar_loansDue => 'Fällige Kreditraten';

  @override
  String get calendar_lendedDue => 'Erwartete Rückzahlungen';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Transaktionen ($count)';
  }

  @override
  String get calendar_noActivity =>
      'Keine Transaktionen oder Fälligkeiten an diesem Tag';

  @override
  String get calendar_today => 'Heute';

  @override
  String get wrapped_title => 'Expensy Rückblick';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Dein $month-Rückblick ist bereit!';
  }

  @override
  String get wrapped_bannerSub =>
      'Tippe, um deine monatliche Finanzgeschichte zu sehen';

  @override
  String get wrapped_theBigPicture => 'Das Gesamtbild';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'So hat sich dein Geld im $month bewegt';
  }

  @override
  String get wrapped_totalInflow => 'Gesamteinnahmen';

  @override
  String get wrapped_totalOutflow => 'Gesamtausgaben';

  @override
  String get wrapped_netSavings => 'Netto gespart';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Sparquote: $rate%';
  }

  @override
  String get wrapped_topCategoryTitle => 'Wohin ging das Geld?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Deine Top-Ausgabenkategorie war $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent% deiner Gesamtausgaben';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Größte Einzelausgabe';

  @override
  String get wrapped_biggestSplurgeSub =>
      'Deine größte Einzelausgabe dieses Monats';

  @override
  String get wrapped_noSplurge =>
      'Keine großen Ausgaben! Du hattest diesen Monat keine Ausgaben.';

  @override
  String get wrapped_heroHabitTitle => 'Helden-Gewohnheit';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count Tage ohne Ausgaben';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Du hast $count Tage ohne Ausgaben geschafft. Hervorragende Finanzdisziplin!';
  }

  @override
  String get wrapped_receiptTitle => 'Monatsabrechnung';

  @override
  String get wrapped_obscureToggle => 'Beträge zum Teilen verbergen';

  @override
  String get wrapped_showToggle => 'Beträge anzeigen';

  @override
  String get wrapped_replay => 'Story wiederholen';

  @override
  String get insights_other => 'Andere';

  @override
  String get insights_noDataYet => 'Noch keine Daten';

  @override
  String get insights_addSomeTransactions =>
      'Füge einige Transaktionen hinzu, um Einblicke zu sehen';

  @override
  String get insights_thisMonthVsLastMonth => 'Dieser Monat vs. Letzter Monat';

  @override
  String get insights_dailyAverage => 'Tagesdurchschnitt';

  @override
  String insights_perDayBasedOn(String days) {
    return 'pro Tag · basierend auf $days Tagen diesen Monat';
  }

  @override
  String get insights_incomeVsExpenses => 'Einnahmen vs. Ausgaben';

  @override
  String insights_incomeAmount(String amount) {
    return 'Einnahmen $amount';
  }

  @override
  String insights_expensesAmount(String amount) {
    return 'Ausgaben $amount';
  }

  @override
  String insights_percentSaved(String percent) {
    return '$percent% diesen Monat gespart';
  }

  @override
  String get insights_topSpendingCategories => 'Top Ausgabenkategorien';

  @override
  String insights_percentOfTotal(String percent) {
    return '$percent% der Gesamtsumme';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'Größte Ausgabe diesen Monat';

  @override
  String get insights_categoryTrends => 'Kategorietrends (vs. Letzter Monat)';

  @override
  String get insights_12MonthTrend => '12-Monats-Trend';

  @override
  String get insights_incomeLabel => 'Einnahmen';

  @override
  String get insights_expensesLabel => 'Ausgaben';

  @override
  String get categories_expenseLabel => 'Ausgabe';

  @override
  String get categories_incomeLabel => 'Einnahme';

  @override
  String get categories_editCategory => 'Kategorie bearbeiten';

  @override
  String get categories_addCategory => 'Kategorie hinzufügen';

  @override
  String get categories_categoryName => 'Kategoriename';

  @override
  String get categories_saveChanges => 'Änderungen speichern';

  @override
  String get statistics_other => 'Andere';

  @override
  String get statistics_allAccounts => 'Alle Konten';

  @override
  String get statistics_income => 'Einnahmen';

  @override
  String get statistics_expenses => 'Ausgaben';

  @override
  String get statistics_expense => 'Ausgabe';

  @override
  String get statistics_net => 'Netto';

  @override
  String statistics_6MonthOverviewAccount(String accountName) {
    return '6-Monats-Übersicht · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6-Monats-Übersicht';

  @override
  String get add_transaction_editTransaction => 'Transaktion bearbeiten';

  @override
  String get add_transaction_addTransaction => 'Transaktion eingeben';

  @override
  String get add_transaction_amount => 'Betrag';

  @override
  String add_transaction_conversionPreview(String amount, String accountName) {
    return '≈ $amount wird von $accountName abgezogen';
  }

  @override
  String get add_transaction_accountFallback => 'Konto';

  @override
  String get add_transaction_descriptionOptional => 'Beschreibung (optional)';

  @override
  String get add_transaction_noteOptional => 'Notiz (optional)';

  @override
  String get add_transaction_saveChanges => 'Änderungen speichern';

  @override
  String get more_statistics => 'Statistiken';

  @override
  String get more_statisticsSub => 'Diagramme & monatliche Zusammenfassung';

  @override
  String get more_insights => 'Einblicke';

  @override
  String get more_insightsSub => 'Trends, Durchschnitte & Kategorieanalyse';

  @override
  String get more_currencyConverter => 'Währungsrechner';

  @override
  String get more_currencyConverterSub => 'Sofort zwischen Währungen umrechnen';

  @override
  String get more_wishlist => 'Wunschliste';

  @override
  String more_wishlistSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Artikel',
      one: '1 Artikel',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Verliehenes Geld';

  @override
  String more_lentMoneySub(int count) {
    return '$count ausstehend';
  }

  @override
  String get more_assets => 'Vermögenswerte';

  @override
  String more_assetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Objekte',
      one: '1 Objekt',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Kategorien';

  @override
  String more_categoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien',
      one: '1 Kategorie',
    );
    return '$_temp0';
  }

  @override
  String get more_exportTransactions => 'Transaktionen exportieren';

  @override
  String get more_exportTransactionsSub => 'Als Excel speichern (.xlsx)';

  @override
  String get more_backupRestore => 'Backup & Wiederherstellen';

  @override
  String get more_backupRestoreSub => 'Daten speichern oder laden';

  @override
  String get more_settings => 'Einstellungen';

  @override
  String get more_sectionTools => 'Finanztools';

  @override
  String get more_sectionAnalytics => 'Analysen & Einblicke';

  @override
  String get more_sectionPreferences => 'Einstellungen & Daten';

  @override
  String get home_income => 'Einnahmen';

  @override
  String get home_expenses => 'Ausgaben';

  @override
  String get wishlist_noItems => 'Keine Wunschlisten-Artikel';

  @override
  String get wishlist_noItemsSub =>
      'Tippe auf +, um Artikel hinzuzufügen, für die du sparst';

  @override
  String get wishlist_editItem => 'Artikel bearbeiten';

  @override
  String get wishlist_addWishlistItem => 'Wunschlisten-Artikel hinzufügen';

  @override
  String get wishlist_itemName => 'Artikelname';

  @override
  String get wishlist_targetPrice => 'Zielpreis';

  @override
  String get wishlist_priorityLow => 'Niedrig';

  @override
  String get wishlist_priorityMedium => 'Mittel';

  @override
  String get wishlist_priorityHigh => 'Hoch';

  @override
  String get wishlist_notesOptional => 'Notizen (optional)';

  @override
  String get wishlist_saveChanges => 'Änderungen speichern';

  @override
  String get wishlist_addItem => 'Artikel hinzufügen';

  @override
  String get wishlist_fundThisItem => 'Artikel ansparen';

  @override
  String wishlist_funded(int percent, String saved, String target) {
    return '$percent% gespart ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Ziel erreicht — bereit zum Kauf!';

  @override
  String get wishlist_buyNow => 'Jetzt kaufen';

  @override
  String get wishlist_purchaseTitle => 'Wunschartikel kaufen';

  @override
  String get wishlist_purchasePrompt =>
      'Möchten Sie eine Ausgabe erfassen und den Betrag von einem Konto abbuchen?';

  @override
  String get wishlist_recordAndDeduct => 'Buchen & abbuchen';

  @override
  String get wishlist_markPurchasedOnly => 'Nur als gekauft markieren';

  @override
  String wishlist_itemPurchased(String name) {
    return '„$name“ als gekauft markiert!';
  }

  @override
  String savings_linkedWishlist(String item) {
    return 'Verknüpft mit Wunschliste: $item';
  }

  @override
  String get lended_theyOweMe => 'Sie schulden mir';

  @override
  String get lended_iOweThem => 'Ich schulde ihnen';

  @override
  String get lended_net => 'Netto';

  @override
  String get lended_noOneYet => 'Noch niemand';

  @override
  String get lended_noOneYetSub =>
      'Tippe auf +, um eine Person hinzuzufügen, der du Geld leihst oder von der du Geld leihst';

  @override
  String get lended_owesYou => 'Schuldet dir';

  @override
  String get lended_youOwe => 'Du schuldest';

  @override
  String get lended_settledUp => 'Beglichen';

  @override
  String get lended_noActiveRecords => 'Keine aktiven Einträge';

  @override
  String lended_activeRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Einträge',
      one: '1 aktiver Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Person bearbeiten';

  @override
  String get lended_addPerson => 'Person hinzufügen';

  @override
  String get lended_name => 'Name';

  @override
  String get lended_notesOptional => 'Notizen (optional)';

  @override
  String get lended_saveChanges => 'Änderungen speichern';

  @override
  String get assets_totalAssets => 'Gesamtvermögen';

  @override
  String get assets_items => 'Artikel';

  @override
  String get assets_noAssetsYet => 'Noch keine Vermögenswerte';

  @override
  String get assets_noAssetsYetSub =>
      'Tippe auf +, um ein Produkt oder einen Vermögenswert hinzuzufügen';

  @override
  String get assets_editAsset => 'Vermögenswert bearbeiten';

  @override
  String get assets_addAsset => 'Vermögenswert hinzufügen';

  @override
  String get assets_productAssetName => 'Produkt- / Vermögenswertname';

  @override
  String get assets_value => 'Wert';

  @override
  String get assets_notesOptional => 'Notizen (optional)';

  @override
  String get assets_saveChanges => 'Änderungen speichern';

  @override
  String get currency_converter_loadingRates => 'Wechselkurse werden geladen…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Wechselkurse nicht verfügbar. Stelle eine Internetverbindung her und synchronisiere.';

  @override
  String get currency_converter_rateAgeJustNow => 'Gerade eben';

  @override
  String currency_converter_rateAgeMins(int minutes) {
    return 'Vor $minutes Min';
  }

  @override
  String currency_converter_rateAgeHours(int hours) {
    return 'Vor $hours Std';
  }

  @override
  String currency_converter_rateAgeDays(int days) {
    return 'Vor $days T';
  }

  @override
  String currency_converter_commonConversions(String fromCurrency) {
    return 'Häufige Umrechnungen von $fromCurrency';
  }

  @override
  String transfer_fromAcc(String currency) {
    return 'Von ($currency)';
  }

  @override
  String transfer_toAcc(String currency) {
    return 'Nach ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Wechselkurse nicht geladen — Betrag wird unverändert überwiesen';

  @override
  String get transfer_noteOptional => 'Notiz (optional)';

  @override
  String get export_from => 'Von';

  @override
  String get export_to => 'Bis';

  @override
  String export_txCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen im Zeitraum',
      one: '1 Transaktion im Zeitraum',
    );
    return '$_temp0';
  }

  @override
  String export_saved(String path) {
    return 'Gespeichert: $path';
  }

  @override
  String get export_exporting => 'Wird exportiert...';

  @override
  String get export_exportAsExcel => 'Als Excel exportieren';

  @override
  String shared_widgets_deleteConfirm(String name) {
    return '\"$name\" löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get shared_widgets_searchByCode => 'Nach Code oder Name suchen...';

  @override
  String get accounts_accounts => 'Konten';

  @override
  String get accounts_totalBalance => 'Gesamtsaldo';

  @override
  String get accounts_excluded => 'Ausgeschlossen';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Goldpreis noch nicht geladen. Warten Sie einen Moment und versuchen Sie es erneut.';

  @override
  String get accounts_accountType => 'Kontotyp';

  @override
  String get accounts_currency => 'Währung';

  @override
  String get accounts_goldPurityKarat => 'Goldreinheit (Karat)';

  @override
  String get accounts_weight => 'Gewicht';

  @override
  String get accounts_excludeFromTotalBala => 'Vom Gesamtsaldo ausschließen';

  @override
  String get accounts_color => 'Farbe';

  @override
  String get accounts_liveGoldValue => 'Aktueller Goldwert';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Geben Sie oben das Gewicht ein, um den Wert zu sehen';

  @override
  String get add_transaction_expense => 'Ausgabe';

  @override
  String get add_transaction_income => 'Einnahme';

  @override
  String get add_transaction_account => 'Konto';

  @override
  String get add_transaction_category => 'Kategorie';

  @override
  String get assets_assets => 'Vermögen';

  @override
  String get backup_restoreBackup => 'Backup wiederherstellen?';

  @override
  String get backup_cancel => 'Abbrechen';

  @override
  String get backup_replaceData => 'Daten ersetzen';

  @override
  String get backup_backupRestore => 'Sichern & Wiederherstellen';

  @override
  String get backup_everythingAlways => 'Alles, immer';

  @override
  String get backup_createBackup => 'Backup erstellen';

  @override
  String get backup_saveAsJson => 'Als ZIP-Archiv speichern';

  @override
  String get backup_exportsAllAppDataToA =>
      'Exportiert alle App-Daten in eine tragbare Datei';

  @override
  String get backup_restoreBackup_ => 'Backup wiederherstellen';

  @override
  String get backup_loadFromJson => 'Aus Backup wiederherstellen';

  @override
  String get backup_picksABackupFileAndR =>
      'Wählt eine Backup-Datei aus und stellt sie wieder her';

  @override
  String get backup_thisOverwritesAllCur =>
      'Dies überschreibt ALLE aktuellen Daten.';

  @override
  String get budget_budgets => 'Budgets';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Budget überschritten';

  @override
  String get budget_thisCategoryAlreadyH =>
      'Diese Kategorie hat bereits ein Budget. Tippen zum Bearbeiten.';

  @override
  String get budget_period => 'Zeitraum';

  @override
  String get budget_monthly => 'Monatlich';

  @override
  String get budget_weekly => 'Wöchentlich';

  @override
  String get budget_category => 'Kategorie';

  @override
  String get categories_categories => 'Kategorien';

  @override
  String get categories_expense => 'Ausgabe';

  @override
  String get categories_income => 'Einnahme';

  @override
  String get categories_color => 'Farbe';

  @override
  String get categories_icon => 'Symbol';

  @override
  String get categories_autoBasedOnName => 'Auto (basierend auf Namen)';

  @override
  String get categories_expenseCategories => 'Ausgabenkategorien';

  @override
  String get categories_incomeCategories => 'Einnahmenkategorien';

  @override
  String get currency_converter_currencyConverter => 'Währungsrechner';

  @override
  String get currency_converter_amount => 'Betrag';

  @override
  String get currency_converter_convertedTo => 'Umrechnung in';

  @override
  String get export_exportTransactions => 'Transaktionen exportieren';

  @override
  String get export_dateRange => 'Datumsbereich';

  @override
  String get export_formatExcelXlsx => 'Format: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Als PDF-Bericht exportieren';

  @override
  String get export_formatPdf => 'Format: PDF-Finanzbericht (.pdf)';

  @override
  String get export_pdfGenerating => 'PDF wird generiert...';

  @override
  String get export_pdfTitle => 'Finanzbericht';

  @override
  String get export_pdfSummary => 'Zusammenfassung';

  @override
  String get export_pdfInflow => 'Gesamteinnahmen';

  @override
  String get export_pdfOutflow => 'Gesamtausgaben';

  @override
  String get export_pdfNet => 'Netto gespart';

  @override
  String get export_pdfSavingsRate => 'Sparquote';

  @override
  String get export_pdfCategoryBreakdown => 'Kategorieübersicht';

  @override
  String get export_pdfTransactions => 'Einzelne Transaktionen';

  @override
  String get export_pdfNetWorthBreakdown => 'Vermögen & Verbindlichkeiten';

  @override
  String get export_pdfShare => 'Bericht teilen';

  @override
  String get export_pdfPrint => 'Drucken / Vorschau';

  @override
  String get export_pdfGeneratedBy => 'Erstellt mit Expensy • Privat & Offline';

  @override
  String get home_totalBalance => 'Gesamtsaldo';

  @override
  String get home_accounts => 'Konten';

  @override
  String get home_recentTransactions => 'Letzte Transaktionen';

  @override
  String get home_noTransactionsYet => 'Noch keine Transaktionen';

  @override
  String get home_add => 'Hinzufügen';

  @override
  String get home_goodMorning => 'Guten Morgen';

  @override
  String get home_goodAfternoon => 'Guten Tag';

  @override
  String get home_goodEvening => 'Guten Abend';

  @override
  String get home_converterAction => 'Umrechner';

  @override
  String get home_calendarAction => 'Kalender';

  @override
  String get home_forecastAction => 'Prognose';

  @override
  String get home_manage => 'Verwalten';

  @override
  String get home_seeAll => 'Alle ansehen';

  @override
  String get home_addAccount => 'Konto hinzufügen';

  @override
  String get home_cards => 'Karten';

  @override
  String get home_addCard => 'Karte hinzufügen';

  @override
  String get home_monthlyOverview => 'Monatsübersicht';

  @override
  String get home_savingsRate => 'Sparquote';

  @override
  String get insights_insights => 'Einblicke';

  @override
  String get lended_person_deletePerson => 'Person löschen';

  @override
  String get lended_person_saveChanges => 'Änderungen speichern';

  @override
  String get lended_person_settled => 'BEGLICHEN';

  @override
  String get lended_person_settle => 'Begleichen';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Legen Sie zuerst ein Fälligkeitsdatum fest, um Erinnerungen zu aktivieren.';

  @override
  String get lended_person_iLent => 'Ich habe verliehen';

  @override
  String get lended_person_iBorrowed => 'Ich habe geliehen';

  @override
  String get lended_person_accountOptional => 'Konto (optional)';

  @override
  String get lended_person_dueDateReminder => 'Fälligkeitserinnerung';

  @override
  String get lended_person_remindMeAt => 'Erinnere mich um';

  @override
  String get lended_person_active => 'Aktiv';

  @override
  String get lended_person_settled_ => 'Beglichen';

  @override
  String get lended_lentMoney => 'Verliehenes Geld';

  @override
  String get lended_overdue => 'ÜBERFÄLLIG';

  @override
  String get lended_color => 'Farbe';

  @override
  String get more_more => 'Mehr';

  @override
  String get onboarding_back => 'Zurück';

  @override
  String get onboarding_welcomeToExpensy => 'Willkommen bei Expensy!';

  @override
  String get onboarding_restoreABackup => 'Ein Backup wiederherstellen';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Eine zuvor gespeicherte Expensy-Backup-Datei laden';

  @override
  String get onboarding_or => 'oder';

  @override
  String get onboarding_startFresh => 'Neu anfangen';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Zuerst, wie sollen wir Sie nennen?';

  @override
  String get onboarding_defaultCurrency => 'Standardwährung';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Dies wird in der gesamten App verwendet.\nSie können dies später in den Einstellungen ändern.';

  @override
  String get onboarding_searchAllCurrencies => 'Alle Währungen durchsuchen';

  @override
  String get onboarding_yourFirstAccount => 'Ihr erstes Konto';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Richten Sie Ihr Hauptkonto ein, um mit der Verfolgung zu beginnen.';

  @override
  String get onboarding_accountType => 'Kontotyp';

  @override
  String get onboarding_currency => 'Währung';

  @override
  String get onboarding_color => 'Farbe';

  @override
  String get recurring_recurring => 'Wiederkehrend';

  @override
  String get recurring_income => 'EINNAHME';

  @override
  String get recurring_2D => '−2t';

  @override
  String get recurring_skipNextPayment => 'Nächste Zahlung überspringen?';

  @override
  String get recurring_cancel => 'Abbrechen';

  @override
  String get recurring_skip => 'Überspringen';

  @override
  String get recurring_noHistoryYet => 'Noch kein Verlauf';

  @override
  String get recurring_expense => 'Ausgabe';

  @override
  String get recurring_income_ => 'Einnahme';

  @override
  String get recurring_every => 'Alle ';

  @override
  String get recurring_days => 'Tage';

  @override
  String get recurring_weeks => 'Wochen';

  @override
  String get recurring_months => 'Monate';

  @override
  String get recurring_years => 'Jahre';

  @override
  String get recurring_payments => 'Zahlungen';

  @override
  String get recurring_totalCost => 'Gesamtkosten';

  @override
  String get recurring_account => 'Konto';

  @override
  String get recurring_category => 'Kategorie';

  @override
  String get recurring_paymentReminder => 'Zahlungserinnerung';

  @override
  String get recurring_notificationWillFire =>
      'Die Benachrichtigung wird am nächsten Fälligkeitsdatum zu dieser Zeit ausgelöst.';

  @override
  String get recurring_remind2DaysBefore => '2 Tage vorher erinnern';

  @override
  String get statistics_statistics => 'Statistiken';

  @override
  String get statistics_expensesByCategory => 'Ausgaben nach Kategorie';

  @override
  String get transactions_transactions => 'Transaktionen';

  @override
  String get transactions_settled => 'Beglichen';

  @override
  String get transfer_transfer => 'Überweisung';

  @override
  String get transfer_from => 'VON';

  @override
  String get transfer_to => 'AN';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Geben Sie einen Betrag ein, um die Umrechnung zu sehen';

  @override
  String get wishlist_wishlist => 'Wunschzettel';

  @override
  String get wishlist_priority => 'Priorität';

  @override
  String get shared_widgets_delete => 'Löschen?';

  @override
  String get shared_widgets_cancel => 'Abbrechen';

  @override
  String get shared_widgets_delete_ => 'Löschen';

  @override
  String get shared_widgets_none => 'Keine';

  @override
  String get shared_widgets_selectCurrency => 'Währung wählen';

  @override
  String get main_home => 'Start';

  @override
  String get main_transactions => 'Transaktionen';

  @override
  String get main_recurring => 'Wiederkehrend';

  @override
  String get main_accounts => 'Konten';

  @override
  String get main_budgets => 'Budgets';

  @override
  String get main_more => 'Mehr';

  @override
  String get onboarding_chooseLanguage => 'Sprache wählen';

  @override
  String get error_required => 'Dieses Feld ist erforderlich';

  @override
  String recurring_subscriptions(Object count) {
    return 'Abonnements ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Ratenzahlungen ($count)';
  }

  @override
  String get recurring_subscription => 'Abonnement';

  @override
  String get recurring_installment => 'Ratenzahlung';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Ratenzahlungen müssen ein endgültiges Zahlungsdatum haben.';

  @override
  String get backup_importFromOtherApps => 'Aus anderen Apps importieren';

  @override
  String get backup_importDescription =>
      'Daten aus unterstützten Apps importieren';

  @override
  String get backup_importFromGreenStash =>
      'Aus GreenStash importieren (.json)';

  @override
  String get backup_automaticBackup => 'Automatische Sicherung';

  @override
  String get backup_dailyAutoBackup => 'Tägliche automatische Sicherung';

  @override
  String get backup_changeFolder => 'Ordner ändern';

  @override
  String get budget_budgetsAndGoals => 'Budgets und Ziele';

  @override
  String get onboarding_restoreGreenStash =>
      'Wiederherstellung von GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Ziel nicht gefunden';

  @override
  String get savings_savedSoFar => 'Bisher gespeichert';

  @override
  String get savings_target => 'Ziel';

  @override
  String savings_targetDate(String date) {
    return 'Zieldatum: $date';
  }

  @override
  String get savings_contribute => 'Mitmachen';

  @override
  String get savings_withdraw => 'Zurückziehen';

  @override
  String get savings_noAccounts =>
      'Keine Konten verfügbar. Bitte fügen Sie zuerst ein Konto hinzu.';

  @override
  String get settings_budgetAlerts => 'Budgetwarnungen';

  @override
  String get settings_budgetAlertsSub =>
      'Benachrichtigen, wenn ein Budget oder Ziel erreicht ist';

  @override
  String get settings_dailyReminder => 'Tägliche Erinnerung';

  @override
  String get settings_dailyReminderSub =>
      'Erinnern Sie daran, Transaktionen täglich zu protokollieren';

  @override
  String get settings_reminderTime => 'Erinnerungszeit';

  @override
  String get settings_hapticFeedback => 'Haptisches Feedback';

  @override
  String get settings_hapticFeedbackSub => 'Bei Interaktionen vibrieren';

  @override
  String get savings_saveGoal => 'Ziel speichern';

  @override
  String get more_loans => 'Kredite';

  @override
  String more_loansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Kredite',
      one: '1 aktiver Kredit',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'Kredite';

  @override
  String get loans_addLoan => 'Kredit hinzufügen';

  @override
  String get loans_editLoan => 'Kredit bearbeiten';

  @override
  String get loans_loanName => 'Kreditname';

  @override
  String get loans_amount => 'Betrag';

  @override
  String get loans_startDate => 'Startdatum';

  @override
  String get loans_endDate => 'Enddatum';

  @override
  String get loans_interestRateOptional => 'Zinssatz (Optional)';

  @override
  String get loans_account => 'Verknüpftes Konto';

  @override
  String get loans_monthlyPayment => 'Monatliche Rate';

  @override
  String get loans_totalPayable => 'Gesamtrückzahlung';

  @override
  String get loans_remaining => 'Verbleibend';

  @override
  String get loans_paid => 'Bezahlt';

  @override
  String get loans_logPayment => 'Zahlung erfassen';

  @override
  String get loans_paymentReminder => 'Zahlungserinnerung';

  @override
  String get loans_reminderDay => 'Erinnerungstag';

  @override
  String get loans_notes => 'Notizen';

  @override
  String get loans_saveLoan => 'Kredit speichern';

  @override
  String get loans_deleteLoan => 'Kredit löschen';

  @override
  String get loans_settled => 'Beglichen';

  @override
  String loans_durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'Zahlungsverlauf';

  @override
  String get loans_noPayments => 'Noch keine Zahlungen erfasst';

  @override
  String get loans_outstandingDebt => 'Restschuld';

  @override
  String get loans_monthlyObligation => 'Monatliche Verpflichtung';

  @override
  String get backup_loans => 'Kredite';

  @override
  String get backup_loanPayments => 'Kreditzahlungen';

  @override
  String get more_yearlyAnalysis => 'Jahresanalyse';

  @override
  String get more_yearlyAnalysisSub => 'Monatliche Cashflow-Prognose';

  @override
  String get yearly_title => 'Jahresanalyse';

  @override
  String get yearly_recurringExp => 'Wiederkehrende Ausgaben';

  @override
  String get yearly_recurringInc => 'Wiederkehrende Einnahmen';

  @override
  String get yearly_loans => 'Kredit-Zahlungen';

  @override
  String get yearly_borrowed => 'Fällige Schulden';

  @override
  String get yearly_lentDue => 'Fällige Forderungen';

  @override
  String get yearly_inflow => 'Einnahmen';

  @override
  String get yearly_outflow => 'Ausgaben';

  @override
  String get yearly_netFlow => 'Netto-Cashflow';

  @override
  String get yearly_totalInflow => 'Gesamteinnahmen';

  @override
  String get yearly_totalOutflow => 'Gesamtausgaben';

  @override
  String get yearly_netCashFlow => 'Netto-Cashflow';

  @override
  String get yearly_noData => 'Noch keine geplante Aktivität';

  @override
  String get yearly_noDataSub =>
      'Fügen Sie wiederkehrende Zahlungen, Kredite oder geliehenes Geld mit Fälligkeitsdatum hinzu, um eine Prognose zu sehen';

  @override
  String get budget_addBudget => 'Budget hinzufügen';

  @override
  String get budget_addGoal => 'Sparziel hinzufügen';

  @override
  String get add_transaction_possibleDuplicate => 'Mögliches Duplikat';

  @override
  String get add_transaction_goBack => 'Zurück';

  @override
  String get add_transaction_saveAnyway => 'Trotzdem speichern';

  @override
  String get loans_confirmDeleteLoan =>
      'Möchten Sie diesen Kredit und alle seine Zahlungen wirklich löschen?';

  @override
  String get loans_confirmDeletePayment =>
      'Möchten Sie diese Zahlung wirklich löschen?';

  @override
  String get split_transactions_title => 'Kategorien aufteilen';

  @override
  String get split_transactions_addSplit => 'Aufteilung hinzufügen';

  @override
  String get split_transactions_removeSplit => 'Aufteilung entfernen';

  @override
  String get split_transactions_allocated => 'Zugewiesen';

  @override
  String get split_transactions_remaining => 'Verbleibend';

  @override
  String get split_transactions_fillRemaining => 'Rest ausfüllen';

  @override
  String get split_transactions_breakdown => 'Aufteilungsdetails';

  @override
  String get split_transactions_mismatchError =>
      'Die Aufteilungsbeträge müssen dem Gesamtbetrag entsprechen.';

  @override
  String get netWorth_title => 'Nettovermögen';

  @override
  String get netWorth_subtitle =>
      'Verfolge Gesamtvermögen, Verbindlichkeiten und Wohlstand';

  @override
  String get netWorth_current => 'Aktuelles Nettovermögen';

  @override
  String get netWorth_trend => 'Nettovermögens-Trend';

  @override
  String get netWorth_totalAssets => 'Gesamtvermögen';

  @override
  String get netWorth_totalLiabilities => 'Gesamtverbindlichkeiten';

  @override
  String get netWorth_liquidCash => 'Bargeld & Bankkonten';

  @override
  String get netWorth_goldValuation => 'Physisches Gold';

  @override
  String get netWorth_fixedAssets => 'Immobilien & Anlagen';

  @override
  String get netWorth_moneyLent => 'Verliehenes Geld (Forderungen)';

  @override
  String get netWorth_creditDebt => 'Kreditkarten & Überziehung';

  @override
  String get netWorth_loanDebt => 'Verbindliche Kredite';

  @override
  String get netWorth_moneyBorrowed => 'Geliehenes Geld (Verbindlichkeiten)';

  @override
  String get netWorth_assetBreakdown => 'Vermögensaufteilung';

  @override
  String get netWorth_liabilityBreakdown => 'Verbindlichkeitenaufteilung';

  @override
  String get netWorth_noHistory =>
      'Der Verlauf des Nettovermögens baut sich im Laufe der Zeit automatisch auf.';

  @override
  String get netWorth_debtRatio => 'Schuldenquote';

  @override
  String get netWorth_history => 'Verlauf der Schnappschüsse';

  @override
  String get creditCard_utilization => 'Kreditkartenauslastung';

  @override
  String get creditCard_availableCredit => 'Verfügbar';

  @override
  String get creditCard_limit => 'Kreditrahmen';

  @override
  String get creditCard_statementBalance => 'Abrechnungssaldo';

  @override
  String get creditCard_unbilledBalance => 'Nicht abgerechnet';

  @override
  String get creditCard_payBill => 'Kartenabrechnung zahlen';

  @override
  String get creditCard_allCaughtUp => 'Alles beglichen! Kein fälliger Betrag';

  @override
  String get creditCard_payBillTitle => 'Kreditkartenabrechnung begleichen';

  @override
  String get creditCard_payFromAccount => 'Zahlen von Konto';

  @override
  String get creditCard_paymentAmount => 'Zahlungsbetrag';

  @override
  String get creditCard_fullStatement => 'Abrechnungssaldo';

  @override
  String get creditCard_fullBalance => 'Gesamtsaldo';

  @override
  String get creditCard_minPayment => 'Mindestzahlung';

  @override
  String get creditCard_customAmount => 'Benutzerdefinierter Betrag';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '$amount an $cardName gezahlt';
  }

  @override
  String get creditCard_insufficientFunds =>
      'Betrag übersteigt verfügbares Guthaben';

  @override
  String get creditCard_invalidAmount =>
      'Bitte einen gültigen Zahlungsbetrag eingeben';

  @override
  String get onboarding_skipForNow => 'Jetzt überspringen';

  @override
  String get accounts_cardHolderOptional => 'Karteninhaber (Optional)';

  @override
  String get accounts_last4Digits => 'Letzte 4 Ziffern';

  @override
  String get accounts_expiryDate => 'Ablaufdatum (MM/JJ)';

  @override
  String get accounts_creditLimitOptional => 'Kreditlimit (Optional)';

  @override
  String get accounts_minPaymentOptional => 'Mindestzahlung (Optional)';

  @override
  String get accounts_statementDayOptional => 'Abrechnungstag (Optional)';

  @override
  String get accounts_statementDayExample => 'z. B. 20';

  @override
  String get accounts_dueDayOptional => 'Fälligkeitstag (Optional)';

  @override
  String get accounts_dueDayExample => 'z. B. 10';

  @override
  String get accounts_linkedAccountOptional =>
      'Verknüpftes Bankkonto (Optional)';

  @override
  String get accounts_cardHolderHeader => 'KARTENINHABER';

  @override
  String get accounts_expHeader => 'GÜLTIG BIS';

  @override
  String get accounts_notifyOnDueDate =>
      'Sie werden am Fälligkeitstag benachrichtigt';

  @override
  String get accounts_notifyWhenDue =>
      'Benachrichtigung bei Fälligkeit erhalten';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      '2 Tage vor dem Fälligkeitstermin vorab erinnert werden';

  @override
  String transactions_selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      one: '1 ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Kategorie ändern';

  @override
  String get transactions_deleteSelected => 'Ausgewählte löschen';

  @override
  String get transactions_advancedFilters => 'Erweiterte Filter';

  @override
  String get transactions_clearAll => 'Alles zurücksetzen';

  @override
  String get transactions_amountRange => 'Betragsbereich';

  @override
  String get transactions_minAmount => 'Mindestbetrag';

  @override
  String get transactions_maxAmount => 'Höchstbetrag';

  @override
  String get transactions_applyFilters => 'Filter anwenden';

  @override
  String get presets_presetName => 'Vorlagenname (z. B. Morgenkaffee)';

  @override
  String get presets_defaultAmount => 'Standardbetrag';

  @override
  String get savings_goalName => 'Zielname';

  @override
  String get savings_goalNameHint => 'z. B. Neues Auto, Urlaub';

  @override
  String get savings_targetAmount => 'Zielbetrag';

  @override
  String get savings_targetDateOptional => 'Zieldatum (Optional)';

  @override
  String get savings_selectDate => 'Datum auswählen';

  @override
  String get savings_amountRequired => 'Betrag ist erforderlich';

  @override
  String get savings_noteOptional => 'Notiz (Optional)';

  @override
  String get loans_skipInstallment => 'Nächste Kreditrate überspringen?';

  @override
  String get recurring_confirmDelete =>
      'Möchten Sie diese wiederkehrende Zahlung wirklich löschen?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF-Bericht';

  @override
  String get export_pdfNoTransactions =>
      'Keine Transaktionen in diesem Zeitraum erfasst.';

  @override
  String get savings_saved => 'Gespart';

  @override
  String get export_pdfDate => 'Datum';

  @override
  String get export_pdfDescription => 'Beschreibung';

  @override
  String get accounts_noCardsYet => 'Keine Karten';

  @override
  String get accounts_tapToAddCard =>
      'Tippe auf +, um deine erste Karte hinzuzufügen';

  @override
  String get savings_noGoalsYet => 'Keine Sparziele';

  @override
  String get savings_tapToAddGoal =>
      'Tippe auf +, um ein neues Ziel festzulegen';

  @override
  String get netWorth_recordSnapshot => 'Schnappschuss aufnehmen';

  @override
  String get netWorth_snapshotRecorded => 'Schnappschuss aufgezeichnet';

  @override
  String get savings_noContributionsYet => 'Noch keine Einzahlungen';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Schließt den aktuellen Abrechnungszyklus';

  @override
  String get creditCard_clearsTotalDebt =>
      'Begleicht die gesamten Kartenschulden vollständig';

  @override
  String get creditCard_requiredMinPayment => 'Erforderliche Mindestzahlung';

  @override
  String get creditCard_specifyCustomAmount =>
      'Benutzerdefinierten Zahlungsbetrag angeben';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" gelöscht';
  }

  @override
  String get common_accountDeleted => 'Konto gelöscht';

  @override
  String get common_cardDeleted => 'Karte gelöscht';

  @override
  String get common_transactionDeleted => 'Transaktion gelöscht';

  @override
  String get common_recordDeleted => 'Eintrag gelöscht';

  @override
  String get loans_skippedInstallment => 'Darlehensrate übersprungen';

  @override
  String loans_loggedPayment(String amount) {
    return 'Zahlung von $amount erfasst';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Benachrichtigungsberechtigung erforderlich';

  @override
  String get creditCard_selectFundingAccount =>
      'Bitte ein Auszahlungskonto auswählen';

  @override
  String get presets_presetUpdated => 'Vorlage aktualisiert';

  @override
  String get presets_presetAdded => 'Vorlage hinzugefügt';

  @override
  String get presets_presetDeleted => 'Vorlage gelöscht';

  @override
  String transactions_deletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente gelöscht',
      one: '1 Element gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Mindestens 2 Kategorien für Aufteilung erforderlich.';

  @override
  String get split_categoryAndAmountRequired =>
      'Jeder Teilbetrag muss eine Kategorie und einen Betrag > 0 haben.';

  @override
  String get presets_addQuickPresets => '1-Tap Schnellvorlagen hinzufügen';

  @override
  String get presets_quickPresetsDesc =>
      'Häufige Ausgaben wie Kaffee, Fahrt oder Essen mit einem Tippen erfassen';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '$title ($amount) erfasst';
  }

  @override
  String get presets_createPreset => 'Vorlage erstellen';

  @override
  String get presets_editQuickPreset => 'Schnellvorlage bearbeiten';

  @override
  String get presets_newQuickPreset => 'Neue Schnellvorlage';

  @override
  String get savings_addContribution => 'Einzahlung hinzufügen';

  @override
  String get savings_withdrawFromGoal => 'Vom Ziel abheben';

  @override
  String get savings_contribution => 'Einzahlung';

  @override
  String get savings_withdrawal => 'Abhebung';

  @override
  String get savings_unknownAccount => 'Unbekanntes Konto';

  @override
  String get savings_fromAccount => 'Von Konto';

  @override
  String get savings_toAccount => 'Auf Konto';

  @override
  String get presets_quickLog => 'Schnell erfassen';

  @override
  String accounts_dueOnDay(int day) {
    return 'Fällig am $day.';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Konto kann nicht gelöscht werden';

  @override
  String get common_ok => 'OK';

  @override
  String get certificates_title => 'Termingelder & Sparbriefe';

  @override
  String get certificates_addCertificate => 'Zertifikat hinzufügen';

  @override
  String get certificates_editCertificate => 'Zertifikat bearbeiten';

  @override
  String get certificates_noCertificates => 'Noch keine Zertifikate';

  @override
  String get certificates_active => 'Aktiv';

  @override
  String get certificates_matured => 'Fällig';

  @override
  String get certificates_amount => 'Anlagebetrag';

  @override
  String get certificates_collectionType => 'Zinsauszahlung';

  @override
  String get certificates_collectedSoFar => 'Bisher erhalten';

  @override
  String get certificates_expectedTotal => 'Erwartete Gesamtrendite';

  @override
  String get certificates_startDate => 'Startdatum';

  @override
  String get certificates_endDate => 'Fälligkeitsdatum';

  @override
  String get certificates_redeem => 'Zertifikat auflösen';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Möchten Sie \"$name\" wirklich auflösen? Der Anlagebetrag von $amount wird Ihrem Bankkonto gutgeschrieben.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Zertifikat aufgelöst und Anlagebetrag erfolgreich gutgeschrieben.';

  @override
  String get certificates_name => 'Zertifikatsname';

  @override
  String get certificates_interestRate => 'Jährlicher Zinssatz (%)';

  @override
  String get certificates_linkedBankAccount => 'Verknüpftes Bankkonto';

  @override
  String get certificates_periodicYield => 'Periodischer Zinsertrag';

  @override
  String get certificates_paymentReminder => 'Erinnerung an Zinsgutschrift';

  @override
  String get certificates_reminderTime => 'Erinnerungszeit';

  @override
  String get certificates_reminder2DaysBefore => 'Erinnerung 2 Tage vorher';

  @override
  String get certificates_deleteCertificate => 'Zertifikat löschen';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Möchten Sie dieses Zertifikat wirklich löschen? Alle zugehörigen Buchungen werden entfernt und der Betrag Ihrem Konto gutgeschrieben.';

  @override
  String get certificates_deleted => 'Zertifikat gelöscht';

  @override
  String get onboarding_stayOnTopOfFinances =>
      'Behalten Sie Ihre Finanzen im Blick';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Aktivieren Sie Erinnerungen, um keine Zahlung, überfällige Rechnung oder Budgetgrenze zu verpassen.';

  @override
  String get onboarding_featureBillTitle =>
      'Rechnungs- & Fälligkeitserinnerungen';

  @override
  String get onboarding_featureBillDesc =>
      'Erhalten Sie rechtzeitig Benachrichtigungen vor Kreditkartenabrechnungen und Kreditraten.';

  @override
  String get onboarding_featureBudgetTitle => 'Budgetwarnungen';

  @override
  String get onboarding_featureBudgetDesc =>
      'Erhalten Sie Benachrichtigungen bei 80% oder 100% Ihres Ausgabenlimits.';

  @override
  String get onboarding_featureRecurringTitle => 'Wiederkehrende Abonnements';

  @override
  String get onboarding_featureRecurringDesc =>
      'Bleiben Sie informiert, bevor sich Abonnements automatisch verlängern.';

  @override
  String get onboarding_allowNotifications => 'Benachrichtigungen erlauben';

  @override
  String get onboarding_maybeLater => 'Vielleicht später';

  @override
  String get categories_subcategories => 'Unterkategorien';

  @override
  String get categories_addSubcategory => 'Unterkategorie hinzufügen';

  @override
  String get categories_parentCategory => 'Übergeordnete Kategorie';

  @override
  String get categories_noneRoot => 'Keine (Hauptkategorie)';

  @override
  String get categories_ignoredBadge => 'Ignoriert';

  @override
  String get categories_excludeFromTotals => 'Von Summen ausschließen';

  @override
  String get categories_excludeFromTotalsSub =>
      'In Budgets und täglichen Ausgabensummen ausblenden';

  @override
  String get statistics_byCategory => 'Nach Kategorie';

  @override
  String get statistics_bySubcategory => 'Nach Unterkategorie';

  @override
  String get backup_importFromTrackWallet =>
      'Aus TrackWallet importieren (.csv)';

  @override
  String backup_importedTransactions(int count) {
    return '$count Transaktionen erfolgreich importiert!';
  }

  @override
  String get onboarding_restoreTrackWallet =>
      'Aus TrackWallet importieren (.csv)';

  @override
  String get transfer_categoryLocked =>
      'Umbuchung (Standard- & einzige Kategorie)';

  @override
  String get loans_noLoans => 'Noch keine Kredite erfasst';

  @override
  String get loans_noLoansSub =>
      'Tippe auf +, um Hypotheken, Raten- oder Privatkredite zu erfassen';

  @override
  String get certificates_noCertificatesSub =>
      'Tippe auf +, um Sparbriefe und Festgelder zu erfassen';

  @override
  String get common_undo => 'Rückgängig';

  @override
  String get common_close => 'Schließen';

  @override
  String get common_required => 'Erforderlich';

  @override
  String get common_invalid => 'Ungültig';

  @override
  String get common_none => 'Keine';

  @override
  String common_enabledAt(String time) {
    return 'Aktiv ($time)';
  }

  @override
  String get common_disabled => 'Deaktiviert';

  @override
  String get freq_daily => 'Täglich';

  @override
  String get freq_yearly => 'Jährlich';

  @override
  String recurring_transfers(Object count) {
    return 'Umbuchungen ($count)';
  }

  @override
  String get recurring_transfer => 'Umbuchung';

  @override
  String get recurring_transferCaps => 'UMBUCHUNG';

  @override
  String get recurring_noRecurringTransfers =>
      'Keine wiederkehrenden Umbuchungen';

  @override
  String recurring_subtitleCount(int count) {
    return '$count Abos & Wiederkehrendes';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / Woche';
  }

  @override
  String get recurring_perMonth => '/ Monat';

  @override
  String get recurring_fromAccount => 'Von Konto';

  @override
  String get recurring_toAccount => 'Auf Konto';

  @override
  String recurring_targetAmount(String currency) {
    return 'Zielbetrag ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Auto-Zahlung um';

  @override
  String get recurring_autoPayOnDueDate => 'Auto-Zahlung am Fälligkeitstag';

  @override
  String get recurring_autoPayEnabledSub =>
      'Wird am Fälligkeitstag automatisch gebucht';

  @override
  String get recurring_autoPayDisabledSub =>
      'Zahlung bei Fälligkeit automatisch buchen';

  @override
  String get recurring_autoPayTime => 'Auto-Zahlungszeit';

  @override
  String get recurring_reminderEnabledSub =>
      'Du wirst am Fälligkeitstag benachrichtigt';

  @override
  String get recurring_reminderDisabledSub =>
      'Erhalte eine Erinnerung bei Fälligkeit';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Zusätzliche Erinnerung 2 Tage vorher';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Auch 2 Tage vor Fälligkeit erinnern';

  @override
  String get recurring_addRecurringBtn => 'Wiederkehrend hinzufügen';

  @override
  String get recurring_paymentDetails => 'Zahlungsdetails';

  @override
  String get recurring_linkedAccount => 'Verknüpftes Konto';

  @override
  String get recurring_deletedAccount => 'Gelöschtes Konto';

  @override
  String get recurring_frequency => 'Häufigkeit';

  @override
  String get recurring_type => 'Typ';

  @override
  String get recurring_startDate => 'Startdatum';

  @override
  String get recurring_nextDueDate => 'Nächste Fälligkeit';

  @override
  String get recurring_autoPay => 'Auto-Zahlung';

  @override
  String get recurring_reminder => 'Erinnerung';

  @override
  String get recurring_endDate => 'Enddatum';

  @override
  String get recurring_totalValue => 'Gesamtwert';

  @override
  String get recurring_notes => 'Notizen';

  @override
  String get recurring_upcomingPayments => 'Anstehende Zahlungen';

  @override
  String recurring_remainingCount(int count) {
    return '$count verbleibend';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'Alle Raten abgeschlossen';

  @override
  String recurring_installmentOf(int num, int total) {
    return '#$num von $total';
  }

  @override
  String get recurring_paymentPaid => 'Zahlung beglichen';

  @override
  String get recurring_paymentSkipped => 'Zahlung übersprungen';

  @override
  String get presets_transfer => 'Umbuchung';

  @override
  String get presets_selectDifferentAccounts =>
      'Bitte wähle unterschiedliche Quell- und Zielkonten.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Zielbetrag in $currency (Optional)';
  }

  @override
  String get transactions_transfers => 'Umbuchungen';

  @override
  String transactions_selectedItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente ausgewählt',
      one: '1 Element ausgewählt',
    );
    return '$_temp0';
  }

  @override
  String transactions_entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get transactions_clearSelection => 'Auswahl aufheben';

  @override
  String get transactions_transferTitle => 'Umbuchung';

  @override
  String get transactions_transferBody =>
      'Diese Buchung ist Teil einer Konto-Umbuchung. Einzelne Teile können nicht direkt bearbeitet werden. Möchtest du die gesamte Umbuchung löschen?';

  @override
  String get transactions_deleteTransfer => 'Umbuchung löschen';

  @override
  String get transactions_transferDeleted => 'Umbuchung gelöscht';

  @override
  String get transactions_certTitle => 'Festgeldbuchung';

  @override
  String get transactions_certBody =>
      'Diese Buchung gehört zu einem Festgeld / Zertifikat. Verwalte sie über den Zertifikate-Bildschirm.';

  @override
  String get transactions_viewCertificate => 'Zertifikat ansehen';

  @override
  String get transactions_openCertificates => 'Zertifikate öffnen';

  @override
  String get transactions_loanFallback => 'Kredit';

  @override
  String get transactions_loanPayment => 'Kreditrate';

  @override
  String get transactions_goalContribution => 'Sparziel-Einzahlung';

  @override
  String get transactions_goalWithdrawal => 'Sparziel-Abhebung';

  @override
  String get calendar_repayment => 'Rückzahlung';

  @override
  String accounts_subtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Konten',
      one: '1 Konto',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Konten';

  @override
  String get accounts_tabCards => 'Karten';

  @override
  String get accounts_addCardBtn => 'Karte hinzufügen';

  @override
  String get accounts_addNewCardBtn => 'Neue Karte hinzufügen';

  @override
  String get accounts_editCard => 'Karte bearbeiten';

  @override
  String get accounts_cardNameHint => 'Kartenname (z. B. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Debitkarte';

  @override
  String get accounts_prepaidCard => 'Prepaid-Karte';

  @override
  String get accounts_pinToWidget => 'An Widget anheften';

  @override
  String get accounts_unpinFromWidget => 'Vom Widget lösen';

  @override
  String get accounts_maxPinnedWarning => 'Maximal 3 Konten anheftbar';

  @override
  String get accounts_selectLinkedBank =>
      'Bitte verknüpftes Bankkonto für diese Debitkarte wählen.';

  @override
  String get accounts_debitSharesBalance =>
      'Debitkarten teilen sich den Saldo mit dem verknüpften Bankkonto.';

  @override
  String get accounts_linkedBankRequired =>
      'Verknüpftes Bankkonto (Erforderlich)';

  @override
  String get accounts_amountCurrentlyOwed => 'Aktuell geschuldeter Betrag';

  @override
  String get accounts_initialAmountOwed => 'Anfänglich geschuldeter Betrag';

  @override
  String get accounts_cardDebtHint =>
      'Aktuellen Schuldenstand dieser Karte eingeben (wird als Schuld gespeichert)';

  @override
  String accounts_nextCycleCloses(int day) {
    return 'Nächste Abrechnung schließt um Tag $day';
  }

  @override
  String accounts_spotPriceLabel(int karat) {
    return 'Spotpreis (${karat}k Gold/g)';
  }

  @override
  String get accounts_weightTimesPurity => 'Gewicht × Feingehalt';

  @override
  String accounts_blockDeleteRecurring(int count) {
    return 'Konto hat $count aktive Daueraufträge. Bitte zuerst umbuchen oder löschen.';
  }

  @override
  String accounts_blockDeleteLoans(int count) {
    return 'Konto hat $count aktive Kredite. Bitte zuerst umbuchen oder löschen.';
  }

  @override
  String accounts_blockDeleteCertificates(int count) {
    return 'Konto hat $count aktive Sparbriefe. Bitte zuerst einlösen oder löschen.';
  }

  @override
  String accounts_blockDeleteLended(int count) {
    return 'Konto hat $count offene Leih-/Schuldeinträge. Bitte zuerst begleichen.';
  }

  @override
  String accounts_blockDeleteSavings(int count) {
    return 'Konto wird von $count Sparbeiträgen verwendet. Bitte zuerst ändern oder löschen.';
  }

  @override
  String accounts_blockDeletePresets(int count) {
    return 'Konto wird in $count Vorlagen verwendet. Bitte zuerst ändern oder löschen.';
  }

  @override
  String accounts_blockDeleteCards(int count) {
    return 'Konto ist mit $count Karten verknüpft. Bitte Verknüpfung aufheben oder Karten löschen.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'Bitte ein Konto oder eine Karte wählen.';

  @override
  String get add_transaction_balanced => 'Ausgeglichen';

  @override
  String add_transaction_similarExists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ähnliche Transaktionen existieren bereits:',
      one: 'Eine ähnliche Transaktion existiert bereits:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(int budgets, int goals) {
    return '$budgets Budgets · $goals Ziele';
  }

  @override
  String get budget_savingsGoalsCaps => 'SPARZIELE';

  @override
  String budget_percentSaved(String percent) {
    return '$percent% gespart';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'von $amount Ziel';
  }

  @override
  String get budget_goalsTab => 'Ziele';

  @override
  String get budget_completed => 'Abgeschlossen';

  @override
  String get savings_newGoal => 'Neues Sparziel';

  @override
  String get savings_editGoal => 'Sparziel bearbeiten';

  @override
  String get certificates_activePrincipal => 'Aktives Kapital';

  @override
  String get certificates_activeCount => 'Aktive Anzahl';

  @override
  String certificates_linkedBank(String name) {
    return 'Verknüpft: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Rendite: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Fällig am: $date';
  }

  @override
  String get certificates_settledCaps => 'EINGELÖST';

  @override
  String get certificates_activeCaps => 'AKTIV';

  @override
  String get certificates_annualRate => 'Jahreszins';

  @override
  String get certificates_periodicYieldLabel => 'Periodische Rendite';

  @override
  String get certificates_maturedAndSettled => 'Fällig & Abgerechnet';

  @override
  String get certificates_payoutOverride => 'Auszahlung (manuell)';

  @override
  String get certificates_dayRange => 'Tag (1-31)';

  @override
  String get certificates_noBankAccounts =>
      'Keine Bankkonten verfügbar. Bitte erst ein Bankkonto für Auszahlungen anlegen.';

  @override
  String get certificates_selectLinkedBank =>
      'Bitte ein verknüpftes Bankkonto wählen.';

  @override
  String get creditCard_noFundingAccounts =>
      'Keine Bank- oder Barkonten für die Zahlung verfügbar.';

  @override
  String get creditCard_processing => 'Wird verarbeitet...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return '$amount zahlen';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Schulden- & Kreditraten diesen Monat';

  @override
  String get insights_spendingForecast => 'Ausgabenprognose';

  @override
  String get insights_forecastPrefix => 'Bei diesem Tempo gibst du ';

  @override
  String insights_forecastSuffix(String month, int days) {
    return ' bis Ende $month aus — noch $days Tage.';
  }

  @override
  String get insights_forecastDisclaimer =>
      'Schätzung anhand bisheriger Ausgaben ohne künftige Daueraufträge.';

  @override
  String insights_forecastAccuracy(int days) {
    return 'Basierend auf den ersten $days Tagen — Genauigkeit steigt im Monatsverlauf.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Progn.: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent% vom Budget)';
  }

  @override
  String get insights_outstanding => 'Ausstehend';

  @override
  String get insights_monthlyObligation => 'Monatliche Rate';

  @override
  String get loans_principal => 'Kreditbetrag';

  @override
  String get loans_interestRate => 'Zinssatz';

  @override
  String get loans_duration => 'Laufzeit';

  @override
  String get loans_transferTo => 'Kreditbetrag gutschreiben auf';

  @override
  String get loans_payFrom => 'Raten zahlen von';

  @override
  String loans_dueDayTime(int day, String time) {
    return 'Fällig: Tag $day um $time';
  }

  @override
  String more_activeCount(int count) {
    return '$count aktiv';
  }

  @override
  String more_toolsSubtitle(int count) {
    return '$count Finanztools & Einstellungen';
  }

  @override
  String get more_totalWealthCaps => 'GESAMTVERMÖGEN';

  @override
  String get more_liveNetWorthSub =>
      'Live-Nettovermögen über alle Konten und Anlagen';

  @override
  String more_assetsAmount(String amount) {
    return 'Vermögen: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Schulden: $amount';
  }

  @override
  String get netWorth_debtFree => 'Schuldenfrei';

  @override
  String get netWorth_showLess => 'Weniger anzeigen';

  @override
  String netWorth_showAll(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get netWorth_zeroLiabilities =>
      'Keine Verbindlichkeiten erfasst! Aktuelle Schulden betragen 0,00.';

  @override
  String get netWorth_lentDebts => 'Verliehen / Schulden';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Vermögen: $assets · Konten: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Name ist erforderlich';

  @override
  String get onboarding_popularCurrencies => 'Beliebte Währungen';

  @override
  String get onboarding_debitCardNextStep =>
      'Du kannst im nächsten Schritt eine Debitkarte für dieses Bankkonto hinzufügen';

  @override
  String get onboarding_addDebitCardTitle => 'Debitkarte hinzufügen';

  @override
  String get onboarding_addDebitCardDesc =>
      'Verknüpfe eine Debitkarte mit deinem neuen Bankkonto für müheloses Tracking.';

  @override
  String get onboarding_cardName => 'Kartenname';

  @override
  String get onboarding_cardholderName => 'Karteninhaber';

  @override
  String get onboarding_last4Digits => 'Letzte 4 Ziffern';

  @override
  String get onboarding_cardColor => 'Kartenfarbe';

  @override
  String wrapped_zeroSpendOfDays(int total) {
    return 'von $total Tagen ohne Ausgaben';
  }

  @override
  String get wrapped_savingsRateLabel => 'Sparquote';

  @override
  String get wrapped_topCategoryLabel => 'Top-Kategorie';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Tage ohne Ausgaben';

  @override
  String get wrapped_footerTag => '★ Private & Offline Finanzkontrolle ★';

  @override
  String get yearly_tapToExpand => 'Tippen zum Erweitern';

  @override
  String get yearly_noDataBadge => 'Keine Daten';

  @override
  String get export_formatHeader => 'EXPORTFORMAT';

  @override
  String export_pdfPeriod(String range) {
    return 'Zeitraum: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Währung: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Erstellt: $date';
  }

  @override
  String export_pdfPageOf(int page, int total) {
    return 'Seite $page von $total';
  }

  @override
  String get export_pdfTotalAssets => 'Gesamtvermögen';

  @override
  String get export_pdfTotalLiabilities => 'Gesamtverbindlichkeiten';

  @override
  String get export_pdfCurrentNetWorth => 'Aktuelles Nettovermögen';

  @override
  String get export_pdfCategory => 'Kategorie';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Betrag ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% der Gesamtausgaben';

  @override
  String get backup_encryptedTitle => 'Verschlüsseltes Backup';

  @override
  String get backup_encryptedPrompt =>
      'Gib das Passwort ein, mit dem diese Backupdatei verschlüsselt wurde:';

  @override
  String get backup_password => 'Passwort';

  @override
  String get backup_confirmPassword => 'Passwort bestätigen';

  @override
  String get backup_decryptContinue => 'Entschlüsseln & Fortfahren';

  @override
  String get backup_chooseRestoreMode => 'Wiederherstellungsmodus wählen';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Wähle, ob das gesamte Backup oder nur bestimmte Finanzdaten wiederhergestellt werden sollen.';

  @override
  String get backup_selectiveRestore => 'Selektive Wiederherstellung';

  @override
  String get backup_selectiveRestoreDesc =>
      'Bestimmte Daten wiederherstellen, ohne den Rest zu überschreiben.';

  @override
  String get backup_fullRestore => 'Vollständige Wiederherstellung';

  @override
  String get backup_fullRestoreDesc =>
      'Ersetzt alle aktuellen Tabellen und Einstellungen vollständig mit den Backupdaten.';

  @override
  String get backup_selectiveBackup => 'Selektives Backup';

  @override
  String get backup_selectiveBackupBtn => 'Selektives Backup...';

  @override
  String get backup_selectiveBackupDesc =>
      'Wählen Sie die Finanzdaten aus, die Sie in ein Backup-Archiv exportieren möchten.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Ausgewählte Daten erfolgreich wiederhergestellt!';

  @override
  String get backup_savingsGoals => 'Sparziele';

  @override
  String get backup_savingsContributions => 'Sparbeiträge';

  @override
  String get backup_encryptionDisabled => 'Backup-Verschlüsselung deaktiviert';

  @override
  String get backup_encryptionEnabled => 'Backup-Verschlüsselung aktiviert';

  @override
  String backup_encryptionFailed(String error) {
    return 'Aktivierung fehlgeschlagen: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Auto-Backups verschlüsseln';

  @override
  String get backup_encryptAutoDesc =>
      'Schützt Auto-Backups mit AES-GCM-256. Ohne Passwort sind Backups unwiederbringlich.';

  @override
  String get backup_passwordEmpty => 'Passwort darf nicht leer sein';

  @override
  String get backup_passwordsMismatch => 'Passwörter stimmen nicht überein';

  @override
  String get backup_setPassword => 'Passwort festlegen';

  @override
  String backup_autoCreated(String file) {
    return 'Auto-Backup erstellt: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Auto-Backup fehlgeschlagen: $error';
  }

  @override
  String get backup_nightlySchedule =>
      'Nächtlich um ca. 02:00 Uhr in gewählten Ordner';

  @override
  String get backup_noFolderSelected => 'Kein Ordner ausgewählt';

  @override
  String get backup_keepCopies => 'Kopien behalten:';

  @override
  String get backup_encryptAes => 'Backup verschlüsseln (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Fehlgeschlagen: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Zuletzt: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'Wird gesichert...';

  @override
  String get backup_backUpNow => 'Jetzt sichern';

  @override
  String get backup_androidIdleNote =>
      'Läuft um ca. 02:00 Uhr. Android kann die Ausführung im Ruhezustand verzögern.';

  @override
  String get backup_selectAll => 'Alle auswählen';

  @override
  String get backup_deselectAll => 'Alle abwählen';

  @override
  String get backup_selectiveSaved => 'Selektives Backup gespeichert!';

  @override
  String backup_exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String backup_exportSelected(int count) {
    return '$count Kategorien exportieren';
  }

  @override
  String backup_restoreSelected(int count) {
    return '$count Kategorien wiederherstellen';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Nur ausgewählte Bereiche werden wiederhergestellt. Übrige Konten und Daten bleiben erhalten.';

  @override
  String backup_countInBackup(int count) {
    return '$count im Backup';
  }

  @override
  String get backup_entityTxSplitsPresets =>
      'Transaktionen, Aufteilungen & Vorlagen';

  @override
  String get backup_entityRecurringHistory => 'Daueraufträge & Verlauf';

  @override
  String get backup_entityLoansPayments => 'Kredite & Zahlungen';

  @override
  String get backup_entityLentContacts => 'Verliehenes Geld & Kontakte';

  @override
  String get backup_entityAssetsValuables => 'Vermögenswerte & Wertsachen';

  @override
  String get backup_entityWishlistGoals => 'Wunschliste & Sparziele';

  @override
  String get common_perDay => '/ Tag';

  @override
  String common_daysShort(int count) {
    return '$count T';
  }

  @override
  String get common_splitCaps => 'GETEILT';

  @override
  String budget_deletedCategory(String name) {
    return '$name gelöscht';
  }

  @override
  String get loans_paymentDeleted => 'Zahlung gelöscht';

  @override
  String certificates_collectionDayLabel(String frequency, int day) {
    return '$frequency (Tag $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount am $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Kreditkartenabrechnung — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Hauptbank';

  @override
  String get onboarding_defaultCardholder => 'EXPENSY MITGLIED';

  @override
  String get onboarding_defaultUser => 'Benutzer';

  @override
  String get export_excelSheetName => 'Transaktionen';

  @override
  String get export_headerDate => 'Datum';

  @override
  String get export_headerDescription => 'Beschreibung';

  @override
  String get export_headerType => 'Typ';

  @override
  String get export_headerAmount => 'Betrag';

  @override
  String get export_headerCurrency => 'Währung';

  @override
  String get export_headerAccount => 'Konto';

  @override
  String get export_headerCategory => 'Kategorie';

  @override
  String get export_headerSubcategory => 'Unterkategorie';

  @override
  String get export_headerNote => 'Notiz';

  @override
  String get cat_food_exp => 'Essen & Trinken';

  @override
  String get cat_transport => 'Verkehr';

  @override
  String get cat_shopping => 'Einkaufen';

  @override
  String get cat_bills => 'Rechnungen & Nebenkosten';

  @override
  String get cat_health => 'Gesundheit';

  @override
  String get cat_entertainment => 'Unterhaltung';

  @override
  String get cat_education => 'Bildung';

  @override
  String get cat_personal => 'Körperpflege';

  @override
  String get cat_salary => 'Gehalt';

  @override
  String get cat_freelance => 'Freiberuf';

  @override
  String get cat_investments => 'Investitionen';

  @override
  String get cat_gifts => 'Geschenke';

  @override
  String get cat_other_inc => 'Sonstige Einnahmen';

  @override
  String get cat_other_exp => 'Sonstige Ausgaben';

  @override
  String get cat_sys_transfer => 'Überweisung';

  @override
  String get cat_sys_investment => 'Anlage';

  @override
  String get sub_groceries => 'Lebensmittel';

  @override
  String get sub_restaurants => 'Restaurants';

  @override
  String get sub_delivery => 'Lieferdienst';

  @override
  String get sub_coffee_tea => 'Kaffee & Tee';

  @override
  String get sub_fuel => 'Kraftstoff';

  @override
  String get sub_public_transit => 'Öffentliche Verkehrsmittel';

  @override
  String get sub_taxi_ride => 'Taxi & Fahrten';

  @override
  String get sub_maintenance => 'Wartung';

  @override
  String get sub_parking_tolls => 'Parken & Maut';

  @override
  String get sub_clothing => 'Kleidung';

  @override
  String get sub_electronics => 'Elektronik';

  @override
  String get sub_home_furniture => 'Haus & Möbel';

  @override
  String get sub_gifts => 'Geschenke';

  @override
  String get sub_electricity => 'Strom';

  @override
  String get sub_internet => 'Internet';

  @override
  String get sub_water => 'Wasser';

  @override
  String get sub_phone => 'Telefon';

  @override
  String get sub_medicine => 'Medikamente';

  @override
  String get sub_doctor => 'Arzt';

  @override
  String get sub_movies => 'Filme';

  @override
  String get sub_games => 'Spiele';

  @override
  String get sub_subscriptions => 'Abonnements';

  @override
  String get notif_overBudgetTitle => '🚨 Budget überschritten';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — $amount über Ihrem $period-Limit';
  }

  @override
  String get notif_goalReachedTitle => '🎉 Sparziel erreicht';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Sie haben Ihr Sparziel von $amount für $name erreicht!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Zertifikatsausschüttung fällig';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Bevorstehende Zertifikatsausschüttung';

  @override
  String notif_certPayoutBody(String name) {
    return 'Zinsertrag für $name ist heute fällig.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'Zinsertrag für $name ist in 2 Tagen fällig.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Rechnung heute fällig';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Rechnung bald fällig';

  @override
  String get notif_dailyReminderTitle => '📝 Tägliche Erinnerung';

  @override
  String get notif_dailyReminderBody =>
      'Vergessen Sie nicht, Ihre heutigen Ausgaben einzutragen.';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji Fällig: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Kreditrate fällig';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'Die Rate für $name ist heute fällig.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Auto-Backup fehlgeschlagen';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy konnte Ihr geplantes Backup nicht erstellen: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Überweisung über $amount fällig';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Einnahme über $amount fällig';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Zahlung über $amount fällig';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Ihre $name-Rechnung ist heute fällig.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Ihre $name-Rechnung ist in 2 Tagen fällig.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount, die Sie an $name verliehen haben, sind heute fällig';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount, die Sie von $name geliehen haben, sind heute fällig';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Überweisung über $amount in 2 Tagen fällig';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount in 2 Tagen erwartet';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount in 2 Tagen fällig';
  }

  @override
  String get currency_USD => 'US-Dollar';

  @override
  String get currency_EUR => 'Euro';

  @override
  String get currency_GBP => 'Britisches Pfund';

  @override
  String get currency_BRL => 'Brasilianischer Real';

  @override
  String get currency_PEN => 'Peruanischer Sol';

  @override
  String get currency_MXN => 'Mexikanischer Peso';

  @override
  String get currency_COP => 'Kolumbianischer Peso';

  @override
  String get currency_CLP => 'Chilenischer Peso';

  @override
  String get currency_ARS => 'Argentinischer Peso';

  @override
  String get currency_CAD => 'Kanadischer Dollar';

  @override
  String get currency_AUD => 'Australischer Dollar';

  @override
  String get currency_EGP => 'Ägyptisches Pfund';

  @override
  String get currency_SAR => 'Saudi-Riyal';

  @override
  String get currency_AED => 'VAE-Dirham';

  @override
  String get currency_KWD => 'Kuwait-Dinar';

  @override
  String get currency_QAR => 'Katar-Riyal';

  @override
  String get currency_BHD => 'Bahrain-Dinar';

  @override
  String get currency_OMR => 'Omanischer Rial';

  @override
  String get currency_JOD => 'Jordanischer Dinar';

  @override
  String get currency_MAD => 'Marokkanischer Dirham';

  @override
  String get currency_TND => 'Tunesischer Dinar';

  @override
  String get currency_LYD => 'Libyscher Dinar';

  @override
  String get currency_DZD => 'Algerischer Dinar';

  @override
  String get currency_SDG => 'Sudanesisches Pfund';

  @override
  String get currency_NGN => 'Nigerianischer Naira';

  @override
  String get currency_GHS => 'Ghanaischer Cedi';

  @override
  String get currency_KES => 'Kenia-Schilling';

  @override
  String get currency_ZAR => 'Südafrikanischer Rand';

  @override
  String get currency_ETB => 'Äthiopischer Birr';

  @override
  String get currency_TZS => 'Tansania-Schilling';

  @override
  String get currency_UGX => 'Uganda-Schilling';

  @override
  String get currency_RWF => 'Ruanda-Franc';

  @override
  String get currency_XOF => 'Westafrikanischer CFA-Franc';

  @override
  String get currency_XAF => 'Zentralafrikanischer CFA-Franc';

  @override
  String get currency_MZN => 'Mosambikanischer Metical';

  @override
  String get currency_ZMW => 'Sambischer Kwacha';

  @override
  String get currency_JPY => 'Japanischer Yen';

  @override
  String get currency_CNY => 'Chinesischer Yuan';

  @override
  String get currency_INR => 'Indische Rupie';

  @override
  String get currency_KRW => 'Südkoreanischer Won';

  @override
  String get currency_IDR => 'Indonesische Rupiah';

  @override
  String get currency_MYR => 'Malaysischer Ringgit';

  @override
  String get currency_SGD => 'Singapur-Dollar';

  @override
  String get currency_THB => 'Thailändischer Baht';

  @override
  String get currency_VND => 'Vietnamesischer Dong';

  @override
  String get currency_PHP => 'Philippinischer Peso';

  @override
  String get currency_PKR => 'Pakistanische Rupie';

  @override
  String get currency_BDT => 'Bangladeschischer Taka';

  @override
  String get currency_LKR => 'Sri-Lanka-Rupie';

  @override
  String get currency_NPR => 'Nepalesische Rupie';

  @override
  String get currency_MMK => 'Myanmarischer Kyat';

  @override
  String get currency_TWD => 'Taiwan-Dollar';

  @override
  String get currency_HKD => 'Hongkong-Dollar';

  @override
  String get currency_ILS => 'Israelischer Schekel';

  @override
  String get currency_TRY => 'Türkische Lira';

  @override
  String get currency_CHF => 'Schweizer Franken';

  @override
  String get currency_SEK => 'Schwedische Krone';

  @override
  String get currency_NOK => 'Norwegische Krone';

  @override
  String get currency_DKK => 'Dänische Krone';

  @override
  String get currency_PLN => 'Polnischer Zloty';

  @override
  String get currency_CZK => 'Tschechische Krone';

  @override
  String get currency_HUF => 'Ungarischer Forint';

  @override
  String get currency_RON => 'Rumänischer Leu';

  @override
  String get currency_BGN => 'Bulgarischer Lew';

  @override
  String get currency_RUB => 'Russischer Rubel';

  @override
  String get currency_UAH => 'Ukrainische Hrywnja';

  @override
  String get currency_GEL => 'Georgischer Lari';

  @override
  String get currency_AFN => 'Afghanischer Afghani';

  @override
  String get currency_ALL => 'Albanischer Lek';

  @override
  String get currency_AMD => 'Armenischer Dram';

  @override
  String get currency_AOA => 'Angolanischer Kwanza';

  @override
  String get currency_AWG => 'Aruba-Florin';

  @override
  String get currency_AZN => 'Aserbaidschan-Manat';

  @override
  String get currency_BAM => 'Bosnien und Herzegowina Konvertible Mark';

  @override
  String get currency_BBD => 'Barbados-Dollar';

  @override
  String get currency_BIF => 'Burundi-Franc';

  @override
  String get currency_BMD => 'Bermuda-Dollar';

  @override
  String get currency_BND => 'Brunei-Dollar';

  @override
  String get currency_BOB => 'Bolivianischer Boliviano';

  @override
  String get currency_BSD => 'Bahamas-Dollar';

  @override
  String get currency_BTN => 'Bhutan-Ngultrum';

  @override
  String get currency_BWP => 'Botswanischer Pula';

  @override
  String get currency_BYN => 'Belarussischer Rubel';

  @override
  String get currency_BZD => 'Belize-Dollar';

  @override
  String get currency_CDF => 'Kongo-Franc';

  @override
  String get currency_CRC => 'Costa-Rica-Colón';

  @override
  String get currency_CUP => 'Kubanischer Peso';

  @override
  String get currency_CVE => 'Kap-Verde-Escudo';

  @override
  String get currency_DJF => 'Dschibuti-Franc';

  @override
  String get currency_DOP => 'Dominikanischer Peso';

  @override
  String get currency_ERN => 'Eritreischer Nakfa';

  @override
  String get currency_FJD => 'Fidschi-Dollar';

  @override
  String get currency_GIP => 'Gibraltar-Pfund';

  @override
  String get currency_GMD => 'Gambia-Dalasi';

  @override
  String get currency_GNF => 'Guinea-Franc';

  @override
  String get currency_GTQ => 'Guatemaltekischer Quetzal';

  @override
  String get currency_GYD => 'Guyana-Dollar';

  @override
  String get currency_HNL => 'Honduranischer Lempira';

  @override
  String get currency_HTG => 'Haitianische Gourde';

  @override
  String get currency_IQD => 'Irakischer Dinar';

  @override
  String get currency_IRR => 'Iranischer Rial';

  @override
  String get currency_ISK => 'Isländische Krone';

  @override
  String get currency_JMD => 'Jamaika-Dollar';

  @override
  String get currency_KGS => 'Kirgisischer Som';

  @override
  String get currency_KHR => 'Kambodschanischer Riel';

  @override
  String get currency_KMF => 'Komoren-Franc';

  @override
  String get currency_KYD => 'Kaiman-Dollar';

  @override
  String get currency_KZT => 'Kasachischer Tenge';

  @override
  String get currency_LAK => 'Laotischer Kip';

  @override
  String get currency_LBP => 'Libanesisches Pfund';

  @override
  String get currency_LRD => 'Liberianischer Dollar';

  @override
  String get currency_LSL => 'Lesotho-Loti';

  @override
  String get currency_MDL => 'Moldauischer Leu';

  @override
  String get currency_MGA => 'Madagaskar-Ariary';

  @override
  String get currency_MKD => 'Mazedonischer Denar';

  @override
  String get currency_MNT => 'Mongolischer Tögrög';

  @override
  String get currency_MOP => 'Macau-Pataca';

  @override
  String get currency_MRU => 'Mauretanischer Ouguiya';

  @override
  String get currency_MUR => 'Mauritius-Rupie';

  @override
  String get currency_MVR => 'Malediven-Rufiyaa';

  @override
  String get currency_MWK => 'Malawi-Kwacha';

  @override
  String get currency_NAD => 'Namibia-Dollar';

  @override
  String get currency_NIO => 'Nicaragua-Córdoba';

  @override
  String get currency_NZD => 'Neuseeland-Dollar';

  @override
  String get currency_PAB => 'Panamaischer Balboa';

  @override
  String get currency_PGK => 'Papua-neuguineischer Kina';

  @override
  String get currency_PYG => 'Paraguayischer Guaraní';

  @override
  String get currency_RSD => 'Serbischer Dinar';

  @override
  String get currency_SBD => 'Salomonen-Dollar';

  @override
  String get currency_SCR => 'Seychellen-Rupie';

  @override
  String get currency_SHP => 'St.-Helena-Pfund';

  @override
  String get currency_SLE => 'Sierra-leonischer Leone';

  @override
  String get currency_SOS => 'Somalia-Schilling';

  @override
  String get currency_SRD => 'Suriname-Dollar';

  @override
  String get currency_SSP => 'Südsudanesisches Pfund';

  @override
  String get currency_STN => 'São-toméischer Dobra';

  @override
  String get currency_SYP => 'Syrisches Pfund';

  @override
  String get currency_SZL => 'Swasiländischer Lilangeni';

  @override
  String get currency_TJS => 'Tadschikistan-Somoni';

  @override
  String get currency_TMT => 'Turkmenistan-Manat';

  @override
  String get currency_TOP => 'Tongaischer Paʻanga';

  @override
  String get currency_TTD => 'Trinidad-und-Tobago-Dollar';

  @override
  String get currency_UYU => 'Uruguayischer Peso';

  @override
  String get currency_UZS => 'Usbekistan-Sum';

  @override
  String get currency_VES => 'Venezolanischer Bolívar';

  @override
  String get currency_VUV => 'Vanuatu-Vatu';

  @override
  String get currency_WST => 'Samoanischer Tālā';

  @override
  String get currency_XCD => 'Ostkaribischer Dollar';

  @override
  String get currency_XCG => 'Karibischer Gulden';

  @override
  String get currency_XPF => 'CFP-Franc';

  @override
  String get currency_YER => 'Jemen-Rial';

  @override
  String get currency_ZWG => 'Simbabwe-Gold';

  @override
  String get seed_violet => 'Violett';

  @override
  String get seed_blue => 'Blau';

  @override
  String get seed_green => 'Grün';

  @override
  String get seed_rose => 'Rosé';

  @override
  String get seed_amber => 'Bernstein';

  @override
  String get seed_teal => 'Petrol';

  @override
  String get seed_orange => 'Orange';

  @override
  String get seed_indigo => 'Indigo';

  @override
  String get seed_cyan => 'Cyan';

  @override
  String get seed_pink => 'Pink';

  @override
  String get seed_lime => 'Limette';

  @override
  String get seed_deep_purple => 'Dunkelviolett';

  @override
  String get seed_crimson => 'Karmesinrot';

  @override
  String get seed_midnight => 'Mitternacht';

  @override
  String get seed_forest => 'Waldgrün';

  @override
  String get seed_mint => 'Minze';

  @override
  String get seed_olive => 'Oliv';

  @override
  String get seed_sage => 'Salbei';

  @override
  String get seed_sky => 'Himmelblau';

  @override
  String get seed_navy => 'Marineblau';

  @override
  String get seed_cobalt => 'Kobaltblau';

  @override
  String get seed_ocean => 'Ozean';

  @override
  String get seed_coral => 'Koralle';

  @override
  String get seed_gold => 'Gold';

  @override
  String get seed_slate => 'Schiefergrau';

  @override
  String get seed_magenta => 'Magenta';

  @override
  String get seed_turquoise => 'Türkis';

  @override
  String get seed_brown => 'Braun';

  @override
  String get seed_lavender => 'Lavendel';

  @override
  String get catIcon_bank => 'Bank';

  @override
  String get catIcon_cash => 'Bargeld';

  @override
  String get catIcon_card => 'Karte';

  @override
  String get catIcon_savings => 'Ersparnisse';

  @override
  String get catIcon_investment => 'Investition';

  @override
  String get catIcon_exchange => 'Tausch';

  @override
  String get catIcon_wallet => 'Geldbörse';

  @override
  String get catIcon_money => 'Geld';

  @override
  String get catIcon_receipt => 'Beleg';

  @override
  String get catIcon_bill => 'Rechnung';

  @override
  String get catIcon_dollar => 'Dollar';

  @override
  String get catIcon_gift => 'Geschenk';

  @override
  String get catIcon_food => 'Essen';

  @override
  String get catIcon_coffee => 'Kaffee';

  @override
  String get catIcon_fastFood => 'Fast Food';

  @override
  String get catIcon_grocery => 'Lebensmittel';

  @override
  String get catIcon_home => 'Zuhause';

  @override
  String get catIcon_house => 'Haus';

  @override
  String get catIcon_electricity => 'Strom';

  @override
  String get catIcon_water => 'Wasser';

  @override
  String get catIcon_internet => 'Internet';

  @override
  String get catIcon_gas => 'Gas';

  @override
  String get catIcon_car => 'Auto';

  @override
  String get catIcon_bus => 'Bus';

  @override
  String get catIcon_flight => 'Flug';

  @override
  String get catIcon_taxi => 'Taxi';

  @override
  String get catIcon_bike => 'Fahrrad';

  @override
  String get catIcon_train => 'Zug';

  @override
  String get catIcon_shopping => 'Einkaufen';

  @override
  String get catIcon_cart => 'Einkaufswagen';

  @override
  String get catIcon_clothes => 'Kleidung';

  @override
  String get catIcon_electronics => 'Elektronik';

  @override
  String get catIcon_health => 'Gesundheit';

  @override
  String get catIcon_medical => 'Medizinisch';

  @override
  String get catIcon_hospital => 'Krankenhaus';

  @override
  String get catIcon_gym => 'Fitnessstudio';

  @override
  String get catIcon_spa => 'Wellness';

  @override
  String get catIcon_movie => 'Film';

  @override
  String get catIcon_gaming => 'Gaming';

  @override
  String get catIcon_music => 'Musik';

  @override
  String get catIcon_book => 'Buch';

  @override
  String get catIcon_school => 'Schule';

  @override
  String get catIcon_sports => 'Sport';

  @override
  String get catIcon_travel => 'Reisen';

  @override
  String get catIcon_work => 'Arbeit';

  @override
  String get catIcon_business => 'Geschäft';

  @override
  String get catIcon_laptop => 'Laptop';

  @override
  String get catIcon_people => 'Personen';

  @override
  String get catIcon_handshake => 'Handschlag';

  @override
  String get catIcon_label => 'Etikett';

  @override
  String get catIcon_star => 'Stern';

  @override
  String get catIcon_trophy => 'Trophäe';

  @override
  String get catIcon_category => 'Kategorie';

  @override
  String get catIcon_pets => 'Haustiere';

  @override
  String get catIcon_child => 'Kind';

  @override
  String get catIcon_phone => 'Telefon';

  @override
  String get catIcon_subscription => 'Abo';

  @override
  String get catIcon_insurance => 'Versicherung';

  @override
  String get catIcon_tax => 'Steuer';

  @override
  String get catIcon_rent => 'Miete';

  @override
  String get catIcon_salary => 'Gehalt';

  @override
  String get catIcon_charity => 'Spende';

  @override
  String get catIcon_laundry => 'Wäsche';

  @override
  String get catIcon_parking => 'Parken';

  @override
  String get catIcon_ev => 'E-Auto';

  @override
  String get catIcon_repairs => 'Reparaturen';

  @override
  String get catIcon_salon => 'Salon';

  @override
  String get catIcon_bakery => 'Bäckerei';

  @override
  String get catIcon_drinks => 'Getränke';

  @override
  String get catIcon_pharmacy => 'Apotheke';

  @override
  String get catIcon_dentist => 'Zahnarzt';

  @override
  String get catIcon_streaming => 'Streaming';

  @override
  String get catIcon_camera => 'Kamera';

  @override
  String get catIcon_cloud => 'Cloud';

  @override
  String get catIcon_shipping => 'Versand';

  @override
  String get catIcon_cleaning => 'Reinigung';

  @override
  String get catIcon_garden => 'Garten';

  @override
  String get catIcon_furniture => 'Möbel';

  @override
  String get catIcon_hotel => 'Hotel';

  @override
  String get catIcon_beach => 'Strand';

  @override
  String get catIcon_security => 'Sicherheit';

  @override
  String get catIcon_certificate => 'Zertifikat';

  @override
  String get catIcon_hobby => 'Hobby';

  @override
  String get catIcon_news => 'Nachrichten';

  @override
  String get catIcon_family => 'Familie';

  @override
  String get catIcon_emergency => 'Notfall';

  @override
  String get catIcon_refund => 'Erstattung';

  @override
  String get notifChannel_recurring_name =>
      'Erinnerungen für wiederkehrende Zahlungen';

  @override
  String get notifChannel_recurring_desc =>
      'Erinnerungen für Rechnungen und wiederkehrende Ausgaben';

  @override
  String get notifChannel_lended_name =>
      'Erinnerungen für Verliehenes & Geliehenes';

  @override
  String get notifChannel_lended_desc =>
      'Erinnerungen für Fälligkeiten verliehener und geliehener Beträge';

  @override
  String get notifChannel_budget_name => 'Budget- & Zielwarnungen';

  @override
  String get notifChannel_budget_desc =>
      'Sofortige Warnungen bei überschrittenen Budgets und erreichten Zielen.';

  @override
  String get notifChannel_daily_name => 'Tägliche Buchungserinnerung';

  @override
  String get notifChannel_daily_desc =>
      'Abendlicher Hinweis, um deine täglichen Ausgaben zu erfassen.';

  @override
  String get notifChannel_loans_name => 'Kreditraten-Erinnerungen';

  @override
  String get notifChannel_loans_desc =>
      'Erinnerungen, wenn eine Kreditrate fällig ist';

  @override
  String get notifChannel_credit_name => 'Kreditkarten-Erinnerungen';

  @override
  String get notifChannel_credit_desc =>
      'Erinnerungen zur Zahlung von Kreditkartenabrechnungen';

  @override
  String get notifChannel_certificates_name => 'Festgeld-Erinnerungen';

  @override
  String get notifChannel_certificates_desc =>
      'Erinnerungen, wenn eine Zertifikats- oder Einlagenauszahlung fällig ist';

  @override
  String get notifChannel_invoices_name => 'Garantie-Erinnerungen';

  @override
  String get notifChannel_invoices_desc =>
      'Erinnerungen vor Ablauf der Garantie gekaufter Artikel';

  @override
  String get notifChannel_backup_name =>
      'Warnungen für automatische Sicherungen';

  @override
  String get notifChannel_backup_desc =>
      'Benachrichtigungen zum Status und zu Fehlern automatischer Sicherungen';

  @override
  String notif_budgetWarningTitle(int percent) {
    return 'Budget-Warnung: $percent% verbraucht';
  }

  @override
  String notif_budgetWarningBody(
      int percent, String period, String category, String remaining) {
    return 'Du hast $percent% deines $period-Budgets für $category verbraucht ($remaining übrig).';
  }

  @override
  String notif_warrantyExpiresTodayTitle(String title) {
    return 'Garantie läuft heute ab: $title';
  }

  @override
  String notif_warrantyExpiresTodayVendorBody(String vendor) {
    return 'Deine Garantie von $vendor endet heute.';
  }

  @override
  String get notif_warrantyExpiresTodayBody =>
      'Dein Garantiezeitraum endet heute.';

  @override
  String notif_warrantyExpiringSoonTitle(String title) {
    return 'Garantie läuft bald ab: $title';
  }

  @override
  String notif_warrantyExpiringSoonBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Tage Restgarantie.',
      one: 'Noch 1 Tag Restgarantie.',
    );
    return '$_temp0';
  }

  @override
  String get common_clear => 'Löschen';

  @override
  String get common_delete => 'Löschen';

  @override
  String get common_share => 'Teilen';

  @override
  String common_karatUnit(int karat) {
    return '$karat kt';
  }

  @override
  String common_gramUnit(String grams) {
    return '$grams g';
  }

  @override
  String common_goldSpec(int karat, String grams) {
    return '$karat kt · $grams g';
  }

  @override
  String get common_paused => 'Pausiert';

  @override
  String get common_pausedCaps => 'PAUSIERT';

  @override
  String get common_completedCaps => 'ABGESCHLOSSEN';

  @override
  String get common_pause => 'Pausieren';

  @override
  String get common_resume => 'Fortsetzen';

  @override
  String get common_sort => 'Sortieren';

  @override
  String get keypad_showTooltip => 'Tastenfeld einblenden';

  @override
  String get keypad_hideTooltip => 'Tastenfeld ausblenden';

  @override
  String get settings_securityAppLock => 'Sicherheit & App-Sperre';

  @override
  String get settings_appLockTitle => 'App-Sperre (PIN / Biometrie)';

  @override
  String get settings_appLockProtectedSub => 'Mit PIN geschützt';

  @override
  String get settings_appLockProtectedBiometricSub =>
      'Mit PIN & Biometrie geschützt';

  @override
  String get settings_appLockDisabledSub =>
      'Authentifizierung beim Öffnen von Expensy verlangen';

  @override
  String get settings_pinSaveFailed =>
      'PIN konnte nicht gespeichert werden. Bitte 4–6 Ziffern verwenden.';

  @override
  String get settings_changePin => 'PIN ändern';

  @override
  String get settings_pinUpdated => 'PIN aktualisiert.';

  @override
  String get settings_biometricUnlock => 'Biometrisches Entsperren';

  @override
  String get settings_hideInRecentApps => 'In letzten Apps verbergen';

  @override
  String get settings_hideInRecentAppsSub =>
      'Blendet die Vorschau im App-Umschalter aus';

  @override
  String get settings_autoLockTimeout => 'Zeit bis zur automatischen Sperre';

  @override
  String get settings_timeoutImmediately => 'Sofort';

  @override
  String get settings_timeout1Min => '1 Min.';

  @override
  String get settings_timeout5Min => '5 Min.';

  @override
  String get settings_timeout15Min => '15 Min.';

  @override
  String get settings_compactLists => 'Kompakte Listenansicht';

  @override
  String get settings_compactListsSub =>
      'Kompaktere Zeilen in Transaktionen & Wiederkehrend';

  @override
  String get settings_smartCategorySuggestions =>
      'Intelligente Kategorievorschläge';

  @override
  String get settings_smartCategorySuggestionsSub =>
      'Vorherige Kategorie beim Tippen vorschlagen';

  @override
  String get settings_displayFinancialCycle => 'Anzeige & Finanzzyklus';

  @override
  String get settings_monthlyCycleStartDay => 'Starttag des Monatszyklus';

  @override
  String settings_monthlyCycleStartDaySub(int day) {
    return 'Budgets am Zahltag ausrichten (Tag $day)';
  }

  @override
  String settings_dayNumber(int day) {
    return 'Tag $day';
  }

  @override
  String get settings_numberFormatting => 'Zahlenformat';

  @override
  String get settings_compactFormatExample => '1,3 Tsd.';

  @override
  String get settings_defaultStartTab => 'Standard-Starttab';

  @override
  String get settings_budgetAlertThreshold => 'Budget-Warnschwelle';

  @override
  String get settings_rateSyncPolicy => 'Kurs-Synchronisierung';

  @override
  String get settings_rateSyncAppOpen => 'Beim App-Start';

  @override
  String get settings_rateSyncWifiOnly => 'Nur WLAN';

  @override
  String get settings_rateSyncManual => 'Manuell';

  @override
  String get settings_reminderControls => 'Erinnerungseinstellungen';

  @override
  String get settings_recurringBills => 'Wiederkehrende Rechnungen';

  @override
  String get settings_creditCardDueDates => 'Kreditkarten-Fälligkeiten';

  @override
  String get settings_loanInstallments => 'Kreditraten';

  @override
  String get settings_certificatePayouts => 'Zertifikatsauszahlungen';

  @override
  String get settings_lentBorrowedDues =>
      'Fälligkeiten Verliehenes / Geliehenes';

  @override
  String get settings_invoiceWarranties => 'Rechnungsgarantien';

  @override
  String get settings_dangerZone => 'Gefahrenbereich';

  @override
  String get settings_resetAllData => 'Alle Daten zurücksetzen';

  @override
  String get settings_resetAllDataSub =>
      'Löscht alle Einträge & Belege (erstellt vorher eine lokale Sicherung)';

  @override
  String get settings_resetAllDataConfirmTitle => 'Alle Daten zurücksetzen?';

  @override
  String get settings_resetAllDataConfirmBody =>
      'Alle Konten, Transaktionen, Budgets, Kredite, Zertifikate, Schuldeneinträge, Rechnungen und Einstellungen werden dauerhaft gelöscht. Vorher wird eine lokale Sicherung erstellt.';

  @override
  String get settings_resetEverything => 'Alles zurücksetzen';

  @override
  String get settings_confirmFactoryReset => 'Zurücksetzen bestätigen';

  @override
  String get settings_confirmFactoryResetSub =>
      'Authentifizieren, um alle Expensy-Daten zu löschen';

  @override
  String get settings_allDataReset => 'Alle Daten wurden zurückgesetzt.';

  @override
  String get settings_enterPinToConfirm => 'PIN eingeben';

  @override
  String get settings_enterPinHint => 'Mit deiner PIN bestätigen';

  @override
  String settings_pinCooldown(int seconds) {
    return 'Zu viele Versuche. Warte $seconds s.';
  }

  @override
  String get settings_incorrectPin => 'Falsche PIN';

  @override
  String get settings_verify => 'Prüfen';

  @override
  String get appLock_unlockTitle => 'Expensy entsperren';

  @override
  String get appLock_biometricSubtitle =>
      'Nutze Biometrie, um auf deine Finanzen zuzugreifen';

  @override
  String get appLock_authContinue => 'Authentifizieren, um fortzufahren';

  @override
  String get appLock_usePin => 'PIN verwenden';

  @override
  String get auth_revealBalancesTitle => 'Kontostände anzeigen';

  @override
  String get auth_revealBalancesSub =>
      'Authentifiziere dich, um ausgeblendete Beträge anzuzeigen';

  @override
  String get appLock_useBiometrics => 'Biometrie verwenden';

  @override
  String get appLock_lockedTitle => 'Expensy ist gesperrt';

  @override
  String appLock_tooManyAttempts(int seconds) {
    return 'Zu viele Versuche. Erneut in $seconds s versuchen';
  }

  @override
  String appLock_incorrectPinAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Falsche PIN ($count Fehlversuche)',
      one: 'Falsche PIN (1 Fehlversuch)',
    );
    return '$_temp0';
  }

  @override
  String get appLock_enterPinToContinue => 'PIN eingeben, um fortzufahren';

  @override
  String get appLock_submitPin => 'PIN bestätigen';

  @override
  String get appLock_deleteLastDigit => 'Letzte Ziffer löschen';

  @override
  String get appLock_setPinTitle => 'App-Sperre-PIN festlegen';

  @override
  String get appLock_newPinLabel => 'Neue PIN (4–6 Ziffern)';

  @override
  String get appLock_confirmPinLabel => 'PIN bestätigen';

  @override
  String get appLock_pinLengthError => 'Die PIN muss 4–6 Ziffern haben';

  @override
  String get appLock_pinMismatchError => 'PINs stimmen nicht überein';

  @override
  String get appLock_savePin => 'PIN speichern';

  @override
  String get invoices_title => 'Rechnungstresor';

  @override
  String get invoices_navLabel => 'Rechnungen';

  @override
  String invoices_navSub(int count) {
    return '$count gespeichert';
  }

  @override
  String invoices_scanError(String error) {
    return 'Rechnung konnte nicht gescannt werden: $error';
  }

  @override
  String get invoices_scannerUnavailable =>
      'Kamera-Scanner nicht verfügbar. Importiere stattdessen aus der Galerie oder als PDF.';

  @override
  String get invoices_sortNewest => 'Neueste zuerst';

  @override
  String get invoices_sortWarrantyAsc => 'Garantie läuft zuerst ab';

  @override
  String get invoices_sortAmountDesc => 'Höchster Betrag';

  @override
  String get invoices_sortBy => 'Rechnungen sortieren';

  @override
  String get invoices_searchTooltip => 'Rechnungen suchen';

  @override
  String get invoices_closeSearchTooltip => 'Suche schließen';

  @override
  String get invoices_sortTooltip => 'Rechnungen sortieren';

  @override
  String get invoices_searchHint =>
      'Nach Titel, Geschäft, Tag oder Notiz suchen…';

  @override
  String get invoices_clearSearchTooltip => 'Suche löschen';

  @override
  String get invoices_warranties => 'Garantien';

  @override
  String get invoices_expiringSoon => 'Läuft ab ≤30 T.';

  @override
  String get invoices_filterExpired => 'Abgelaufen';

  @override
  String get invoices_emptyTitle => 'Noch keine Rechnungen gespeichert';

  @override
  String get invoices_noMatches => 'Keine passenden Rechnungen';

  @override
  String get invoices_emptySub =>
      'Tippe auf +, um einen Beleg zu scannen oder ein Foto / PDF zu importieren.';

  @override
  String get invoices_noMatchesSub =>
      'Versuche einen anderen Titel, ein Geschäft oder Tag.';

  @override
  String get invoices_scanInvoice => 'Rechnung scannen';

  @override
  String get invoices_fromGallery => 'Aus Galerie';

  @override
  String get invoices_importPdf => 'PDF importieren';

  @override
  String invoices_warrantyDaysLeft(int days) {
    return 'Garantie: noch $days T.';
  }

  @override
  String get invoices_warrantyExpired => 'Garantie abgelaufen';

  @override
  String get invoices_editInvoice => 'Rechnung bearbeiten';

  @override
  String get invoices_deleteInvoice => 'Rechnung löschen';

  @override
  String get invoices_deleteConfirm => 'Diese Rechnung und ihren Scan löschen?';

  @override
  String get invoices_pdfDocument => 'PDF-Rechnungsdokument';

  @override
  String get invoices_pdfDocumentAttached => 'PDF-Dokument angehängt';

  @override
  String get invoices_pdfMissing => 'PDF-Datei auf dem Gerät nicht gefunden';

  @override
  String get invoices_pdfOpenFailed =>
      'PDF-Rechnung konnte nicht geöffnet werden.';

  @override
  String get invoices_openPrint => 'Öffnen / Drucken';

  @override
  String get invoices_pdfShareFailed =>
      'PDF-Rechnung konnte nicht geteilt werden.';

  @override
  String get invoices_vendor => 'Geschäft / Händler';

  @override
  String get invoices_purchaseDate => 'Kaufdatum';

  @override
  String invoices_purchaseDateValue(String date) {
    return 'Kaufdatum: $date';
  }

  @override
  String get invoices_tag => 'Tag';

  @override
  String get invoices_warrantyStatus => 'Garantiestatus';

  @override
  String invoices_daysRemaining(int days) {
    return 'noch $days T.';
  }

  @override
  String invoices_validUntil(String date) {
    return 'Gültig bis $date';
  }

  @override
  String get invoices_titleRequiredError =>
      'Bitte gib einen Titel für diese Rechnung ein.';

  @override
  String get invoices_priceInvalidError =>
      'Bitte gib einen gültigen, nicht negativen Preis ein.';

  @override
  String invoices_saveFailed(String error) {
    return 'Rechnung konnte nicht gespeichert werden: $error';
  }

  @override
  String get invoices_saveInvoice => 'Rechnung speichern';

  @override
  String get invoices_ocrAutoFilled =>
      'Automatisch per Offline-OCR ausgefüllt — bitte vor dem Speichern prüfen.';

  @override
  String get invoices_itemTitleLabel => 'Artikel- / Rechnungstitel *';

  @override
  String get invoices_totalPriceLabel => 'Gesamtpreis';

  @override
  String get invoices_warrantyHeader => 'GARANTIE';

  @override
  String get invoices_warranty6Months => '6 Monate';

  @override
  String get invoices_warranty1Year => '1 Jahr';

  @override
  String get invoices_warranty2Years => '2 Jahre';

  @override
  String get invoices_warranty3Years => '3 Jahre';

  @override
  String get invoices_warrantyReminderTitle => 'Garantieablauf-Erinnerung';

  @override
  String invoices_warrantyReminderSub(String date) {
    return 'Endet am $date (Erinnerung 7 T. vorher & am Tag)';
  }

  @override
  String get invoices_categoryTagLabel => 'Kategorie-Tag (optional)';

  @override
  String get invoices_categoryTagHint => 'Elektronik, Haushalt, Auto...';

  @override
  String get invoices_notesSerialLabel => 'Notizen / Seriennummer';

  @override
  String get invoices_removePage => 'Seite entfernen';

  @override
  String get backup_csvNeedsRows =>
      'Die CSV-Datei benötigt eine Kopfzeile und Datenzeilen.';

  @override
  String backup_csvImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen aus CSV importiert.',
      one: '1 Transaktion aus CSV importiert.',
    );
    return '$_temp0';
  }

  @override
  String backup_csvReadFailed(String error) {
    return 'CSV konnte nicht gelesen werden: $error';
  }

  @override
  String get backup_csvTemplateSaved => 'CSV-Vorlage gespeichert.';

  @override
  String backup_csvTemplateFailed(String error) {
    return 'Vorlage konnte nicht gespeichert werden: $error';
  }

  @override
  String get backup_lentRepayments => 'Schuldtilgungen';

  @override
  String get backup_invoicesVault => 'Rechnungstresor';

  @override
  String get backup_encryptEnc => 'Sicherung verschlüsseln (.enc)';

  @override
  String get backup_importGenericCsv => 'Allgemeine CSV importieren';

  @override
  String get backup_csvTemplateHeader => 'CSV-Vorlage';

  @override
  String get backup_csvTemplateDesc =>
      'Speichere eine fertige CSV-Vorlage mit Beispielzeilen zum einfachen Import.';

  @override
  String get backup_downloadCsvTemplate => 'CSV-Vorlage herunterladen';

  @override
  String get backup_saveCsvTemplateTitle => 'CSV-Vorlage speichern';

  @override
  String get backup_mapperSkip => '— Überspringen —';

  @override
  String backup_mapperColumn(int index) {
    return 'Spalte $index';
  }

  @override
  String get backup_mapperTab => 'TAB';

  @override
  String get backup_mapperTitle => 'CSV-Spalten zuordnen';

  @override
  String backup_mapperSubtitle(String fileName, int count, String delimiter) {
    return '$fileName · $count Zeilen (Trennzeichen: \"$delimiter\")';
  }

  @override
  String get backup_mapperTypeLabel => 'Typ (Einnahme/Ausgabe)';

  @override
  String get backup_mapperRequiredError =>
      'Bitte ordne sowohl die Datums- als auch die Betragsspalte zu.';

  @override
  String backup_mapperImportFailed(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String backup_mapperImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen importieren',
      one: '1 Zeile importieren',
    );
    return '$_temp0';
  }

  @override
  String get backup_zipEncodeFailed =>
      'ZIP-Sicherungsarchiv konnte nicht erstellt werden.';

  @override
  String get backup_zipMissingJson =>
      'Ungültiges Sicherungsarchiv: backup.json nicht im ZIP gefunden.';

  @override
  String get backup_zipReadJsonFailed =>
      'Ungültiges Sicherungsarchiv: backup.json konnte nicht gelesen werden.';

  @override
  String get backup_encFileTooShort => 'Die Datei ist beschädigt oder zu kurz.';

  @override
  String get backup_encInvalidFormat =>
      'Ungültiges oder unbekanntes Sicherungsformat.';

  @override
  String get backup_encCorrupted => 'Beschädigte verschlüsselte Sicherung.';

  @override
  String get backup_encWrongPassword =>
      'Falsches Passwort oder beschädigte Sicherungsdatei.';

  @override
  String backup_valNewerVersion(int version, int currentVersion) {
    return 'Sicherungsversion $version ist neuer als die aktuelle App-Version ($currentVersion).';
  }

  @override
  String backup_valOrphanPayments(int count) {
    return '$count Teilzahlungen ohne zugehörigen Verliehen/Geliehen-Eintrag gefunden.';
  }

  @override
  String backup_valOrphanSplits(int count) {
    return '$count Transaktionsaufteilungen ohne Haupttransaktion gefunden.';
  }

  @override
  String backup_valOrphanHistory(int count) {
    return '$count Verlaufseinträge ohne zugehörige wiederkehrende Zahlung gefunden.';
  }

  @override
  String backup_valMissingTxAccounts(int count) {
    return '$count Transaktionen verweisen auf Konten, die nicht in dieser Sicherung enthalten sind.';
  }

  @override
  String backup_valMissingRecAccounts(int count) {
    return '$count wiederkehrende Regeln verweisen auf fehlende Konten.';
  }

  @override
  String backup_valMissingPresetAccounts(int count) {
    return '$count Vorlagen verweisen auf Konten, die nicht in dieser Sicherung enthalten sind.';
  }

  @override
  String backup_valOrphanSubcategories(int count) {
    return '$count Unterkategorien verweisen auf eine fehlende Hauptkategorie und werden beim Wiederherstellen hochgestuft.';
  }

  @override
  String get export_asCsv => 'Als CSV exportieren';

  @override
  String get export_formatCsv => 'Kommagetrennte Werte (.csv)';

  @override
  String get export_formatCsvOption => 'CSV';

  @override
  String get export_typeHeader => 'TYP';

  @override
  String get export_noTransactionsInRange =>
      'Keine Transaktionen in diesem Zeitraum';

  @override
  String get export_excelEncodeFailed => 'Excel-Kodierung fehlgeschlagen';

  @override
  String get recurring_sortDueAsc => 'Nächste Fälligkeit (früheste zuerst)';

  @override
  String get recurring_sortDueDesc => 'Nächste Fälligkeit (späteste zuerst)';

  @override
  String get recurring_sortAmountDesc => 'Betrag (hoch → niedrig)';

  @override
  String get recurring_sortAmountAsc => 'Betrag (niedrig → hoch)';

  @override
  String get recurring_sortFrequency => 'Häufigkeit (täglich → jährlich)';

  @override
  String get recurring_sortNameAsc => 'Name (A → Z)';

  @override
  String get recurring_sortTitle => 'Wiederkehrende Zahlungen sortieren';

  @override
  String get recurring_payCustomAmount => 'Eigenen Betrag zahlen';

  @override
  String recurring_amountWithCurrency(String currency) {
    return 'Betrag ($currency)';
  }

  @override
  String get recurring_invalidPositiveAmount =>
      'Gib einen gültigen positiven Betrag ein';

  @override
  String get recurring_payNow => 'Jetzt zahlen';

  @override
  String recurring_paidAmount(String amount) {
    return '$amount bezahlt';
  }

  @override
  String get recurring_accountRequired => 'Bitte wähle ein Konto aus.';

  @override
  String get recurring_frequencyMinError =>
      'Die Häufigkeit muss mindestens 1 sein.';

  @override
  String get recurring_categoryRequired => 'Bitte wähle eine Kategorie aus.';

  @override
  String get recurring_skippedRestored =>
      'Übersprungene Zahlung wiederhergestellt.';

  @override
  String get recurring_undoPaidTitle => 'Bezahlte Zahlung rückgängig machen?';

  @override
  String get recurring_undoPaidConfirm =>
      'Dies entfernt die verknüpfte Transaktion (falls vorhanden), stellt den Kontostand wieder her und setzt das nächste Fälligkeitsdatum zurück.';

  @override
  String get recurring_paidRestored => 'Bezahlte Zahlung wiederhergestellt.';

  @override
  String get installment_congratulations => 'Herzlichen Glückwunsch! 🎉';

  @override
  String installment_completedMessage(String name) {
    return 'Du hast alle Raten für \"$name\" abgeschlossen.';
  }

  @override
  String get installment_totalPaidCaps => 'GESAMT BEZAHLT';

  @override
  String get installment_paymentsCaps => 'ZAHLUNGEN';

  @override
  String get installment_completedFooter =>
      'Diese Ratenzahlung wurde aus deiner aktiven Liste entfernt. Alle bisherigen Buchungen bleiben sicher im Verlauf.';

  @override
  String get installment_awesome => 'Super!';

  @override
  String get transactions_sortTooltip => 'Transaktionen sortieren';

  @override
  String get transactions_sortTitle => 'Transaktionen sortieren';

  @override
  String get transactions_sortNewest => 'Neueste zuerst';

  @override
  String get transactions_sortOldest => 'Älteste zuerst';

  @override
  String get transactions_sortHighest => 'Höchster Betrag';

  @override
  String get transactions_sortLowest => 'Niedrigster Betrag';

  @override
  String get transactions_presetAllTime => 'Gesamt';

  @override
  String get transactions_presetThisMonth => 'Dieser Monat';

  @override
  String get transactions_presetLastMonth => 'Letzter Monat';

  @override
  String get transactions_presetLast30 => 'Letzte 30 Tage';

  @override
  String get transactions_presetCustomRange => 'Benutzerdefiniert';

  @override
  String get transactions_certificateProtected =>
      'Zertifikatsbuchungen sind geschützt und können hier nicht gelöscht werden.';

  @override
  String transactions_deletedSkippedCerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zertifikatsbuchungen übersprungen',
      one: '1 Zertifikatsbuchung übersprungen',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_duplicateAction => 'Duplizieren (erneut erfassen)';

  @override
  String get add_transaction_saveAsPreset => 'Als Vorlage speichern';

  @override
  String get add_transaction_makeRecurring => 'Wiederkehrend machen';

  @override
  String add_transaction_useSuggestedCategory(String category) {
    return '$category nutzen';
  }

  @override
  String get home_showBalancesTooltip => 'Kontostände einblenden';

  @override
  String get home_hideBalancesTooltip => 'Kontostände ausblenden';

  @override
  String get more_backupNudgeNeverTitle => 'Daten sichern';

  @override
  String get more_backupNudgeOldTitle => 'Sicherung ist älter als 30 Tage';

  @override
  String get more_backupNudgeBody =>
      'Deine Finanzdaten liegen nur auf diesem Gerät. Speichere eine lokale Sicherung.';

  @override
  String get more_dismiss => 'Schließen';

  @override
  String get accounts_amountOwedToggle => 'Offener Betrag';

  @override
  String get accounts_overpaidToggle => 'Überzahlt (+)';

  @override
  String get accounts_creditOverpaymentBalance => 'Guthaben / Überzahlung';

  @override
  String get accounts_creditOverpaymentHelper =>
      'Wird als positives Guthaben auf dieser Karte gespeichert.';

  @override
  String get budget_refundGoalTitle => 'Gespartes Guthaben erstatten?';

  @override
  String budget_refundGoalBody(String amount) {
    return 'Dieses Ziel enthält noch $amount. Wähle ein Konto für die Rückzahlung:';
  }

  @override
  String get budget_refundToAccount => 'Auf Konto erstatten';

  @override
  String get budget_discardFunds => 'Guthaben verwerfen';

  @override
  String get budget_refundAndDelete => 'Erstatten & löschen';

  @override
  String savings_exceedsBalance(String amount) {
    return 'Überschreitet gesparten Betrag ($amount)';
  }

  @override
  String lended_paidAmountLabel(String amount) {
    return 'Bezahlt $amount';
  }

  @override
  String lended_leftAmountLabel(String amount) {
    return 'Offen $amount';
  }

  @override
  String lended_repaymentsHeader(int count) {
    return 'Rückzahlungen ($count)';
  }

  @override
  String get lended_deleteRepaymentTooltip => 'Rückzahlung löschen';

  @override
  String get lended_deleteRepaymentConfirm => 'Diese Teilrückzahlung löschen?';

  @override
  String get lended_repaymentDeleted => 'Rückzahlung gelöscht';

  @override
  String get lended_payPart => 'Teilzahlung';

  @override
  String get lended_settleConfirm =>
      'Diesen Eintrag als vollständig beglichen markieren?';

  @override
  String get lended_deleteRecordConfirm => 'Diesen Eintrag löschen?';

  @override
  String lended_amountBelowPaid(String amount) {
    return 'Kann nicht kleiner als bezahlt sein ($amount)';
  }

  @override
  String get lended_clearDueDateTooltip => 'Fälligkeitsdatum löschen';

  @override
  String get lended_recordPartialPayment => 'Teilzahlung erfassen';

  @override
  String lended_remainingAmountLabel(String amount) {
    return 'Offen: $amount';
  }

  @override
  String lended_paymentAmountLabel(String currency) {
    return 'Zahlungsbetrag ($currency)';
  }

  @override
  String get lended_accountOptional => 'Konto (optional)';

  @override
  String get lended_noAccountLinked => 'Kein Konto verknüpft';

  @override
  String get lended_positiveAmountError => 'Einen positiven Betrag eingeben';

  @override
  String lended_exceedsRemainingError(String amount) {
    return 'Darf den offenen Betrag $amount nicht überschreiten';
  }

  @override
  String lended_paymentRecorded(String amount) {
    return 'Zahlung über $amount erfasst';
  }

  @override
  String get lended_savePayment => 'Zahlung speichern';

  @override
  String get loans_skippedEntry => 'Übersprungen';

  @override
  String loans_overpaymentWarning(String amount) {
    return 'Betrag überschreitet den Restbetrag ($amount).';
  }

  @override
  String certificates_percentPerAnnum(String rate) {
    return '$rate% p.a.';
  }

  @override
  String certificates_earlyRedeemBanner(String date) {
    return 'Dieses Zertifikat wird am $date fällig. Vorzeitige Einlösung kann Strafgebühren oder Zinsverlust verursachen.';
  }

  @override
  String certificates_earlyRedeemWarning(String date) {
    return 'Warnung: Einlösung vor Fälligkeit ($date) kann Strafgebühren verursachen.';
  }

  @override
  String get wishlist_useLinkedGoalFunds => 'Verknüpftes Zielguthaben nutzen';

  @override
  String wishlist_useLinkedGoalFundsSub(String amount, String goalName) {
    return 'Doppelbelastung vermeiden ($amount in $goalName gespart)';
  }

  @override
  String wishlist_convertedPreview(String amount, String accountName) {
    return '≈ $amount von $accountName';
  }

  @override
  String wishlist_rateUnavailable(String fromCurrency, String toCurrency) {
    return 'Wechselkurs nicht verfügbar für $fromCurrency → $toCurrency';
  }

  @override
  String get assets_deleteConfirm => 'Dieses Vermögen löschen?';

  @override
  String categories_usageSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Unterkategorien',
      one: '1 Unterkategorie',
    );
    return '$_temp0';
  }

  @override
  String categories_usageBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Budgets',
      one: '1 Budget',
    );
    return '$_temp0';
  }

  @override
  String categories_usageRecurring(int count) {
    return '$count wiederkehrend';
  }

  @override
  String categories_usagePresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorlagen',
      one: '1 Vorlage',
    );
    return '$_temp0';
  }

  @override
  String categories_usageTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen',
      one: '1 Transaktion',
    );
    return '$_temp0';
  }

  @override
  String categories_usageSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufteilungen',
      one: '1 Aufteilung',
    );
    return '$_temp0';
  }

  @override
  String get categories_deleteConfirm => 'Diese Kategorie löschen?';

  @override
  String categories_deleteUsedConfirm(String details) {
    return 'Verwendet von: $details. Budgets für diese Kategorie werden entfernt.';
  }

  @override
  String get categories_deleteSubConfirm => 'Diese Unterkategorie löschen?';

  @override
  String categories_deleteSubUsedConfirm(String details) {
    return 'Verwendet von: $details. Budgets für diese Unterkategorie werden entfernt.';
  }

  @override
  String get onboarding_accountNameRequired =>
      'Gib einen Kontonamen ein oder tippe auf Später.';

  @override
  String creditCard_crossCurrencyDeduction(String amount, String accountName) {
    return '≈ $amount werden von $accountName abgebucht';
  }

  @override
  String get netWorth_range7D => '7T';

  @override
  String get netWorth_range30D => '30T';

  @override
  String get netWorth_range90D => '90T';

  @override
  String get netWorth_range1Y => '1J';

  @override
  String get netWorth_rangeAll => 'ALLE';

  @override
  String get calendar_certMaturity => 'Fälligkeit';

  @override
  String get calendar_certPayout => 'Auszahlung';

  @override
  String get calendar_creditCardsDue => 'Fällige Kreditkarten';

  @override
  String get wrapped_saveReceiptDialogTitle => 'Rückblick-Beleg speichern';

  @override
  String get wrapped_receiptSaved => 'Belegbild gespeichert.';

  @override
  String wrapped_receiptSaveFailed(String error) {
    return 'Beleg konnte nicht gespeichert werden: $error';
  }

  @override
  String get wrapped_saveReceiptPng => 'Beleg als PNG speichern';

  @override
  String get currency_converter_logExpense => 'Als Ausgabe erfassen';

  @override
  String get backup_createEncTitle => 'Backup verschlüsseln';

  @override
  String get backup_createEncDesc =>
      'Lege ein Passwort fest, um dieses Backup mit AES-GCM-256 zu schützen. Wenn du es vergisst, kann das Backup nicht wiederhergestellt werden.';

  @override
  String get backup_createEncAction => 'Verschlüsseln & speichern';

  @override
  String get backup_wrongPasswordRetry =>
      'Falsches Passwort. Bitte versuche es erneut.';

  @override
  String get backup_mergeRestore => 'Zusammenführen';

  @override
  String get backup_mergeRestoreDesc =>
      'Fügt neue Einträge aus dem Backup hinzu, ohne bestehende lokale Daten und Salden zu verändern.';

  @override
  String backup_mergeRestoredSummary(int inserted, int skipped) {
    return 'Zusammenführung abgeschlossen: $inserted neu hinzugefügt, $skipped vorhandene übersprungen.';
  }

  @override
  String backup_missingPrereqWarning(String deps) {
    return 'Fehlt im Backup: $deps. Ohne diese Daten können unverknüpfte Einträge entstehen.';
  }

  @override
  String get backup_emptyBackupMessage =>
      'Dieses Backup enthält keine wiederherstellbaren Einträge.';

  @override
  String get backup_undoAvailableBanner =>
      'Vorherige Daten gesichert — du kannst die letzte Wiederherstellung rückgängig machen.';

  @override
  String get backup_undoRestoreBtn => 'Wiederherstellung rückgängig';

  @override
  String get backup_confirmDisableAutoTitle =>
      'Automatisches Backup ausschalten?';

  @override
  String get backup_confirmDisableAutoBody =>
      'Dadurch wird der ausgewählte Backup-Ordner entfernt und das Verschlüsselungspasswort gelöscht. Beim erneuten Aktivieren musst du beides neu einrichten.';

  @override
  String get backup_confirmDisableEncTitle =>
      'Backup-Verschlüsselung deaktivieren?';

  @override
  String get backup_confirmDisableEncBody =>
      'Künftige Auto-Backups werden unverschlüsselt gespeichert und das gespeicherte Passwort wird gelöscht.';

  @override
  String get backup_disableAction => 'Deaktivieren';

  @override
  String get backup_autoPending => 'Es wurde noch kein Auto-Backup ausgeführt.';

  @override
  String backup_autoNextRun(String time) {
    return 'Nächster geplanter Lauf: $time';
  }

  @override
  String backup_autoSkipped(String reason) {
    return 'Auto-Backup übersprungen: $reason';
  }

  @override
  String backup_folderSelectFailed(String error) {
    return 'Ordner konnte nicht ausgewählt werden: $error';
  }

  @override
  String get backup_csvDateFormat => 'Datumsformat';

  @override
  String get backup_csvDateAuto => 'Auto';

  @override
  String get backup_csvDateDmy => 'TT/MM/JJJJ';

  @override
  String get backup_csvDateMdy => 'MM/TT/JJJJ';

  @override
  String get backup_csvDateYmd => 'JJJJ-MM-TT';

  @override
  String get backup_csvFallbackAccount => 'Standardkonto';

  @override
  String get backup_csvDuplicateColError =>
      'Jedes Pflichtfeld muss einer anderen Spalte zugeordnet sein.';

  @override
  String backup_csvPreviewHeader(int valid, int skipped, int duplicates) {
    return 'Vorschau · $valid gültig, $skipped übersprungen, $duplicates Duplikate';
  }

  @override
  String backup_csvImportSummary(int imported, int skipped, int duplicates) {
    return '$imported Zeilen importiert ($skipped übersprungen, $duplicates Duplikate).';
  }

  @override
  String backup_greenStashImportedSummary(int count, int contributions) {
    return '$count Ziele und $contributions Einzahlungen aus GreenStash importiert.';
  }

  @override
  String backup_trackWalletImportedSummary(
      int imported, int skipped, int duplicates) {
    return '$imported Transaktionen aus TrackWallet importiert ($skipped übersprungen, $duplicates Duplikate).';
  }

  @override
  String get backup_csvEncodingHint =>
      'Dateikodierung konnte nicht gelesen werden. Bitte speichere die CSV als UTF-8 und versuche es erneut.';

  @override
  String get backup_csvNoAccountError =>
      'Bitte erstelle vor dem CSV-Import ein Konto (nicht Gold).';

  @override
  String get export_csvRoundTripNote =>
      'CSV eignet sich für Tabellen und einfachen Re-Import. Für ein verlustfreies Voll-Backup nutze (.zip / .enc).';

  @override
  String get export_asCsvLabel => 'Als CSV exportieren (.csv)';
}
