// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Teuer';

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
  String get settings_accentColorSubtitle =>
      'Wählen Sie eine Ausgangsfarbe für die App';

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
  String get recurring_addExpense => 'Ausgabe hinzufügen';

  @override
  String get recurring_addIncome => 'Einnahme hinzufügen';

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
  String recurring_totalAmount(Object amount) {
    return 'Gesamt: $amount';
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
  String get recurring_del => 'Löschen';

  @override
  String recurring_historyCount(Object count) {
    return 'Verlauf ($count)';
  }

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
  String get accounts_addAccountBtn => 'Konto hinzufügen';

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
  String get lended_person_name => 'Name';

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
  String get onboarding_getStarted => 'Loslegen';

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
  String get onboarding_credit => 'Kredit';

  @override
  String get onboarding_wallet => 'Geldbörse';

  @override
  String get onboarding_startingBalance => 'Anfangssaldo';

  @override
  String get backup_replaceDataWarning =>
      'Dies wird ALLE deine aktuellen Daten durch das Backup ersetzen.\nDies kann nicht rückgängig gemacht werden.';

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
  String backup_backupSavedSuccessfully(Object savedPath) {
    return 'Backup erfolgreich gespeichert:\n$savedPath';
  }

  @override
  String backup_backupFailed(Object error) {
    return 'Backup fehlgeschlagen: $error';
  }

  @override
  String backup_upgradedFrom(Object originalVersion, Object schemaVersion) {
    return ' (aktualisiert von v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(Object vLabel) {
    return 'Daten erfolgreich wiederhergestellt!$vLabel';
  }

  @override
  String backup_restoreFailed(Object error) {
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
  String budget_overAmount(Object amount) {
    return '$amount darüber';
  }

  @override
  String budget_leftAmount(Object amount) {
    return '$amount übrig';
  }

  @override
  String budget_percentUsed(Object percent) {
    return '$percent% verbraucht';
  }

  @override
  String get budget_editBudget => 'Budget bearbeiten';

  @override
  String get budget_setBudget => 'Neues Budget hinzufügen';

  @override
  String get budget_budgetAmount => 'Budgetbetrag';

  @override
  String budget_previewFor(Object catName) {
    return 'Vorschau für \"$catName\"';
  }

  @override
  String budget_spentAmount(Object amount) {
    return 'Ausgegeben: $amount';
  }

  @override
  String budget_ofAmount(Object amount) {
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
  String calendar_averageDaily(Object amount) {
    return 'Tagesdurchschnitt: $amount';
  }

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
  String insights_perDayBasedOn(Object days) {
    return 'pro Tag · basierend auf $days Tagen diesen Monat';
  }

  @override
  String get insights_incomeVsExpenses => 'Einnahmen vs. Ausgaben';

  @override
  String insights_incomeAmount(Object amount) {
    return 'Einnahmen $amount';
  }

  @override
  String insights_expensesAmount(Object amount) {
    return 'Ausgaben $amount';
  }

  @override
  String insights_percentSaved(Object percent) {
    return '$percent% diesen Monat gespart';
  }

  @override
  String get insights_topSpendingCategories => 'Top Ausgabenkategorien';

  @override
  String insights_percentOfTotal(Object percent) {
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
  String statistics_6MonthOverviewAccount(Object accountName) {
    return '6-Monats-Übersicht · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6-Monats-Übersicht';

  @override
  String statistics_percentOfBudget(Object percent) {
    return '$percent% des Budgets';
  }

  @override
  String get add_transaction_editTransaction => 'Transaktion bearbeiten';

  @override
  String get add_transaction_addTransaction => 'Transaktion eingeben';

  @override
  String get add_transaction_amount => 'Betrag';

  @override
  String add_transaction_conversionPreview(Object accountName, Object amount) {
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
  String more_wishlistSub(num count) {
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
  String more_lentMoneySub(Object count) {
    return '$count ausstehend';
  }

  @override
  String get more_assets => 'Vermögenswerte';

  @override
  String more_assetsSub(num count) {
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
  String more_categoriesSub(num count) {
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
  String get more_settingsSub => 'Thema, Währung & Präferenzen';

  @override
  String get more_sectionTools => 'Finanztools';

  @override
  String get more_sectionAnalytics => 'Analysen & Einblicke';

  @override
  String get more_sectionPreferences => 'Einstellungen & Daten';

  @override
  String home_greeting(Object name) {
    return 'Hallo, $name 👋';
  }

  @override
  String get home_there => 'da';

  @override
  String get home_income => 'Einnahmen';

  @override
  String get home_expenses => 'Ausgaben';

  @override
  String get home_net => 'Netto';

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
  String get wishlist_viewGoal => 'Sparziel anzeigen';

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
  String lended_activeRecords(num count) {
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
  String currency_converter_rateAgeMins(Object minutes) {
    return 'Vor $minutes Min';
  }

  @override
  String currency_converter_rateAgeHours(Object hours) {
    return 'Vor $hours Std';
  }

  @override
  String currency_converter_rateAgeDays(Object days) {
    return 'Vor $days T';
  }

  @override
  String currency_converter_commonConversions(Object fromCurrency) {
    return 'Häufige Umrechnungen von $fromCurrency';
  }

  @override
  String transfer_fromAcc(Object currency) {
    return 'Von ($currency)';
  }

  @override
  String transfer_toAcc(Object currency) {
    return 'Nach ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Wechselkurse nicht geladen — Betrag wird unverändert überwiesen';

  @override
  String get transfer_amount => 'Betrag';

  @override
  String get transfer_noteOptional => 'Notiz (optional)';

  @override
  String get export_from => 'Von';

  @override
  String get export_to => 'Bis';

  @override
  String export_txCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Transaktionen im Zeitraum',
      one: '1 Transaktion im Zeitraum',
    );
    return '$_temp0';
  }

  @override
  String export_saved(Object path) {
    return 'Gespeichert: $path';
  }

  @override
  String get export_complete => 'Export abgeschlossen';

  @override
  String get export_exporting => 'Wird exportiert...';

  @override
  String get export_exportAsExcel => 'Als Excel exportieren';

  @override
  String shared_widgets_deleteConfirm(Object name) {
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
  String get accounts_dontLinkToCard => 'Nicht mit Karte verknüpfen';

  @override
  String get accounts_dontLinkToCardDesc =>
      'Diesen Kontostand manuell verwalten und Kartenverknüpfung verhindern';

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
  String get home_transferAction => 'Überweisen';

  @override
  String get home_converterAction => 'Umrechner';

  @override
  String get home_insightsAction => 'Einblicke';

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
  String get lended_person_editPerson => 'Person bearbeiten';

  @override
  String get lended_person_color => 'Farbe';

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
  String get recurring_recurringType => 'Wiederholungsart';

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
  String backup_runsDailyAt(String time) {
    return 'Läuft täglich um $time';
  }

  @override
  String backup_lastBackup(String time) {
    return 'Letzte Sicherung: $time';
  }

  @override
  String backup_savingTo(String path) {
    return 'Speichern unter: $path';
  }

  @override
  String get backup_changeTime => 'Zeit ändern';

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
  String more_loansSub(num count) {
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
  String loans_durationMonths(num count) {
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
  String get insights_loans => 'Kredite';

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
  String get loans_deletePayment => 'Zahlung löschen';

  @override
  String get loans_confirmDeletePayment =>
      'Möchten Sie diese Zahlung wirklich löschen?';

  @override
  String get split_transactions_title => 'Kategorien aufteilen';

  @override
  String get split_transactions_badge => 'Aufgeteilt';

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
  String get netWorth_quickActions => 'Schnellaktionen';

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
  String get onboarding_addCard => 'Karte hinzufügen';

  @override
  String get onboarding_skipCardDesc =>
      'Sie können diesen Schritt überspringen, wenn Sie jetzt keine Karte hinzufügen möchten.';

  @override
  String get onboarding_cardNameLabel => 'Kartenname (z. B. Visa Platinum)';

  @override
  String get onboarding_debitCard => 'Debitkarte';

  @override
  String get onboarding_creditLimit => 'Kreditlimit';

  @override
  String get onboarding_amountUsed => 'Genutzter Betrag';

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
  String get accounts_excludeCardBalance =>
      'Kartensaldo vom Kontostand ausschließen';

  @override
  String get accounts_excludeCardBalanceDesc =>
      'Das Guthaben dieser Karte wird nicht zum verknüpften Bankkonto hinzugerechnet.';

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
  String get accounts_targetSaved => 'Ziel / Gespart';

  @override
  String transactions_selectedCount(num count) {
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
  String get presets_new => 'Neu';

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
  String get common_paymentDeleted => 'Zahlung gelöscht';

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
  String get certificates_noCertificatesDesc =>
      'Verfolgen Sie Ihre Festgelder, Zinserträge und automatischen Auszahlungen.';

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
  String get categories_loadDefaults => 'Standard-Unterkategorien laden';

  @override
  String categories_defaultsLoaded(int count) {
    return '$count Standard-Unterkategorien geladen';
  }

  @override
  String get categories_defaultsAlreadyLoaded =>
      'Standard-Unterkategorien sind bereits geladen';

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
  String get calendar_transfersDue => 'Fällige Umbuchungen';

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
}
