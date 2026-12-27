import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh')
  ];

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settings_appearance;

  /// No description provided for @settings_theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settings_theme;

  /// No description provided for @settings_system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settings_system;

  /// No description provided for @settings_light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settings_light;

  /// No description provided for @settings_dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settings_dark;

  /// No description provided for @settings_amoledTitle.
  ///
  /// In en, this message translates to:
  /// **'Pure Black (AMOLED)'**
  String get settings_amoledTitle;

  /// No description provided for @settings_amoledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Forces black backgrounds in dark mode'**
  String get settings_amoledSubtitle;

  /// System default option in settings
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settings_systemDefault;

  /// Dynamic Color toggle title
  ///
  /// In en, this message translates to:
  /// **'Dynamic Color'**
  String get settings_dynamicColor;

  /// Dynamic Color toggle subtitle
  ///
  /// In en, this message translates to:
  /// **'Use system wallpaper colors'**
  String get settings_dynamicColorSubtitle;

  /// Accent Color title
  ///
  /// In en, this message translates to:
  /// **'Accent Color'**
  String get settings_accentColor;

  /// No description provided for @settings_appFont.
  ///
  /// In en, this message translates to:
  /// **'App Font'**
  String get settings_appFont;

  /// No description provided for @settings_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settings_currency;

  /// No description provided for @settings_defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get settings_defaultCurrency;

  /// No description provided for @settings_preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settings_preferences;

  /// No description provided for @settings_weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week Starts On'**
  String get settings_weekStartsOn;

  /// No description provided for @settings_monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get settings_monday;

  /// No description provided for @settings_sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get settings_sunday;

  /// No description provided for @settings_hideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide Balance'**
  String get settings_hideBalance;

  /// No description provided for @settings_hideBalanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show ••••• instead of amounts'**
  String get settings_hideBalanceSubtitle;

  /// No description provided for @settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// No description provided for @settings_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settings_profile;

  /// No description provided for @settings_displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get settings_displayName;

  /// No description provided for @settings_notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settings_notSet;

  /// No description provided for @settings_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_about;

  /// No description provided for @settings_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settings_version;

  /// No description provided for @settings_privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settings_privacy;

  /// No description provided for @settings_privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'All data stored locally — 100% offline'**
  String get settings_privacySubtitle;

  /// No description provided for @settings_github.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get settings_github;

  /// No description provided for @settings_githubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View source code'**
  String get settings_githubSubtitle;

  /// No description provided for @settings_developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get settings_developer;

  /// No description provided for @settings_developerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover more projects by Mina Android'**
  String get settings_developerSubtitle;

  /// No description provided for @settings_githubProfile.
  ///
  /// In en, this message translates to:
  /// **'GitHub Profile'**
  String get settings_githubProfile;

  /// No description provided for @settings_developerWebsite.
  ///
  /// In en, this message translates to:
  /// **'Developer Website'**
  String get settings_developerWebsite;

  /// No description provided for @settings_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settings_close;

  /// No description provided for @settings_yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get settings_yourName;

  /// No description provided for @settings_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get settings_cancel;

  /// No description provided for @settings_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settings_save;

  /// No description provided for @recurring_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses ({count})'**
  String recurring_expenses(Object count);

  /// No description provided for @recurring_incomeList.
  ///
  /// In en, this message translates to:
  /// **'Income ({count})'**
  String recurring_incomeList(Object count);

  /// No description provided for @recurring_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurring_monthly;

  /// No description provided for @recurring_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get recurring_weekly;

  /// No description provided for @recurring_noRecurringExpenses.
  ///
  /// In en, this message translates to:
  /// **'No recurring expenses'**
  String get recurring_noRecurringExpenses;

  /// No description provided for @recurring_noRecurringIncome.
  ///
  /// In en, this message translates to:
  /// **'No recurring income'**
  String get recurring_noRecurringIncome;

  /// No description provided for @recurring_tapPlusToAddOne.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one'**
  String get recurring_tapPlusToAddOne;

  /// No description provided for @recurring_fromOngoing.
  ///
  /// In en, this message translates to:
  /// **'From {date} · Ongoing'**
  String recurring_fromOngoing(Object date);

  /// No description provided for @recurring_paidPayments.
  ///
  /// In en, this message translates to:
  /// **'{paid}/{total} paid'**
  String recurring_paidPayments(Object paid, Object total);

  /// No description provided for @recurring_overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue!'**
  String get recurring_overdue;

  /// No description provided for @recurring_dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get recurring_dueToday;

  /// No description provided for @recurring_dueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days}d'**
  String recurring_dueInDays(Object days);

  /// No description provided for @recurring_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get recurring_edit;

  /// No description provided for @recurring_skipBtn.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get recurring_skipBtn;

  /// No description provided for @recurring_nextDate.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurring_nextDate(Object date);

  /// No description provided for @recurring_pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get recurring_pay;

  /// No description provided for @recurring_paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get recurring_paymentHistory;

  /// No description provided for @recurring_notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Enable it in Settings → Apps → Expensy → Notifications.'**
  String get recurring_notificationPermissionDenied;

  /// No description provided for @recurring_remindMeAt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get recurring_remindMeAt;

  /// No description provided for @recurring_editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit Recurring'**
  String get recurring_editRecurring;

  /// No description provided for @recurring_addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add a Recurring Payment'**
  String get recurring_addRecurring;

  /// No description provided for @recurring_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get recurring_name;

  /// No description provided for @recurring_amountPerPayment.
  ///
  /// In en, this message translates to:
  /// **'Amount per payment'**
  String get recurring_amountPerPayment;

  /// No description provided for @recurring_firstDate.
  ///
  /// In en, this message translates to:
  /// **'First: {date}'**
  String recurring_firstDate(Object date);

  /// No description provided for @recurring_lastDate.
  ///
  /// In en, this message translates to:
  /// **'Last: {date}'**
  String recurring_lastDate(Object date);

  /// No description provided for @recurring_noLastPaymentOngoing.
  ///
  /// In en, this message translates to:
  /// **'No last payment (ongoing)'**
  String get recurring_noLastPaymentOngoing;

  /// No description provided for @accounts_refreshExchangeRates.
  ///
  /// In en, this message translates to:
  /// **'Refresh exchange rates'**
  String get accounts_refreshExchangeRates;

  /// No description provided for @accounts_noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get accounts_noAccounts;

  /// No description provided for @accounts_tapPlusToAddYourFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first account'**
  String get accounts_tapPlusToAddYourFirst;

  /// No description provided for @accounts_fetchingExchangeRates.
  ///
  /// In en, this message translates to:
  /// **'Fetching exchange rates…'**
  String get accounts_fetchingExchangeRates;

  /// No description provided for @accounts_exchangeRatesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates unavailable (offline). Balances shown in native currency.'**
  String get accounts_exchangeRatesUnavailable;

  /// No description provided for @accounts_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get accounts_unknown;

  /// No description provided for @accounts_ratesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Rates updated {timeStr} · Tap ↺ to refresh'**
  String accounts_ratesUpdated(Object timeStr);

  /// No description provided for @accounts_goldCaps.
  ///
  /// In en, this message translates to:
  /// **'GOLD'**
  String get accounts_goldCaps;

  /// No description provided for @accounts_balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accounts_balance;

  /// No description provided for @accounts_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get accounts_income;

  /// No description provided for @accounts_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get accounts_expense;

  /// No description provided for @accounts_txs.
  ///
  /// In en, this message translates to:
  /// **'Txs'**
  String get accounts_txs;

  /// No description provided for @accounts_value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get accounts_value;

  /// No description provided for @accounts_karat.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get accounts_karat;

  /// No description provided for @accounts_pure.
  ///
  /// In en, this message translates to:
  /// **'{percentage}% pure'**
  String accounts_pure(Object percentage);

  /// No description provided for @accounts_weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get accounts_weightLabel;

  /// No description provided for @accounts_perGram.
  ///
  /// In en, this message translates to:
  /// **'Per gram'**
  String get accounts_perGram;

  /// No description provided for @accounts_bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accounts_bank;

  /// No description provided for @accounts_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accounts_cash;

  /// No description provided for @accounts_savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accounts_savings;

  /// No description provided for @accounts_creditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get accounts_creditCard;

  /// No description provided for @accounts_eWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get accounts_eWallet;

  /// No description provided for @accounts_gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get accounts_gold;

  /// No description provided for @accounts_editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get accounts_editAccount;

  /// No description provided for @accounts_addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add New Account'**
  String get accounts_addAccount;

  /// No description provided for @accounts_accountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accounts_accountName;

  /// No description provided for @accounts_weightInGrams.
  ///
  /// In en, this message translates to:
  /// **'Weight in grams'**
  String get accounts_weightInGrams;

  /// No description provided for @accounts_initialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get accounts_initialBalance;

  /// No description provided for @accounts_wontCountTowardYourHome.
  ///
  /// In en, this message translates to:
  /// **'Won\'t count toward your home screen total'**
  String get accounts_wontCountTowardYourHome;

  /// No description provided for @accounts_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get accounts_saveChanges;

  /// No description provided for @accounts_fetchingGoldPrice.
  ///
  /// In en, this message translates to:
  /// **'Fetching gold price…'**
  String get accounts_fetchingGoldPrice;

  /// No description provided for @accounts_goldPriceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gold price unavailable — check your connection'**
  String get accounts_goldPriceUnavailable;

  /// No description provided for @lended_person_owesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you'**
  String lended_person_owesYou(Object name);

  /// No description provided for @lended_person_youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {name}'**
  String lended_person_youOwe(Object name);

  /// No description provided for @lended_person_allSettledUp.
  ///
  /// In en, this message translates to:
  /// **'All settled up'**
  String get lended_person_allSettledUp;

  /// No description provided for @lended_person_noRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get lended_person_noRecordsYet;

  /// No description provided for @lended_person_tapPlusToLog.
  ///
  /// In en, this message translates to:
  /// **'Tap + to log money lent or borrowed'**
  String get lended_person_tapPlusToLog;

  /// No description provided for @lended_person_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get lended_person_notesOptional;

  /// No description provided for @lended_person_lent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get lended_person_lent;

  /// No description provided for @lended_person_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get lended_person_borrowed;

  /// No description provided for @lended_person_overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue!'**
  String get lended_person_overdue;

  /// No description provided for @lended_person_due.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String lended_person_due(Object date);

  /// No description provided for @lended_person_reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String lended_person_reminderAt(Object time);

  /// No description provided for @lended_person_notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied. Enable it in Settings → Apps → Expensy → Notifications.'**
  String get lended_person_notificationPermissionDenied;

  /// No description provided for @lended_person_remindMeAtPrompt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get lended_person_remindMeAtPrompt;

  /// No description provided for @lended_person_editRecord.
  ///
  /// In en, this message translates to:
  /// **'Edit Record'**
  String get lended_person_editRecord;

  /// No description provided for @lended_person_addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get lended_person_addRecord;

  /// No description provided for @lended_person_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get lended_person_amount;

  /// No description provided for @lended_person_dueColon.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String lended_person_dueColon(Object date);

  /// No description provided for @lended_person_noDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get lended_person_noDueDate;

  /// No description provided for @lended_person_setDueFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a due date first'**
  String get lended_person_setDueFirst;

  /// No description provided for @lended_person_notifiedOnDue.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified on the due date'**
  String get lended_person_notifiedOnDue;

  /// No description provided for @lended_person_getNotifiedWhenDue.
  ///
  /// In en, this message translates to:
  /// **'Get notified when this is due'**
  String get lended_person_getNotifiedWhenDue;

  /// No description provided for @lended_person_thatTimePassed.
  ///
  /// In en, this message translates to:
  /// **'That time today has already passed — you\'ll be notified shortly instead.'**
  String get lended_person_thatTimePassed;

  /// No description provided for @lended_person_notificationFiresOn.
  ///
  /// In en, this message translates to:
  /// **'Notification fires on {date} at {time}.'**
  String lended_person_notificationFiresOn(Object date, Object time);

  /// No description provided for @lended_person_saveChangesBtn.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get lended_person_saveChangesBtn;

  /// No description provided for @lended_person_addRecordBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get lended_person_addRecordBtn;

  /// No description provided for @transactions_searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions...'**
  String get transactions_searchTransactions;

  /// No description provided for @transactions_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get transactions_all;

  /// No description provided for @transactions_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get transactions_income;

  /// No description provided for @transactions_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get transactions_expenses;

  /// No description provided for @transactions_lent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get transactions_lent;

  /// No description provided for @transactions_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get transactions_borrowed;

  /// No description provided for @transactions_noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get transactions_noTransactions;

  /// No description provided for @transactions_tapPlusToAddOne.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add one'**
  String get transactions_tapPlusToAddOne;

  /// No description provided for @transactions_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get transactions_today;

  /// No description provided for @transactions_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get transactions_yesterday;

  /// No description provided for @transactions_lentTo.
  ///
  /// In en, this message translates to:
  /// **'Lent to {name}'**
  String transactions_lentTo(Object name);

  /// No description provided for @transactions_borrowedFrom.
  ///
  /// In en, this message translates to:
  /// **'Borrowed from {name}'**
  String transactions_borrowedFrom(Object name);

  /// No description provided for @transactions_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get transactions_unknown;

  /// No description provided for @transactions_due.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String transactions_due(Object date);

  /// No description provided for @transactions_unsettled.
  ///
  /// In en, this message translates to:
  /// **'Unsettled'**
  String get transactions_unsettled;

  /// No description provided for @onboarding_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: the file may be corrupted or not an Expensy backup.'**
  String get onboarding_restoreFailed;

  /// No description provided for @onboarding_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboarding_continue;

  /// No description provided for @onboarding_yourPersonalTracker.
  ///
  /// In en, this message translates to:
  /// **'Your personal, 100% offline finance tracker.\nAlready have a backup from another device or a previous install?'**
  String get onboarding_yourPersonalTracker;

  /// No description provided for @onboarding_restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get onboarding_restoring;

  /// No description provided for @onboarding_chooseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Backup File'**
  String get onboarding_chooseBackupFile;

  /// No description provided for @onboarding_letsGetYouSetUp.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you set up'**
  String get onboarding_letsGetYouSetUp;

  /// No description provided for @onboarding_yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onboarding_yourName;

  /// No description provided for @onboarding_accountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get onboarding_accountName;

  /// No description provided for @onboarding_bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get onboarding_bank;

  /// No description provided for @onboarding_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get onboarding_cash;

  /// No description provided for @onboarding_savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get onboarding_savings;

  /// No description provided for @onboarding_wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get onboarding_wallet;

  /// No description provided for @onboarding_startingBalance.
  ///
  /// In en, this message translates to:
  /// **'Starting Balance'**
  String get onboarding_startingBalance;

  /// No description provided for @backup_replaceDataWarning.
  ///
  /// In en, this message translates to:
  /// **'This will replace ALL your current data with the backup.\nA safety snapshot is saved so you can undo this restore.'**
  String get backup_replaceDataWarning;

  /// No description provided for @backup_whatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get backup_whatsIncluded;

  /// No description provided for @backup_backupDescription.
  ///
  /// In en, this message translates to:
  /// **'Every backup includes all of your data — accounts, transactions, recurring payments and their pay/skip history, budgets, wishlist items, lent & borrowed people and records, assets, categories, and app settings.'**
  String get backup_backupDescription;

  /// No description provided for @backup_saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get backup_saving;

  /// No description provided for @backup_saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save Backup'**
  String get backup_saveBackup;

  /// No description provided for @backup_restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get backup_restoring;

  /// No description provided for @backup_restoreBackupBtn.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get backup_restoreBackupBtn;

  /// No description provided for @backup_restoreWarningText.
  ///
  /// In en, this message translates to:
  /// **'Compatible with backups from any app version. Missing fields are filled with safe defaults.'**
  String get backup_restoreWarningText;

  /// No description provided for @backup_included.
  ///
  /// In en, this message translates to:
  /// **'included'**
  String get backup_included;

  /// No description provided for @backup_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get backup_accounts;

  /// No description provided for @backup_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get backup_transactions;

  /// No description provided for @backup_recurringPayments.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payments'**
  String get backup_recurringPayments;

  /// No description provided for @backup_recurringHistory.
  ///
  /// In en, this message translates to:
  /// **'Recurring History'**
  String get backup_recurringHistory;

  /// No description provided for @backup_budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get backup_budgets;

  /// No description provided for @backup_wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get backup_wishlist;

  /// No description provided for @backup_lentPeople.
  ///
  /// In en, this message translates to:
  /// **'Lent/Borrowed — People'**
  String get backup_lentPeople;

  /// No description provided for @backup_lentRecords.
  ///
  /// In en, this message translates to:
  /// **'Lent/Borrowed — Records'**
  String get backup_lentRecords;

  /// No description provided for @backup_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get backup_assets;

  /// No description provided for @backup_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get backup_categories;

  /// No description provided for @backup_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get backup_settings;

  /// No description provided for @backup_backupSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Backup saved successfully:\n{savedPath}'**
  String backup_backupSavedSuccessfully(String savedPath);

  /// No description provided for @backup_backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String backup_backupFailed(String error);

  /// No description provided for @backup_upgradedFrom.
  ///
  /// In en, this message translates to:
  /// **' (upgraded from v{originalVersion} → v{schemaVersion})'**
  String backup_upgradedFrom(String originalVersion, String schemaVersion);

  /// No description provided for @backup_dataRestoredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully!{vLabel}'**
  String backup_dataRestoredSuccessfully(String vLabel);

  /// No description provided for @backup_restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String backup_restoreFailed(String error);

  /// No description provided for @backup_restoreFailedCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: the file may be corrupted or not an Expensy backup.'**
  String get backup_restoreFailedCorrupted;

  /// No description provided for @budget_noBudgetsYet.
  ///
  /// In en, this message translates to:
  /// **'No budgets yet'**
  String get budget_noBudgetsYet;

  /// No description provided for @budget_tapToAddBudget.
  ///
  /// In en, this message translates to:
  /// **'Tap + to set a spending limit per category'**
  String get budget_tapToAddBudget;

  /// No description provided for @budget_budgeted.
  ///
  /// In en, this message translates to:
  /// **'Budgeted'**
  String get budget_budgeted;

  /// No description provided for @budget_leftToSpend.
  ///
  /// In en, this message translates to:
  /// **'Left to Spend'**
  String get budget_leftToSpend;

  /// No description provided for @budget_spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budget_spent;

  /// No description provided for @budget_overLimit.
  ///
  /// In en, this message translates to:
  /// **'Over limit'**
  String get budget_overLimit;

  /// No description provided for @budget_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get budget_unknown;

  /// No description provided for @budget_weeklyLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budget_weeklyLabel;

  /// No description provided for @budget_monthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budget_monthlyLabel;

  /// No description provided for @budget_overAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String budget_overAmount(String amount);

  /// No description provided for @budget_leftAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budget_leftAmount(String amount);

  /// No description provided for @budget_percentUsed.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String budget_percentUsed(String percent);

  /// No description provided for @budget_editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get budget_editBudget;

  /// No description provided for @budget_setBudget.
  ///
  /// In en, this message translates to:
  /// **'Add New Budget'**
  String get budget_setBudget;

  /// No description provided for @budget_budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Budget amount'**
  String get budget_budgetAmount;

  /// No description provided for @budget_previewFor.
  ///
  /// In en, this message translates to:
  /// **'Preview for \"{catName}\"'**
  String budget_previewFor(String catName);

  /// No description provided for @budget_spentAmount.
  ///
  /// In en, this message translates to:
  /// **'Spent: {amount}'**
  String budget_spentAmount(String amount);

  /// No description provided for @budget_ofAmount.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String budget_ofAmount(String amount);

  /// No description provided for @budget_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get budget_saveChanges;

  /// No description provided for @budget_budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget_budget;

  /// No description provided for @budget_rollover.
  ///
  /// In en, this message translates to:
  /// **'Rollover (Envelope)'**
  String get budget_rollover;

  /// No description provided for @budget_rolloverDesc.
  ///
  /// In en, this message translates to:
  /// **'Carry forward unused surplus or deficits to the next period'**
  String get budget_rolloverDesc;

  /// No description provided for @budget_rolloverBadge.
  ///
  /// In en, this message translates to:
  /// **'Rollover'**
  String get budget_rolloverBadge;

  /// No description provided for @budget_base.
  ///
  /// In en, this message translates to:
  /// **'Base: {amount}'**
  String budget_base(Object amount);

  /// No description provided for @budget_rolloverFrom.
  ///
  /// In en, this message translates to:
  /// **'Rollover ({period}): {amount}'**
  String budget_rolloverFrom(Object period, Object amount);

  /// No description provided for @budget_totalAvailable.
  ///
  /// In en, this message translates to:
  /// **'Total Available: {amount}'**
  String budget_totalAvailable(Object amount);

  /// No description provided for @budget_lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get budget_lastWeek;

  /// No description provided for @pacing_dailyBudget.
  ///
  /// In en, this message translates to:
  /// **'Safe-to-Spend'**
  String get pacing_dailyBudget;

  /// No description provided for @pacing_safeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend: {amount}/day ({days} left)'**
  String pacing_safeToSpend(Object amount, Object days);

  /// No description provided for @pacing_caution.
  ///
  /// In en, this message translates to:
  /// **'Pacing fast — limit to {amount}/day'**
  String pacing_caution(Object amount);

  /// No description provided for @pacing_overPaced.
  ///
  /// In en, this message translates to:
  /// **'Pace Alert — slow down to stay in budget'**
  String get pacing_overPaced;

  /// No description provided for @pacing_budgetExhausted.
  ///
  /// In en, this message translates to:
  /// **'Budget reached — no daily allowance left'**
  String get pacing_budgetExhausted;

  /// No description provided for @pacing_onTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get pacing_onTrack;

  /// No description provided for @pacing_fast.
  ///
  /// In en, this message translates to:
  /// **'Pacing fast'**
  String get pacing_fast;

  /// No description provided for @pacing_alert.
  ///
  /// In en, this message translates to:
  /// **'Pace alert'**
  String get pacing_alert;

  /// No description provided for @pacing_daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String pacing_daysLeft(Object days);

  /// No description provided for @pacing_setBudgetPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap to set budget limits →'**
  String get pacing_setBudgetPrompt;

  /// No description provided for @pacing_dailyAvgPace.
  ///
  /// In en, this message translates to:
  /// **'Daily Pace'**
  String get pacing_dailyAvgPace;

  /// No description provided for @pacing_perDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String pacing_perDay(Object amount);

  /// No description provided for @calendar_title.
  ///
  /// In en, this message translates to:
  /// **'Financial Calendar'**
  String get calendar_title;

  /// No description provided for @calendar_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily spending heatmap & due dates'**
  String get calendar_subtitle;

  /// No description provided for @calendar_zeroSpendDays.
  ///
  /// In en, this message translates to:
  /// **'{count} Zero-Spend Days'**
  String calendar_zeroSpendDays(Object count);

  /// No description provided for @calendar_zeroSpendDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Zero-Spend Day! 🎉'**
  String get calendar_zeroSpendDayTitle;

  /// No description provided for @calendar_zeroSpendDayDesc.
  ///
  /// In en, this message translates to:
  /// **'Great job maintaining financial discipline with no expenses today.'**
  String get calendar_zeroSpendDayDesc;

  /// No description provided for @calendar_billsDue.
  ///
  /// In en, this message translates to:
  /// **'Bills & Subscriptions Due'**
  String get calendar_billsDue;

  /// No description provided for @calendar_loansDue.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments Due'**
  String get calendar_loansDue;

  /// No description provided for @calendar_lendedDue.
  ///
  /// In en, this message translates to:
  /// **'Expected Repayments'**
  String get calendar_lendedDue;

  /// No description provided for @calendar_dayTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions ({count})'**
  String calendar_dayTransactions(Object count);

  /// No description provided for @calendar_noActivity.
  ///
  /// In en, this message translates to:
  /// **'No transactions or obligations on this date'**
  String get calendar_noActivity;

  /// No description provided for @calendar_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendar_today;

  /// No description provided for @wrapped_title.
  ///
  /// In en, this message translates to:
  /// **'Expensy Wrapped'**
  String get wrapped_title;

  /// No description provided for @wrapped_bannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {month} Wrapped is ready!'**
  String wrapped_bannerTitle(Object month);

  /// No description provided for @wrapped_bannerSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to explore your monthly financial story'**
  String get wrapped_bannerSub;

  /// No description provided for @wrapped_theBigPicture.
  ///
  /// In en, this message translates to:
  /// **'The Big Picture'**
  String get wrapped_theBigPicture;

  /// No description provided for @wrapped_howMoneyMoved.
  ///
  /// In en, this message translates to:
  /// **'Here is how your money moved in {month}'**
  String wrapped_howMoneyMoved(Object month);

  /// No description provided for @wrapped_totalInflow.
  ///
  /// In en, this message translates to:
  /// **'Total Inflow'**
  String get wrapped_totalInflow;

  /// No description provided for @wrapped_totalOutflow.
  ///
  /// In en, this message translates to:
  /// **'Total Outflow'**
  String get wrapped_totalOutflow;

  /// No description provided for @wrapped_netSavings.
  ///
  /// In en, this message translates to:
  /// **'Net Saved'**
  String get wrapped_netSavings;

  /// No description provided for @wrapped_savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate: {rate}%'**
  String wrapped_savingsRate(Object rate);

  /// No description provided for @wrapped_topCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Where Did It Go?'**
  String get wrapped_topCategoryTitle;

  /// No description provided for @wrapped_topCategorySub.
  ///
  /// In en, this message translates to:
  /// **'Your top spending category was {category}'**
  String wrapped_topCategorySub(Object category);

  /// No description provided for @wrapped_topCategoryShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your total spending'**
  String wrapped_topCategoryShare(Object percent);

  /// No description provided for @wrapped_biggestSplurgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Biggest Splurge'**
  String get wrapped_biggestSplurgeTitle;

  /// No description provided for @wrapped_biggestSplurgeSub.
  ///
  /// In en, this message translates to:
  /// **'Your single largest expense of the month'**
  String get wrapped_biggestSplurgeSub;

  /// No description provided for @wrapped_noSplurge.
  ///
  /// In en, this message translates to:
  /// **'No splurges! You had zero expenses this month.'**
  String get wrapped_noSplurge;

  /// No description provided for @wrapped_heroHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Hero Habit'**
  String get wrapped_heroHabitTitle;

  /// No description provided for @wrapped_zeroSpendAchieved.
  ///
  /// In en, this message translates to:
  /// **'{count} Zero-Spend Days'**
  String wrapped_zeroSpendAchieved(Object count);

  /// No description provided for @wrapped_heroHabitDesc.
  ///
  /// In en, this message translates to:
  /// **'You achieved {count} days with zero expenses. Outstanding financial discipline!'**
  String wrapped_heroHabitDesc(Object count);

  /// No description provided for @wrapped_receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Statement'**
  String get wrapped_receiptTitle;

  /// No description provided for @wrapped_obscureToggle.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts for sharing'**
  String get wrapped_obscureToggle;

  /// No description provided for @wrapped_showToggle.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get wrapped_showToggle;

  /// No description provided for @wrapped_replay.
  ///
  /// In en, this message translates to:
  /// **'Replay Story'**
  String get wrapped_replay;

  /// No description provided for @insights_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get insights_other;

  /// No description provided for @insights_noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get insights_noDataYet;

  /// No description provided for @insights_addSomeTransactions.
  ///
  /// In en, this message translates to:
  /// **'Add some transactions to see insights'**
  String get insights_addSomeTransactions;

  /// No description provided for @insights_thisMonthVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month vs Last Month'**
  String get insights_thisMonthVsLastMonth;

  /// No description provided for @insights_dailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily Average'**
  String get insights_dailyAverage;

  /// No description provided for @insights_perDayBasedOn.
  ///
  /// In en, this message translates to:
  /// **'per day · based on {days} days this month'**
  String insights_perDayBasedOn(String days);

  /// No description provided for @insights_incomeVsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Income vs Expenses'**
  String get insights_incomeVsExpenses;

  /// No description provided for @insights_incomeAmount.
  ///
  /// In en, this message translates to:
  /// **'Income {amount}'**
  String insights_incomeAmount(String amount);

  /// No description provided for @insights_expensesAmount.
  ///
  /// In en, this message translates to:
  /// **'Expenses {amount}'**
  String insights_expensesAmount(String amount);

  /// No description provided for @insights_percentSaved.
  ///
  /// In en, this message translates to:
  /// **'{percent}% saved this month'**
  String insights_percentSaved(String percent);

  /// No description provided for @insights_topSpendingCategories.
  ///
  /// In en, this message translates to:
  /// **'Top Spending Categories'**
  String get insights_topSpendingCategories;

  /// No description provided for @insights_percentOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of total'**
  String insights_percentOfTotal(String percent);

  /// No description provided for @insights_biggestExpenseThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Biggest Expense This Month'**
  String get insights_biggestExpenseThisMonth;

  /// No description provided for @insights_categoryTrends.
  ///
  /// In en, this message translates to:
  /// **'Category Trends (vs Last Month)'**
  String get insights_categoryTrends;

  /// No description provided for @insights_12MonthTrend.
  ///
  /// In en, this message translates to:
  /// **'12-Month Trend'**
  String get insights_12MonthTrend;

  /// No description provided for @insights_incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get insights_incomeLabel;

  /// No description provided for @insights_expensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get insights_expensesLabel;

  /// No description provided for @categories_expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categories_expenseLabel;

  /// No description provided for @categories_incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categories_incomeLabel;

  /// No description provided for @categories_editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categories_editCategory;

  /// No description provided for @categories_addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get categories_addCategory;

  /// No description provided for @categories_categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categories_categoryName;

  /// No description provided for @categories_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get categories_saveChanges;

  /// No description provided for @statistics_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get statistics_other;

  /// No description provided for @statistics_allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get statistics_allAccounts;

  /// No description provided for @statistics_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get statistics_income;

  /// No description provided for @statistics_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get statistics_expenses;

  /// No description provided for @statistics_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get statistics_expense;

  /// No description provided for @statistics_net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get statistics_net;

  /// No description provided for @statistics_6MonthOverviewAccount.
  ///
  /// In en, this message translates to:
  /// **'6-Month Overview · {accountName}'**
  String statistics_6MonthOverviewAccount(String accountName);

  /// No description provided for @statistics_6MonthOverview.
  ///
  /// In en, this message translates to:
  /// **'6-Month Overview'**
  String get statistics_6MonthOverview;

  /// No description provided for @add_transaction_editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get add_transaction_editTransaction;

  /// No description provided for @add_transaction_addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Enter Transaction'**
  String get add_transaction_addTransaction;

  /// No description provided for @add_transaction_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get add_transaction_amount;

  /// No description provided for @add_transaction_conversionPreview.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} will be deducted from {accountName}'**
  String add_transaction_conversionPreview(String amount, String accountName);

  /// No description provided for @add_transaction_accountFallback.
  ///
  /// In en, this message translates to:
  /// **'account'**
  String get add_transaction_accountFallback;

  /// No description provided for @add_transaction_descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get add_transaction_descriptionOptional;

  /// No description provided for @add_transaction_noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get add_transaction_noteOptional;

  /// No description provided for @add_transaction_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get add_transaction_saveChanges;

  /// No description provided for @more_statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get more_statistics;

  /// No description provided for @more_statisticsSub.
  ///
  /// In en, this message translates to:
  /// **'Charts & monthly summary'**
  String get more_statisticsSub;

  /// No description provided for @more_insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get more_insights;

  /// No description provided for @more_insightsSub.
  ///
  /// In en, this message translates to:
  /// **'Trends, averages & category analysis'**
  String get more_insightsSub;

  /// No description provided for @more_currencyConverter.
  ///
  /// In en, this message translates to:
  /// **'Currency Converter'**
  String get more_currencyConverter;

  /// No description provided for @more_currencyConverterSub.
  ///
  /// In en, this message translates to:
  /// **'Convert between currencies instantly'**
  String get more_currencyConverterSub;

  /// No description provided for @more_wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get more_wishlist;

  /// No description provided for @more_wishlistSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String more_wishlistSub(int count);

  /// No description provided for @more_lentMoney.
  ///
  /// In en, this message translates to:
  /// **'Lent Money'**
  String get more_lentMoney;

  /// No description provided for @more_lentMoneySub.
  ///
  /// In en, this message translates to:
  /// **'{count} outstanding'**
  String more_lentMoneySub(int count);

  /// No description provided for @more_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get more_assets;

  /// No description provided for @more_assetsSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String more_assetsSub(int count);

  /// No description provided for @more_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get more_categories;

  /// No description provided for @more_categoriesSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String more_categoriesSub(int count);

  /// No description provided for @more_exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get more_exportTransactions;

  /// No description provided for @more_exportTransactionsSub.
  ///
  /// In en, this message translates to:
  /// **'Save as Excel (.xlsx)'**
  String get more_exportTransactionsSub;

  /// No description provided for @more_backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get more_backupRestore;

  /// No description provided for @more_backupRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'Save or load your data'**
  String get more_backupRestoreSub;

  /// No description provided for @more_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get more_settings;

  /// No description provided for @more_sectionTools.
  ///
  /// In en, this message translates to:
  /// **'Financial Tools'**
  String get more_sectionTools;

  /// No description provided for @more_sectionAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics & Insights'**
  String get more_sectionAnalytics;

  /// No description provided for @more_sectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences & Data'**
  String get more_sectionPreferences;

  /// No description provided for @home_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get home_income;

  /// No description provided for @home_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get home_expenses;

  /// No description provided for @wishlist_noItems.
  ///
  /// In en, this message translates to:
  /// **'No wishlist items'**
  String get wishlist_noItems;

  /// No description provided for @wishlist_noItemsSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add items you\'re saving for'**
  String get wishlist_noItemsSub;

  /// No description provided for @wishlist_editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get wishlist_editItem;

  /// No description provided for @wishlist_addWishlistItem.
  ///
  /// In en, this message translates to:
  /// **'Add Wishlist Item'**
  String get wishlist_addWishlistItem;

  /// No description provided for @wishlist_itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get wishlist_itemName;

  /// No description provided for @wishlist_targetPrice.
  ///
  /// In en, this message translates to:
  /// **'Target Price'**
  String get wishlist_targetPrice;

  /// No description provided for @wishlist_priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get wishlist_priorityLow;

  /// No description provided for @wishlist_priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get wishlist_priorityMedium;

  /// No description provided for @wishlist_priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get wishlist_priorityHigh;

  /// No description provided for @wishlist_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get wishlist_notesOptional;

  /// No description provided for @wishlist_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get wishlist_saveChanges;

  /// No description provided for @wishlist_addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get wishlist_addItem;

  /// No description provided for @wishlist_fundThisItem.
  ///
  /// In en, this message translates to:
  /// **'Fund Item'**
  String get wishlist_fundThisItem;

  /// No description provided for @wishlist_funded.
  ///
  /// In en, this message translates to:
  /// **'{percent}% funded ({saved} / {target})'**
  String wishlist_funded(int percent, String saved, String target);

  /// No description provided for @wishlist_goalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal Achieved — Ready to Buy!'**
  String get wishlist_goalAchieved;

  /// No description provided for @wishlist_buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get wishlist_buyNow;

  /// No description provided for @wishlist_purchaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Wishlist Item'**
  String get wishlist_purchaseTitle;

  /// No description provided for @wishlist_purchasePrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you want to record an expense transaction to deduct this purchase from an account?'**
  String get wishlist_purchasePrompt;

  /// No description provided for @wishlist_recordAndDeduct.
  ///
  /// In en, this message translates to:
  /// **'Record & Deduct'**
  String get wishlist_recordAndDeduct;

  /// No description provided for @wishlist_markPurchasedOnly.
  ///
  /// In en, this message translates to:
  /// **'Mark Purchased Only'**
  String get wishlist_markPurchasedOnly;

  /// No description provided for @wishlist_itemPurchased.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" marked as purchased!'**
  String wishlist_itemPurchased(String name);

  /// No description provided for @savings_linkedWishlist.
  ///
  /// In en, this message translates to:
  /// **'Linked to Wishlist: {item}'**
  String savings_linkedWishlist(String item);

  /// No description provided for @lended_theyOweMe.
  ///
  /// In en, this message translates to:
  /// **'They Owe Me'**
  String get lended_theyOweMe;

  /// No description provided for @lended_iOweThem.
  ///
  /// In en, this message translates to:
  /// **'I Owe Them'**
  String get lended_iOweThem;

  /// No description provided for @lended_net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get lended_net;

  /// No description provided for @lended_noOneYet.
  ///
  /// In en, this message translates to:
  /// **'No one yet'**
  String get lended_noOneYet;

  /// No description provided for @lended_noOneYetSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a person you lend to or borrow from'**
  String get lended_noOneYetSub;

  /// No description provided for @lended_owesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get lended_owesYou;

  /// No description provided for @lended_youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get lended_youOwe;

  /// No description provided for @lended_settledUp.
  ///
  /// In en, this message translates to:
  /// **'Settled up'**
  String get lended_settledUp;

  /// No description provided for @lended_noActiveRecords.
  ///
  /// In en, this message translates to:
  /// **'No active records'**
  String get lended_noActiveRecords;

  /// No description provided for @lended_activeRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active record} other{{count} active records}}'**
  String lended_activeRecords(int count);

  /// No description provided for @lended_editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit Person'**
  String get lended_editPerson;

  /// No description provided for @lended_addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get lended_addPerson;

  /// No description provided for @lended_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get lended_name;

  /// No description provided for @lended_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get lended_notesOptional;

  /// No description provided for @lended_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get lended_saveChanges;

  /// No description provided for @assets_totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get assets_totalAssets;

  /// No description provided for @assets_items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get assets_items;

  /// No description provided for @assets_noAssetsYet.
  ///
  /// In en, this message translates to:
  /// **'No assets yet'**
  String get assets_noAssetsYet;

  /// No description provided for @assets_noAssetsYetSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a product or asset'**
  String get assets_noAssetsYetSub;

  /// No description provided for @assets_editAsset.
  ///
  /// In en, this message translates to:
  /// **'Edit Asset'**
  String get assets_editAsset;

  /// No description provided for @assets_addAsset.
  ///
  /// In en, this message translates to:
  /// **'Add Asset'**
  String get assets_addAsset;

  /// No description provided for @assets_productAssetName.
  ///
  /// In en, this message translates to:
  /// **'Product / Asset Name'**
  String get assets_productAssetName;

  /// No description provided for @assets_value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get assets_value;

  /// No description provided for @assets_notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get assets_notesOptional;

  /// No description provided for @assets_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get assets_saveChanges;

  /// No description provided for @currency_converter_loadingRates.
  ///
  /// In en, this message translates to:
  /// **'Loading exchange rates…'**
  String get currency_converter_loadingRates;

  /// No description provided for @currency_converter_ratesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates unavailable. Connect to the internet and sync.'**
  String get currency_converter_ratesUnavailable;

  /// No description provided for @currency_converter_rateAgeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get currency_converter_rateAgeJustNow;

  /// No description provided for @currency_converter_rateAgeMins.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String currency_converter_rateAgeMins(int minutes);

  /// No description provided for @currency_converter_rateAgeHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String currency_converter_rateAgeHours(int hours);

  /// No description provided for @currency_converter_rateAgeDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String currency_converter_rateAgeDays(int days);

  /// No description provided for @currency_converter_commonConversions.
  ///
  /// In en, this message translates to:
  /// **'Common Conversions from {fromCurrency}'**
  String currency_converter_commonConversions(String fromCurrency);

  /// No description provided for @transfer_fromAcc.
  ///
  /// In en, this message translates to:
  /// **'From ({currency})'**
  String transfer_fromAcc(String currency);

  /// No description provided for @transfer_toAcc.
  ///
  /// In en, this message translates to:
  /// **'To ({currency})'**
  String transfer_toAcc(String currency);

  /// No description provided for @transfer_exchangeRatesNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates not loaded — amount will be transferred as-is'**
  String get transfer_exchangeRatesNotLoaded;

  /// No description provided for @transfer_noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get transfer_noteOptional;

  /// No description provided for @export_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get export_from;

  /// No description provided for @export_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get export_to;

  /// No description provided for @export_txCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction in range} other{{count} transactions in range}}'**
  String export_txCount(int count);

  /// No description provided for @export_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {path}'**
  String export_saved(String path);

  /// No description provided for @export_exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get export_exporting;

  /// No description provided for @export_exportAsExcel.
  ///
  /// In en, this message translates to:
  /// **'Export as Excel'**
  String get export_exportAsExcel;

  /// No description provided for @shared_widgets_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String shared_widgets_deleteConfirm(String name);

  /// No description provided for @shared_widgets_searchByCode.
  ///
  /// In en, this message translates to:
  /// **'Search by code or name...'**
  String get shared_widgets_searchByCode;

  /// No description provided for @accounts_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts_accounts;

  /// No description provided for @accounts_totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get accounts_totalBalance;

  /// No description provided for @accounts_excluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get accounts_excluded;

  /// No description provided for @accounts_goldPriceNotYetLoade.
  ///
  /// In en, this message translates to:
  /// **'Gold price not yet loaded. Wait a moment and try again.'**
  String get accounts_goldPriceNotYetLoade;

  /// No description provided for @accounts_accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accounts_accountType;

  /// No description provided for @accounts_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accounts_currency;

  /// No description provided for @accounts_goldPurityKarat.
  ///
  /// In en, this message translates to:
  /// **'Gold Purity (Karat)'**
  String get accounts_goldPurityKarat;

  /// No description provided for @accounts_weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get accounts_weight;

  /// No description provided for @accounts_excludeFromTotalBala.
  ///
  /// In en, this message translates to:
  /// **'Exclude from Total Balance'**
  String get accounts_excludeFromTotalBala;

  /// No description provided for @accounts_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get accounts_color;

  /// No description provided for @accounts_liveGoldValue.
  ///
  /// In en, this message translates to:
  /// **'Live Gold Value'**
  String get accounts_liveGoldValue;

  /// No description provided for @accounts_enterWeightAboveToSe.
  ///
  /// In en, this message translates to:
  /// **'Enter weight above to see value'**
  String get accounts_enterWeightAboveToSe;

  /// No description provided for @add_transaction_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get add_transaction_expense;

  /// No description provided for @add_transaction_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get add_transaction_income;

  /// No description provided for @add_transaction_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get add_transaction_account;

  /// No description provided for @add_transaction_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get add_transaction_category;

  /// No description provided for @assets_assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assets_assets;

  /// No description provided for @backup_restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup?'**
  String get backup_restoreBackup;

  /// No description provided for @backup_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backup_cancel;

  /// No description provided for @backup_replaceData.
  ///
  /// In en, this message translates to:
  /// **'Replace Data'**
  String get backup_replaceData;

  /// No description provided for @backup_backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backup_backupRestore;

  /// No description provided for @backup_everythingAlways.
  ///
  /// In en, this message translates to:
  /// **'Everything, always'**
  String get backup_everythingAlways;

  /// No description provided for @backup_createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create Backup'**
  String get backup_createBackup;

  /// No description provided for @backup_saveAsJson.
  ///
  /// In en, this message translates to:
  /// **'Save as ZIP Archive'**
  String get backup_saveAsJson;

  /// No description provided for @backup_exportsAllAppDataToA.
  ///
  /// In en, this message translates to:
  /// **'Exports ALL app data to a portable file'**
  String get backup_exportsAllAppDataToA;

  /// No description provided for @backup_restoreBackup_.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get backup_restoreBackup_;

  /// No description provided for @backup_loadFromJson.
  ///
  /// In en, this message translates to:
  /// **'Restore from Backup'**
  String get backup_loadFromJson;

  /// No description provided for @backup_picksABackupFileAndR.
  ///
  /// In en, this message translates to:
  /// **'Picks a backup file and restores it'**
  String get backup_picksABackupFileAndR;

  /// No description provided for @backup_thisOverwritesAllCur.
  ///
  /// In en, this message translates to:
  /// **'This overwrites ALL current data.'**
  String get backup_thisOverwritesAllCur;

  /// No description provided for @budget_budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budget_budgets;

  /// No description provided for @budget_empty.
  ///
  /// In en, this message translates to:
  /// **'·'**
  String get budget_empty;

  /// No description provided for @budget_overBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budget_overBudget;

  /// No description provided for @budget_thisCategoryAlreadyH.
  ///
  /// In en, this message translates to:
  /// **'This category already has a budget. Tap it to edit.'**
  String get budget_thisCategoryAlreadyH;

  /// No description provided for @budget_period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get budget_period;

  /// No description provided for @budget_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budget_monthly;

  /// No description provided for @budget_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budget_weekly;

  /// No description provided for @budget_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get budget_category;

  /// No description provided for @categories_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories_categories;

  /// No description provided for @categories_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categories_expense;

  /// No description provided for @categories_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categories_income;

  /// No description provided for @categories_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categories_color;

  /// No description provided for @categories_icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categories_icon;

  /// No description provided for @categories_autoBasedOnName.
  ///
  /// In en, this message translates to:
  /// **'Auto (based on name)'**
  String get categories_autoBasedOnName;

  /// No description provided for @categories_expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories'**
  String get categories_expenseCategories;

  /// No description provided for @categories_incomeCategories.
  ///
  /// In en, this message translates to:
  /// **'Income Categories'**
  String get categories_incomeCategories;

  /// No description provided for @currency_converter_currencyConverter.
  ///
  /// In en, this message translates to:
  /// **'Currency Converter'**
  String get currency_converter_currencyConverter;

  /// No description provided for @currency_converter_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get currency_converter_amount;

  /// No description provided for @currency_converter_convertedTo.
  ///
  /// In en, this message translates to:
  /// **'Converted to'**
  String get currency_converter_convertedTo;

  /// No description provided for @export_exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get export_exportTransactions;

  /// No description provided for @export_dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get export_dateRange;

  /// No description provided for @export_formatExcelXlsx.
  ///
  /// In en, this message translates to:
  /// **'Format: Excel (.xlsx)'**
  String get export_formatExcelXlsx;

  /// No description provided for @export_exportAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF Report'**
  String get export_exportAsPdf;

  /// No description provided for @export_formatPdf.
  ///
  /// In en, this message translates to:
  /// **'Format: PDF Financial Report (.pdf)'**
  String get export_formatPdf;

  /// No description provided for @export_pdfGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF...'**
  String get export_pdfGenerating;

  /// No description provided for @export_pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Report'**
  String get export_pdfTitle;

  /// No description provided for @export_pdfSummary.
  ///
  /// In en, this message translates to:
  /// **'Executive Summary'**
  String get export_pdfSummary;

  /// No description provided for @export_pdfInflow.
  ///
  /// In en, this message translates to:
  /// **'Total Inflow'**
  String get export_pdfInflow;

  /// No description provided for @export_pdfOutflow.
  ///
  /// In en, this message translates to:
  /// **'Total Outflow'**
  String get export_pdfOutflow;

  /// No description provided for @export_pdfNet.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get export_pdfNet;

  /// No description provided for @export_pdfSavingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get export_pdfSavingsRate;

  /// No description provided for @export_pdfCategoryBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Category Breakdown'**
  String get export_pdfCategoryBreakdown;

  /// No description provided for @export_pdfTransactions.
  ///
  /// In en, this message translates to:
  /// **'Itemized Transactions'**
  String get export_pdfTransactions;

  /// No description provided for @export_pdfNetWorthBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Assets & Liabilities'**
  String get export_pdfNetWorthBreakdown;

  /// No description provided for @export_pdfShare.
  ///
  /// In en, this message translates to:
  /// **'Share Report'**
  String get export_pdfShare;

  /// No description provided for @export_pdfPrint.
  ///
  /// In en, this message translates to:
  /// **'Print / Preview'**
  String get export_pdfPrint;

  /// No description provided for @export_pdfGeneratedBy.
  ///
  /// In en, this message translates to:
  /// **'Generated by Expensy • Private & Offline'**
  String get export_pdfGeneratedBy;

  /// No description provided for @home_totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get home_totalBalance;

  /// No description provided for @home_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get home_accounts;

  /// No description provided for @home_recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get home_recentTransactions;

  /// No description provided for @home_noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get home_noTransactionsYet;

  /// No description provided for @home_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get home_add;

  /// No description provided for @home_goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get home_goodMorning;

  /// No description provided for @home_goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get home_goodAfternoon;

  /// No description provided for @home_goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get home_goodEvening;

  /// No description provided for @home_converterAction.
  ///
  /// In en, this message translates to:
  /// **'Converter'**
  String get home_converterAction;

  /// No description provided for @home_calendarAction.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get home_calendarAction;

  /// No description provided for @home_forecastAction.
  ///
  /// In en, this message translates to:
  /// **'Forecast'**
  String get home_forecastAction;

  /// No description provided for @home_manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get home_manage;

  /// No description provided for @home_seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get home_seeAll;

  /// No description provided for @home_addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get home_addAccount;

  /// No description provided for @home_cards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get home_cards;

  /// No description provided for @home_addCard.
  ///
  /// In en, this message translates to:
  /// **'Add Card'**
  String get home_addCard;

  /// No description provided for @home_monthlyOverview.
  ///
  /// In en, this message translates to:
  /// **'Monthly Overview'**
  String get home_monthlyOverview;

  /// No description provided for @home_savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get home_savingsRate;

  /// No description provided for @insights_insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights_insights;

  /// No description provided for @lended_person_deletePerson.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get lended_person_deletePerson;

  /// No description provided for @lended_person_saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get lended_person_saveChanges;

  /// No description provided for @lended_person_settled.
  ///
  /// In en, this message translates to:
  /// **'SETTLED'**
  String get lended_person_settled;

  /// No description provided for @lended_person_settle.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get lended_person_settle;

  /// No description provided for @lended_person_setADueDateFirstToEn.
  ///
  /// In en, this message translates to:
  /// **'Set a due date first to enable reminders.'**
  String get lended_person_setADueDateFirstToEn;

  /// No description provided for @lended_person_iLent.
  ///
  /// In en, this message translates to:
  /// **'I Lent'**
  String get lended_person_iLent;

  /// No description provided for @lended_person_iBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I Borrowed'**
  String get lended_person_iBorrowed;

  /// No description provided for @lended_person_accountOptional.
  ///
  /// In en, this message translates to:
  /// **'Account (optional)'**
  String get lended_person_accountOptional;

  /// No description provided for @lended_person_dueDateReminder.
  ///
  /// In en, this message translates to:
  /// **'Due Date Reminder'**
  String get lended_person_dueDateReminder;

  /// No description provided for @lended_person_remindMeAt.
  ///
  /// In en, this message translates to:
  /// **'Remind me at'**
  String get lended_person_remindMeAt;

  /// No description provided for @lended_person_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get lended_person_active;

  /// No description provided for @lended_person_settled_.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get lended_person_settled_;

  /// No description provided for @lended_lentMoney.
  ///
  /// In en, this message translates to:
  /// **'Lent Money'**
  String get lended_lentMoney;

  /// No description provided for @lended_overdue.
  ///
  /// In en, this message translates to:
  /// **'OVERDUE'**
  String get lended_overdue;

  /// No description provided for @lended_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get lended_color;

  /// No description provided for @more_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more_more;

  /// No description provided for @onboarding_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboarding_back;

  /// No description provided for @onboarding_welcomeToExpensy.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Expensy!'**
  String get onboarding_welcomeToExpensy;

  /// No description provided for @onboarding_restoreABackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a Backup'**
  String get onboarding_restoreABackup;

  /// No description provided for @onboarding_loadAPreviouslySaved.
  ///
  /// In en, this message translates to:
  /// **'Load a previously saved Expensy backup file'**
  String get onboarding_loadAPreviouslySaved;

  /// No description provided for @onboarding_or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get onboarding_or;

  /// No description provided for @onboarding_startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start Fresh'**
  String get onboarding_startFresh;

  /// No description provided for @onboarding_firstWhatShouldWeCal.
  ///
  /// In en, this message translates to:
  /// **'First, what should we call you?'**
  String get onboarding_firstWhatShouldWeCal;

  /// No description provided for @onboarding_defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get onboarding_defaultCurrency;

  /// No description provided for @onboarding_thisWillBeUsedAcross.
  ///
  /// In en, this message translates to:
  /// **'This will be used across the app.\\nYou can change it later in Settings.'**
  String get onboarding_thisWillBeUsedAcross;

  /// No description provided for @onboarding_searchAllCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Search all currencies'**
  String get onboarding_searchAllCurrencies;

  /// No description provided for @onboarding_yourFirstAccount.
  ///
  /// In en, this message translates to:
  /// **'Your First Account'**
  String get onboarding_yourFirstAccount;

  /// No description provided for @onboarding_setUpYourMainAccount.
  ///
  /// In en, this message translates to:
  /// **'Set up your main account to start tracking.'**
  String get onboarding_setUpYourMainAccount;

  /// No description provided for @onboarding_accountType.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get onboarding_accountType;

  /// No description provided for @onboarding_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get onboarding_currency;

  /// No description provided for @onboarding_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get onboarding_color;

  /// No description provided for @recurring_recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurring_recurring;

  /// No description provided for @recurring_income.
  ///
  /// In en, this message translates to:
  /// **'INCOME'**
  String get recurring_income;

  /// No description provided for @recurring_2D.
  ///
  /// In en, this message translates to:
  /// **'−2d'**
  String get recurring_2D;

  /// No description provided for @recurring_skipNextPayment.
  ///
  /// In en, this message translates to:
  /// **'Skip Next Payment?'**
  String get recurring_skipNextPayment;

  /// No description provided for @recurring_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recurring_cancel;

  /// No description provided for @recurring_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get recurring_skip;

  /// No description provided for @recurring_noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get recurring_noHistoryYet;

  /// No description provided for @recurring_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get recurring_expense;

  /// No description provided for @recurring_income_.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get recurring_income_;

  /// No description provided for @recurring_every.
  ///
  /// In en, this message translates to:
  /// **'Every '**
  String get recurring_every;

  /// No description provided for @recurring_days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get recurring_days;

  /// No description provided for @recurring_weeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get recurring_weeks;

  /// No description provided for @recurring_months.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get recurring_months;

  /// No description provided for @recurring_years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get recurring_years;

  /// No description provided for @recurring_payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get recurring_payments;

  /// No description provided for @recurring_totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get recurring_totalCost;

  /// No description provided for @recurring_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get recurring_account;

  /// No description provided for @recurring_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recurring_category;

  /// No description provided for @recurring_paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminder'**
  String get recurring_paymentReminder;

  /// No description provided for @recurring_notificationWillFire.
  ///
  /// In en, this message translates to:
  /// **'Notification will fire on the next due date at this time.'**
  String get recurring_notificationWillFire;

  /// No description provided for @recurring_remind2DaysBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind 2 days before'**
  String get recurring_remind2DaysBefore;

  /// No description provided for @statistics_statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics_statistics;

  /// No description provided for @statistics_expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by Category'**
  String get statistics_expensesByCategory;

  /// No description provided for @transactions_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions_transactions;

  /// No description provided for @transactions_settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get transactions_settled;

  /// No description provided for @transfer_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer_transfer;

  /// No description provided for @transfer_from.
  ///
  /// In en, this message translates to:
  /// **'FROM'**
  String get transfer_from;

  /// No description provided for @transfer_to.
  ///
  /// In en, this message translates to:
  /// **'TO'**
  String get transfer_to;

  /// No description provided for @transfer_enterAnAmountToSeeTh.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount to see the conversion'**
  String get transfer_enterAnAmountToSeeTh;

  /// No description provided for @wishlist_wishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlist_wishlist;

  /// No description provided for @wishlist_priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get wishlist_priority;

  /// No description provided for @shared_widgets_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get shared_widgets_delete;

  /// No description provided for @shared_widgets_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get shared_widgets_cancel;

  /// No description provided for @shared_widgets_delete_.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shared_widgets_delete_;

  /// No description provided for @shared_widgets_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get shared_widgets_none;

  /// No description provided for @shared_widgets_selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get shared_widgets_selectCurrency;

  /// No description provided for @main_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get main_home;

  /// No description provided for @main_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get main_transactions;

  /// No description provided for @main_recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get main_recurring;

  /// No description provided for @main_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get main_accounts;

  /// No description provided for @main_budgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get main_budgets;

  /// No description provided for @main_more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get main_more;

  /// No description provided for @onboarding_chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get onboarding_chooseLanguage;

  /// No description provided for @error_required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get error_required;

  /// No description provided for @recurring_subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions ({count})'**
  String recurring_subscriptions(Object count);

  /// No description provided for @recurring_installments.
  ///
  /// In en, this message translates to:
  /// **'Installments ({count})'**
  String recurring_installments(Object count);

  /// No description provided for @recurring_subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get recurring_subscription;

  /// No description provided for @recurring_installment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get recurring_installment;

  /// No description provided for @recurring_installmentsRequireEndDate.
  ///
  /// In en, this message translates to:
  /// **'Installments must have a final payment date.'**
  String get recurring_installmentsRequireEndDate;

  /// No description provided for @backup_importFromOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Import from Other Apps'**
  String get backup_importFromOtherApps;

  /// No description provided for @backup_importDescription.
  ///
  /// In en, this message translates to:
  /// **'Import data from supported apps'**
  String get backup_importDescription;

  /// No description provided for @backup_importFromGreenStash.
  ///
  /// In en, this message translates to:
  /// **'Import from GreenStash (.json)'**
  String get backup_importFromGreenStash;

  /// No description provided for @backup_automaticBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic Backup'**
  String get backup_automaticBackup;

  /// No description provided for @backup_dailyAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Daily Auto Backup'**
  String get backup_dailyAutoBackup;

  /// No description provided for @backup_changeFolder.
  ///
  /// In en, this message translates to:
  /// **'Change Folder'**
  String get backup_changeFolder;

  /// No description provided for @budget_budgetsAndGoals.
  ///
  /// In en, this message translates to:
  /// **'Budgets & Goals'**
  String get budget_budgetsAndGoals;

  /// No description provided for @onboarding_restoreGreenStash.
  ///
  /// In en, this message translates to:
  /// **'Restore from GreenStash (.json)'**
  String get onboarding_restoreGreenStash;

  /// No description provided for @savings_goalNotFound.
  ///
  /// In en, this message translates to:
  /// **'Goal not found'**
  String get savings_goalNotFound;

  /// No description provided for @savings_savedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get savings_savedSoFar;

  /// No description provided for @savings_target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get savings_target;

  /// No description provided for @savings_targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target Date: {date}'**
  String savings_targetDate(String date);

  /// No description provided for @savings_contribute.
  ///
  /// In en, this message translates to:
  /// **'Contribute'**
  String get savings_contribute;

  /// No description provided for @savings_withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get savings_withdraw;

  /// No description provided for @savings_noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts available. Please add an account first.'**
  String get savings_noAccounts;

  /// No description provided for @settings_budgetAlerts.
  ///
  /// In en, this message translates to:
  /// **'Budget Alerts'**
  String get settings_budgetAlerts;

  /// No description provided for @settings_budgetAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Notify when a budget or goal is reached'**
  String get settings_budgetAlertsSub;

  /// No description provided for @settings_dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Reminder'**
  String get settings_dailyReminder;

  /// No description provided for @settings_dailyReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Remind to log transactions daily'**
  String get settings_dailyReminderSub;

  /// No description provided for @settings_reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get settings_reminderTime;

  /// No description provided for @settings_hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get settings_hapticFeedback;

  /// No description provided for @settings_hapticFeedbackSub.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on interactions'**
  String get settings_hapticFeedbackSub;

  /// No description provided for @savings_saveGoal.
  ///
  /// In en, this message translates to:
  /// **'Save Goal'**
  String get savings_saveGoal;

  /// No description provided for @more_loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get more_loans;

  /// No description provided for @more_loansSub.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active loan} other{{count} active loans}}'**
  String more_loansSub(int count);

  /// No description provided for @loans_title.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans_title;

  /// No description provided for @loans_addLoan.
  ///
  /// In en, this message translates to:
  /// **'Add Loan'**
  String get loans_addLoan;

  /// No description provided for @loans_editLoan.
  ///
  /// In en, this message translates to:
  /// **'Edit Loan'**
  String get loans_editLoan;

  /// No description provided for @loans_loanName.
  ///
  /// In en, this message translates to:
  /// **'Loan Name'**
  String get loans_loanName;

  /// No description provided for @loans_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get loans_amount;

  /// No description provided for @loans_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get loans_startDate;

  /// No description provided for @loans_endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get loans_endDate;

  /// No description provided for @loans_interestRateOptional.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate (Optional)'**
  String get loans_interestRateOptional;

  /// No description provided for @loans_account.
  ///
  /// In en, this message translates to:
  /// **'Linked Account'**
  String get loans_account;

  /// No description provided for @loans_monthlyPayment.
  ///
  /// In en, this message translates to:
  /// **'Monthly Payment'**
  String get loans_monthlyPayment;

  /// No description provided for @loans_totalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total Payable'**
  String get loans_totalPayable;

  /// No description provided for @loans_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get loans_remaining;

  /// No description provided for @loans_paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get loans_paid;

  /// No description provided for @loans_logPayment.
  ///
  /// In en, this message translates to:
  /// **'Log Payment'**
  String get loans_logPayment;

  /// No description provided for @loans_paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payment Reminder'**
  String get loans_paymentReminder;

  /// No description provided for @loans_reminderDay.
  ///
  /// In en, this message translates to:
  /// **'Reminder Day'**
  String get loans_reminderDay;

  /// No description provided for @loans_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get loans_notes;

  /// No description provided for @loans_saveLoan.
  ///
  /// In en, this message translates to:
  /// **'Save Loan'**
  String get loans_saveLoan;

  /// No description provided for @loans_deleteLoan.
  ///
  /// In en, this message translates to:
  /// **'Delete Loan'**
  String get loans_deleteLoan;

  /// No description provided for @loans_settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get loans_settled;

  /// No description provided for @loans_durationMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String loans_durationMonths(int count);

  /// No description provided for @loans_paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get loans_paymentHistory;

  /// No description provided for @loans_noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments logged yet'**
  String get loans_noPayments;

  /// No description provided for @loans_outstandingDebt.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Debt'**
  String get loans_outstandingDebt;

  /// No description provided for @loans_monthlyObligation.
  ///
  /// In en, this message translates to:
  /// **'Monthly Obligation'**
  String get loans_monthlyObligation;

  /// No description provided for @backup_loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get backup_loans;

  /// No description provided for @backup_loanPayments.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments'**
  String get backup_loanPayments;

  /// No description provided for @more_yearlyAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Yearly Analysis'**
  String get more_yearlyAnalysis;

  /// No description provided for @more_yearlyAnalysisSub.
  ///
  /// In en, this message translates to:
  /// **'Month-by-month cash flow forecast'**
  String get more_yearlyAnalysisSub;

  /// No description provided for @yearly_title.
  ///
  /// In en, this message translates to:
  /// **'Yearly Analysis'**
  String get yearly_title;

  /// No description provided for @yearly_recurringExp.
  ///
  /// In en, this message translates to:
  /// **'Recurring Expenses'**
  String get yearly_recurringExp;

  /// No description provided for @yearly_recurringInc.
  ///
  /// In en, this message translates to:
  /// **'Recurring Income'**
  String get yearly_recurringInc;

  /// No description provided for @yearly_loans.
  ///
  /// In en, this message translates to:
  /// **'Loan Payments'**
  String get yearly_loans;

  /// No description provided for @yearly_borrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed Due'**
  String get yearly_borrowed;

  /// No description provided for @yearly_lentDue.
  ///
  /// In en, this message translates to:
  /// **'Lent Due Back'**
  String get yearly_lentDue;

  /// No description provided for @yearly_inflow.
  ///
  /// In en, this message translates to:
  /// **'Inflows'**
  String get yearly_inflow;

  /// No description provided for @yearly_outflow.
  ///
  /// In en, this message translates to:
  /// **'Outflows'**
  String get yearly_outflow;

  /// No description provided for @yearly_netFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Flow'**
  String get yearly_netFlow;

  /// No description provided for @yearly_totalInflow.
  ///
  /// In en, this message translates to:
  /// **'Total Inflow'**
  String get yearly_totalInflow;

  /// No description provided for @yearly_totalOutflow.
  ///
  /// In en, this message translates to:
  /// **'Total Outflow'**
  String get yearly_totalOutflow;

  /// No description provided for @yearly_netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow'**
  String get yearly_netCashFlow;

  /// No description provided for @yearly_noData.
  ///
  /// In en, this message translates to:
  /// **'No projected activity yet'**
  String get yearly_noData;

  /// No description provided for @yearly_noDataSub.
  ///
  /// In en, this message translates to:
  /// **'Add recurring payments, loans, or lent money with due dates to see a forecast'**
  String get yearly_noDataSub;

  /// No description provided for @budget_addBudget.
  ///
  /// In en, this message translates to:
  /// **'Add Budget'**
  String get budget_addBudget;

  /// No description provided for @budget_addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add Savings Goal'**
  String get budget_addGoal;

  /// No description provided for @add_transaction_possibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate'**
  String get add_transaction_possibleDuplicate;

  /// No description provided for @add_transaction_goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get add_transaction_goBack;

  /// No description provided for @add_transaction_saveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get add_transaction_saveAnyway;

  /// No description provided for @loans_confirmDeleteLoan.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this loan and all its payments?'**
  String get loans_confirmDeleteLoan;

  /// No description provided for @loans_confirmDeletePayment.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this payment record?'**
  String get loans_confirmDeletePayment;

  /// No description provided for @split_transactions_title.
  ///
  /// In en, this message translates to:
  /// **'Split Categories'**
  String get split_transactions_title;

  /// No description provided for @split_transactions_addSplit.
  ///
  /// In en, this message translates to:
  /// **'Add Split'**
  String get split_transactions_addSplit;

  /// No description provided for @split_transactions_removeSplit.
  ///
  /// In en, this message translates to:
  /// **'Remove Split'**
  String get split_transactions_removeSplit;

  /// No description provided for @split_transactions_allocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated'**
  String get split_transactions_allocated;

  /// No description provided for @split_transactions_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get split_transactions_remaining;

  /// No description provided for @split_transactions_fillRemaining.
  ///
  /// In en, this message translates to:
  /// **'Fill Remaining'**
  String get split_transactions_fillRemaining;

  /// No description provided for @split_transactions_breakdown.
  ///
  /// In en, this message translates to:
  /// **'Split Breakdown'**
  String get split_transactions_breakdown;

  /// No description provided for @split_transactions_mismatchError.
  ///
  /// In en, this message translates to:
  /// **'Split amounts must equal the total amount.'**
  String get split_transactions_mismatchError;

  /// No description provided for @netWorth_title.
  ///
  /// In en, this message translates to:
  /// **'Net Worth'**
  String get netWorth_title;

  /// No description provided for @netWorth_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Track total assets, liabilities & wealth over time'**
  String get netWorth_subtitle;

  /// No description provided for @netWorth_current.
  ///
  /// In en, this message translates to:
  /// **'Current Net Worth'**
  String get netWorth_current;

  /// No description provided for @netWorth_trend.
  ///
  /// In en, this message translates to:
  /// **'Net Worth Trend'**
  String get netWorth_trend;

  /// No description provided for @netWorth_totalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get netWorth_totalAssets;

  /// No description provided for @netWorth_totalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get netWorth_totalLiabilities;

  /// No description provided for @netWorth_liquidCash.
  ///
  /// In en, this message translates to:
  /// **'Cash & Bank Accounts'**
  String get netWorth_liquidCash;

  /// No description provided for @netWorth_goldValuation.
  ///
  /// In en, this message translates to:
  /// **'Physical Gold'**
  String get netWorth_goldValuation;

  /// No description provided for @netWorth_fixedAssets.
  ///
  /// In en, this message translates to:
  /// **'Property & Investments'**
  String get netWorth_fixedAssets;

  /// No description provided for @netWorth_moneyLent.
  ///
  /// In en, this message translates to:
  /// **'Money Lent (Receivables)'**
  String get netWorth_moneyLent;

  /// No description provided for @netWorth_creditDebt.
  ///
  /// In en, this message translates to:
  /// **'Credit Cards & Overdraft'**
  String get netWorth_creditDebt;

  /// No description provided for @netWorth_loanDebt.
  ///
  /// In en, this message translates to:
  /// **'Loans Payable'**
  String get netWorth_loanDebt;

  /// No description provided for @netWorth_moneyBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Money Borrowed (Payables)'**
  String get netWorth_moneyBorrowed;

  /// No description provided for @netWorth_assetBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Assets Breakdown'**
  String get netWorth_assetBreakdown;

  /// No description provided for @netWorth_liabilityBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Liabilities Breakdown'**
  String get netWorth_liabilityBreakdown;

  /// No description provided for @netWorth_noHistory.
  ///
  /// In en, this message translates to:
  /// **'Net worth history will build up automatically over time as daily snapshots are recorded.'**
  String get netWorth_noHistory;

  /// No description provided for @netWorth_debtRatio.
  ///
  /// In en, this message translates to:
  /// **'Debt Ratio'**
  String get netWorth_debtRatio;

  /// No description provided for @netWorth_history.
  ///
  /// In en, this message translates to:
  /// **'Snapshot History'**
  String get netWorth_history;

  /// No description provided for @creditCard_utilization.
  ///
  /// In en, this message translates to:
  /// **'Credit Utilization'**
  String get creditCard_utilization;

  /// No description provided for @creditCard_availableCredit.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get creditCard_availableCredit;

  /// No description provided for @creditCard_limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get creditCard_limit;

  /// No description provided for @creditCard_statementBalance.
  ///
  /// In en, this message translates to:
  /// **'Statement Balance'**
  String get creditCard_statementBalance;

  /// No description provided for @creditCard_unbilledBalance.
  ///
  /// In en, this message translates to:
  /// **'Unbilled'**
  String get creditCard_unbilledBalance;

  /// No description provided for @creditCard_payBill.
  ///
  /// In en, this message translates to:
  /// **'Pay Card Bill'**
  String get creditCard_payBill;

  /// No description provided for @creditCard_allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up! No balance due'**
  String get creditCard_allCaughtUp;

  /// No description provided for @creditCard_payBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay Credit Card Bill'**
  String get creditCard_payBillTitle;

  /// No description provided for @creditCard_payFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Pay From Account'**
  String get creditCard_payFromAccount;

  /// No description provided for @creditCard_paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Payment Amount'**
  String get creditCard_paymentAmount;

  /// No description provided for @creditCard_fullStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement Balance'**
  String get creditCard_fullStatement;

  /// No description provided for @creditCard_fullBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get creditCard_fullBalance;

  /// No description provided for @creditCard_minPayment.
  ///
  /// In en, this message translates to:
  /// **'Minimum Payment'**
  String get creditCard_minPayment;

  /// No description provided for @creditCard_customAmount.
  ///
  /// In en, this message translates to:
  /// **'Custom Amount'**
  String get creditCard_customAmount;

  /// No description provided for @creditCard_paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} towards {cardName}'**
  String creditCard_paymentSuccess(String amount, String cardName);

  /// No description provided for @creditCard_insufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Amount exceeds available balance'**
  String get creditCard_insufficientFunds;

  /// No description provided for @creditCard_invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid payment amount'**
  String get creditCard_invalidAmount;

  /// No description provided for @onboarding_skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboarding_skipForNow;

  /// No description provided for @accounts_cardHolderOptional.
  ///
  /// In en, this message translates to:
  /// **'Card Holder Name (Optional)'**
  String get accounts_cardHolderOptional;

  /// No description provided for @accounts_last4Digits.
  ///
  /// In en, this message translates to:
  /// **'Last 4 Digits'**
  String get accounts_last4Digits;

  /// No description provided for @accounts_expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date (MM/YY)'**
  String get accounts_expiryDate;

  /// No description provided for @accounts_creditLimitOptional.
  ///
  /// In en, this message translates to:
  /// **'Credit Limit (Optional)'**
  String get accounts_creditLimitOptional;

  /// No description provided for @accounts_minPaymentOptional.
  ///
  /// In en, this message translates to:
  /// **'Min. Payment (Optional)'**
  String get accounts_minPaymentOptional;

  /// No description provided for @accounts_statementDayOptional.
  ///
  /// In en, this message translates to:
  /// **'Statement Day (Optional)'**
  String get accounts_statementDayOptional;

  /// No description provided for @accounts_statementDayExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. 20'**
  String get accounts_statementDayExample;

  /// No description provided for @accounts_dueDayOptional.
  ///
  /// In en, this message translates to:
  /// **'Due Day (Optional)'**
  String get accounts_dueDayOptional;

  /// No description provided for @accounts_dueDayExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10'**
  String get accounts_dueDayExample;

  /// No description provided for @accounts_linkedAccountOptional.
  ///
  /// In en, this message translates to:
  /// **'Linked Bank Account (Optional)'**
  String get accounts_linkedAccountOptional;

  /// No description provided for @accounts_cardHolderHeader.
  ///
  /// In en, this message translates to:
  /// **'CARD HOLDER'**
  String get accounts_cardHolderHeader;

  /// No description provided for @accounts_expHeader.
  ///
  /// In en, this message translates to:
  /// **'EXP'**
  String get accounts_expHeader;

  /// No description provided for @accounts_notifyOnDueDate.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified on the due date'**
  String get accounts_notifyOnDueDate;

  /// No description provided for @accounts_notifyWhenDue.
  ///
  /// In en, this message translates to:
  /// **'Get notified when payment is due'**
  String get accounts_notifyWhenDue;

  /// No description provided for @accounts_remind2DaysBeforeDesc.
  ///
  /// In en, this message translates to:
  /// **'Get an advance heads-up 2 days before due date'**
  String get accounts_remind2DaysBeforeDesc;

  /// No description provided for @transactions_selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String transactions_selectedCount(int count);

  /// No description provided for @transactions_changeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change Category'**
  String get transactions_changeCategory;

  /// No description provided for @transactions_deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete Selected'**
  String get transactions_deleteSelected;

  /// No description provided for @transactions_advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced Filters'**
  String get transactions_advancedFilters;

  /// No description provided for @transactions_clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get transactions_clearAll;

  /// No description provided for @transactions_amountRange.
  ///
  /// In en, this message translates to:
  /// **'Amount Range'**
  String get transactions_amountRange;

  /// No description provided for @transactions_minAmount.
  ///
  /// In en, this message translates to:
  /// **'Min Amount'**
  String get transactions_minAmount;

  /// No description provided for @transactions_maxAmount.
  ///
  /// In en, this message translates to:
  /// **'Max Amount'**
  String get transactions_maxAmount;

  /// No description provided for @transactions_applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get transactions_applyFilters;

  /// No description provided for @presets_presetName.
  ///
  /// In en, this message translates to:
  /// **'Preset Name (e.g. Morning Coffee)'**
  String get presets_presetName;

  /// No description provided for @presets_defaultAmount.
  ///
  /// In en, this message translates to:
  /// **'Default Amount'**
  String get presets_defaultAmount;

  /// No description provided for @savings_goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal Name'**
  String get savings_goalName;

  /// No description provided for @savings_goalNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. New Car, Vacation'**
  String get savings_goalNameHint;

  /// No description provided for @savings_targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target Amount'**
  String get savings_targetAmount;

  /// No description provided for @savings_targetDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Target Date (Optional)'**
  String get savings_targetDateOptional;

  /// No description provided for @savings_selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get savings_selectDate;

  /// No description provided for @savings_amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get savings_amountRequired;

  /// No description provided for @savings_noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get savings_noteOptional;

  /// No description provided for @loans_skipInstallment.
  ///
  /// In en, this message translates to:
  /// **'Skip the next loan installment?'**
  String get loans_skipInstallment;

  /// No description provided for @recurring_confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this recurring payment?'**
  String get recurring_confirmDelete;

  /// No description provided for @export_formatExcelOption.
  ///
  /// In en, this message translates to:
  /// **'Excel (.xlsx)'**
  String get export_formatExcelOption;

  /// No description provided for @export_formatPdfOption.
  ///
  /// In en, this message translates to:
  /// **'PDF Report'**
  String get export_formatPdfOption;

  /// No description provided for @export_pdfNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions recorded within this date range.'**
  String get export_pdfNoTransactions;

  /// No description provided for @savings_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savings_saved;

  /// No description provided for @export_pdfDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get export_pdfDate;

  /// No description provided for @export_pdfDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get export_pdfDescription;

  /// No description provided for @accounts_noCardsYet.
  ///
  /// In en, this message translates to:
  /// **'No Cards'**
  String get accounts_noCardsYet;

  /// No description provided for @accounts_tapToAddCard.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first card'**
  String get accounts_tapToAddCard;

  /// No description provided for @savings_noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No Savings Goals'**
  String get savings_noGoalsYet;

  /// No description provided for @savings_tapToAddGoal.
  ///
  /// In en, this message translates to:
  /// **'Tap + to set a new goal'**
  String get savings_tapToAddGoal;

  /// No description provided for @netWorth_recordSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Record Snapshot'**
  String get netWorth_recordSnapshot;

  /// No description provided for @netWorth_snapshotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Snapshot recorded'**
  String get netWorth_snapshotRecorded;

  /// No description provided for @savings_noContributionsYet.
  ///
  /// In en, this message translates to:
  /// **'No contributions yet'**
  String get savings_noContributionsYet;

  /// No description provided for @creditCard_closesStatementBillingCycle.
  ///
  /// In en, this message translates to:
  /// **'Closes current statement billing cycle'**
  String get creditCard_closesStatementBillingCycle;

  /// No description provided for @creditCard_clearsTotalDebt.
  ///
  /// In en, this message translates to:
  /// **'Clears total card debt in full'**
  String get creditCard_clearsTotalDebt;

  /// No description provided for @creditCard_requiredMinPayment.
  ///
  /// In en, this message translates to:
  /// **'Required minimum payment'**
  String get creditCard_requiredMinPayment;

  /// No description provided for @creditCard_specifyCustomAmount.
  ///
  /// In en, this message translates to:
  /// **'Specify custom payment amount'**
  String get creditCard_specifyCustomAmount;

  /// No description provided for @common_itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String common_itemDeleted(String name);

  /// No description provided for @common_accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get common_accountDeleted;

  /// No description provided for @common_cardDeleted.
  ///
  /// In en, this message translates to:
  /// **'Card deleted'**
  String get common_cardDeleted;

  /// No description provided for @common_transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get common_transactionDeleted;

  /// No description provided for @common_recordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Record deleted'**
  String get common_recordDeleted;

  /// No description provided for @loans_skippedInstallment.
  ///
  /// In en, this message translates to:
  /// **'Skipped loan installment'**
  String get loans_skippedInstallment;

  /// No description provided for @loans_loggedPayment.
  ///
  /// In en, this message translates to:
  /// **'Logged payment of {amount}'**
  String loans_loggedPayment(String amount);

  /// No description provided for @loans_notificationsPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Notifications permission required'**
  String get loans_notificationsPermissionRequired;

  /// No description provided for @creditCard_selectFundingAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select a funding account'**
  String get creditCard_selectFundingAccount;

  /// No description provided for @presets_presetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Preset updated'**
  String get presets_presetUpdated;

  /// No description provided for @presets_presetAdded.
  ///
  /// In en, this message translates to:
  /// **'Preset added'**
  String get presets_presetAdded;

  /// No description provided for @presets_presetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Preset deleted'**
  String get presets_presetDeleted;

  /// No description provided for @transactions_deletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 item} other{Deleted {count} items}}'**
  String transactions_deletedCount(int count);

  /// No description provided for @split_atLeastTwoCategories.
  ///
  /// In en, this message translates to:
  /// **'At least 2 categories required for split.'**
  String get split_atLeastTwoCategories;

  /// No description provided for @split_categoryAndAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Each split item must have a category and amount > 0.'**
  String get split_categoryAndAmountRequired;

  /// No description provided for @presets_addQuickPresets.
  ///
  /// In en, this message translates to:
  /// **'Add 1-Tap Quick Presets'**
  String get presets_addQuickPresets;

  /// No description provided for @presets_quickPresetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Log frequent coffees, commute, or meals with one tap'**
  String get presets_quickPresetsDesc;

  /// No description provided for @presets_loggedPreset.
  ///
  /// In en, this message translates to:
  /// **'Logged {title} ({amount})'**
  String presets_loggedPreset(String title, String amount);

  /// No description provided for @presets_createPreset.
  ///
  /// In en, this message translates to:
  /// **'Create Preset'**
  String get presets_createPreset;

  /// No description provided for @presets_editQuickPreset.
  ///
  /// In en, this message translates to:
  /// **'Edit Quick Preset'**
  String get presets_editQuickPreset;

  /// No description provided for @presets_newQuickPreset.
  ///
  /// In en, this message translates to:
  /// **'New Quick Preset'**
  String get presets_newQuickPreset;

  /// No description provided for @savings_addContribution.
  ///
  /// In en, this message translates to:
  /// **'Add Contribution'**
  String get savings_addContribution;

  /// No description provided for @savings_withdrawFromGoal.
  ///
  /// In en, this message translates to:
  /// **'Withdraw from Goal'**
  String get savings_withdrawFromGoal;

  /// No description provided for @savings_contribution.
  ///
  /// In en, this message translates to:
  /// **'Contribution'**
  String get savings_contribution;

  /// No description provided for @savings_withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get savings_withdrawal;

  /// No description provided for @savings_unknownAccount.
  ///
  /// In en, this message translates to:
  /// **'Unknown Account'**
  String get savings_unknownAccount;

  /// No description provided for @savings_fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get savings_fromAccount;

  /// No description provided for @savings_toAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get savings_toAccount;

  /// No description provided for @presets_quickLog.
  ///
  /// In en, this message translates to:
  /// **'Quick Log'**
  String get presets_quickLog;

  /// No description provided for @accounts_dueOnDay.
  ///
  /// In en, this message translates to:
  /// **'Due on {day}'**
  String accounts_dueOnDay(int day);

  /// No description provided for @accounts_cannotDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Cannot Delete Account'**
  String get accounts_cannotDeleteAccount;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @certificates_title.
  ///
  /// In en, this message translates to:
  /// **'Time Deposits & Certificates'**
  String get certificates_title;

  /// No description provided for @certificates_addCertificate.
  ///
  /// In en, this message translates to:
  /// **'Add Certificate'**
  String get certificates_addCertificate;

  /// No description provided for @certificates_editCertificate.
  ///
  /// In en, this message translates to:
  /// **'Edit Certificate'**
  String get certificates_editCertificate;

  /// No description provided for @certificates_noCertificates.
  ///
  /// In en, this message translates to:
  /// **'No Certificates Yet'**
  String get certificates_noCertificates;

  /// No description provided for @certificates_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get certificates_active;

  /// No description provided for @certificates_matured.
  ///
  /// In en, this message translates to:
  /// **'Matured'**
  String get certificates_matured;

  /// No description provided for @certificates_amount.
  ///
  /// In en, this message translates to:
  /// **'Principal Amount'**
  String get certificates_amount;

  /// No description provided for @certificates_collectionType.
  ///
  /// In en, this message translates to:
  /// **'Interest Collection'**
  String get certificates_collectionType;

  /// No description provided for @certificates_collectedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Collected So Far'**
  String get certificates_collectedSoFar;

  /// No description provided for @certificates_expectedTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Expected Return'**
  String get certificates_expectedTotal;

  /// No description provided for @certificates_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get certificates_startDate;

  /// No description provided for @certificates_endDate.
  ///
  /// In en, this message translates to:
  /// **'Maturity Date'**
  String get certificates_endDate;

  /// No description provided for @certificates_redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem Certificate'**
  String get certificates_redeem;

  /// No description provided for @certificates_redeemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to redeem \"{name}\"? The principal of {amount} will be returned to your bank account.'**
  String certificates_redeemConfirm(String name, String amount);

  /// No description provided for @certificates_redeemedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Certificate redeemed and principal returned successfully.'**
  String get certificates_redeemedSuccess;

  /// No description provided for @certificates_name.
  ///
  /// In en, this message translates to:
  /// **'Certificate Name'**
  String get certificates_name;

  /// No description provided for @certificates_interestRate.
  ///
  /// In en, this message translates to:
  /// **'Annual Interest Rate (%)'**
  String get certificates_interestRate;

  /// No description provided for @certificates_linkedBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Bank Account'**
  String get certificates_linkedBankAccount;

  /// No description provided for @certificates_periodicYield.
  ///
  /// In en, this message translates to:
  /// **'Periodic Interest Return'**
  String get certificates_periodicYield;

  /// No description provided for @certificates_paymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Payout Reminder Notification'**
  String get certificates_paymentReminder;

  /// No description provided for @certificates_reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get certificates_reminderTime;

  /// No description provided for @certificates_reminder2DaysBefore.
  ///
  /// In en, this message translates to:
  /// **'Reminder 2 days before'**
  String get certificates_reminder2DaysBefore;

  /// No description provided for @certificates_deleteCertificate.
  ///
  /// In en, this message translates to:
  /// **'Delete Certificate'**
  String get certificates_deleteCertificate;

  /// No description provided for @certificates_confirmDeleteCertificate.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this certificate? All associated deposit and interest transactions will be removed and money returned to your account.'**
  String get certificates_confirmDeleteCertificate;

  /// No description provided for @certificates_deleted.
  ///
  /// In en, this message translates to:
  /// **'Certificate deleted'**
  String get certificates_deleted;

  /// No description provided for @onboarding_stayOnTopOfFinances.
  ///
  /// In en, this message translates to:
  /// **'Stay on Top of Your Finances'**
  String get onboarding_stayOnTopOfFinances;

  /// No description provided for @onboarding_stayOnTopOfFinancesDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable timely reminders so you never miss a payment, overdue bill, or budget threshold.'**
  String get onboarding_stayOnTopOfFinancesDesc;

  /// No description provided for @onboarding_featureBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill & Due Date Reminders'**
  String get onboarding_featureBillTitle;

  /// No description provided for @onboarding_featureBillDesc.
  ///
  /// In en, this message translates to:
  /// **'Get alerted before credit card statement dates and loan installments are due.'**
  String get onboarding_featureBillDesc;

  /// No description provided for @onboarding_featureBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Tracking Alerts'**
  String get onboarding_featureBudgetTitle;

  /// No description provided for @onboarding_featureBudgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive alerts when you reach 80% or 100% of your category spending limit.'**
  String get onboarding_featureBudgetDesc;

  /// No description provided for @onboarding_featureRecurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring Subscriptions'**
  String get onboarding_featureRecurringTitle;

  /// No description provided for @onboarding_featureRecurringDesc.
  ///
  /// In en, this message translates to:
  /// **'Stay informed before recurring bills and memberships auto-renew.'**
  String get onboarding_featureRecurringDesc;

  /// No description provided for @onboarding_allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get onboarding_allowNotifications;

  /// No description provided for @onboarding_maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get onboarding_maybeLater;

  /// No description provided for @categories_subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get categories_subcategories;

  /// No description provided for @categories_addSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Add Subcategory'**
  String get categories_addSubcategory;

  /// No description provided for @categories_parentCategory.
  ///
  /// In en, this message translates to:
  /// **'Parent Category'**
  String get categories_parentCategory;

  /// No description provided for @categories_noneRoot.
  ///
  /// In en, this message translates to:
  /// **'None (Top-Level Category)'**
  String get categories_noneRoot;

  /// No description provided for @categories_ignoredBadge.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get categories_ignoredBadge;

  /// No description provided for @categories_excludeFromTotals.
  ///
  /// In en, this message translates to:
  /// **'Exclude from totals'**
  String get categories_excludeFromTotals;

  /// No description provided for @categories_excludeFromTotalsSub.
  ///
  /// In en, this message translates to:
  /// **'Hide from budgets and daily spending totals'**
  String get categories_excludeFromTotalsSub;

  /// No description provided for @statistics_byCategory.
  ///
  /// In en, this message translates to:
  /// **'By Category'**
  String get statistics_byCategory;

  /// No description provided for @statistics_bySubcategory.
  ///
  /// In en, this message translates to:
  /// **'By Subcategory'**
  String get statistics_bySubcategory;

  /// No description provided for @backup_importFromTrackWallet.
  ///
  /// In en, this message translates to:
  /// **'Import from TrackWallet (.csv)'**
  String get backup_importFromTrackWallet;

  /// No description provided for @backup_importedTransactions.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} transactions successfully!'**
  String backup_importedTransactions(int count);

  /// No description provided for @onboarding_restoreTrackWallet.
  ///
  /// In en, this message translates to:
  /// **'Import from TrackWallet (.csv)'**
  String get onboarding_restoreTrackWallet;

  /// No description provided for @transfer_categoryLocked.
  ///
  /// In en, this message translates to:
  /// **'Transfer (Default & Only Category)'**
  String get transfer_categoryLocked;

  /// No description provided for @loans_noLoans.
  ///
  /// In en, this message translates to:
  /// **'No loans tracked yet'**
  String get loans_noLoans;

  /// No description provided for @loans_noLoansSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to track mortgages, personal loans, or installments'**
  String get loans_noLoansSub;

  /// No description provided for @certificates_noCertificatesSub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to track bank certificates and fixed deposits'**
  String get certificates_noCertificatesSub;

  /// No description provided for @common_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get common_undo;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get common_required;

  /// No description provided for @common_invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get common_invalid;

  /// No description provided for @common_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get common_none;

  /// No description provided for @common_enabledAt.
  ///
  /// In en, this message translates to:
  /// **'Enabled ({time})'**
  String common_enabledAt(String time);

  /// No description provided for @common_disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get common_disabled;

  /// No description provided for @freq_daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freq_daily;

  /// No description provided for @freq_yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get freq_yearly;

  /// No description provided for @recurring_transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers ({count})'**
  String recurring_transfers(Object count);

  /// No description provided for @recurring_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get recurring_transfer;

  /// No description provided for @recurring_transferCaps.
  ///
  /// In en, this message translates to:
  /// **'TRANSFER'**
  String get recurring_transferCaps;

  /// No description provided for @recurring_noRecurringTransfers.
  ///
  /// In en, this message translates to:
  /// **'No recurring transfers'**
  String get recurring_noRecurringTransfers;

  /// No description provided for @recurring_subtitleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} subscriptions & recurring'**
  String recurring_subtitleCount(int count);

  /// No description provided for @recurring_perWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} / week'**
  String recurring_perWeek(String amount);

  /// No description provided for @recurring_perMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get recurring_perMonth;

  /// No description provided for @recurring_fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get recurring_fromAccount;

  /// No description provided for @recurring_toAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get recurring_toAccount;

  /// No description provided for @recurring_targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target Amount ({currency})'**
  String recurring_targetAmount(String currency);

  /// No description provided for @recurring_autoPayAt.
  ///
  /// In en, this message translates to:
  /// **'Auto Pay at'**
  String get recurring_autoPayAt;

  /// No description provided for @recurring_autoPayOnDueDate.
  ///
  /// In en, this message translates to:
  /// **'Auto pay on Due date'**
  String get recurring_autoPayOnDueDate;

  /// No description provided for @recurring_autoPayEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'Automatically recorded on due date'**
  String get recurring_autoPayEnabledSub;

  /// No description provided for @recurring_autoPayDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Automatically record this payment when due'**
  String get recurring_autoPayDisabledSub;

  /// No description provided for @recurring_autoPayTime.
  ///
  /// In en, this message translates to:
  /// **'Auto pay time'**
  String get recurring_autoPayTime;

  /// No description provided for @recurring_reminderEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified on the due date'**
  String get recurring_reminderEnabledSub;

  /// No description provided for @recurring_reminderDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Get notified when a payment is due'**
  String get recurring_reminderDisabledSub;

  /// No description provided for @recurring_earlyReminderEnabledSub.
  ///
  /// In en, this message translates to:
  /// **'Extra heads-up 2 days early at the same time'**
  String get recurring_earlyReminderEnabledSub;

  /// No description provided for @recurring_earlyReminderDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Also get notified 2 days before the due date'**
  String get recurring_earlyReminderDisabledSub;

  /// No description provided for @recurring_addRecurringBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Recurring'**
  String get recurring_addRecurringBtn;

  /// No description provided for @recurring_paymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Payment Details'**
  String get recurring_paymentDetails;

  /// No description provided for @recurring_linkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked Account'**
  String get recurring_linkedAccount;

  /// No description provided for @recurring_deletedAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleted Account'**
  String get recurring_deletedAccount;

  /// No description provided for @recurring_frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get recurring_frequency;

  /// No description provided for @recurring_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get recurring_type;

  /// No description provided for @recurring_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get recurring_startDate;

  /// No description provided for @recurring_nextDueDate.
  ///
  /// In en, this message translates to:
  /// **'Next Due Date'**
  String get recurring_nextDueDate;

  /// No description provided for @recurring_autoPay.
  ///
  /// In en, this message translates to:
  /// **'Auto Pay'**
  String get recurring_autoPay;

  /// No description provided for @recurring_reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get recurring_reminder;

  /// No description provided for @recurring_endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get recurring_endDate;

  /// No description provided for @recurring_totalValue.
  ///
  /// In en, this message translates to:
  /// **'Total Value'**
  String get recurring_totalValue;

  /// No description provided for @recurring_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get recurring_notes;

  /// No description provided for @recurring_upcomingPayments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Payments'**
  String get recurring_upcomingPayments;

  /// No description provided for @recurring_remainingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String recurring_remainingCount(int count);

  /// No description provided for @recurring_allInstallmentsCompleted.
  ///
  /// In en, this message translates to:
  /// **'All installments completed'**
  String get recurring_allInstallmentsCompleted;

  /// No description provided for @recurring_installmentOf.
  ///
  /// In en, this message translates to:
  /// **'#{num} of {total}'**
  String recurring_installmentOf(int num, int total);

  /// No description provided for @recurring_paymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment Paid'**
  String get recurring_paymentPaid;

  /// No description provided for @recurring_paymentSkipped.
  ///
  /// In en, this message translates to:
  /// **'Payment Skipped'**
  String get recurring_paymentSkipped;

  /// No description provided for @presets_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get presets_transfer;

  /// No description provided for @presets_selectDifferentAccounts.
  ///
  /// In en, this message translates to:
  /// **'Please select different source and destination accounts.'**
  String get presets_selectDifferentAccounts;

  /// No description provided for @presets_targetAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Target Amount in {currency} (Optional)'**
  String presets_targetAmountOptional(String currency);

  /// No description provided for @transactions_transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transactions_transfers;

  /// No description provided for @transactions_selectedItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item selected} other{{count} items selected}}'**
  String transactions_selectedItemsCount(int count);

  /// No description provided for @transactions_entriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String transactions_entriesCount(int count);

  /// No description provided for @transactions_clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get transactions_clearSelection;

  /// No description provided for @transactions_transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Transaction'**
  String get transactions_transferTitle;

  /// No description provided for @transactions_transferBody.
  ///
  /// In en, this message translates to:
  /// **'This transaction is part of an account transfer. Individual legs cannot be modified directly to preserve balance integrity. Would you like to delete this transfer?'**
  String get transactions_transferBody;

  /// No description provided for @transactions_deleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'Delete Transfer'**
  String get transactions_deleteTransfer;

  /// No description provided for @transactions_transferDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transfer deleted'**
  String get transactions_transferDeleted;

  /// No description provided for @transactions_certTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate Transaction'**
  String get transactions_certTitle;

  /// No description provided for @transactions_certBody.
  ///
  /// In en, this message translates to:
  /// **'This transaction is linked to a time deposit / certificate. To keep principal and yield ledgers in sync, manage it from the Certificates screen.'**
  String get transactions_certBody;

  /// No description provided for @transactions_viewCertificate.
  ///
  /// In en, this message translates to:
  /// **'View Certificate'**
  String get transactions_viewCertificate;

  /// No description provided for @transactions_openCertificates.
  ///
  /// In en, this message translates to:
  /// **'Open Certificates'**
  String get transactions_openCertificates;

  /// No description provided for @transactions_loanFallback.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get transactions_loanFallback;

  /// No description provided for @transactions_loanPayment.
  ///
  /// In en, this message translates to:
  /// **'Loan Payment'**
  String get transactions_loanPayment;

  /// No description provided for @transactions_goalContribution.
  ///
  /// In en, this message translates to:
  /// **'Goal Contribution'**
  String get transactions_goalContribution;

  /// No description provided for @transactions_goalWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Goal Withdrawal'**
  String get transactions_goalWithdrawal;

  /// No description provided for @calendar_repayment.
  ///
  /// In en, this message translates to:
  /// **'Repayment'**
  String get calendar_repayment;

  /// No description provided for @accounts_subtitleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String accounts_subtitleCount(int count);

  /// No description provided for @accounts_tabAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts_tabAccounts;

  /// No description provided for @accounts_tabCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get accounts_tabCards;

  /// No description provided for @accounts_addCardBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Card'**
  String get accounts_addCardBtn;

  /// No description provided for @accounts_addNewCardBtn.
  ///
  /// In en, this message translates to:
  /// **'Add New Card'**
  String get accounts_addNewCardBtn;

  /// No description provided for @accounts_editCard.
  ///
  /// In en, this message translates to:
  /// **'Edit Card'**
  String get accounts_editCard;

  /// No description provided for @accounts_cardNameHint.
  ///
  /// In en, this message translates to:
  /// **'Card Name (e.g. Visa Platinum)'**
  String get accounts_cardNameHint;

  /// No description provided for @accounts_debitCard.
  ///
  /// In en, this message translates to:
  /// **'Debit Card'**
  String get accounts_debitCard;

  /// No description provided for @accounts_prepaidCard.
  ///
  /// In en, this message translates to:
  /// **'Prepaid Card'**
  String get accounts_prepaidCard;

  /// No description provided for @accounts_pinToWidget.
  ///
  /// In en, this message translates to:
  /// **'Pin to Widget'**
  String get accounts_pinToWidget;

  /// No description provided for @accounts_unpinFromWidget.
  ///
  /// In en, this message translates to:
  /// **'Unpin from Widget'**
  String get accounts_unpinFromWidget;

  /// No description provided for @accounts_maxPinnedWarning.
  ///
  /// In en, this message translates to:
  /// **'You cannot pin more than 3 accounts'**
  String get accounts_maxPinnedWarning;

  /// No description provided for @accounts_selectLinkedBank.
  ///
  /// In en, this message translates to:
  /// **'Please select a linked bank account for this debit card.'**
  String get accounts_selectLinkedBank;

  /// No description provided for @accounts_debitSharesBalance.
  ///
  /// In en, this message translates to:
  /// **'Debit cards share balance with their linked bank account.'**
  String get accounts_debitSharesBalance;

  /// No description provided for @accounts_linkedBankRequired.
  ///
  /// In en, this message translates to:
  /// **'Linked Bank Account (Required)'**
  String get accounts_linkedBankRequired;

  /// No description provided for @accounts_amountCurrentlyOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount Currently Owed'**
  String get accounts_amountCurrentlyOwed;

  /// No description provided for @accounts_initialAmountOwed.
  ///
  /// In en, this message translates to:
  /// **'Initial Amount Owed'**
  String get accounts_initialAmountOwed;

  /// No description provided for @accounts_cardDebtHint.
  ///
  /// In en, this message translates to:
  /// **'Enter amount currently owed on this card (saved as debt)'**
  String get accounts_cardDebtHint;

  /// No description provided for @accounts_nextCycleCloses.
  ///
  /// In en, this message translates to:
  /// **'Next cycle closes around day {day}'**
  String accounts_nextCycleCloses(int day);

  /// No description provided for @accounts_spotPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Spot price ({karat}k gold/g)'**
  String accounts_spotPriceLabel(int karat);

  /// No description provided for @accounts_weightTimesPurity.
  ///
  /// In en, this message translates to:
  /// **'Weight × purity'**
  String get accounts_weightTimesPurity;

  /// No description provided for @accounts_blockDeleteRecurring.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} active recurring payments. Please reassign or delete them first.'**
  String accounts_blockDeleteRecurring(int count);

  /// No description provided for @accounts_blockDeleteLoans.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} active loans. Please reassign or delete them first.'**
  String accounts_blockDeleteLoans(int count);

  /// No description provided for @accounts_blockDeleteCertificates.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} active certificates. Please redeem or delete them first.'**
  String accounts_blockDeleteCertificates(int count);

  /// No description provided for @accounts_blockDeleteLended.
  ///
  /// In en, this message translates to:
  /// **'Account has {count} unsettled lend/borrow records. Please settle them first.'**
  String accounts_blockDeleteLended(int count);

  /// No description provided for @accounts_blockDeleteSavings.
  ///
  /// In en, this message translates to:
  /// **'Account is referenced by {count} savings contributions. Please reassign or delete them first.'**
  String accounts_blockDeleteSavings(int count);

  /// No description provided for @accounts_blockDeletePresets.
  ///
  /// In en, this message translates to:
  /// **'Account is used by {count} transaction presets. Please reassign or delete them first.'**
  String accounts_blockDeletePresets(int count);

  /// No description provided for @accounts_blockDeleteCards.
  ///
  /// In en, this message translates to:
  /// **'Account is linked to {count} cards. Please unlink or delete them first.'**
  String accounts_blockDeleteCards(int count);

  /// No description provided for @add_transaction_selectAccountOrCard.
  ///
  /// In en, this message translates to:
  /// **'Please select an account or card.'**
  String get add_transaction_selectAccountOrCard;

  /// No description provided for @add_transaction_balanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get add_transaction_balanced;

  /// No description provided for @add_transaction_similarExists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{A similar transaction already exists:} other{{count} similar transactions already exist:}}'**
  String add_transaction_similarExists(int count);

  /// No description provided for @budget_goalsCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{budgets} budgets · {goals} goals'**
  String budget_goalsCountSubtitle(int budgets, int goals);

  /// No description provided for @budget_savingsGoalsCaps.
  ///
  /// In en, this message translates to:
  /// **'SAVINGS GOALS'**
  String get budget_savingsGoalsCaps;

  /// No description provided for @budget_percentSaved.
  ///
  /// In en, this message translates to:
  /// **'{percent}% saved'**
  String budget_percentSaved(String percent);

  /// No description provided for @budget_ofTarget.
  ///
  /// In en, this message translates to:
  /// **'of {amount} target'**
  String budget_ofTarget(String amount);

  /// No description provided for @budget_goalsTab.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get budget_goalsTab;

  /// No description provided for @budget_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get budget_completed;

  /// No description provided for @savings_newGoal.
  ///
  /// In en, this message translates to:
  /// **'New Savings Goal'**
  String get savings_newGoal;

  /// No description provided for @savings_editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit Savings Goal'**
  String get savings_editGoal;

  /// No description provided for @certificates_activePrincipal.
  ///
  /// In en, this message translates to:
  /// **'Active Principal'**
  String get certificates_activePrincipal;

  /// No description provided for @certificates_activeCount.
  ///
  /// In en, this message translates to:
  /// **'Active Count'**
  String get certificates_activeCount;

  /// No description provided for @certificates_linkedBank.
  ///
  /// In en, this message translates to:
  /// **'Linked: {name}'**
  String certificates_linkedBank(String name);

  /// No description provided for @certificates_yieldSummary.
  ///
  /// In en, this message translates to:
  /// **'Yield: {amount} ({type})'**
  String certificates_yieldSummary(String amount, String type);

  /// No description provided for @certificates_maturesOn.
  ///
  /// In en, this message translates to:
  /// **'Matures: {date}'**
  String certificates_maturesOn(String date);

  /// No description provided for @certificates_settledCaps.
  ///
  /// In en, this message translates to:
  /// **'SETTLED'**
  String get certificates_settledCaps;

  /// No description provided for @certificates_activeCaps.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get certificates_activeCaps;

  /// No description provided for @certificates_annualRate.
  ///
  /// In en, this message translates to:
  /// **'Annual Rate'**
  String get certificates_annualRate;

  /// No description provided for @certificates_periodicYieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Periodic Yield'**
  String get certificates_periodicYieldLabel;

  /// No description provided for @certificates_maturedAndSettled.
  ///
  /// In en, this message translates to:
  /// **'Certificate Matured & Settled'**
  String get certificates_maturedAndSettled;

  /// No description provided for @certificates_payoutOverride.
  ///
  /// In en, this message translates to:
  /// **'Payout (override)'**
  String get certificates_payoutOverride;

  /// No description provided for @certificates_dayRange.
  ///
  /// In en, this message translates to:
  /// **'Day (1-31)'**
  String get certificates_dayRange;

  /// No description provided for @certificates_noBankAccounts.
  ///
  /// In en, this message translates to:
  /// **'No Bank Accounts available. Please create a bank account to receive payouts.'**
  String get certificates_noBankAccounts;

  /// No description provided for @certificates_selectLinkedBank.
  ///
  /// In en, this message translates to:
  /// **'Please select a linked Bank Account.'**
  String get certificates_selectLinkedBank;

  /// No description provided for @creditCard_noFundingAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank or cash accounts available to fund payment.'**
  String get creditCard_noFundingAccounts;

  /// No description provided for @creditCard_processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get creditCard_processing;

  /// No description provided for @creditCard_payAmountBtn.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String creditCard_payAmountBtn(String amount);

  /// No description provided for @insights_loanPaymentsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Debt / Loan Payments This Month'**
  String get insights_loanPaymentsThisMonth;

  /// No description provided for @insights_spendingForecast.
  ///
  /// In en, this message translates to:
  /// **'Spending Forecast'**
  String get insights_spendingForecast;

  /// No description provided for @insights_forecastPrefix.
  ///
  /// In en, this message translates to:
  /// **'At this rate, you\'ll spend '**
  String get insights_forecastPrefix;

  /// No description provided for @insights_forecastSuffix.
  ///
  /// In en, this message translates to:
  /// **' by the end of {month} — {days} days left.'**
  String insights_forecastSuffix(String month, int days);

  /// No description provided for @insights_forecastDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Projection based on spending so far, doesn\'t include upcoming recurring bills.'**
  String get insights_forecastDisclaimer;

  /// No description provided for @insights_forecastAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Based on the first {days} days — accuracy improves as the month goes on.'**
  String insights_forecastAccuracy(int days);

  /// No description provided for @insights_projAmount.
  ///
  /// In en, this message translates to:
  /// **'Proj: {amount}'**
  String insights_projAmount(String amount);

  /// No description provided for @insights_projOfBudget.
  ///
  /// In en, this message translates to:
  /// **' ({percent}% of budget)'**
  String insights_projOfBudget(String percent);

  /// No description provided for @insights_outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get insights_outstanding;

  /// No description provided for @insights_monthlyObligation.
  ///
  /// In en, this message translates to:
  /// **'Monthly Obligation'**
  String get insights_monthlyObligation;

  /// No description provided for @loans_principal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get loans_principal;

  /// No description provided for @loans_interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate'**
  String get loans_interestRate;

  /// No description provided for @loans_duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get loans_duration;

  /// No description provided for @loans_transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer Loan Amount To'**
  String get loans_transferTo;

  /// No description provided for @loans_payFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay Installments From'**
  String get loans_payFrom;

  /// No description provided for @loans_dueDayTime.
  ///
  /// In en, this message translates to:
  /// **'Due: Day {day} @ {time}'**
  String loans_dueDayTime(int day, String time);

  /// No description provided for @more_activeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String more_activeCount(int count);

  /// No description provided for @more_toolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} financial tools & preferences'**
  String more_toolsSubtitle(int count);

  /// No description provided for @more_totalWealthCaps.
  ///
  /// In en, this message translates to:
  /// **'TOTAL WEALTH'**
  String get more_totalWealthCaps;

  /// No description provided for @more_liveNetWorthSub.
  ///
  /// In en, this message translates to:
  /// **'Live aggregated net worth across all holdings'**
  String get more_liveNetWorthSub;

  /// No description provided for @more_assetsAmount.
  ///
  /// In en, this message translates to:
  /// **'Assets: {amount}'**
  String more_assetsAmount(String amount);

  /// No description provided for @more_liabilitiesAmount.
  ///
  /// In en, this message translates to:
  /// **'Liabilities: {amount}'**
  String more_liabilitiesAmount(String amount);

  /// No description provided for @netWorth_debtFree.
  ///
  /// In en, this message translates to:
  /// **'Debt-free'**
  String get netWorth_debtFree;

  /// No description provided for @netWorth_showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get netWorth_showLess;

  /// No description provided for @netWorth_showAll.
  ///
  /// In en, this message translates to:
  /// **'Show All ({count})'**
  String netWorth_showAll(int count);

  /// No description provided for @netWorth_zeroLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Zero liabilities recorded! Outstanding debt is \$0.00.'**
  String get netWorth_zeroLiabilities;

  /// No description provided for @netWorth_lentDebts.
  ///
  /// In en, this message translates to:
  /// **'Lent/Debts'**
  String get netWorth_lentDebts;

  /// No description provided for @netWorth_snapBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Assets: {assets} · Accounts: {accounts}'**
  String netWorth_snapBreakdown(String assets, String accounts);

  /// No description provided for @onboarding_nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get onboarding_nameRequired;

  /// No description provided for @onboarding_popularCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Popular Currencies'**
  String get onboarding_popularCurrencies;

  /// No description provided for @onboarding_debitCardNextStep.
  ///
  /// In en, this message translates to:
  /// **'You can add a debit card for this bank account in the next step'**
  String get onboarding_debitCardNextStep;

  /// No description provided for @onboarding_addDebitCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Debit Card'**
  String get onboarding_addDebitCardTitle;

  /// No description provided for @onboarding_addDebitCardDesc.
  ///
  /// In en, this message translates to:
  /// **'Link a debit card to your new bank account for effortless expense tracking.'**
  String get onboarding_addDebitCardDesc;

  /// No description provided for @onboarding_cardName.
  ///
  /// In en, this message translates to:
  /// **'Card Name'**
  String get onboarding_cardName;

  /// No description provided for @onboarding_cardholderName.
  ///
  /// In en, this message translates to:
  /// **'Cardholder Name'**
  String get onboarding_cardholderName;

  /// No description provided for @onboarding_last4Digits.
  ///
  /// In en, this message translates to:
  /// **'Last 4 Digits'**
  String get onboarding_last4Digits;

  /// No description provided for @onboarding_cardColor.
  ///
  /// In en, this message translates to:
  /// **'Card Color'**
  String get onboarding_cardColor;

  /// No description provided for @wrapped_zeroSpendOfDays.
  ///
  /// In en, this message translates to:
  /// **'of {total} days with zero spend'**
  String wrapped_zeroSpendOfDays(int total);

  /// No description provided for @wrapped_savingsRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Savings Rate'**
  String get wrapped_savingsRateLabel;

  /// No description provided for @wrapped_topCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Top Category'**
  String get wrapped_topCategoryLabel;

  /// No description provided for @wrapped_zeroSpendDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Zero-Spend Days'**
  String get wrapped_zeroSpendDaysLabel;

  /// No description provided for @wrapped_footerTag.
  ///
  /// In en, this message translates to:
  /// **'★ Private & Offline Financial Mastery ★'**
  String get wrapped_footerTag;

  /// No description provided for @yearly_tapToExpand.
  ///
  /// In en, this message translates to:
  /// **'Tap to expand'**
  String get yearly_tapToExpand;

  /// No description provided for @yearly_noDataBadge.
  ///
  /// In en, this message translates to:
  /// **'No Data'**
  String get yearly_noDataBadge;

  /// No description provided for @export_formatHeader.
  ///
  /// In en, this message translates to:
  /// **'EXPORT FORMAT'**
  String get export_formatHeader;

  /// No description provided for @export_pdfPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {range}'**
  String export_pdfPeriod(String range);

  /// No description provided for @export_pdfCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency: {currency}'**
  String export_pdfCurrency(String currency);

  /// No description provided for @export_pdfGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date}'**
  String export_pdfGenerated(String date);

  /// No description provided for @export_pdfPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String export_pdfPageOf(int page, int total);

  /// No description provided for @export_pdfTotalAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Assets'**
  String get export_pdfTotalAssets;

  /// No description provided for @export_pdfTotalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Total Liabilities'**
  String get export_pdfTotalLiabilities;

  /// No description provided for @export_pdfCurrentNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Current Net Worth'**
  String get export_pdfCurrentNetWorth;

  /// No description provided for @export_pdfCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get export_pdfCategory;

  /// No description provided for @export_pdfAmountHeader.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String export_pdfAmountHeader(String currency);

  /// No description provided for @export_pdfPercentOfExpenses.
  ///
  /// In en, this message translates to:
  /// **'% of Total Expenses'**
  String get export_pdfPercentOfExpenses;

  /// No description provided for @backup_encryptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Backup'**
  String get backup_encryptedTitle;

  /// No description provided for @backup_encryptedPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the password used to encrypt this backup file:'**
  String get backup_encryptedPrompt;

  /// No description provided for @backup_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backup_password;

  /// No description provided for @backup_confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get backup_confirmPassword;

  /// No description provided for @backup_decryptContinue.
  ///
  /// In en, this message translates to:
  /// **'Decrypt & Continue'**
  String get backup_decryptContinue;

  /// No description provided for @backup_chooseRestoreMode.
  ///
  /// In en, this message translates to:
  /// **'Choose Restore Mode'**
  String get backup_chooseRestoreMode;

  /// No description provided for @backup_chooseRestoreModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Select whether you want to restore the entire backup or only specific financial data.'**
  String get backup_chooseRestoreModeDesc;

  /// No description provided for @backup_selectiveRestore.
  ///
  /// In en, this message translates to:
  /// **'Selective Restore'**
  String get backup_selectiveRestore;

  /// No description provided for @backup_selectiveRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose specific entities without erasing your other data or settings.'**
  String get backup_selectiveRestoreDesc;

  /// No description provided for @backup_fullRestore.
  ///
  /// In en, this message translates to:
  /// **'Full Restore'**
  String get backup_fullRestore;

  /// No description provided for @backup_fullRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Completely replaces all current database tables and settings with backup data.'**
  String get backup_fullRestoreDesc;

  /// No description provided for @backup_selectiveBackup.
  ///
  /// In en, this message translates to:
  /// **'Selective Backup'**
  String get backup_selectiveBackup;

  /// No description provided for @backup_selectiveBackupBtn.
  ///
  /// In en, this message translates to:
  /// **'Selective Backup...'**
  String get backup_selectiveBackupBtn;

  /// No description provided for @backup_selectiveBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the financial data entities you want to export into a backup archive.'**
  String get backup_selectiveBackupDesc;

  /// No description provided for @backup_selectedRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Selected data restored successfully!'**
  String get backup_selectedRestoredSuccess;

  /// No description provided for @backup_savingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings Goals'**
  String get backup_savingsGoals;

  /// No description provided for @backup_savingsContributions.
  ///
  /// In en, this message translates to:
  /// **'Savings Contributions'**
  String get backup_savingsContributions;

  /// No description provided for @backup_encryptionDisabled.
  ///
  /// In en, this message translates to:
  /// **'Backup encryption disabled'**
  String get backup_encryptionDisabled;

  /// No description provided for @backup_encryptionEnabled.
  ///
  /// In en, this message translates to:
  /// **'Backup encryption enabled'**
  String get backup_encryptionEnabled;

  /// No description provided for @backup_encryptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to enable encryption: {error}'**
  String backup_encryptionFailed(String error);

  /// No description provided for @backup_encryptAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt Auto Backups'**
  String get backup_encryptAutoTitle;

  /// No description provided for @backup_encryptAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Protect your auto-backups with AES-GCM-256 encryption. If you forget this password, your backups cannot be restored.'**
  String get backup_encryptAutoDesc;

  /// No description provided for @backup_passwordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Password cannot be empty'**
  String get backup_passwordEmpty;

  /// No description provided for @backup_passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get backup_passwordsMismatch;

  /// No description provided for @backup_setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set Password'**
  String get backup_setPassword;

  /// No description provided for @backup_autoCreated.
  ///
  /// In en, this message translates to:
  /// **'Auto backup created: {file}'**
  String backup_autoCreated(String file);

  /// No description provided for @backup_autoFailed.
  ///
  /// In en, this message translates to:
  /// **'Auto backup failed: {error}'**
  String backup_autoFailed(String error);

  /// No description provided for @backup_nightlySchedule.
  ///
  /// In en, this message translates to:
  /// **'Nightly at ~2:00 AM to a chosen folder'**
  String get backup_nightlySchedule;

  /// No description provided for @backup_noFolderSelected.
  ///
  /// In en, this message translates to:
  /// **'No folder selected'**
  String get backup_noFolderSelected;

  /// No description provided for @backup_keepCopies.
  ///
  /// In en, this message translates to:
  /// **'Keep copies:'**
  String get backup_keepCopies;

  /// No description provided for @backup_encryptAes.
  ///
  /// In en, this message translates to:
  /// **'Encrypt backup (AES-GCM)'**
  String get backup_encryptAes;

  /// No description provided for @backup_failedError.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String backup_failedError(String error);

  /// No description provided for @backup_lastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Last: {date} ({kb} KB)'**
  String backup_lastSuccess(String date, String kb);

  /// No description provided for @backup_backingUp.
  ///
  /// In en, this message translates to:
  /// **'Backing up...'**
  String get backup_backingUp;

  /// No description provided for @backup_backUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back Up Now'**
  String get backup_backUpNow;

  /// No description provided for @backup_androidIdleNote.
  ///
  /// In en, this message translates to:
  /// **'Runs at ~2:00 AM. Android may delay it while the phone is idle.'**
  String get backup_androidIdleNote;

  /// No description provided for @backup_selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get backup_selectAll;

  /// No description provided for @backup_deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get backup_deselectAll;

  /// No description provided for @backup_selectiveSaved.
  ///
  /// In en, this message translates to:
  /// **'Selective backup saved successfully!'**
  String get backup_selectiveSaved;

  /// No description provided for @backup_exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String backup_exportFailed(String error);

  /// No description provided for @backup_exportSelected.
  ///
  /// In en, this message translates to:
  /// **'Export Selected ({count}) Entities'**
  String backup_exportSelected(int count);

  /// No description provided for @backup_restoreSelected.
  ///
  /// In en, this message translates to:
  /// **'Restore Selected ({count}) Entities'**
  String backup_restoreSelected(int count);

  /// No description provided for @backup_selectiveRestoreNote.
  ///
  /// In en, this message translates to:
  /// **'Only the selected items will be restored. Your other accounts, transactions, and settings remain untouched.'**
  String get backup_selectiveRestoreNote;

  /// No description provided for @backup_countInBackup.
  ///
  /// In en, this message translates to:
  /// **'{count} in backup'**
  String backup_countInBackup(int count);

  /// No description provided for @backup_entityTxSplitsPresets.
  ///
  /// In en, this message translates to:
  /// **'Transactions, Splits & Presets'**
  String get backup_entityTxSplitsPresets;

  /// No description provided for @backup_entityRecurringHistory.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payments & History'**
  String get backup_entityRecurringHistory;

  /// No description provided for @backup_entityLoansPayments.
  ///
  /// In en, this message translates to:
  /// **'Loans & Payments'**
  String get backup_entityLoansPayments;

  /// No description provided for @backup_entityLentContacts.
  ///
  /// In en, this message translates to:
  /// **'Lent Money & Contacts'**
  String get backup_entityLentContacts;

  /// No description provided for @backup_entityAssetsValuables.
  ///
  /// In en, this message translates to:
  /// **'Assets & Valuables'**
  String get backup_entityAssetsValuables;

  /// No description provided for @backup_entityWishlistGoals.
  ///
  /// In en, this message translates to:
  /// **'Wishlist & Savings Goals'**
  String get backup_entityWishlistGoals;

  /// No description provided for @common_perDay.
  ///
  /// In en, this message translates to:
  /// **'/ day'**
  String get common_perDay;

  /// No description provided for @common_daysShort.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String common_daysShort(int count);

  /// No description provided for @common_splitCaps.
  ///
  /// In en, this message translates to:
  /// **'SPLIT'**
  String get common_splitCaps;

  /// No description provided for @budget_deletedCategory.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}'**
  String budget_deletedCategory(String name);

  /// No description provided for @loans_paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted'**
  String get loans_paymentDeleted;

  /// No description provided for @certificates_collectionDayLabel.
  ///
  /// In en, this message translates to:
  /// **'{frequency} (Day {day})'**
  String certificates_collectionDayLabel(String frequency, int day);

  /// No description provided for @add_transaction_duplicateItem.
  ///
  /// In en, this message translates to:
  /// **'• {amount} on {date}{desc}'**
  String add_transaction_duplicateItem(String amount, String date, String desc);

  /// No description provided for @creditCard_billPaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Bill Payment — {name}'**
  String creditCard_billPaymentDesc(String name);

  /// No description provided for @onboarding_defaultBankName.
  ///
  /// In en, this message translates to:
  /// **'Main Bank'**
  String get onboarding_defaultBankName;

  /// No description provided for @onboarding_defaultCardholder.
  ///
  /// In en, this message translates to:
  /// **'EXPENSY MEMBER'**
  String get onboarding_defaultCardholder;

  /// No description provided for @onboarding_defaultUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get onboarding_defaultUser;

  /// No description provided for @export_excelSheetName.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get export_excelSheetName;

  /// No description provided for @export_headerDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get export_headerDate;

  /// No description provided for @export_headerDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get export_headerDescription;

  /// No description provided for @export_headerType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get export_headerType;

  /// No description provided for @export_headerAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get export_headerAmount;

  /// No description provided for @export_headerCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get export_headerCurrency;

  /// No description provided for @export_headerAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get export_headerAccount;

  /// No description provided for @export_headerCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get export_headerCategory;

  /// No description provided for @export_headerSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get export_headerSubcategory;

  /// No description provided for @export_headerNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get export_headerNote;

  /// No description provided for @cat_food_exp.
  ///
  /// In en, this message translates to:
  /// **'Food & Dining'**
  String get cat_food_exp;

  /// No description provided for @cat_transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get cat_transport;

  /// No description provided for @cat_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get cat_shopping;

  /// No description provided for @cat_bills.
  ///
  /// In en, this message translates to:
  /// **'Bills & Utilities'**
  String get cat_bills;

  /// No description provided for @cat_health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get cat_health;

  /// No description provided for @cat_entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get cat_entertainment;

  /// No description provided for @cat_education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get cat_education;

  /// No description provided for @cat_personal.
  ///
  /// In en, this message translates to:
  /// **'Personal Care'**
  String get cat_personal;

  /// No description provided for @cat_salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get cat_salary;

  /// No description provided for @cat_freelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get cat_freelance;

  /// No description provided for @cat_investments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get cat_investments;

  /// No description provided for @cat_gifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get cat_gifts;

  /// No description provided for @cat_other_inc.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get cat_other_inc;

  /// No description provided for @cat_other_exp.
  ///
  /// In en, this message translates to:
  /// **'Other Expense'**
  String get cat_other_exp;

  /// No description provided for @cat_sys_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get cat_sys_transfer;

  /// No description provided for @cat_sys_investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get cat_sys_investment;

  /// No description provided for @sub_groceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get sub_groceries;

  /// No description provided for @sub_restaurants.
  ///
  /// In en, this message translates to:
  /// **'Restaurants'**
  String get sub_restaurants;

  /// No description provided for @sub_delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get sub_delivery;

  /// No description provided for @sub_coffee_tea.
  ///
  /// In en, this message translates to:
  /// **'Coffee & Tea'**
  String get sub_coffee_tea;

  /// No description provided for @sub_fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get sub_fuel;

  /// No description provided for @sub_public_transit.
  ///
  /// In en, this message translates to:
  /// **'Public Transit'**
  String get sub_public_transit;

  /// No description provided for @sub_taxi_ride.
  ///
  /// In en, this message translates to:
  /// **'Taxi & Ride'**
  String get sub_taxi_ride;

  /// No description provided for @sub_maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get sub_maintenance;

  /// No description provided for @sub_parking_tolls.
  ///
  /// In en, this message translates to:
  /// **'Parking & Tolls'**
  String get sub_parking_tolls;

  /// No description provided for @sub_clothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get sub_clothing;

  /// No description provided for @sub_electronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get sub_electronics;

  /// No description provided for @sub_home_furniture.
  ///
  /// In en, this message translates to:
  /// **'Home & Furniture'**
  String get sub_home_furniture;

  /// No description provided for @sub_gifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get sub_gifts;

  /// No description provided for @sub_electricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get sub_electricity;

  /// No description provided for @sub_internet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get sub_internet;

  /// No description provided for @sub_water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get sub_water;

  /// No description provided for @sub_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get sub_phone;

  /// No description provided for @sub_medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get sub_medicine;

  /// No description provided for @sub_doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get sub_doctor;

  /// No description provided for @sub_movies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get sub_movies;

  /// No description provided for @sub_games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get sub_games;

  /// No description provided for @sub_subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get sub_subscriptions;

  /// No description provided for @notif_overBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'🚨 Over Budget'**
  String get notif_overBudgetTitle;

  /// No description provided for @notif_overBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'{category} — {amount} over your {period} limit'**
  String notif_overBudgetBody(String category, String amount, String period);

  /// No description provided for @notif_goalReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'🎉 Goal Reached'**
  String get notif_goalReachedTitle;

  /// No description provided for @notif_goalReachedBody.
  ///
  /// In en, this message translates to:
  /// **'You reached your goal of {amount} for {name}!'**
  String notif_goalReachedBody(String amount, String name);

  /// No description provided for @notif_certPayoutDueTitle.
  ///
  /// In en, this message translates to:
  /// **'📈 Certificate Payout Due'**
  String get notif_certPayoutDueTitle;

  /// No description provided for @notif_certPayoutUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'📈 Upcoming Certificate Payout'**
  String get notif_certPayoutUpcomingTitle;

  /// No description provided for @notif_certPayoutBody.
  ///
  /// In en, this message translates to:
  /// **'{name} interest return is due today.'**
  String notif_certPayoutBody(String name);

  /// No description provided for @notif_certPayoutSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{name} interest return is due in 2 days.'**
  String notif_certPayoutSoonBody(String name);

  /// No description provided for @notif_creditBillDueTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'💳 Bill Due Today'**
  String get notif_creditBillDueTodayTitle;

  /// No description provided for @notif_creditBillDueSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'💳 Bill Due Soon'**
  String get notif_creditBillDueSoonTitle;

  /// No description provided for @notif_dailyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'📝 Daily Reminder'**
  String get notif_dailyReminderTitle;

  /// No description provided for @notif_dailyReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget to log today\'s spending.'**
  String get notif_dailyReminderBody;

  /// No description provided for @notif_lendedDueTitle.
  ///
  /// In en, this message translates to:
  /// **'{emoji} Due: {name}'**
  String notif_lendedDueTitle(String emoji, String name);

  /// No description provided for @notif_loanPaymentDueTitle.
  ///
  /// In en, this message translates to:
  /// **'🏦 Loan Payment Due'**
  String get notif_loanPaymentDueTitle;

  /// No description provided for @notif_loanPaymentDueBody.
  ///
  /// In en, this message translates to:
  /// **'{name} installment is due today.'**
  String notif_loanPaymentDueBody(String name);

  /// No description provided for @notif_autoBackupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup Failed'**
  String get notif_autoBackupFailedTitle;

  /// No description provided for @notif_autoBackupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Expensy was unable to create your scheduled backup: {error}'**
  String notif_autoBackupFailedBody(String error);

  /// No description provided for @notif_recurringTransferBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} transfer is due'**
  String notif_recurringTransferBody(String amount);

  /// No description provided for @notif_recurringIncomeBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} income is due'**
  String notif_recurringIncomeBody(String amount);

  /// No description provided for @notif_recurringExpenseBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} payment is due'**
  String notif_recurringExpenseBody(String amount);

  /// No description provided for @notif_creditBillDueTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Your {name} bill is due today.'**
  String notif_creditBillDueTodayBody(String name);

  /// No description provided for @notif_creditBillDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Your {name} bill is due in 2 days.'**
  String notif_creditBillDueSoonBody(String name);

  /// No description provided for @notif_lendedLentDueBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} you lent to {name} is due today'**
  String notif_lendedLentDueBody(String amount, String name);

  /// No description provided for @notif_lendedBorrowedDueBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} you borrowed from {name} is due today'**
  String notif_lendedBorrowedDueBody(String amount, String name);

  /// No description provided for @notif_recurringTransferDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} transfer due in 2 days'**
  String notif_recurringTransferDueSoonBody(String amount);

  /// No description provided for @notif_recurringIncomeDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} expected in 2 days'**
  String notif_recurringIncomeDueSoonBody(String amount);

  /// No description provided for @notif_recurringExpenseDueSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} due in 2 days'**
  String notif_recurringExpenseDueSoonBody(String amount);

  /// No description provided for @currency_USD.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currency_USD;

  /// No description provided for @currency_EUR.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currency_EUR;

  /// No description provided for @currency_GBP.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get currency_GBP;

  /// No description provided for @currency_BRL.
  ///
  /// In en, this message translates to:
  /// **'Brazilian Real'**
  String get currency_BRL;

  /// No description provided for @currency_PEN.
  ///
  /// In en, this message translates to:
  /// **'Peruvian Sol'**
  String get currency_PEN;

  /// No description provided for @currency_MXN.
  ///
  /// In en, this message translates to:
  /// **'Mexican Peso'**
  String get currency_MXN;

  /// No description provided for @currency_COP.
  ///
  /// In en, this message translates to:
  /// **'Colombian Peso'**
  String get currency_COP;

  /// No description provided for @currency_CLP.
  ///
  /// In en, this message translates to:
  /// **'Chilean Peso'**
  String get currency_CLP;

  /// No description provided for @currency_ARS.
  ///
  /// In en, this message translates to:
  /// **'Argentine Peso'**
  String get currency_ARS;

  /// No description provided for @currency_CAD.
  ///
  /// In en, this message translates to:
  /// **'Canadian Dollar'**
  String get currency_CAD;

  /// No description provided for @currency_AUD.
  ///
  /// In en, this message translates to:
  /// **'Australian Dollar'**
  String get currency_AUD;

  /// No description provided for @currency_EGP.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Pound'**
  String get currency_EGP;

  /// No description provided for @currency_SAR.
  ///
  /// In en, this message translates to:
  /// **'Saudi Riyal'**
  String get currency_SAR;

  /// No description provided for @currency_AED.
  ///
  /// In en, this message translates to:
  /// **'UAE Dirham'**
  String get currency_AED;

  /// No description provided for @currency_KWD.
  ///
  /// In en, this message translates to:
  /// **'Kuwaiti Dinar'**
  String get currency_KWD;

  /// No description provided for @currency_QAR.
  ///
  /// In en, this message translates to:
  /// **'Qatari Riyal'**
  String get currency_QAR;

  /// No description provided for @currency_BHD.
  ///
  /// In en, this message translates to:
  /// **'Bahraini Dinar'**
  String get currency_BHD;

  /// No description provided for @currency_OMR.
  ///
  /// In en, this message translates to:
  /// **'Omani Rial'**
  String get currency_OMR;

  /// No description provided for @currency_JOD.
  ///
  /// In en, this message translates to:
  /// **'Jordanian Dinar'**
  String get currency_JOD;

  /// No description provided for @currency_MAD.
  ///
  /// In en, this message translates to:
  /// **'Moroccan Dirham'**
  String get currency_MAD;

  /// No description provided for @currency_TND.
  ///
  /// In en, this message translates to:
  /// **'Tunisian Dinar'**
  String get currency_TND;

  /// No description provided for @currency_LYD.
  ///
  /// In en, this message translates to:
  /// **'Libyan Dinar'**
  String get currency_LYD;

  /// No description provided for @currency_DZD.
  ///
  /// In en, this message translates to:
  /// **'Algerian Dinar'**
  String get currency_DZD;

  /// No description provided for @currency_SDG.
  ///
  /// In en, this message translates to:
  /// **'Sudanese Pound'**
  String get currency_SDG;

  /// No description provided for @currency_NGN.
  ///
  /// In en, this message translates to:
  /// **'Nigerian Naira'**
  String get currency_NGN;

  /// No description provided for @currency_GHS.
  ///
  /// In en, this message translates to:
  /// **'Ghanaian Cedi'**
  String get currency_GHS;

  /// No description provided for @currency_KES.
  ///
  /// In en, this message translates to:
  /// **'Kenyan Shilling'**
  String get currency_KES;

  /// No description provided for @currency_ZAR.
  ///
  /// In en, this message translates to:
  /// **'South African Rand'**
  String get currency_ZAR;

  /// No description provided for @currency_ETB.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian Birr'**
  String get currency_ETB;

  /// No description provided for @currency_TZS.
  ///
  /// In en, this message translates to:
  /// **'Tanzanian Shilling'**
  String get currency_TZS;

  /// No description provided for @currency_UGX.
  ///
  /// In en, this message translates to:
  /// **'Ugandan Shilling'**
  String get currency_UGX;

  /// No description provided for @currency_RWF.
  ///
  /// In en, this message translates to:
  /// **'Rwandan Franc'**
  String get currency_RWF;

  /// No description provided for @currency_XOF.
  ///
  /// In en, this message translates to:
  /// **'West African CFA'**
  String get currency_XOF;

  /// No description provided for @currency_XAF.
  ///
  /// In en, this message translates to:
  /// **'Central African CFA'**
  String get currency_XAF;

  /// No description provided for @currency_MZN.
  ///
  /// In en, this message translates to:
  /// **'Mozambican Metical'**
  String get currency_MZN;

  /// No description provided for @currency_ZMW.
  ///
  /// In en, this message translates to:
  /// **'Zambian Kwacha'**
  String get currency_ZMW;

  /// No description provided for @currency_JPY.
  ///
  /// In en, this message translates to:
  /// **'Japanese Yen'**
  String get currency_JPY;

  /// No description provided for @currency_CNY.
  ///
  /// In en, this message translates to:
  /// **'Chinese Yuan'**
  String get currency_CNY;

  /// No description provided for @currency_INR.
  ///
  /// In en, this message translates to:
  /// **'Indian Rupee'**
  String get currency_INR;

  /// No description provided for @currency_KRW.
  ///
  /// In en, this message translates to:
  /// **'South Korean Won'**
  String get currency_KRW;

  /// No description provided for @currency_IDR.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Rupiah'**
  String get currency_IDR;

  /// No description provided for @currency_MYR.
  ///
  /// In en, this message translates to:
  /// **'Malaysian Ringgit'**
  String get currency_MYR;

  /// No description provided for @currency_SGD.
  ///
  /// In en, this message translates to:
  /// **'Singapore Dollar'**
  String get currency_SGD;

  /// No description provided for @currency_THB.
  ///
  /// In en, this message translates to:
  /// **'Thai Baht'**
  String get currency_THB;

  /// No description provided for @currency_VND.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese Dong'**
  String get currency_VND;

  /// No description provided for @currency_PHP.
  ///
  /// In en, this message translates to:
  /// **'Philippine Peso'**
  String get currency_PHP;

  /// No description provided for @currency_PKR.
  ///
  /// In en, this message translates to:
  /// **'Pakistani Rupee'**
  String get currency_PKR;

  /// No description provided for @currency_BDT.
  ///
  /// In en, this message translates to:
  /// **'Bangladeshi Taka'**
  String get currency_BDT;

  /// No description provided for @currency_LKR.
  ///
  /// In en, this message translates to:
  /// **'Sri Lankan Rupee'**
  String get currency_LKR;

  /// No description provided for @currency_NPR.
  ///
  /// In en, this message translates to:
  /// **'Nepali Rupee'**
  String get currency_NPR;

  /// No description provided for @currency_MMK.
  ///
  /// In en, this message translates to:
  /// **'Myanmar Kyat'**
  String get currency_MMK;

  /// No description provided for @currency_TWD.
  ///
  /// In en, this message translates to:
  /// **'Taiwan Dollar'**
  String get currency_TWD;

  /// No description provided for @currency_HKD.
  ///
  /// In en, this message translates to:
  /// **'Hong Kong Dollar'**
  String get currency_HKD;

  /// No description provided for @currency_ILS.
  ///
  /// In en, this message translates to:
  /// **'Israeli Shekel'**
  String get currency_ILS;

  /// No description provided for @currency_TRY.
  ///
  /// In en, this message translates to:
  /// **'Turkish Lira'**
  String get currency_TRY;

  /// No description provided for @currency_CHF.
  ///
  /// In en, this message translates to:
  /// **'Swiss Franc'**
  String get currency_CHF;

  /// No description provided for @currency_SEK.
  ///
  /// In en, this message translates to:
  /// **'Swedish Krona'**
  String get currency_SEK;

  /// No description provided for @currency_NOK.
  ///
  /// In en, this message translates to:
  /// **'Norwegian Krone'**
  String get currency_NOK;

  /// No description provided for @currency_DKK.
  ///
  /// In en, this message translates to:
  /// **'Danish Krone'**
  String get currency_DKK;

  /// No description provided for @currency_PLN.
  ///
  /// In en, this message translates to:
  /// **'Polish Zloty'**
  String get currency_PLN;

  /// No description provided for @currency_CZK.
  ///
  /// In en, this message translates to:
  /// **'Czech Koruna'**
  String get currency_CZK;

  /// No description provided for @currency_HUF.
  ///
  /// In en, this message translates to:
  /// **'Hungarian Forint'**
  String get currency_HUF;

  /// No description provided for @currency_RON.
  ///
  /// In en, this message translates to:
  /// **'Romanian Leu'**
  String get currency_RON;

  /// No description provided for @currency_BGN.
  ///
  /// In en, this message translates to:
  /// **'Bulgarian Lev'**
  String get currency_BGN;

  /// No description provided for @currency_RUB.
  ///
  /// In en, this message translates to:
  /// **'Russian Ruble'**
  String get currency_RUB;

  /// No description provided for @currency_UAH.
  ///
  /// In en, this message translates to:
  /// **'Ukrainian Hryvnia'**
  String get currency_UAH;

  /// No description provided for @currency_GEL.
  ///
  /// In en, this message translates to:
  /// **'Georgian Lari'**
  String get currency_GEL;

  /// No description provided for @currency_AFN.
  ///
  /// In en, this message translates to:
  /// **'Afghan Afghani'**
  String get currency_AFN;

  /// No description provided for @currency_ALL.
  ///
  /// In en, this message translates to:
  /// **'Albanian Lek'**
  String get currency_ALL;

  /// No description provided for @currency_AMD.
  ///
  /// In en, this message translates to:
  /// **'Armenian Dram'**
  String get currency_AMD;

  /// No description provided for @currency_AOA.
  ///
  /// In en, this message translates to:
  /// **'Angolan Kwanza'**
  String get currency_AOA;

  /// No description provided for @currency_AWG.
  ///
  /// In en, this message translates to:
  /// **'Aruban Florin'**
  String get currency_AWG;

  /// No description provided for @currency_AZN.
  ///
  /// In en, this message translates to:
  /// **'Azerbaijani Manat'**
  String get currency_AZN;

  /// No description provided for @currency_BAM.
  ///
  /// In en, this message translates to:
  /// **'Bosnia-Herzegovina Convertible Mark'**
  String get currency_BAM;

  /// No description provided for @currency_BBD.
  ///
  /// In en, this message translates to:
  /// **'Barbadian Dollar'**
  String get currency_BBD;

  /// No description provided for @currency_BIF.
  ///
  /// In en, this message translates to:
  /// **'Burundian Franc'**
  String get currency_BIF;

  /// No description provided for @currency_BMD.
  ///
  /// In en, this message translates to:
  /// **'Bermudian Dollar'**
  String get currency_BMD;

  /// No description provided for @currency_BND.
  ///
  /// In en, this message translates to:
  /// **'Brunei Dollar'**
  String get currency_BND;

  /// No description provided for @currency_BOB.
  ///
  /// In en, this message translates to:
  /// **'Bolivian Boliviano'**
  String get currency_BOB;

  /// No description provided for @currency_BSD.
  ///
  /// In en, this message translates to:
  /// **'Bahamian Dollar'**
  String get currency_BSD;

  /// No description provided for @currency_BTN.
  ///
  /// In en, this message translates to:
  /// **'Bhutanese Ngultrum'**
  String get currency_BTN;

  /// No description provided for @currency_BWP.
  ///
  /// In en, this message translates to:
  /// **'Botswana Pula'**
  String get currency_BWP;

  /// No description provided for @currency_BYN.
  ///
  /// In en, this message translates to:
  /// **'Belarusian Ruble'**
  String get currency_BYN;

  /// No description provided for @currency_BZD.
  ///
  /// In en, this message translates to:
  /// **'Belize Dollar'**
  String get currency_BZD;

  /// No description provided for @currency_CDF.
  ///
  /// In en, this message translates to:
  /// **'Congolese Franc'**
  String get currency_CDF;

  /// No description provided for @currency_CRC.
  ///
  /// In en, this message translates to:
  /// **'Costa Rican Colón'**
  String get currency_CRC;

  /// No description provided for @currency_CUP.
  ///
  /// In en, this message translates to:
  /// **'Cuban Peso'**
  String get currency_CUP;

  /// No description provided for @currency_CVE.
  ///
  /// In en, this message translates to:
  /// **'Cape Verdean Escudo'**
  String get currency_CVE;

  /// No description provided for @currency_DJF.
  ///
  /// In en, this message translates to:
  /// **'Djiboutian Franc'**
  String get currency_DJF;

  /// No description provided for @currency_DOP.
  ///
  /// In en, this message translates to:
  /// **'Dominican Peso'**
  String get currency_DOP;

  /// No description provided for @currency_ERN.
  ///
  /// In en, this message translates to:
  /// **'Eritrean Nakfa'**
  String get currency_ERN;

  /// No description provided for @currency_FJD.
  ///
  /// In en, this message translates to:
  /// **'Fijian Dollar'**
  String get currency_FJD;

  /// No description provided for @currency_GIP.
  ///
  /// In en, this message translates to:
  /// **'Gibraltar Pound'**
  String get currency_GIP;

  /// No description provided for @currency_GMD.
  ///
  /// In en, this message translates to:
  /// **'Gambian Dalasi'**
  String get currency_GMD;

  /// No description provided for @currency_GNF.
  ///
  /// In en, this message translates to:
  /// **'Guinean Franc'**
  String get currency_GNF;

  /// No description provided for @currency_GTQ.
  ///
  /// In en, this message translates to:
  /// **'Guatemalan Quetzal'**
  String get currency_GTQ;

  /// No description provided for @currency_GYD.
  ///
  /// In en, this message translates to:
  /// **'Guyanese Dollar'**
  String get currency_GYD;

  /// No description provided for @currency_HNL.
  ///
  /// In en, this message translates to:
  /// **'Honduran Lempira'**
  String get currency_HNL;

  /// No description provided for @currency_HTG.
  ///
  /// In en, this message translates to:
  /// **'Haitian Gourde'**
  String get currency_HTG;

  /// No description provided for @currency_IQD.
  ///
  /// In en, this message translates to:
  /// **'Iraqi Dinar'**
  String get currency_IQD;

  /// No description provided for @currency_IRR.
  ///
  /// In en, this message translates to:
  /// **'Iranian Rial'**
  String get currency_IRR;

  /// No description provided for @currency_ISK.
  ///
  /// In en, this message translates to:
  /// **'Icelandic Króna'**
  String get currency_ISK;

  /// No description provided for @currency_JMD.
  ///
  /// In en, this message translates to:
  /// **'Jamaican Dollar'**
  String get currency_JMD;

  /// No description provided for @currency_KGS.
  ///
  /// In en, this message translates to:
  /// **'Kyrgyzstani Som'**
  String get currency_KGS;

  /// No description provided for @currency_KHR.
  ///
  /// In en, this message translates to:
  /// **'Cambodian Riel'**
  String get currency_KHR;

  /// No description provided for @currency_KMF.
  ///
  /// In en, this message translates to:
  /// **'Comorian Franc'**
  String get currency_KMF;

  /// No description provided for @currency_KYD.
  ///
  /// In en, this message translates to:
  /// **'Cayman Islands Dollar'**
  String get currency_KYD;

  /// No description provided for @currency_KZT.
  ///
  /// In en, this message translates to:
  /// **'Kazakhstani Tenge'**
  String get currency_KZT;

  /// No description provided for @currency_LAK.
  ///
  /// In en, this message translates to:
  /// **'Lao Kip'**
  String get currency_LAK;

  /// No description provided for @currency_LBP.
  ///
  /// In en, this message translates to:
  /// **'Lebanese Pound'**
  String get currency_LBP;

  /// No description provided for @currency_LRD.
  ///
  /// In en, this message translates to:
  /// **'Liberian Dollar'**
  String get currency_LRD;

  /// No description provided for @currency_LSL.
  ///
  /// In en, this message translates to:
  /// **'Lesotho Loti'**
  String get currency_LSL;

  /// No description provided for @currency_MDL.
  ///
  /// In en, this message translates to:
  /// **'Moldovan Leu'**
  String get currency_MDL;

  /// No description provided for @currency_MGA.
  ///
  /// In en, this message translates to:
  /// **'Malagasy Ariary'**
  String get currency_MGA;

  /// No description provided for @currency_MKD.
  ///
  /// In en, this message translates to:
  /// **'Macedonian Denar'**
  String get currency_MKD;

  /// No description provided for @currency_MNT.
  ///
  /// In en, this message translates to:
  /// **'Mongolian Tögrög'**
  String get currency_MNT;

  /// No description provided for @currency_MOP.
  ///
  /// In en, this message translates to:
  /// **'Macanese Pataca'**
  String get currency_MOP;

  /// No description provided for @currency_MRU.
  ///
  /// In en, this message translates to:
  /// **'Mauritanian Ouguiya'**
  String get currency_MRU;

  /// No description provided for @currency_MUR.
  ///
  /// In en, this message translates to:
  /// **'Mauritian Rupee'**
  String get currency_MUR;

  /// No description provided for @currency_MVR.
  ///
  /// In en, this message translates to:
  /// **'Maldivian Rufiyaa'**
  String get currency_MVR;

  /// No description provided for @currency_MWK.
  ///
  /// In en, this message translates to:
  /// **'Malawian Kwacha'**
  String get currency_MWK;

  /// No description provided for @currency_NAD.
  ///
  /// In en, this message translates to:
  /// **'Namibian Dollar'**
  String get currency_NAD;

  /// No description provided for @currency_NIO.
  ///
  /// In en, this message translates to:
  /// **'Nicaraguan Córdoba'**
  String get currency_NIO;

  /// No description provided for @currency_NZD.
  ///
  /// In en, this message translates to:
  /// **'New Zealand Dollar'**
  String get currency_NZD;

  /// No description provided for @currency_PAB.
  ///
  /// In en, this message translates to:
  /// **'Panamanian Balboa'**
  String get currency_PAB;

  /// No description provided for @currency_PGK.
  ///
  /// In en, this message translates to:
  /// **'Papua New Guinean Kina'**
  String get currency_PGK;

  /// No description provided for @currency_PYG.
  ///
  /// In en, this message translates to:
  /// **'Paraguayan Guaraní'**
  String get currency_PYG;

  /// No description provided for @currency_RSD.
  ///
  /// In en, this message translates to:
  /// **'Serbian Dinar'**
  String get currency_RSD;

  /// No description provided for @currency_SBD.
  ///
  /// In en, this message translates to:
  /// **'Solomon Islands Dollar'**
  String get currency_SBD;

  /// No description provided for @currency_SCR.
  ///
  /// In en, this message translates to:
  /// **'Seychellois Rupee'**
  String get currency_SCR;

  /// No description provided for @currency_SHP.
  ///
  /// In en, this message translates to:
  /// **'Saint Helena Pound'**
  String get currency_SHP;

  /// No description provided for @currency_SLE.
  ///
  /// In en, this message translates to:
  /// **'Sierra Leonean Leone'**
  String get currency_SLE;

  /// No description provided for @currency_SOS.
  ///
  /// In en, this message translates to:
  /// **'Somali Shilling'**
  String get currency_SOS;

  /// No description provided for @currency_SRD.
  ///
  /// In en, this message translates to:
  /// **'Surinamese Dollar'**
  String get currency_SRD;

  /// No description provided for @currency_SSP.
  ///
  /// In en, this message translates to:
  /// **'South Sudanese Pound'**
  String get currency_SSP;

  /// No description provided for @currency_STN.
  ///
  /// In en, this message translates to:
  /// **'São Tomé & Príncipe Dobra'**
  String get currency_STN;

  /// No description provided for @currency_SYP.
  ///
  /// In en, this message translates to:
  /// **'Syrian Pound'**
  String get currency_SYP;

  /// No description provided for @currency_SZL.
  ///
  /// In en, this message translates to:
  /// **'Swazi Lilangeni'**
  String get currency_SZL;

  /// No description provided for @currency_TJS.
  ///
  /// In en, this message translates to:
  /// **'Tajikistani Somoni'**
  String get currency_TJS;

  /// No description provided for @currency_TMT.
  ///
  /// In en, this message translates to:
  /// **'Turkmenistani Manat'**
  String get currency_TMT;

  /// No description provided for @currency_TOP.
  ///
  /// In en, this message translates to:
  /// **'Tongan Paʻanga'**
  String get currency_TOP;

  /// No description provided for @currency_TTD.
  ///
  /// In en, this message translates to:
  /// **'Trinidad & Tobago Dollar'**
  String get currency_TTD;

  /// No description provided for @currency_UYU.
  ///
  /// In en, this message translates to:
  /// **'Uruguayan Peso'**
  String get currency_UYU;

  /// No description provided for @currency_UZS.
  ///
  /// In en, this message translates to:
  /// **'Uzbekistani Som'**
  String get currency_UZS;

  /// No description provided for @currency_VES.
  ///
  /// In en, this message translates to:
  /// **'Venezuelan Bolívar'**
  String get currency_VES;

  /// No description provided for @currency_VUV.
  ///
  /// In en, this message translates to:
  /// **'Vanuatu Vatu'**
  String get currency_VUV;

  /// No description provided for @currency_WST.
  ///
  /// In en, this message translates to:
  /// **'Samoan Tālā'**
  String get currency_WST;

  /// No description provided for @currency_XCD.
  ///
  /// In en, this message translates to:
  /// **'East Caribbean Dollar'**
  String get currency_XCD;

  /// No description provided for @currency_XCG.
  ///
  /// In en, this message translates to:
  /// **'Caribbean Guilder'**
  String get currency_XCG;

  /// No description provided for @currency_XPF.
  ///
  /// In en, this message translates to:
  /// **'CFP Franc'**
  String get currency_XPF;

  /// No description provided for @currency_YER.
  ///
  /// In en, this message translates to:
  /// **'Yemeni Rial'**
  String get currency_YER;

  /// No description provided for @currency_ZWG.
  ///
  /// In en, this message translates to:
  /// **'Zimbabwe Gold'**
  String get currency_ZWG;

  /// No description provided for @seed_violet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get seed_violet;

  /// No description provided for @seed_blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get seed_blue;

  /// No description provided for @seed_green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get seed_green;

  /// No description provided for @seed_rose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get seed_rose;

  /// No description provided for @seed_amber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get seed_amber;

  /// No description provided for @seed_teal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get seed_teal;

  /// No description provided for @seed_orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get seed_orange;

  /// No description provided for @seed_indigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get seed_indigo;

  /// No description provided for @seed_cyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get seed_cyan;

  /// No description provided for @seed_pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get seed_pink;

  /// No description provided for @seed_lime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get seed_lime;

  /// No description provided for @seed_deep_purple.
  ///
  /// In en, this message translates to:
  /// **'Deep Purple'**
  String get seed_deep_purple;

  /// No description provided for @seed_crimson.
  ///
  /// In en, this message translates to:
  /// **'Crimson'**
  String get seed_crimson;

  /// No description provided for @seed_midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get seed_midnight;

  /// No description provided for @seed_forest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get seed_forest;

  /// No description provided for @seed_mint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get seed_mint;

  /// No description provided for @seed_olive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get seed_olive;

  /// No description provided for @seed_sage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get seed_sage;

  /// No description provided for @seed_sky.
  ///
  /// In en, this message translates to:
  /// **'Sky Blue'**
  String get seed_sky;

  /// No description provided for @seed_navy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get seed_navy;

  /// No description provided for @seed_cobalt.
  ///
  /// In en, this message translates to:
  /// **'Cobalt'**
  String get seed_cobalt;

  /// No description provided for @seed_ocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get seed_ocean;

  /// No description provided for @seed_coral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get seed_coral;

  /// No description provided for @seed_gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get seed_gold;

  /// No description provided for @seed_slate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get seed_slate;

  /// No description provided for @seed_magenta.
  ///
  /// In en, this message translates to:
  /// **'Magenta'**
  String get seed_magenta;

  /// No description provided for @seed_turquoise.
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get seed_turquoise;

  /// No description provided for @seed_brown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get seed_brown;

  /// No description provided for @seed_lavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get seed_lavender;

  /// No description provided for @catIcon_bank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get catIcon_bank;

  /// No description provided for @catIcon_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get catIcon_cash;

  /// No description provided for @catIcon_card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get catIcon_card;

  /// No description provided for @catIcon_savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get catIcon_savings;

  /// No description provided for @catIcon_investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get catIcon_investment;

  /// No description provided for @catIcon_exchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get catIcon_exchange;

  /// No description provided for @catIcon_wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get catIcon_wallet;

  /// No description provided for @catIcon_money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get catIcon_money;

  /// No description provided for @catIcon_receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get catIcon_receipt;

  /// No description provided for @catIcon_bill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get catIcon_bill;

  /// No description provided for @catIcon_dollar.
  ///
  /// In en, this message translates to:
  /// **'Dollar'**
  String get catIcon_dollar;

  /// No description provided for @catIcon_gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get catIcon_gift;

  /// No description provided for @catIcon_food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catIcon_food;

  /// No description provided for @catIcon_coffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get catIcon_coffee;

  /// No description provided for @catIcon_fastFood.
  ///
  /// In en, this message translates to:
  /// **'Fast Food'**
  String get catIcon_fastFood;

  /// No description provided for @catIcon_grocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get catIcon_grocery;

  /// No description provided for @catIcon_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catIcon_home;

  /// No description provided for @catIcon_house.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get catIcon_house;

  /// No description provided for @catIcon_electricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get catIcon_electricity;

  /// No description provided for @catIcon_water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get catIcon_water;

  /// No description provided for @catIcon_internet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get catIcon_internet;

  /// No description provided for @catIcon_gas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get catIcon_gas;

  /// No description provided for @catIcon_car.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get catIcon_car;

  /// No description provided for @catIcon_bus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get catIcon_bus;

  /// No description provided for @catIcon_flight.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get catIcon_flight;

  /// No description provided for @catIcon_taxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get catIcon_taxi;

  /// No description provided for @catIcon_bike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get catIcon_bike;

  /// No description provided for @catIcon_train.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get catIcon_train;

  /// No description provided for @catIcon_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catIcon_shopping;

  /// No description provided for @catIcon_cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get catIcon_cart;

  /// No description provided for @catIcon_clothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get catIcon_clothes;

  /// No description provided for @catIcon_electronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get catIcon_electronics;

  /// No description provided for @catIcon_health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catIcon_health;

  /// No description provided for @catIcon_medical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get catIcon_medical;

  /// No description provided for @catIcon_hospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get catIcon_hospital;

  /// No description provided for @catIcon_gym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get catIcon_gym;

  /// No description provided for @catIcon_spa.
  ///
  /// In en, this message translates to:
  /// **'Spa'**
  String get catIcon_spa;

  /// No description provided for @catIcon_movie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get catIcon_movie;

  /// No description provided for @catIcon_gaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get catIcon_gaming;

  /// No description provided for @catIcon_music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get catIcon_music;

  /// No description provided for @catIcon_book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get catIcon_book;

  /// No description provided for @catIcon_school.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get catIcon_school;

  /// No description provided for @catIcon_sports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get catIcon_sports;

  /// No description provided for @catIcon_travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get catIcon_travel;

  /// No description provided for @catIcon_work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get catIcon_work;

  /// No description provided for @catIcon_business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get catIcon_business;

  /// No description provided for @catIcon_laptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get catIcon_laptop;

  /// No description provided for @catIcon_people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get catIcon_people;

  /// No description provided for @catIcon_handshake.
  ///
  /// In en, this message translates to:
  /// **'Handshake'**
  String get catIcon_handshake;

  /// No description provided for @catIcon_label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get catIcon_label;

  /// No description provided for @catIcon_star.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get catIcon_star;

  /// No description provided for @catIcon_trophy.
  ///
  /// In en, this message translates to:
  /// **'Trophy'**
  String get catIcon_trophy;

  /// No description provided for @catIcon_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get catIcon_category;

  /// No description provided for @catIcon_pets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get catIcon_pets;

  /// No description provided for @catIcon_child.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get catIcon_child;

  /// No description provided for @catIcon_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get catIcon_phone;

  /// No description provided for @catIcon_subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get catIcon_subscription;

  /// No description provided for @catIcon_insurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get catIcon_insurance;

  /// No description provided for @catIcon_tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get catIcon_tax;

  /// No description provided for @catIcon_rent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get catIcon_rent;

  /// No description provided for @catIcon_salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catIcon_salary;

  /// No description provided for @catIcon_charity.
  ///
  /// In en, this message translates to:
  /// **'Charity'**
  String get catIcon_charity;

  /// No description provided for @catIcon_laundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get catIcon_laundry;

  /// No description provided for @catIcon_parking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get catIcon_parking;

  /// No description provided for @catIcon_ev.
  ///
  /// In en, this message translates to:
  /// **'EV'**
  String get catIcon_ev;

  /// No description provided for @catIcon_repairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get catIcon_repairs;

  /// No description provided for @catIcon_salon.
  ///
  /// In en, this message translates to:
  /// **'Salon'**
  String get catIcon_salon;

  /// No description provided for @catIcon_bakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get catIcon_bakery;

  /// No description provided for @catIcon_drinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get catIcon_drinks;

  /// No description provided for @catIcon_pharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get catIcon_pharmacy;

  /// No description provided for @catIcon_dentist.
  ///
  /// In en, this message translates to:
  /// **'Dentist'**
  String get catIcon_dentist;

  /// No description provided for @catIcon_streaming.
  ///
  /// In en, this message translates to:
  /// **'Streaming'**
  String get catIcon_streaming;

  /// No description provided for @catIcon_camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get catIcon_camera;

  /// No description provided for @catIcon_cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get catIcon_cloud;

  /// No description provided for @catIcon_shipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get catIcon_shipping;

  /// No description provided for @catIcon_cleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get catIcon_cleaning;

  /// No description provided for @catIcon_garden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get catIcon_garden;

  /// No description provided for @catIcon_furniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get catIcon_furniture;

  /// No description provided for @catIcon_hotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get catIcon_hotel;

  /// No description provided for @catIcon_beach.
  ///
  /// In en, this message translates to:
  /// **'Beach'**
  String get catIcon_beach;

  /// No description provided for @catIcon_security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get catIcon_security;

  /// No description provided for @catIcon_certificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get catIcon_certificate;

  /// No description provided for @catIcon_hobby.
  ///
  /// In en, this message translates to:
  /// **'Hobby'**
  String get catIcon_hobby;

  /// No description provided for @catIcon_news.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get catIcon_news;

  /// No description provided for @catIcon_family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get catIcon_family;

  /// No description provided for @catIcon_emergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get catIcon_emergency;

  /// No description provided for @catIcon_refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get catIcon_refund;

  /// No description provided for @notifChannel_recurring_name.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payment Reminders'**
  String get notifChannel_recurring_name;

  /// No description provided for @notifChannel_recurring_desc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for bills and recurring expenses'**
  String get notifChannel_recurring_desc;

  /// No description provided for @notifChannel_lended_name.
  ///
  /// In en, this message translates to:
  /// **'Lent & Borrowed Reminders'**
  String get notifChannel_lended_name;

  /// No description provided for @notifChannel_lended_desc.
  ///
  /// In en, this message translates to:
  /// **'Reminders for lent and borrowed money due dates'**
  String get notifChannel_lended_desc;

  /// No description provided for @notifChannel_budget_name.
  ///
  /// In en, this message translates to:
  /// **'Budget & Goal Alerts'**
  String get notifChannel_budget_name;

  /// No description provided for @notifChannel_budget_desc.
  ///
  /// In en, this message translates to:
  /// **'Immediate alerts for exceeded budgets and completed goals.'**
  String get notifChannel_budget_desc;

  /// No description provided for @notifChannel_daily_name.
  ///
  /// In en, this message translates to:
  /// **'Daily Transaction Reminder'**
  String get notifChannel_daily_name;

  /// No description provided for @notifChannel_daily_desc.
  ///
  /// In en, this message translates to:
  /// **'Nightly nudge to log your daily spending.'**
  String get notifChannel_daily_desc;

  /// No description provided for @notifChannel_loans_name.
  ///
  /// In en, this message translates to:
  /// **'Loan Payment Reminders'**
  String get notifChannel_loans_name;

  /// No description provided for @notifChannel_loans_desc.
  ///
  /// In en, this message translates to:
  /// **'Reminders when a loan installment is due'**
  String get notifChannel_loans_desc;

  /// No description provided for @notifChannel_credit_name.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Reminders'**
  String get notifChannel_credit_name;

  /// No description provided for @notifChannel_credit_desc.
  ///
  /// In en, this message translates to:
  /// **'Reminders to pay credit card bills'**
  String get notifChannel_credit_desc;

  /// No description provided for @notifChannel_certificates_name.
  ///
  /// In en, this message translates to:
  /// **'Time Deposit Reminders'**
  String get notifChannel_certificates_name;

  /// No description provided for @notifChannel_certificates_desc.
  ///
  /// In en, this message translates to:
  /// **'Reminders when a certificate or deposit payout is due'**
  String get notifChannel_certificates_desc;

  /// No description provided for @notifChannel_invoices_name.
  ///
  /// In en, this message translates to:
  /// **'Warranty Reminders'**
  String get notifChannel_invoices_name;

  /// No description provided for @notifChannel_invoices_desc.
  ///
  /// In en, this message translates to:
  /// **'Reminders before purchased item warranties expire'**
  String get notifChannel_invoices_desc;

  /// No description provided for @notifChannel_backup_name.
  ///
  /// In en, this message translates to:
  /// **'Automatic Backup Alerts'**
  String get notifChannel_backup_name;

  /// No description provided for @notifChannel_backup_desc.
  ///
  /// In en, this message translates to:
  /// **'Notifications for automated backup status and error alerts'**
  String get notifChannel_backup_desc;

  /// No description provided for @notif_budgetWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget Warning: {percent}% Used'**
  String notif_budgetWarningTitle(int percent);

  /// No description provided for @notif_budgetWarningBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used {percent}% of your {period} {category} budget ({remaining} remaining).'**
  String notif_budgetWarningBody(
      int percent, String period, String category, String remaining);

  /// No description provided for @notif_warrantyExpiresTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty expires today: {title}'**
  String notif_warrantyExpiresTodayTitle(String title);

  /// No description provided for @notif_warrantyExpiresTodayVendorBody.
  ///
  /// In en, this message translates to:
  /// **'Your warranty from {vendor} ends today.'**
  String notif_warrantyExpiresTodayVendorBody(String vendor);

  /// No description provided for @notif_warrantyExpiresTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Your warranty period ends today.'**
  String get notif_warrantyExpiresTodayBody;

  /// No description provided for @notif_warrantyExpiringSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty expiring soon: {title}'**
  String notif_warrantyExpiringSoonTitle(String title);

  /// No description provided for @notif_warrantyExpiringSoonBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day remaining on your warranty.} other{{count} days remaining on your warranty.}}'**
  String notif_warrantyExpiringSoonBody(int count);

  /// No description provided for @common_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get common_share;

  /// No description provided for @common_karatUnit.
  ///
  /// In en, this message translates to:
  /// **'{karat}k'**
  String common_karatUnit(int karat);

  /// No description provided for @common_gramUnit.
  ///
  /// In en, this message translates to:
  /// **'{grams} g'**
  String common_gramUnit(String grams);

  /// No description provided for @common_goldSpec.
  ///
  /// In en, this message translates to:
  /// **'{karat}k · {grams} g'**
  String common_goldSpec(int karat, String grams);

  /// No description provided for @common_paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get common_paused;

  /// No description provided for @common_pausedCaps.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get common_pausedCaps;

  /// No description provided for @common_completedCaps.
  ///
  /// In en, this message translates to:
  /// **'COMPLETED'**
  String get common_completedCaps;

  /// No description provided for @common_pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get common_pause;

  /// No description provided for @common_resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get common_resume;

  /// No description provided for @common_sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get common_sort;

  /// No description provided for @keypad_showTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show keypad'**
  String get keypad_showTooltip;

  /// No description provided for @keypad_hideTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide keypad'**
  String get keypad_hideTooltip;

  /// No description provided for @settings_securityAppLock.
  ///
  /// In en, this message translates to:
  /// **'Security & App Lock'**
  String get settings_securityAppLock;

  /// No description provided for @settings_appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App Lock (PIN / Biometrics)'**
  String get settings_appLockTitle;

  /// No description provided for @settings_appLockProtectedSub.
  ///
  /// In en, this message translates to:
  /// **'Protected with PIN'**
  String get settings_appLockProtectedSub;

  /// No description provided for @settings_appLockProtectedBiometricSub.
  ///
  /// In en, this message translates to:
  /// **'Protected with PIN & biometrics'**
  String get settings_appLockProtectedBiometricSub;

  /// No description provided for @settings_appLockDisabledSub.
  ///
  /// In en, this message translates to:
  /// **'Require authentication when opening Expensy'**
  String get settings_appLockDisabledSub;

  /// No description provided for @settings_pinSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save PIN. Use 4–6 digits.'**
  String get settings_pinSaveFailed;

  /// No description provided for @settings_changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get settings_changePin;

  /// No description provided for @settings_pinUpdated.
  ///
  /// In en, this message translates to:
  /// **'PIN updated.'**
  String get settings_pinUpdated;

  /// No description provided for @settings_biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric Unlock'**
  String get settings_biometricUnlock;

  /// No description provided for @settings_hideInRecentApps.
  ///
  /// In en, this message translates to:
  /// **'Hide in Recent Apps'**
  String get settings_hideInRecentApps;

  /// No description provided for @settings_hideInRecentAppsSub.
  ///
  /// In en, this message translates to:
  /// **'Blanks screen preview in app switcher'**
  String get settings_hideInRecentAppsSub;

  /// No description provided for @settings_autoLockTimeout.
  ///
  /// In en, this message translates to:
  /// **'Auto-Lock Timeout'**
  String get settings_autoLockTimeout;

  /// No description provided for @settings_timeoutImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get settings_timeoutImmediately;

  /// No description provided for @settings_timeout1Min.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get settings_timeout1Min;

  /// No description provided for @settings_timeout5Min.
  ///
  /// In en, this message translates to:
  /// **'5 min'**
  String get settings_timeout5Min;

  /// No description provided for @settings_timeout15Min.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get settings_timeout15Min;

  /// No description provided for @settings_compactLists.
  ///
  /// In en, this message translates to:
  /// **'Compact List Density'**
  String get settings_compactLists;

  /// No description provided for @settings_compactListsSub.
  ///
  /// In en, this message translates to:
  /// **'Tighter rows in Transactions & Recurring'**
  String get settings_compactListsSub;

  /// No description provided for @settings_smartCategorySuggestions.
  ///
  /// In en, this message translates to:
  /// **'Smart Category Suggestions'**
  String get settings_smartCategorySuggestions;

  /// No description provided for @settings_smartCategorySuggestionsSub.
  ///
  /// In en, this message translates to:
  /// **'Suggest past category when typing description'**
  String get settings_smartCategorySuggestionsSub;

  /// No description provided for @settings_displayFinancialCycle.
  ///
  /// In en, this message translates to:
  /// **'Display & Financial Cycle'**
  String get settings_displayFinancialCycle;

  /// No description provided for @settings_monthlyCycleStartDay.
  ///
  /// In en, this message translates to:
  /// **'Monthly Cycle Start Day'**
  String get settings_monthlyCycleStartDay;

  /// No description provided for @settings_monthlyCycleStartDaySub.
  ///
  /// In en, this message translates to:
  /// **'Align budgets to payday (day {day})'**
  String settings_monthlyCycleStartDaySub(int day);

  /// No description provided for @settings_dayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String settings_dayNumber(int day);

  /// No description provided for @settings_numberFormatting.
  ///
  /// In en, this message translates to:
  /// **'Number Formatting'**
  String get settings_numberFormatting;

  /// No description provided for @settings_compactFormatExample.
  ///
  /// In en, this message translates to:
  /// **'1.3K'**
  String get settings_compactFormatExample;

  /// No description provided for @settings_defaultStartTab.
  ///
  /// In en, this message translates to:
  /// **'Default Start Tab'**
  String get settings_defaultStartTab;

  /// No description provided for @settings_budgetAlertThreshold.
  ///
  /// In en, this message translates to:
  /// **'Budget Alert Threshold'**
  String get settings_budgetAlertThreshold;

  /// No description provided for @settings_rateSyncPolicy.
  ///
  /// In en, this message translates to:
  /// **'Rate Sync Policy'**
  String get settings_rateSyncPolicy;

  /// No description provided for @settings_rateSyncAppOpen.
  ///
  /// In en, this message translates to:
  /// **'App Open'**
  String get settings_rateSyncAppOpen;

  /// No description provided for @settings_rateSyncWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi Only'**
  String get settings_rateSyncWifiOnly;

  /// No description provided for @settings_rateSyncManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get settings_rateSyncManual;

  /// No description provided for @settings_reminderControls.
  ///
  /// In en, this message translates to:
  /// **'Reminder Controls'**
  String get settings_reminderControls;

  /// No description provided for @settings_recurringBills.
  ///
  /// In en, this message translates to:
  /// **'Recurring Bills'**
  String get settings_recurringBills;

  /// No description provided for @settings_creditCardDueDates.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Due Dates'**
  String get settings_creditCardDueDates;

  /// No description provided for @settings_loanInstallments.
  ///
  /// In en, this message translates to:
  /// **'Loan Installments'**
  String get settings_loanInstallments;

  /// No description provided for @settings_certificatePayouts.
  ///
  /// In en, this message translates to:
  /// **'Certificate Payouts'**
  String get settings_certificatePayouts;

  /// No description provided for @settings_lentBorrowedDues.
  ///
  /// In en, this message translates to:
  /// **'Lent / Borrowed Dues'**
  String get settings_lentBorrowedDues;

  /// No description provided for @settings_invoiceWarranties.
  ///
  /// In en, this message translates to:
  /// **'Invoice Warranties'**
  String get settings_invoiceWarranties;

  /// No description provided for @settings_dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get settings_dangerZone;

  /// No description provided for @settings_resetAllData.
  ///
  /// In en, this message translates to:
  /// **'Reset All Data'**
  String get settings_resetAllData;

  /// No description provided for @settings_resetAllDataSub.
  ///
  /// In en, this message translates to:
  /// **'Wipes all records & invoice scans (saves a local safety snapshot first)'**
  String get settings_resetAllDataSub;

  /// No description provided for @settings_resetAllDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset All Data?'**
  String get settings_resetAllDataConfirmTitle;

  /// No description provided for @settings_resetAllDataConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will permanently clear all accounts, transactions, budgets, loans, certificates, lent records, invoices, and settings. A local pre-reset safety snapshot will be created first.'**
  String get settings_resetAllDataConfirmBody;

  /// No description provided for @settings_resetEverything.
  ///
  /// In en, this message translates to:
  /// **'Reset Everything'**
  String get settings_resetEverything;

  /// No description provided for @settings_confirmFactoryReset.
  ///
  /// In en, this message translates to:
  /// **'Confirm Factory Reset'**
  String get settings_confirmFactoryReset;

  /// No description provided for @settings_confirmFactoryResetSub.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to erase all Expensy data'**
  String get settings_confirmFactoryResetSub;

  /// No description provided for @settings_allDataReset.
  ///
  /// In en, this message translates to:
  /// **'All data has been reset.'**
  String get settings_allDataReset;

  /// No description provided for @settings_enterPinToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get settings_enterPinToConfirm;

  /// No description provided for @settings_enterPinHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm with your PIN'**
  String get settings_enterPinHint;

  /// No description provided for @settings_pinCooldown.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait {seconds}s.'**
  String settings_pinCooldown(int seconds);

  /// No description provided for @settings_incorrectPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get settings_incorrectPin;

  /// No description provided for @settings_verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get settings_verify;

  /// No description provided for @appLock_unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Expensy'**
  String get appLock_unlockTitle;

  /// No description provided for @appLock_biometricSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics to access your finances'**
  String get appLock_biometricSubtitle;

  /// No description provided for @appLock_authContinue.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to continue'**
  String get appLock_authContinue;

  /// No description provided for @appLock_usePin.
  ///
  /// In en, this message translates to:
  /// **'Use PIN'**
  String get appLock_usePin;

  /// No description provided for @auth_revealBalancesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reveal Balances'**
  String get auth_revealBalancesTitle;

  /// No description provided for @auth_revealBalancesSub.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to show hidden monetary amounts'**
  String get auth_revealBalancesSub;

  /// No description provided for @appLock_useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use Biometrics'**
  String get appLock_useBiometrics;

  /// No description provided for @appLock_lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Expensy is Locked'**
  String get appLock_lockedTitle;

  /// No description provided for @appLock_tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s'**
  String appLock_tooManyAttempts(int seconds);

  /// No description provided for @appLock_incorrectPinAttempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Incorrect PIN (1 failed attempt)} other{Incorrect PIN ({count} failed attempts)}}'**
  String appLock_incorrectPinAttempts(int count);

  /// No description provided for @appLock_enterPinToContinue.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to continue'**
  String get appLock_enterPinToContinue;

  /// No description provided for @appLock_submitPin.
  ///
  /// In en, this message translates to:
  /// **'Submit PIN'**
  String get appLock_submitPin;

  /// No description provided for @appLock_deleteLastDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get appLock_deleteLastDigit;

  /// No description provided for @appLock_setPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set App Lock PIN'**
  String get appLock_setPinTitle;

  /// No description provided for @appLock_newPinLabel.
  ///
  /// In en, this message translates to:
  /// **'New PIN (4–6 digits)'**
  String get appLock_newPinLabel;

  /// No description provided for @appLock_confirmPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get appLock_confirmPinLabel;

  /// No description provided for @appLock_pinLengthError.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4–6 digits'**
  String get appLock_pinLengthError;

  /// No description provided for @appLock_pinMismatchError.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get appLock_pinMismatchError;

  /// No description provided for @appLock_savePin.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get appLock_savePin;

  /// No description provided for @invoices_title.
  ///
  /// In en, this message translates to:
  /// **'Invoices Vault'**
  String get invoices_title;

  /// No description provided for @invoices_navLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices_navLabel;

  /// No description provided for @invoices_navSub.
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String invoices_navSub(int count);

  /// No description provided for @invoices_scanError.
  ///
  /// In en, this message translates to:
  /// **'Could not scan invoice: {error}'**
  String invoices_scanError(String error);

  /// No description provided for @invoices_scannerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera scanner unavailable. You can import from Gallery or PDF instead.'**
  String get invoices_scannerUnavailable;

  /// No description provided for @invoices_sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get invoices_sortNewest;

  /// No description provided for @invoices_sortWarrantyAsc.
  ///
  /// In en, this message translates to:
  /// **'Warranty Expiring Soonest'**
  String get invoices_sortWarrantyAsc;

  /// No description provided for @invoices_sortAmountDesc.
  ///
  /// In en, this message translates to:
  /// **'Highest Amount'**
  String get invoices_sortAmountDesc;

  /// No description provided for @invoices_sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort Invoices'**
  String get invoices_sortBy;

  /// No description provided for @invoices_searchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search invoices'**
  String get invoices_searchTooltip;

  /// No description provided for @invoices_closeSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get invoices_closeSearchTooltip;

  /// No description provided for @invoices_sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort invoices'**
  String get invoices_sortTooltip;

  /// No description provided for @invoices_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title, store, tag, or notes…'**
  String get invoices_searchHint;

  /// No description provided for @invoices_clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get invoices_clearSearchTooltip;

  /// No description provided for @invoices_warranties.
  ///
  /// In en, this message translates to:
  /// **'Warranties'**
  String get invoices_warranties;

  /// No description provided for @invoices_expiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring ≤30d'**
  String get invoices_expiringSoon;

  /// No description provided for @invoices_filterExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get invoices_filterExpired;

  /// No description provided for @invoices_emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No invoices saved yet'**
  String get invoices_emptyTitle;

  /// No description provided for @invoices_noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching invoices'**
  String get invoices_noMatches;

  /// No description provided for @invoices_emptySub.
  ///
  /// In en, this message translates to:
  /// **'Tap + to scan a receipt with your camera or import a photo / PDF.'**
  String get invoices_emptySub;

  /// No description provided for @invoices_noMatchesSub.
  ///
  /// In en, this message translates to:
  /// **'Try a different title, store, or tag.'**
  String get invoices_noMatchesSub;

  /// No description provided for @invoices_scanInvoice.
  ///
  /// In en, this message translates to:
  /// **'Scan Invoice'**
  String get invoices_scanInvoice;

  /// No description provided for @invoices_fromGallery.
  ///
  /// In en, this message translates to:
  /// **'From Gallery'**
  String get invoices_fromGallery;

  /// No description provided for @invoices_importPdf.
  ///
  /// In en, this message translates to:
  /// **'Import PDF'**
  String get invoices_importPdf;

  /// No description provided for @invoices_warrantyDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Warranty: {days}d left'**
  String invoices_warrantyDaysLeft(int days);

  /// No description provided for @invoices_warrantyExpired.
  ///
  /// In en, this message translates to:
  /// **'Warranty expired'**
  String get invoices_warrantyExpired;

  /// No description provided for @invoices_editInvoice.
  ///
  /// In en, this message translates to:
  /// **'Edit Invoice'**
  String get invoices_editInvoice;

  /// No description provided for @invoices_deleteInvoice.
  ///
  /// In en, this message translates to:
  /// **'Delete invoice'**
  String get invoices_deleteInvoice;

  /// No description provided for @invoices_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this invoice and its saved scan?'**
  String get invoices_deleteConfirm;

  /// No description provided for @invoices_pdfDocument.
  ///
  /// In en, this message translates to:
  /// **'PDF Invoice Document'**
  String get invoices_pdfDocument;

  /// No description provided for @invoices_pdfDocumentAttached.
  ///
  /// In en, this message translates to:
  /// **'PDF Document Attached'**
  String get invoices_pdfDocumentAttached;

  /// No description provided for @invoices_pdfMissing.
  ///
  /// In en, this message translates to:
  /// **'PDF file not found on device'**
  String get invoices_pdfMissing;

  /// No description provided for @invoices_pdfOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open PDF invoice.'**
  String get invoices_pdfOpenFailed;

  /// No description provided for @invoices_openPrint.
  ///
  /// In en, this message translates to:
  /// **'Open / Print'**
  String get invoices_openPrint;

  /// No description provided for @invoices_pdfShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share PDF invoice.'**
  String get invoices_pdfShareFailed;

  /// No description provided for @invoices_vendor.
  ///
  /// In en, this message translates to:
  /// **'Store / Vendor'**
  String get invoices_vendor;

  /// No description provided for @invoices_purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date'**
  String get invoices_purchaseDate;

  /// No description provided for @invoices_purchaseDateValue.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date: {date}'**
  String invoices_purchaseDateValue(String date);

  /// No description provided for @invoices_tag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get invoices_tag;

  /// No description provided for @invoices_warrantyStatus.
  ///
  /// In en, this message translates to:
  /// **'Warranty Status'**
  String get invoices_warrantyStatus;

  /// No description provided for @invoices_daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days}d remaining'**
  String invoices_daysRemaining(int days);

  /// No description provided for @invoices_validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String invoices_validUntil(String date);

  /// No description provided for @invoices_titleRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title for this invoice.'**
  String get invoices_titleRequiredError;

  /// No description provided for @invoices_priceInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid non-negative price.'**
  String get invoices_priceInvalidError;

  /// No description provided for @invoices_saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save invoice: {error}'**
  String invoices_saveFailed(String error);

  /// No description provided for @invoices_saveInvoice.
  ///
  /// In en, this message translates to:
  /// **'Save Invoice'**
  String get invoices_saveInvoice;

  /// No description provided for @invoices_ocrAutoFilled.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled from offline OCR — please review before saving.'**
  String get invoices_ocrAutoFilled;

  /// No description provided for @invoices_itemTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Item / Invoice Title *'**
  String get invoices_itemTitleLabel;

  /// No description provided for @invoices_totalPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get invoices_totalPriceLabel;

  /// No description provided for @invoices_warrantyHeader.
  ///
  /// In en, this message translates to:
  /// **'WARRANTY'**
  String get invoices_warrantyHeader;

  /// No description provided for @invoices_warranty6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get invoices_warranty6Months;

  /// No description provided for @invoices_warranty1Year.
  ///
  /// In en, this message translates to:
  /// **'1 Year'**
  String get invoices_warranty1Year;

  /// No description provided for @invoices_warranty2Years.
  ///
  /// In en, this message translates to:
  /// **'2 Years'**
  String get invoices_warranty2Years;

  /// No description provided for @invoices_warranty3Years.
  ///
  /// In en, this message translates to:
  /// **'3 Years'**
  String get invoices_warranty3Years;

  /// No description provided for @invoices_warrantyReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty expiry reminder'**
  String get invoices_warrantyReminderTitle;

  /// No description provided for @invoices_warrantyReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Ends {date} (alerts 7d before & on day)'**
  String invoices_warrantyReminderSub(String date);

  /// No description provided for @invoices_categoryTagLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Tag (optional)'**
  String get invoices_categoryTagLabel;

  /// No description provided for @invoices_categoryTagHint.
  ///
  /// In en, this message translates to:
  /// **'Electronics, Appliance, Car...'**
  String get invoices_categoryTagHint;

  /// No description provided for @invoices_notesSerialLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes / Serial Number'**
  String get invoices_notesSerialLabel;

  /// No description provided for @invoices_removePage.
  ///
  /// In en, this message translates to:
  /// **'Remove page'**
  String get invoices_removePage;

  /// No description provided for @backup_csvNeedsRows.
  ///
  /// In en, this message translates to:
  /// **'CSV file needs a header row and data rows.'**
  String get backup_csvNeedsRows;

  /// No description provided for @backup_csvImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 transaction from CSV.} other{Imported {count} transactions from CSV.}}'**
  String backup_csvImported(int count);

  /// No description provided for @backup_csvReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read CSV: {error}'**
  String backup_csvReadFailed(String error);

  /// No description provided for @backup_csvTemplateSaved.
  ///
  /// In en, this message translates to:
  /// **'CSV template saved.'**
  String get backup_csvTemplateSaved;

  /// No description provided for @backup_csvTemplateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save template: {error}'**
  String backup_csvTemplateFailed(String error);

  /// No description provided for @backup_lentRepayments.
  ///
  /// In en, this message translates to:
  /// **'Lent Repayments'**
  String get backup_lentRepayments;

  /// No description provided for @backup_invoicesVault.
  ///
  /// In en, this message translates to:
  /// **'Invoices Vault'**
  String get backup_invoicesVault;

  /// No description provided for @backup_encryptEnc.
  ///
  /// In en, this message translates to:
  /// **'Encrypt backup (.enc)'**
  String get backup_encryptEnc;

  /// No description provided for @backup_importGenericCsv.
  ///
  /// In en, this message translates to:
  /// **'Import Generic CSV'**
  String get backup_importGenericCsv;

  /// No description provided for @backup_csvTemplateHeader.
  ///
  /// In en, this message translates to:
  /// **'CSV Template'**
  String get backup_csvTemplateHeader;

  /// No description provided for @backup_csvTemplateDesc.
  ///
  /// In en, this message translates to:
  /// **'Save a ready-to-fill CSV with sample rows for easy importing.'**
  String get backup_csvTemplateDesc;

  /// No description provided for @backup_downloadCsvTemplate.
  ///
  /// In en, this message translates to:
  /// **'Download CSV Template'**
  String get backup_downloadCsvTemplate;

  /// No description provided for @backup_saveCsvTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Save CSV Template'**
  String get backup_saveCsvTemplateTitle;

  /// No description provided for @backup_mapperSkip.
  ///
  /// In en, this message translates to:
  /// **'— Skip —'**
  String get backup_mapperSkip;

  /// No description provided for @backup_mapperColumn.
  ///
  /// In en, this message translates to:
  /// **'Column {index}'**
  String backup_mapperColumn(int index);

  /// No description provided for @backup_mapperTab.
  ///
  /// In en, this message translates to:
  /// **'TAB'**
  String get backup_mapperTab;

  /// No description provided for @backup_mapperTitle.
  ///
  /// In en, this message translates to:
  /// **'Map CSV Columns'**
  String get backup_mapperTitle;

  /// No description provided for @backup_mapperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{fileName} · {count} rows (delimiter: \"{delimiter}\")'**
  String backup_mapperSubtitle(String fileName, int count, String delimiter);

  /// No description provided for @backup_mapperTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type (Income/Expense)'**
  String get backup_mapperTypeLabel;

  /// No description provided for @backup_mapperRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please map both Date and Amount columns.'**
  String get backup_mapperRequiredError;

  /// No description provided for @backup_mapperImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String backup_mapperImportFailed(String error);

  /// No description provided for @backup_mapperImportRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 Row} other{Import {count} Rows}}'**
  String backup_mapperImportRows(int count);

  /// No description provided for @backup_zipEncodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to encode backup ZIP archive.'**
  String get backup_zipEncodeFailed;

  /// No description provided for @backup_zipMissingJson.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup archive: backup.json not found inside ZIP.'**
  String get backup_zipMissingJson;

  /// No description provided for @backup_zipReadJsonFailed.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup archive: could not read backup.json.'**
  String get backup_zipReadJsonFailed;

  /// No description provided for @backup_encFileTooShort.
  ///
  /// In en, this message translates to:
  /// **'File is corrupted or too short.'**
  String get backup_encFileTooShort;

  /// No description provided for @backup_encInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid or unrecognized backup format.'**
  String get backup_encInvalidFormat;

  /// No description provided for @backup_encCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Corrupted encrypted backup.'**
  String get backup_encCorrupted;

  /// No description provided for @backup_encWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password or corrupted backup file.'**
  String get backup_encWrongPassword;

  /// No description provided for @backup_valNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'Backup version {version} is newer than current app version ({currentVersion}).'**
  String backup_valNewerVersion(int version, int currentVersion);

  /// No description provided for @backup_valOrphanPayments.
  ///
  /// In en, this message translates to:
  /// **'Found {count} partial repayment records without a parent lent/borrowed entry.'**
  String backup_valOrphanPayments(int count);

  /// No description provided for @backup_valOrphanSplits.
  ///
  /// In en, this message translates to:
  /// **'Found {count} transaction splits without a parent transaction.'**
  String backup_valOrphanSplits(int count);

  /// No description provided for @backup_valOrphanHistory.
  ///
  /// In en, this message translates to:
  /// **'Found {count} recurring history records without a parent recurring payment.'**
  String backup_valOrphanHistory(int count);

  /// No description provided for @backup_valMissingTxAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions reference accounts not in this backup.'**
  String backup_valMissingTxAccounts(int count);

  /// No description provided for @backup_valMissingRecAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count} recurring rules reference accounts not in this backup.'**
  String backup_valMissingRecAccounts(int count);

  /// No description provided for @backup_valMissingPresetAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count} presets reference accounts not in this backup.'**
  String backup_valMissingPresetAccounts(int count);

  /// No description provided for @backup_valOrphanSubcategories.
  ///
  /// In en, this message translates to:
  /// **'{count} subcategories reference a missing parent category and will be promoted on restore.'**
  String backup_valOrphanSubcategories(int count);

  /// No description provided for @export_asCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get export_asCsv;

  /// No description provided for @export_formatCsv.
  ///
  /// In en, this message translates to:
  /// **'Comma-Separated Values (.csv)'**
  String get export_formatCsv;

  /// No description provided for @export_formatCsvOption.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get export_formatCsvOption;

  /// No description provided for @export_typeHeader.
  ///
  /// In en, this message translates to:
  /// **'TYPE'**
  String get export_typeHeader;

  /// No description provided for @export_noTransactionsInRange.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this date range'**
  String get export_noTransactionsInRange;

  /// No description provided for @export_excelEncodeFailed.
  ///
  /// In en, this message translates to:
  /// **'Excel encoding failed'**
  String get export_excelEncodeFailed;

  /// No description provided for @recurring_sortDueAsc.
  ///
  /// In en, this message translates to:
  /// **'Next Due (Soonest first)'**
  String get recurring_sortDueAsc;

  /// No description provided for @recurring_sortDueDesc.
  ///
  /// In en, this message translates to:
  /// **'Next Due (Latest first)'**
  String get recurring_sortDueDesc;

  /// No description provided for @recurring_sortAmountDesc.
  ///
  /// In en, this message translates to:
  /// **'Amount (High → Low)'**
  String get recurring_sortAmountDesc;

  /// No description provided for @recurring_sortAmountAsc.
  ///
  /// In en, this message translates to:
  /// **'Amount (Low → High)'**
  String get recurring_sortAmountAsc;

  /// No description provided for @recurring_sortFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency (Daily → Yearly)'**
  String get recurring_sortFrequency;

  /// No description provided for @recurring_sortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name (A → Z)'**
  String get recurring_sortNameAsc;

  /// No description provided for @recurring_sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort Recurring Payments'**
  String get recurring_sortTitle;

  /// No description provided for @recurring_payCustomAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay Custom Amount'**
  String get recurring_payCustomAmount;

  /// No description provided for @recurring_amountWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String recurring_amountWithCurrency(String currency);

  /// No description provided for @recurring_invalidPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive amount'**
  String get recurring_invalidPositiveAmount;

  /// No description provided for @recurring_payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get recurring_payNow;

  /// No description provided for @recurring_paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String recurring_paidAmount(String amount);

  /// No description provided for @recurring_accountRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an account.'**
  String get recurring_accountRequired;

  /// No description provided for @recurring_frequencyMinError.
  ///
  /// In en, this message translates to:
  /// **'Frequency must be at least 1.'**
  String get recurring_frequencyMinError;

  /// No description provided for @recurring_categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a category.'**
  String get recurring_categoryRequired;

  /// No description provided for @recurring_skippedRestored.
  ///
  /// In en, this message translates to:
  /// **'Skipped payment restored.'**
  String get recurring_skippedRestored;

  /// No description provided for @recurring_undoPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo paid payment?'**
  String get recurring_undoPaidTitle;

  /// No description provided for @recurring_undoPaidConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes the linked transaction (if any), restores the account balance, and moves the next due date back.'**
  String get recurring_undoPaidConfirm;

  /// No description provided for @recurring_paidRestored.
  ///
  /// In en, this message translates to:
  /// **'Paid payment restored.'**
  String get recurring_paidRestored;

  /// No description provided for @installment_congratulations.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! 🎉'**
  String get installment_congratulations;

  /// No description provided for @installment_completedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have completed all installments for \"{name}\".'**
  String installment_completedMessage(String name);

  /// No description provided for @installment_totalPaidCaps.
  ///
  /// In en, this message translates to:
  /// **'TOTAL PAID'**
  String get installment_totalPaidCaps;

  /// No description provided for @installment_paymentsCaps.
  ///
  /// In en, this message translates to:
  /// **'PAYMENTS'**
  String get installment_paymentsCaps;

  /// No description provided for @installment_completedFooter.
  ///
  /// In en, this message translates to:
  /// **'This installment has been removed from your active recurring list. All past transactions remain safely in your history.'**
  String get installment_completedFooter;

  /// No description provided for @installment_awesome.
  ///
  /// In en, this message translates to:
  /// **'Awesome!'**
  String get installment_awesome;

  /// No description provided for @transactions_sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort transactions'**
  String get transactions_sortTooltip;

  /// No description provided for @transactions_sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort Transactions'**
  String get transactions_sortTitle;

  /// No description provided for @transactions_sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest First'**
  String get transactions_sortNewest;

  /// No description provided for @transactions_sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest First'**
  String get transactions_sortOldest;

  /// No description provided for @transactions_sortHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest Amount'**
  String get transactions_sortHighest;

  /// No description provided for @transactions_sortLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest Amount'**
  String get transactions_sortLowest;

  /// No description provided for @transactions_presetAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get transactions_presetAllTime;

  /// No description provided for @transactions_presetThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get transactions_presetThisMonth;

  /// No description provided for @transactions_presetLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get transactions_presetLastMonth;

  /// No description provided for @transactions_presetLast30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days'**
  String get transactions_presetLast30;

  /// No description provided for @transactions_presetCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom Range'**
  String get transactions_presetCustomRange;

  /// No description provided for @transactions_certificateProtected.
  ///
  /// In en, this message translates to:
  /// **'Certificate transactions are protected and cannot be deleted here.'**
  String get transactions_certificateProtected;

  /// No description provided for @transactions_deletedSkippedCerts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 certificate transaction skipped} other{{count} certificate transactions skipped}}'**
  String transactions_deletedSkippedCerts(int count);

  /// No description provided for @add_transaction_duplicateAction.
  ///
  /// In en, this message translates to:
  /// **'Duplicate (Log Again)'**
  String get add_transaction_duplicateAction;

  /// No description provided for @add_transaction_saveAsPreset.
  ///
  /// In en, this message translates to:
  /// **'Save as Preset'**
  String get add_transaction_saveAsPreset;

  /// No description provided for @add_transaction_makeRecurring.
  ///
  /// In en, this message translates to:
  /// **'Make Recurring'**
  String get add_transaction_makeRecurring;

  /// No description provided for @add_transaction_useSuggestedCategory.
  ///
  /// In en, this message translates to:
  /// **'Use {category}'**
  String add_transaction_useSuggestedCategory(String category);

  /// No description provided for @home_showBalancesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show balances'**
  String get home_showBalancesTooltip;

  /// No description provided for @home_hideBalancesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get home_hideBalancesTooltip;

  /// No description provided for @more_backupNudgeNeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up your data'**
  String get more_backupNudgeNeverTitle;

  /// No description provided for @more_backupNudgeOldTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup is over 30 days old'**
  String get more_backupNudgeOldTitle;

  /// No description provided for @more_backupNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Your finances live only on this device. Save a local backup to keep them safe.'**
  String get more_backupNudgeBody;

  /// No description provided for @more_dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get more_dismiss;

  /// No description provided for @accounts_amountOwedToggle.
  ///
  /// In en, this message translates to:
  /// **'Amount Owed'**
  String get accounts_amountOwedToggle;

  /// No description provided for @accounts_overpaidToggle.
  ///
  /// In en, this message translates to:
  /// **'Overpaid (+)'**
  String get accounts_overpaidToggle;

  /// No description provided for @accounts_creditOverpaymentBalance.
  ///
  /// In en, this message translates to:
  /// **'Credit / Overpayment Balance'**
  String get accounts_creditOverpaymentBalance;

  /// No description provided for @accounts_creditOverpaymentHelper.
  ///
  /// In en, this message translates to:
  /// **'Stored as a positive credit balance on this card.'**
  String get accounts_creditOverpaymentHelper;

  /// No description provided for @budget_refundGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund Saved Balance?'**
  String get budget_refundGoalTitle;

  /// No description provided for @budget_refundGoalBody.
  ///
  /// In en, this message translates to:
  /// **'This goal still holds {amount}. Choose an account to refund the funds to:'**
  String budget_refundGoalBody(String amount);

  /// No description provided for @budget_refundToAccount.
  ///
  /// In en, this message translates to:
  /// **'Refund to account'**
  String get budget_refundToAccount;

  /// No description provided for @budget_discardFunds.
  ///
  /// In en, this message translates to:
  /// **'Discard Funds'**
  String get budget_discardFunds;

  /// No description provided for @budget_refundAndDelete.
  ///
  /// In en, this message translates to:
  /// **'Refund & Delete'**
  String get budget_refundAndDelete;

  /// No description provided for @savings_exceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'Exceeds saved balance ({amount})'**
  String savings_exceedsBalance(String amount);

  /// No description provided for @lended_paidAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String lended_paidAmountLabel(String amount);

  /// No description provided for @lended_leftAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Left {amount}'**
  String lended_leftAmountLabel(String amount);

  /// No description provided for @lended_repaymentsHeader.
  ///
  /// In en, this message translates to:
  /// **'Repayments ({count})'**
  String lended_repaymentsHeader(int count);

  /// No description provided for @lended_deleteRepaymentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete repayment'**
  String get lended_deleteRepaymentTooltip;

  /// No description provided for @lended_deleteRepaymentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this partial repayment?'**
  String get lended_deleteRepaymentConfirm;

  /// No description provided for @lended_repaymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Repayment deleted'**
  String get lended_repaymentDeleted;

  /// No description provided for @lended_payPart.
  ///
  /// In en, this message translates to:
  /// **'Pay Part'**
  String get lended_payPart;

  /// No description provided for @lended_settleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this record as fully settled?'**
  String get lended_settleConfirm;

  /// No description provided for @lended_deleteRecordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get lended_deleteRecordConfirm;

  /// No description provided for @lended_amountBelowPaid.
  ///
  /// In en, this message translates to:
  /// **'Cannot be less than paid ({amount})'**
  String lended_amountBelowPaid(String amount);

  /// No description provided for @lended_clearDueDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get lended_clearDueDateTooltip;

  /// No description provided for @lended_recordPartialPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Partial Payment'**
  String get lended_recordPartialPayment;

  /// No description provided for @lended_remainingAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String lended_remainingAmountLabel(String amount);

  /// No description provided for @lended_paymentAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Amount ({currency})'**
  String lended_paymentAmountLabel(String currency);

  /// No description provided for @lended_accountOptional.
  ///
  /// In en, this message translates to:
  /// **'Account (optional)'**
  String get lended_accountOptional;

  /// No description provided for @lended_noAccountLinked.
  ///
  /// In en, this message translates to:
  /// **'No account linked'**
  String get lended_noAccountLinked;

  /// No description provided for @lended_positiveAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive amount'**
  String get lended_positiveAmountError;

  /// No description provided for @lended_exceedsRemainingError.
  ///
  /// In en, this message translates to:
  /// **'Cannot exceed remaining {amount}'**
  String lended_exceedsRemainingError(String amount);

  /// No description provided for @lended_paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded {amount} payment'**
  String lended_paymentRecorded(String amount);

  /// No description provided for @lended_savePayment.
  ///
  /// In en, this message translates to:
  /// **'Save Payment'**
  String get lended_savePayment;

  /// No description provided for @loans_skippedEntry.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get loans_skippedEntry;

  /// No description provided for @loans_overpaymentWarning.
  ///
  /// In en, this message translates to:
  /// **'Amount exceeds remaining balance ({amount}).'**
  String loans_overpaymentWarning(String amount);

  /// No description provided for @certificates_percentPerAnnum.
  ///
  /// In en, this message translates to:
  /// **'{rate}% p.a.'**
  String certificates_percentPerAnnum(String rate);

  /// No description provided for @certificates_earlyRedeemBanner.
  ///
  /// In en, this message translates to:
  /// **'This certificate matures on {date}. Redeeming early may incur bank penalties or forfeit remaining interest.'**
  String certificates_earlyRedeemBanner(String date);

  /// No description provided for @certificates_earlyRedeemWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: Redeeming before maturity ({date}) may incur early-break penalties.'**
  String certificates_earlyRedeemWarning(String date);

  /// No description provided for @wishlist_useLinkedGoalFunds.
  ///
  /// In en, this message translates to:
  /// **'Use Linked Goal Funds'**
  String get wishlist_useLinkedGoalFunds;

  /// No description provided for @wishlist_useLinkedGoalFundsSub.
  ///
  /// In en, this message translates to:
  /// **'Avoid double-charging ({amount} saved in {goalName})'**
  String wishlist_useLinkedGoalFundsSub(String amount, String goalName);

  /// No description provided for @wishlist_convertedPreview.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} from {accountName}'**
  String wishlist_convertedPreview(String amount, String accountName);

  /// No description provided for @wishlist_rateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate unavailable for {fromCurrency} → {toCurrency}'**
  String wishlist_rateUnavailable(String fromCurrency, String toCurrency);

  /// No description provided for @assets_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this asset?'**
  String get assets_deleteConfirm;

  /// No description provided for @categories_usageSubcategories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subcategory} other{{count} subcategories}}'**
  String categories_usageSubcategories(int count);

  /// No description provided for @categories_usageBudgets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 budget} other{{count} budgets}}'**
  String categories_usageBudgets(int count);

  /// No description provided for @categories_usageRecurring.
  ///
  /// In en, this message translates to:
  /// **'{count} recurring'**
  String categories_usageRecurring(int count);

  /// No description provided for @categories_usagePresets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 preset} other{{count} presets}}'**
  String categories_usagePresets(int count);

  /// No description provided for @categories_usageTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String categories_usageTransactions(int count);

  /// No description provided for @categories_usageSplits.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 split} other{{count} splits}}'**
  String categories_usageSplits(int count);

  /// No description provided for @categories_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get categories_deleteConfirm;

  /// No description provided for @categories_deleteUsedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Used by: {details}. Budgets for this category will be removed.'**
  String categories_deleteUsedConfirm(String details);

  /// No description provided for @categories_deleteSubConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this subcategory?'**
  String get categories_deleteSubConfirm;

  /// No description provided for @categories_deleteSubUsedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Used by: {details}. Budgets for this subcategory will be removed.'**
  String categories_deleteSubUsedConfirm(String details);

  /// No description provided for @onboarding_accountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an account name or tap Skip for now.'**
  String get onboarding_accountNameRequired;

  /// No description provided for @creditCard_crossCurrencyDeduction.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} will be deducted from {accountName}'**
  String creditCard_crossCurrencyDeduction(String amount, String accountName);

  /// No description provided for @netWorth_range7D.
  ///
  /// In en, this message translates to:
  /// **'7D'**
  String get netWorth_range7D;

  /// No description provided for @netWorth_range30D.
  ///
  /// In en, this message translates to:
  /// **'30D'**
  String get netWorth_range30D;

  /// No description provided for @netWorth_range90D.
  ///
  /// In en, this message translates to:
  /// **'90D'**
  String get netWorth_range90D;

  /// No description provided for @netWorth_range1Y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get netWorth_range1Y;

  /// No description provided for @netWorth_rangeAll.
  ///
  /// In en, this message translates to:
  /// **'ALL'**
  String get netWorth_rangeAll;

  /// No description provided for @calendar_certMaturity.
  ///
  /// In en, this message translates to:
  /// **'Maturity'**
  String get calendar_certMaturity;

  /// No description provided for @calendar_certPayout.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get calendar_certPayout;

  /// No description provided for @calendar_creditCardsDue.
  ///
  /// In en, this message translates to:
  /// **'Credit Cards Due'**
  String get calendar_creditCardsDue;

  /// No description provided for @wrapped_saveReceiptDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Wrapped Receipt'**
  String get wrapped_saveReceiptDialogTitle;

  /// No description provided for @wrapped_receiptSaved.
  ///
  /// In en, this message translates to:
  /// **'Receipt image saved.'**
  String get wrapped_receiptSaved;

  /// No description provided for @wrapped_receiptSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save receipt: {error}'**
  String wrapped_receiptSaveFailed(String error);

  /// No description provided for @wrapped_saveReceiptPng.
  ///
  /// In en, this message translates to:
  /// **'Save Receipt PNG'**
  String get wrapped_saveReceiptPng;

  /// No description provided for @currency_converter_logExpense.
  ///
  /// In en, this message translates to:
  /// **'Log Expense'**
  String get currency_converter_logExpense;

  /// No description provided for @backup_createEncTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt Backup'**
  String get backup_createEncTitle;

  /// No description provided for @backup_createEncDesc.
  ///
  /// In en, this message translates to:
  /// **'Set a password to protect this backup archive with AES-GCM-256 encryption. If you forget it, the backup cannot be restored.'**
  String get backup_createEncDesc;

  /// No description provided for @backup_createEncAction.
  ///
  /// In en, this message translates to:
  /// **'Encrypt & Save'**
  String get backup_createEncAction;

  /// No description provided for @backup_wrongPasswordRetry.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get backup_wrongPasswordRetry;

  /// No description provided for @backup_mergeRestore.
  ///
  /// In en, this message translates to:
  /// **'Merge Restore'**
  String get backup_mergeRestore;

  /// No description provided for @backup_mergeRestoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Adds new records from the backup while keeping existing local items and balances untouched.'**
  String get backup_mergeRestoreDesc;

  /// No description provided for @backup_mergeRestoredSummary.
  ///
  /// In en, this message translates to:
  /// **'Merge complete: {inserted} new added, {skipped} existing skipped.'**
  String backup_mergeRestoredSummary(int inserted, int skipped);

  /// No description provided for @backup_missingPrereqWarning.
  ///
  /// In en, this message translates to:
  /// **'Missing in backup: {deps}. Restoring without them may leave unlinked records.'**
  String backup_missingPrereqWarning(String deps);

  /// No description provided for @backup_emptyBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup does not contain any restorable records.'**
  String get backup_emptyBackupMessage;

  /// No description provided for @backup_undoAvailableBanner.
  ///
  /// In en, this message translates to:
  /// **'Previous data saved — you can undo the last restore.'**
  String get backup_undoAvailableBanner;

  /// No description provided for @backup_undoRestoreBtn.
  ///
  /// In en, this message translates to:
  /// **'Undo Restore'**
  String get backup_undoRestoreBtn;

  /// No description provided for @backup_confirmDisableAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn Off Auto Backup?'**
  String get backup_confirmDisableAutoTitle;

  /// No description provided for @backup_confirmDisableAutoBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the selected backup folder and clears your auto-backup encryption password. You will need to set them up again if you re-enable it.'**
  String get backup_confirmDisableAutoBody;

  /// No description provided for @backup_confirmDisableEncTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable Auto-Backup Encryption?'**
  String get backup_confirmDisableEncTitle;

  /// No description provided for @backup_confirmDisableEncBody.
  ///
  /// In en, this message translates to:
  /// **'Future auto-backups will be saved unencrypted and the saved encryption password will be cleared.'**
  String get backup_confirmDisableEncBody;

  /// No description provided for @backup_disableAction.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get backup_disableAction;

  /// No description provided for @backup_autoPending.
  ///
  /// In en, this message translates to:
  /// **'No auto-backup has run yet.'**
  String get backup_autoPending;

  /// No description provided for @backup_autoNextRun.
  ///
  /// In en, this message translates to:
  /// **'Next scheduled run: {time}'**
  String backup_autoNextRun(String time);

  /// No description provided for @backup_autoSkipped.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup skipped: {reason}'**
  String backup_autoSkipped(String reason);

  /// No description provided for @backup_folderSelectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not select folder: {error}'**
  String backup_folderSelectFailed(String error);

  /// No description provided for @backup_csvDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get backup_csvDateFormat;

  /// No description provided for @backup_csvDateAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get backup_csvDateAuto;

  /// No description provided for @backup_csvDateDmy.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get backup_csvDateDmy;

  /// No description provided for @backup_csvDateMdy.
  ///
  /// In en, this message translates to:
  /// **'MM/DD/YYYY'**
  String get backup_csvDateMdy;

  /// No description provided for @backup_csvDateYmd.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get backup_csvDateYmd;

  /// No description provided for @backup_csvFallbackAccount.
  ///
  /// In en, this message translates to:
  /// **'Default Account'**
  String get backup_csvFallbackAccount;

  /// No description provided for @backup_csvDuplicateColError.
  ///
  /// In en, this message translates to:
  /// **'Each required field must be mapped to a different column.'**
  String get backup_csvDuplicateColError;

  /// No description provided for @backup_csvPreviewHeader.
  ///
  /// In en, this message translates to:
  /// **'Preview · {valid} valid, {skipped} skipped, {duplicates} duplicate'**
  String backup_csvPreviewHeader(int valid, int skipped, int duplicates);

  /// No description provided for @backup_csvImportSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} rows ({skipped} skipped, {duplicates} duplicates).'**
  String backup_csvImportSummary(int imported, int skipped, int duplicates);

  /// No description provided for @backup_greenStashImportedSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} goals and {contributions} contributions from GreenStash.'**
  String backup_greenStashImportedSummary(int count, int contributions);

  /// No description provided for @backup_trackWalletImportedSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {imported} transactions from TrackWallet ({skipped} skipped, {duplicates} duplicates).'**
  String backup_trackWalletImportedSummary(
      int imported, int skipped, int duplicates);

  /// No description provided for @backup_csvEncodingHint.
  ///
  /// In en, this message translates to:
  /// **'Could not decode file text. Please save the CSV as UTF-8 and try again.'**
  String get backup_csvEncodingHint;

  /// No description provided for @backup_csvNoAccountError.
  ///
  /// In en, this message translates to:
  /// **'Please create a non-gold account before importing CSV transactions.'**
  String get backup_csvNoAccountError;

  /// No description provided for @export_csvRoundTripNote.
  ///
  /// In en, this message translates to:
  /// **'CSV is ideal for spreadsheets and basic re-imports. Use Backup (.zip / .enc) for a complete lossless backup.'**
  String get export_csvRoundTripNote;

  /// No description provided for @export_asCsvLabel.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV (.csv)'**
  String get export_asCsvLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'ar',
        'bn',
        'de',
        'en',
        'es',
        'fr',
        'hi',
        'it',
        'ja',
        'pt',
        'ru',
        'zh'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
