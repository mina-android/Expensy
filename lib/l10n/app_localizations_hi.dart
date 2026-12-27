// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get settings_title => 'सेटिंग्स';

  @override
  String get settings_appearance => 'प्रकटन';

  @override
  String get settings_theme => 'थीम';

  @override
  String get settings_system => 'सिस्टम';

  @override
  String get settings_light => 'हल्का';

  @override
  String get settings_dark => 'गहरा';

  @override
  String get settings_amoledTitle => 'प्योर ब्लैक (AMOLED)';

  @override
  String get settings_amoledSubtitle =>
      'डार्क मोड में काली पृष्ठभूमि को लागू करता है';

  @override
  String get settings_systemDefault => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get settings_dynamicColor => 'गतिशील रंग';

  @override
  String get settings_dynamicColorSubtitle =>
      'सिस्टम वॉलपेपर रंगों का उपयोग करें';

  @override
  String get settings_accentColor => 'एक्सेंट रंग';

  @override
  String get settings_appFont => 'ऐप फ़ॉन्ट';

  @override
  String get settings_currency => 'मुद्रा';

  @override
  String get settings_defaultCurrency => 'डिफ़ॉल्ट मुद्रा';

  @override
  String get settings_preferences => 'प्राथमिकताएं';

  @override
  String get settings_weekStartsOn => 'सप्ताह शुरू होता है';

  @override
  String get settings_monday => 'सोमवार';

  @override
  String get settings_sunday => 'रविवार';

  @override
  String get settings_hideBalance => 'बैलेंस छुपाएं';

  @override
  String get settings_hideBalanceSubtitle => 'राशियों के बजाय ••••• दिखाएं';

  @override
  String get settings_language => 'भाषा';

  @override
  String get settings_profile => 'प्रोफ़ाइल';

  @override
  String get settings_displayName => 'प्रदर्शित नाम';

  @override
  String get settings_notSet => 'सेट नहीं किया गया';

  @override
  String get settings_about => 'के बारे में';

  @override
  String get settings_version => 'संस्करण';

  @override
  String get settings_privacy => 'गोपनीयता';

  @override
  String get settings_privacySubtitle =>
      'सभी डेटा स्थानीय रूप से संग्रहीत — 100% ऑफ़लाइन';

  @override
  String get settings_github => 'गिटहब';

  @override
  String get settings_githubSubtitle => 'स्रोत कोड देखें';

  @override
  String get settings_developer => 'डेवलपर';

  @override
  String get settings_developerSubtitle =>
      'Mina Android द्वारा और प्रोजेक्ट्स खोजें';

  @override
  String get settings_githubProfile => 'GitHub प्रोफ़ाइल';

  @override
  String get settings_developerWebsite => 'डेवलपर वेबसाइट';

  @override
  String get settings_close => 'बंद करें';

  @override
  String get settings_yourName => 'आपका नाम';

  @override
  String get settings_cancel => 'रद्द करें';

  @override
  String get settings_save => 'सहेजें';

  @override
  String recurring_expenses(Object count) {
    return 'खर्च ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'आय ($count)';
  }

  @override
  String get recurring_monthly => 'मासिक';

  @override
  String get recurring_weekly => 'साप्ताहिक';

  @override
  String get recurring_noRecurringExpenses => 'कोई आवर्ती खर्च नहीं';

  @override
  String get recurring_noRecurringIncome => 'कोई आवर्ती आय नहीं';

  @override
  String get recurring_tapPlusToAddOne => 'जोड़ने के लिए + टैप करें';

  @override
  String recurring_fromOngoing(Object date) {
    return '$date से · जारी';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$total में से $paid का भुगतान किया गया';
  }

  @override
  String get recurring_overdue => 'अतिदेय!';

  @override
  String get recurring_dueToday => 'आज देय';

  @override
  String recurring_dueInDays(Object days) {
    return '$days दिन में देय';
  }

  @override
  String get recurring_edit => 'संपादित करें';

  @override
  String get recurring_skipBtn => 'छोड़ें';

  @override
  String recurring_nextDate(Object date) {
    return 'अगला: $date';
  }

  @override
  String get recurring_pay => 'भुगतान करें';

  @override
  String get recurring_paymentHistory => 'भुगतान इतिहास';

  @override
  String get recurring_notificationPermissionDenied =>
      'सूचना की अनुमति अस्वीकृत। इसे सेटिंग्स → ऐप्स → Expensy → सूचनाएँ में सक्षम करें।';

  @override
  String get recurring_remindMeAt => 'मुझे याद दिलाएं';

  @override
  String get recurring_editRecurring => 'आवर्ती संपादित करें';

  @override
  String get recurring_addRecurring => 'आवर्ती भुगतान जोड़ें';

  @override
  String get recurring_name => 'नाम';

  @override
  String get recurring_amountPerPayment => 'प्रति भुगतान राशि';

  @override
  String recurring_firstDate(Object date) {
    return 'प्रथम: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'अंतिम: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'कोई अंतिम भुगतान नहीं (जारी)';

  @override
  String get accounts_refreshExchangeRates => 'विनिमय दरें रीफ़्रेश करें';

  @override
  String get accounts_noAccounts => 'कोई खाते नहीं';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'अपना पहला खाता जोड़ने के लिए + टैप करें';

  @override
  String get accounts_fetchingExchangeRates =>
      'विनिमय दरें प्राप्त की जा रही हैं…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'विनिमय दरें अनुपलब्ध (ऑफ़लाइन)। शेष राशि मूल मुद्रा में दिखाई गई है।';

  @override
  String get accounts_unknown => 'अज्ञात';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'दरें $timeStr अपडेट की गईं · रीफ़्रेश करने के लिए ↺ टैप करें';
  }

  @override
  String get accounts_goldCaps => 'स्वर्ण';

  @override
  String get accounts_balance => 'शेष राशि';

  @override
  String get accounts_income => 'आय';

  @override
  String get accounts_expense => 'खर्च';

  @override
  String get accounts_txs => 'लेन-देन';

  @override
  String get accounts_value => 'मूल्य';

  @override
  String get accounts_karat => 'कैरेट';

  @override
  String accounts_pure(Object percentage) {
    return '$percentage% शुद्ध';
  }

  @override
  String get accounts_weightLabel => 'वजन';

  @override
  String get accounts_perGram => 'प्रति ग्राम';

  @override
  String get accounts_bank => 'बैंक';

  @override
  String get accounts_cash => 'नकद';

  @override
  String get accounts_savings => 'बचत';

  @override
  String get accounts_creditCard => 'क्रेडिट कार्ड';

  @override
  String get accounts_eWallet => 'ई-वॉलेट';

  @override
  String get accounts_gold => 'स्वर्ण';

  @override
  String get accounts_editAccount => 'खाता संपादित करें';

  @override
  String get accounts_addAccount => 'नया खाता जोड़ें';

  @override
  String get accounts_accountName => 'खाता नाम';

  @override
  String get accounts_weightInGrams => 'ग्राम में वजन';

  @override
  String get accounts_initialBalance => 'प्रारंभिक शेष';

  @override
  String get accounts_wontCountTowardYourHome =>
      'आपकी होम स्क्रीन के कुल योग में नहीं गिना जाएगा';

  @override
  String get accounts_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get accounts_fetchingGoldPrice => 'सोने की कीमत प्राप्त की जा रही है…';

  @override
  String get accounts_goldPriceUnavailable =>
      'सोने की कीमत अनुपलब्ध — अपना कनेक्शन जांचें';

  @override
  String lended_person_owesYou(Object name) {
    return '$name आप पर बकाया है';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'आप $name पर बकाया हैं';
  }

  @override
  String get lended_person_allSettledUp => 'सब चुकता हो गया';

  @override
  String get lended_person_noRecordsYet => 'अभी कोई रिकॉर्ड नहीं';

  @override
  String get lended_person_tapPlusToLog =>
      'उधार दिए गए या लिए गए पैसे लॉग करने के लिए + टैप करें';

  @override
  String get lended_person_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get lended_person_lent => 'उधार दिया';

  @override
  String get lended_person_borrowed => 'उधार लिया';

  @override
  String get lended_person_overdue => 'अतिदेय!';

  @override
  String lended_person_due(Object date) {
    return '$date को देय';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return '$time पर अनुस्मारक';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'सूचना की अनुमति अस्वीकृत। इसे सेटिंग्स → ऐप्स → Expensy → सूचनाएँ में सक्षम करें।';

  @override
  String get lended_person_remindMeAtPrompt => 'मुझे याद दिलाएं';

  @override
  String get lended_person_editRecord => 'रिकॉर्ड संपादित करें';

  @override
  String get lended_person_addRecord => 'रिकॉर्ड जोड़ें';

  @override
  String get lended_person_amount => 'राशि';

  @override
  String lended_person_dueColon(Object date) {
    return 'देय: $date';
  }

  @override
  String get lended_person_noDueDate => 'कोई देय तिथि नहीं';

  @override
  String get lended_person_setDueFirst => 'पहले देय तिथि सेट करें';

  @override
  String get lended_person_notifiedOnDue => 'आपको देय तिथि पर सूचित किया जाएगा';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'यह देय होने पर सूचना प्राप्त करें';

  @override
  String get lended_person_thatTimePassed =>
      'आज वह समय बीत चुका है — आपको इसके बजाय शीघ्र ही सूचित किया जाएगा।';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'सूचना $date को $time पर आएगी।';
  }

  @override
  String get lended_person_saveChangesBtn => 'परिवर्तन सहेजें';

  @override
  String get lended_person_addRecordBtn => 'रिकॉर्ड जोड़ें';

  @override
  String get transactions_searchTransactions => 'लेन-देन खोजें...';

  @override
  String get transactions_all => 'सभी';

  @override
  String get transactions_income => 'आय';

  @override
  String get transactions_expenses => 'खर्च';

  @override
  String get transactions_lent => 'उधार दिया';

  @override
  String get transactions_borrowed => 'उधार लिया';

  @override
  String get transactions_noTransactions => 'कोई लेन-देन नहीं';

  @override
  String get transactions_tapPlusToAddOne => 'एक जोड़ने के लिए + टैप करें';

  @override
  String get transactions_today => 'आज';

  @override
  String get transactions_yesterday => 'कल';

  @override
  String transactions_lentTo(Object name) {
    return '$name को उधार दिया';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return '$name से उधार लिया';
  }

  @override
  String get transactions_unknown => 'अज्ञात';

  @override
  String transactions_due(Object date) {
    return '$date को देय';
  }

  @override
  String get transactions_unsettled => 'अनिर्णीत';

  @override
  String get onboarding_restoreFailed =>
      'पुनर्स्थापना विफल: फ़ाइल दूषित हो सकती है या Expensy बैकअप नहीं हो सकती है।';

  @override
  String get onboarding_continue => 'जारी रखें';

  @override
  String get onboarding_yourPersonalTracker =>
      'आपका व्यक्तिगत, 100% ऑफ़लाइन वित्त ट्रैकर।\nक्या आपके पास पहले से किसी अन्य डिवाइस या पिछले इंस्टॉल से बैकअप है?';

  @override
  String get onboarding_restoring => 'पुनर्स्थापित किया जा रहा है...';

  @override
  String get onboarding_chooseBackupFile => 'बैकअप फ़ाइल चुनें';

  @override
  String get onboarding_letsGetYouSetUp => 'आइए आपका सेटअप करें';

  @override
  String get onboarding_yourName => 'आपका नाम';

  @override
  String get onboarding_accountName => 'खाता नाम';

  @override
  String get onboarding_bank => 'बैंक';

  @override
  String get onboarding_cash => 'नकद';

  @override
  String get onboarding_savings => 'बचत';

  @override
  String get onboarding_wallet => 'वॉलेट';

  @override
  String get onboarding_startingBalance => 'प्रारंभिक शेष';

  @override
  String get backup_replaceDataWarning =>
      'यह आपके सभी वर्तमान डेटा को बैकअप से बदल देगा।\nएक सुरक्षा स्नैपशॉट सहेजा जाता है ताकि आप इस पुनर्स्थापना को पूर्ववत कर सकें।';

  @override
  String get backup_whatsIncluded => 'क्या शामिल है';

  @override
  String get backup_backupDescription =>
      'हर बैकअप में आपका सारा डेटा शामिल है — खाते, लेन-देन, आवर्ती भुगतान और उनका भुगतान/छोड़ने का इतिहास, बजट, विशलिस्ट आइटम, उधार दिए गए और लिए गए व्यक्ति और रिकॉर्ड, संपत्तियां, श्रेणियां और ऐप सेटिंग्स।';

  @override
  String get backup_saving => 'सहेजा जा रहा है...';

  @override
  String get backup_saveBackup => 'बैकअप सहेजें';

  @override
  String get backup_restoring => 'पुनर्स्थापित किया जा रहा है...';

  @override
  String get backup_restoreBackupBtn => 'बैकअप पुनर्स्थापित करें';

  @override
  String get backup_restoreWarningText =>
      'किसी भी ऐप संस्करण के बैकअप के साथ संगत। गुम फ़ील्ड सुरक्षित डिफ़ॉल्ट से भरे गए हैं।';

  @override
  String get backup_included => 'शामिल';

  @override
  String get backup_accounts => 'खाते';

  @override
  String get backup_transactions => 'लेन-देन';

  @override
  String get backup_recurringPayments => 'आवर्ती भुगतान';

  @override
  String get backup_recurringHistory => 'आवर्ती इतिहास';

  @override
  String get backup_budgets => 'बजट';

  @override
  String get backup_wishlist => 'विशलिस्ट';

  @override
  String get backup_lentPeople => 'उधार दिया/लिया — लोग';

  @override
  String get backup_lentRecords => 'उधार दिया/लिया — रिकॉर्ड';

  @override
  String get backup_assets => 'संपत्तियां';

  @override
  String get backup_categories => 'श्रेणियां';

  @override
  String get backup_settings => 'सेटिंग्स';

  @override
  String backup_backupSavedSuccessfully(String savedPath) {
    return 'बैकअप सफलतापूर्वक सहेजा गया:\n$savedPath';
  }

  @override
  String backup_backupFailed(String error) {
    return 'बैकअप विफल: $error';
  }

  @override
  String backup_upgradedFrom(String originalVersion, String schemaVersion) {
    return ' (v$originalVersion से v$schemaVersion में अपग्रेड किया गया)';
  }

  @override
  String backup_dataRestoredSuccessfully(String vLabel) {
    return 'डेटा सफलतापूर्वक पुनर्स्थापित किया गया!$vLabel';
  }

  @override
  String backup_restoreFailed(String error) {
    return 'पुनर्स्थापना विफल: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'पुनर्स्थापना विफल: फ़ाइल दूषित हो सकती है या Expensy बैकअप नहीं हो सकती है।';

  @override
  String get budget_noBudgetsYet => 'अभी तक कोई बजट नहीं';

  @override
  String get budget_tapToAddBudget =>
      'प्रति श्रेणी खर्च सीमा निर्धारित करने के लिए + टैप करें';

  @override
  String get budget_budgeted => 'बजट में रखा गया';

  @override
  String get budget_leftToSpend => 'खर्च के लिए शेष';

  @override
  String get budget_spent => 'खर्च किया गया';

  @override
  String get budget_overLimit => 'सीमा से अधिक';

  @override
  String get budget_unknown => 'अज्ञात';

  @override
  String get budget_weeklyLabel => 'साप्ताहिक';

  @override
  String get budget_monthlyLabel => 'मासिक';

  @override
  String budget_overAmount(String amount) {
    return '$amount अधिक';
  }

  @override
  String budget_leftAmount(String amount) {
    return '$amount शेष';
  }

  @override
  String budget_percentUsed(String percent) {
    return '$percent% उपयोग किया गया';
  }

  @override
  String get budget_editBudget => 'बजट संपादित करें';

  @override
  String get budget_setBudget => 'नया बजट जोड़ें';

  @override
  String get budget_budgetAmount => 'बजट राशि';

  @override
  String budget_previewFor(String catName) {
    return '\"$catName\" के लिए पूर्वावलोकन';
  }

  @override
  String budget_spentAmount(String amount) {
    return 'खर्च: $amount';
  }

  @override
  String budget_ofAmount(String amount) {
    return '$amount में से';
  }

  @override
  String get budget_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get budget_budget => 'बजट';

  @override
  String get budget_rollover => 'रोलओवर (लिफाफा)';

  @override
  String get budget_rolloverDesc =>
      'अप्रयुक्त अधिशेष या घाटे को अगली अवधि में ले जाएं';

  @override
  String get budget_rolloverBadge => 'रोलओवर';

  @override
  String budget_base(Object amount) {
    return 'आधार: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'रोलओवर ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'कुल उपलब्ध: $amount';
  }

  @override
  String get budget_lastWeek => 'पिछला सप्ताह';

  @override
  String get pacing_dailyBudget => 'सुरक्षित दैनिक खर्च';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'सुरक्षित खर्च: $amount/दिन ($days दिन शेष)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'खर्च की गति तेज — $amount/दिन तक सीमित रखें';
  }

  @override
  String get pacing_overPaced =>
      'गति चेतावनी — बजट में रहने के लिए खर्च धीमा करें';

  @override
  String get pacing_budgetExhausted => 'बजट समाप्त — कोई दैनिक भत्ता शेष नहीं';

  @override
  String get pacing_onTrack => 'नियंत्रण में';

  @override
  String get pacing_fast => 'तेज गति';

  @override
  String get pacing_alert => 'गति चेतावनी';

  @override
  String pacing_daysLeft(Object days) {
    return '$days दिन शेष';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'बजट सीमा निर्धारित करने के लिए टैप करें →';

  @override
  String get pacing_dailyAvgPace => 'दैनिक गति';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / दिन';
  }

  @override
  String get calendar_title => 'वित्तीय कैलेंडर';

  @override
  String get calendar_subtitle => 'दैनिक खर्च हीटमैप और देय तिथियां';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count शून्य-खर्च दिन';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'शून्य-खर्च दिवस! 🎉';

  @override
  String get calendar_zeroSpendDayDesc =>
      'शानदार वित्तीय अनुशासन! आज कोई खर्च नहीं हुआ।';

  @override
  String get calendar_billsDue => 'देय बिल और सदस्यताएँ';

  @override
  String get calendar_loansDue => 'देय ऋण किश्तें';

  @override
  String get calendar_lendedDue => 'अपेक्षित पुनर्भुगतान';

  @override
  String calendar_dayTransactions(Object count) {
    return 'लेन-देन ($count)';
  }

  @override
  String get calendar_noActivity => 'इस तिथि पर कोई लेन-देन या देयता नहीं है';

  @override
  String get calendar_today => 'आज';

  @override
  String get wrapped_title => 'Expensy रैप्ड';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'आपका $month का रैप तैयार है!';
  }

  @override
  String get wrapped_bannerSub =>
      'अपनी मासिक वित्तीय कहानी देखने के लिए टैप करें';

  @override
  String get wrapped_theBigPicture => 'पूरी तस्वीर';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return '$month में आपके पैसे का प्रवाह इस प्रकार रहा';
  }

  @override
  String get wrapped_totalInflow => 'कुल आय';

  @override
  String get wrapped_totalOutflow => 'कुल व्यय';

  @override
  String get wrapped_netSavings => 'शुद्ध बचत';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'बचत दर: $rate%';
  }

  @override
  String get wrapped_topCategoryTitle => 'पैसा कहाँ खर्च हुआ?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'आपकी शीर्ष खर्च श्रेणी $category थी';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return 'आपके कुल खर्च का $percent%';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'सबसे बड़ा खर्च';

  @override
  String get wrapped_biggestSplurgeSub => 'महीने का आपका सबसे बड़ा खर्च';

  @override
  String get wrapped_noSplurge =>
      'कोई बड़ा खर्च नहीं! इस महीने आपका कोई खर्च नहीं था।';

  @override
  String get wrapped_heroHabitTitle => 'हीरो आदत';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count शून्य खर्च वाले दिन';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'आपने शून्य खर्च के साथ $count दिन हासिल किए। उत्कृष्ट वित्तीय अनुशासन!';
  }

  @override
  String get wrapped_receiptTitle => 'मासिक विवरण';

  @override
  String get wrapped_obscureToggle => 'साझा करने के लिए राशि छुपाएं';

  @override
  String get wrapped_showToggle => 'राशि दिखाएं';

  @override
  String get wrapped_replay => 'कहानी फिर से चलाएं';

  @override
  String get insights_other => 'अन्य';

  @override
  String get insights_noDataYet => 'अभी कोई डेटा नहीं';

  @override
  String get insights_addSomeTransactions =>
      'इनसाइट देखने के लिए कुछ लेन-देन जोड़ें';

  @override
  String get insights_thisMonthVsLastMonth => 'इस महीने बनाम पिछले महीने';

  @override
  String get insights_dailyAverage => 'दैनिक औसत';

  @override
  String insights_perDayBasedOn(String days) {
    return 'प्रति दिन · इस महीने के $days दिनों के आधार पर';
  }

  @override
  String get insights_incomeVsExpenses => 'आय बनाम खर्च';

  @override
  String insights_incomeAmount(String amount) {
    return 'आय $amount';
  }

  @override
  String insights_expensesAmount(String amount) {
    return 'खर्च $amount';
  }

  @override
  String insights_percentSaved(String percent) {
    return 'इस महीने $percent% बचाया गया';
  }

  @override
  String get insights_topSpendingCategories => 'शीर्ष खर्च श्रेणियां';

  @override
  String insights_percentOfTotal(String percent) {
    return 'कुल का $percent%';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'इस महीने का सबसे बड़ा खर्च';

  @override
  String get insights_categoryTrends =>
      'श्रेणी रुझान (पिछले महीने की तुलना में)';

  @override
  String get insights_12MonthTrend => '12-महीने का रुझान';

  @override
  String get insights_incomeLabel => 'आय';

  @override
  String get insights_expensesLabel => 'खर्च';

  @override
  String get categories_expenseLabel => 'खर्च';

  @override
  String get categories_incomeLabel => 'आय';

  @override
  String get categories_editCategory => 'श्रेणी संपादित करें';

  @override
  String get categories_addCategory => 'श्रेणी जोड़ें';

  @override
  String get categories_categoryName => 'श्रेणी का नाम';

  @override
  String get categories_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get statistics_other => 'अन्य';

  @override
  String get statistics_allAccounts => 'सभी खाते';

  @override
  String get statistics_income => 'आय';

  @override
  String get statistics_expenses => 'खर्च';

  @override
  String get statistics_expense => 'खर्च';

  @override
  String get statistics_net => 'शुद्ध';

  @override
  String statistics_6MonthOverviewAccount(String accountName) {
    return '6-महीने का अवलोकन · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6-महीने का अवलोकन';

  @override
  String get add_transaction_editTransaction => 'लेन-देन संपादित करें';

  @override
  String get add_transaction_addTransaction => 'लेन-देन दर्ज करें';

  @override
  String get add_transaction_amount => 'राशि';

  @override
  String add_transaction_conversionPreview(String amount, String accountName) {
    return '≈ $amount $accountName से काटे जाएंगे';
  }

  @override
  String get add_transaction_accountFallback => 'खाता';

  @override
  String get add_transaction_descriptionOptional => 'विवरण (वैकल्पिक)';

  @override
  String get add_transaction_noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get add_transaction_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get more_statistics => 'आँकड़े';

  @override
  String get more_statisticsSub => 'चार्ट और मासिक सारांश';

  @override
  String get more_insights => 'इनसाइट';

  @override
  String get more_insightsSub => 'रुझान, औसत और श्रेणी विश्लेषण';

  @override
  String get more_currencyConverter => 'मुद्रा परिवर्तक';

  @override
  String get more_currencyConverterSub => 'तुरंत मुद्राओं के बीच कनवर्ट करें';

  @override
  String get more_wishlist => 'विशलिस्ट';

  @override
  String more_wishlistSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'उधार दिया गया पैसा';

  @override
  String more_lentMoneySub(int count) {
    return '$count बकाया';
  }

  @override
  String get more_assets => 'संपत्तियां';

  @override
  String more_assetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count संपत्तियां',
      one: '1 संपत्ति',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'श्रेणियां';

  @override
  String more_categoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count श्रेणियां',
      one: '1 श्रेणी',
    );
    return '$_temp0';
  }

  @override
  String get more_exportTransactions => 'लेन-देन निर्यात करें';

  @override
  String get more_exportTransactionsSub => 'एक्सेल (.xlsx) के रूप में सहेजें';

  @override
  String get more_backupRestore => 'बैकअप और पुनर्स्थापना';

  @override
  String get more_backupRestoreSub => 'अपना डेटा सहेजें या लोड करें';

  @override
  String get more_settings => 'सेटिंग्स';

  @override
  String get more_sectionTools => 'वित्तीय उपकरण';

  @override
  String get more_sectionAnalytics => 'विश्लेषण और अंतर्दृष्टि';

  @override
  String get more_sectionPreferences => 'प्राथमिकताएं और डेटा';

  @override
  String get home_income => 'आय';

  @override
  String get home_expenses => 'खर्च';

  @override
  String get wishlist_noItems => 'कोई विशलिस्ट आइटम नहीं';

  @override
  String get wishlist_noItemsSub =>
      'आप जिन चीज़ों के लिए बचत कर रहे हैं उन्हें जोड़ने के लिए + टैप करें';

  @override
  String get wishlist_editItem => 'आइटम संपादित करें';

  @override
  String get wishlist_addWishlistItem => 'विशलिस्ट आइटम जोड़ें';

  @override
  String get wishlist_itemName => 'आइटम का नाम';

  @override
  String get wishlist_targetPrice => 'लक्ष्य मूल्य';

  @override
  String get wishlist_priorityLow => 'कम';

  @override
  String get wishlist_priorityMedium => 'मध्यम';

  @override
  String get wishlist_priorityHigh => 'उच्च';

  @override
  String get wishlist_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get wishlist_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get wishlist_addItem => 'आइटम जोड़ें';

  @override
  String get wishlist_fundThisItem => 'फंड करें';

  @override
  String wishlist_funded(int percent, String saved, String target) {
    return '$percent% फंड हुआ ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'लक्ष्य पूरा हुआ — खरीदने के लिए तैयार!';

  @override
  String get wishlist_buyNow => 'अभी खरीदें';

  @override
  String get wishlist_purchaseTitle => 'इच्छा सूची आइटम खरीदें';

  @override
  String get wishlist_purchasePrompt =>
      'क्या आप इस खरीदारी को खाते से घटाने के लिए व्यय लेनदेन दर्ज करना चाहते हैं?';

  @override
  String get wishlist_recordAndDeduct => 'दर्ज करें और काटें';

  @override
  String get wishlist_markPurchasedOnly => 'केवल खरीदा हुआ चिह्नित करें';

  @override
  String wishlist_itemPurchased(String name) {
    return '\"$name\" को खरीदा हुआ चिह्नित किया गया!';
  }

  @override
  String savings_linkedWishlist(String item) {
    return 'इच्छा सूची से जुड़ा: $item';
  }

  @override
  String get lended_theyOweMe => 'उन पर मेरा बकाया है';

  @override
  String get lended_iOweThem => 'मुझ पर उनका बकाया है';

  @override
  String get lended_net => 'शुद्ध';

  @override
  String get lended_noOneYet => 'अभी कोई नहीं';

  @override
  String get lended_noOneYetSub =>
      'उधार देने या लेने वाले व्यक्ति को जोड़ने के लिए + टैप करें';

  @override
  String get lended_owesYou => 'आप पर बकाया है';

  @override
  String get lended_youOwe => 'आप बकाया हैं';

  @override
  String get lended_settledUp => 'चुकता हो गया';

  @override
  String get lended_noActiveRecords => 'कोई सक्रिय रिकॉर्ड नहीं';

  @override
  String lended_activeRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय रिकॉर्ड',
      one: '1 सक्रिय रिकॉर्ड',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'व्यक्ति को संपादित करें';

  @override
  String get lended_addPerson => 'व्यक्ति जोड़ें';

  @override
  String get lended_name => 'नाम';

  @override
  String get lended_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get lended_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get assets_totalAssets => 'कुल संपत्तियां';

  @override
  String get assets_items => 'आइटम';

  @override
  String get assets_noAssetsYet => 'अभी कोई संपत्तियां नहीं';

  @override
  String get assets_noAssetsYetSub =>
      'उत्पाद या संपत्ति जोड़ने के लिए + टैप करें';

  @override
  String get assets_editAsset => 'संपत्ति संपादित करें';

  @override
  String get assets_addAsset => 'संपत्ति जोड़ें';

  @override
  String get assets_productAssetName => 'उत्पाद / संपत्ति का नाम';

  @override
  String get assets_value => 'मूल्य';

  @override
  String get assets_notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get assets_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get currency_converter_loadingRates =>
      'विनिमय दरें लोड की जा रही हैं…';

  @override
  String get currency_converter_ratesUnavailable =>
      'विनिमय दरें अनुपलब्ध। इंटरनेट से कनेक्ट करें और सिंक करें।';

  @override
  String get currency_converter_rateAgeJustNow => 'अभी-अभी';

  @override
  String currency_converter_rateAgeMins(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String currency_converter_rateAgeHours(int hours) {
    return '$hours घंटे पहले';
  }

  @override
  String currency_converter_rateAgeDays(int days) {
    return '$days दिन पहले';
  }

  @override
  String currency_converter_commonConversions(String fromCurrency) {
    return '$fromCurrency से सामान्य रूपांतरण';
  }

  @override
  String transfer_fromAcc(String currency) {
    return 'से ($currency)';
  }

  @override
  String transfer_toAcc(String currency) {
    return 'में ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'विनिमय दरें लोड नहीं हुईं — राशि को ज्यों का त्यों स्थानांतरित किया जाएगा';

  @override
  String get transfer_noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get export_from => 'से';

  @override
  String get export_to => 'तक';

  @override
  String export_txCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अवधि में $count लेनदेन',
      one: 'अवधि में 1 लेनदेन',
    );
    return '$_temp0';
  }

  @override
  String export_saved(String path) {
    return 'सहेजा गया: $path';
  }

  @override
  String get export_exporting => 'निर्यात किया जा रहा है...';

  @override
  String get export_exportAsExcel => 'एक्सेल के रूप में निर्यात करें';

  @override
  String shared_widgets_deleteConfirm(String name) {
    return '\"$name\" को हटाएं? इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get shared_widgets_searchByCode => 'कोड या नाम से खोजें...';

  @override
  String get accounts_accounts => 'खाते';

  @override
  String get accounts_totalBalance => 'कुल शेष';

  @override
  String get accounts_excluded => 'बाहर रखा गया';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'सोने की कीमत अभी लोड नहीं हुई है। एक पल रुकें और पुनः प्रयास करें।';

  @override
  String get accounts_accountType => 'खाता प्रकार';

  @override
  String get accounts_currency => 'मुद्रा';

  @override
  String get accounts_goldPurityKarat => 'सोने की शुद्धता (कैरेट)';

  @override
  String get accounts_weight => 'वजन';

  @override
  String get accounts_excludeFromTotalBala => 'कुल शेष से बाहर रखें';

  @override
  String get accounts_color => 'रंग';

  @override
  String get accounts_liveGoldValue => 'लाइव सोने का मूल्य';

  @override
  String get accounts_enterWeightAboveToSe =>
      'मूल्य देखने के लिए ऊपर वजन दर्ज करें';

  @override
  String get add_transaction_expense => 'खर्च';

  @override
  String get add_transaction_income => 'आय';

  @override
  String get add_transaction_account => 'खाता';

  @override
  String get add_transaction_category => 'श्रेणी';

  @override
  String get assets_assets => 'संपत्ति';

  @override
  String get backup_restoreBackup => 'बैकअप पुनर्स्थापित करें?';

  @override
  String get backup_cancel => 'रद्द करें';

  @override
  String get backup_replaceData => 'डेटा बदलें';

  @override
  String get backup_backupRestore => 'बैकअप और पुनर्स्थापना';

  @override
  String get backup_everythingAlways => 'सब कुछ, हमेशा';

  @override
  String get backup_createBackup => 'बैकअप बनाएं';

  @override
  String get backup_saveAsJson => 'ZIP आर्काइव के रूप में सहेजें';

  @override
  String get backup_exportsAllAppDataToA =>
      'पोर्टेबल फ़ाइल में सभी ऐप डेटा निर्यात करता है';

  @override
  String get backup_restoreBackup_ => 'बैकअप पुनर्स्थापित करें';

  @override
  String get backup_loadFromJson => 'बैकअप से पुनर्स्थापित करें';

  @override
  String get backup_picksABackupFileAndR =>
      'एक बैकअप फ़ाइल चुनता है और उसे पुनर्स्थापित करता है';

  @override
  String get backup_thisOverwritesAllCur =>
      'यह सभी वर्तमान डेटा को अधिलेखित कर देगा।';

  @override
  String get budget_budgets => 'बजट';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'बजट से अधिक';

  @override
  String get budget_thisCategoryAlreadyH =>
      'इस श्रेणी में पहले से ही एक बजट है। संपादित करने के लिए टैप करें।';

  @override
  String get budget_period => 'अवधि';

  @override
  String get budget_monthly => 'मासिक';

  @override
  String get budget_weekly => 'साप्ताहिक';

  @override
  String get budget_category => 'श्रेणी';

  @override
  String get categories_categories => 'श्रेणियां';

  @override
  String get categories_expense => 'खर्च';

  @override
  String get categories_income => 'आय';

  @override
  String get categories_color => 'रंग';

  @override
  String get categories_icon => 'आइकन';

  @override
  String get categories_autoBasedOnName => 'ऑटो (नाम के आधार पर)';

  @override
  String get categories_expenseCategories => 'खर्च श्रेणियां';

  @override
  String get categories_incomeCategories => 'आय श्रेणियां';

  @override
  String get currency_converter_currencyConverter => 'मुद्रा परिवर्तक';

  @override
  String get currency_converter_amount => 'राशि';

  @override
  String get currency_converter_convertedTo => 'में परिवर्तित';

  @override
  String get export_exportTransactions => 'लेनदेन निर्यात करें';

  @override
  String get export_dateRange => 'तिथि सीमा';

  @override
  String get export_formatExcelXlsx => 'प्रारूप: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'PDF रिपोर्ट के रूप में निर्यात करें';

  @override
  String get export_formatPdf => 'प्रारूप: PDF वित्तीय रिपोर्ट (.pdf)';

  @override
  String get export_pdfGenerating => 'PDF तैयार किया जा रहा है...';

  @override
  String get export_pdfTitle => 'वित्तीय रिपोर्ट';

  @override
  String get export_pdfSummary => 'कार्यकारी सारांश';

  @override
  String get export_pdfInflow => 'कुल आय';

  @override
  String get export_pdfOutflow => 'कुल व्यय';

  @override
  String get export_pdfNet => 'शुद्ध बचत';

  @override
  String get export_pdfSavingsRate => 'बचत दर';

  @override
  String get export_pdfCategoryBreakdown => 'श्रेणीवार विवरण';

  @override
  String get export_pdfTransactions => 'विस्तृत लेनदेन';

  @override
  String get export_pdfNetWorthBreakdown => 'परिसंपत्तियां और देनदारियां';

  @override
  String get export_pdfShare => 'रिपोर्ट साझा करें';

  @override
  String get export_pdfPrint => 'प्रिंट / पूर्वावलोकन';

  @override
  String get export_pdfGeneratedBy =>
      'Expensy द्वारा निर्मित • निजी और ऑफ़लाइन';

  @override
  String get home_totalBalance => 'कुल शेष';

  @override
  String get home_accounts => 'खाते';

  @override
  String get home_recentTransactions => 'हाल के लेनदेन';

  @override
  String get home_noTransactionsYet => 'अभी तक कोई लेनदेन नहीं';

  @override
  String get home_add => 'जोड़ें';

  @override
  String get home_goodMorning => 'शुभ प्रभात';

  @override
  String get home_goodAfternoon => 'शुभ दोपहर';

  @override
  String get home_goodEvening => 'शुभ संध्या';

  @override
  String get home_converterAction => 'कनवर्टर';

  @override
  String get home_calendarAction => 'कैलेंडर';

  @override
  String get home_forecastAction => 'पूर्वानुमान';

  @override
  String get home_manage => 'प्रबंधित करें';

  @override
  String get home_seeAll => 'सभी देखें';

  @override
  String get home_addAccount => 'खाता जोड़ें';

  @override
  String get home_cards => 'कार्ड';

  @override
  String get home_addCard => 'कार्ड जोड़ें';

  @override
  String get home_monthlyOverview => 'मासिक अवलोकन';

  @override
  String get home_savingsRate => 'बचत दर';

  @override
  String get insights_insights => 'अंतर्दृष्टि';

  @override
  String get lended_person_deletePerson => 'व्यक्ति को हटाएं';

  @override
  String get lended_person_saveChanges => 'परिवर्तन सहेजें';

  @override
  String get lended_person_settled => 'निपटाया गया';

  @override
  String get lended_person_settle => 'निपटान करें';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'रिमाइंडर सक्षम करने के लिए पहले एक नियत तिथि निर्धारित करें।';

  @override
  String get lended_person_iLent => 'मैंने उधार दिया';

  @override
  String get lended_person_iBorrowed => 'मैंने उधार लिया';

  @override
  String get lended_person_accountOptional => 'खाता (वैकल्पिक)';

  @override
  String get lended_person_dueDateReminder => 'नियत तिथि रिमाइंडर';

  @override
  String get lended_person_remindMeAt => 'मुझे याद दिलाएं';

  @override
  String get lended_person_active => 'सक्रिय';

  @override
  String get lended_person_settled_ => 'निपटाया गया';

  @override
  String get lended_lentMoney => 'उधार दिया गया पैसा';

  @override
  String get lended_overdue => 'अतिदेय';

  @override
  String get lended_color => 'रंग';

  @override
  String get more_more => 'अधिक';

  @override
  String get onboarding_back => 'पीछे';

  @override
  String get onboarding_welcomeToExpensy => 'Expensy में आपका स्वागत है!';

  @override
  String get onboarding_restoreABackup => 'एक बैकअप पुनर्स्थापित करें';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'पहले सहेजी गई Expensy बैकअप फ़ाइल लोड करें';

  @override
  String get onboarding_or => 'या';

  @override
  String get onboarding_startFresh => 'नई शुरुआत करें';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'सबसे पहले, हम आपको क्या बुलाएं?';

  @override
  String get onboarding_defaultCurrency => 'डिफ़ॉल्ट मुद्रा';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'इसका उपयोग पूरे ऐप में किया जाएगा।\nआप इसे बाद में सेटिंग्स में बदल सकते हैं।';

  @override
  String get onboarding_searchAllCurrencies => 'सभी मुद्राएं खोजें';

  @override
  String get onboarding_yourFirstAccount => 'आपका पहला खाता';

  @override
  String get onboarding_setUpYourMainAccount =>
      'ट्रैकिंग शुरू करने के लिए अपना मुख्य खाता सेट करें।';

  @override
  String get onboarding_accountType => 'खाता प्रकार';

  @override
  String get onboarding_currency => 'मुद्रा';

  @override
  String get onboarding_color => 'रंग';

  @override
  String get recurring_recurring => 'आवर्ती';

  @override
  String get recurring_income => 'आय';

  @override
  String get recurring_2D => '−2द';

  @override
  String get recurring_skipNextPayment => 'अगला भुगतान छोड़ें?';

  @override
  String get recurring_cancel => 'रद्द करें';

  @override
  String get recurring_skip => 'छोड़ें';

  @override
  String get recurring_noHistoryYet => 'अभी तक कोई इतिहास नहीं';

  @override
  String get recurring_expense => 'खर्च';

  @override
  String get recurring_income_ => 'आय';

  @override
  String get recurring_every => 'हर ';

  @override
  String get recurring_days => 'दिन';

  @override
  String get recurring_weeks => 'सप्ताह';

  @override
  String get recurring_months => 'महीने';

  @override
  String get recurring_years => 'साल';

  @override
  String get recurring_payments => 'भुगतान';

  @override
  String get recurring_totalCost => 'कुल लागत';

  @override
  String get recurring_account => 'खाता';

  @override
  String get recurring_category => 'श्रेणी';

  @override
  String get recurring_paymentReminder => 'भुगतान रिमाइंडर';

  @override
  String get recurring_notificationWillFire =>
      'इस समय अगली नियत तिथि पर अधिसूचना फायर होगी।';

  @override
  String get recurring_remind2DaysBefore => '2 दिन पहले याद दिलाएं';

  @override
  String get statistics_statistics => 'आंकड़े';

  @override
  String get statistics_expensesByCategory => 'श्रेणी के अनुसार खर्च';

  @override
  String get transactions_transactions => 'लेनदेन';

  @override
  String get transactions_settled => 'निपटाया गया';

  @override
  String get transfer_transfer => 'स्थानांतरण';

  @override
  String get transfer_from => 'से';

  @override
  String get transfer_to => 'तक';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'रूपांतरण देखने के लिए राशि दर्ज करें';

  @override
  String get wishlist_wishlist => 'इच्छा सूची';

  @override
  String get wishlist_priority => 'प्राथमिकता';

  @override
  String get shared_widgets_delete => 'हटाएं?';

  @override
  String get shared_widgets_cancel => 'रद्द करें';

  @override
  String get shared_widgets_delete_ => 'हटाएं';

  @override
  String get shared_widgets_none => 'कोई नहीं';

  @override
  String get shared_widgets_selectCurrency => 'मुद्रा चुनें';

  @override
  String get main_home => 'होम';

  @override
  String get main_transactions => 'लेन-देन';

  @override
  String get main_recurring => 'आवर्ती';

  @override
  String get main_accounts => 'खाते';

  @override
  String get main_budgets => 'बजट';

  @override
  String get main_more => 'अधिक';

  @override
  String get onboarding_chooseLanguage => 'भाषा चुनें';

  @override
  String get error_required => 'यह फ़ील्ड आवश्यक है';

  @override
  String recurring_subscriptions(Object count) {
    return 'सदस्यता ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'किस्तें ($count)';
  }

  @override
  String get recurring_subscription => 'सदस्यता';

  @override
  String get recurring_installment => 'किस्त';

  @override
  String get recurring_installmentsRequireEndDate =>
      'किस्तों की अंतिम भुगतान तिथि होनी चाहिए।';

  @override
  String get backup_importFromOtherApps => 'अन्य ऐप्स से आयात करें';

  @override
  String get backup_importDescription => 'समर्थित ऐप्स से डेटा आयात करें';

  @override
  String get backup_importFromGreenStash => 'GreenStash से आयात करें (.json)';

  @override
  String get backup_automaticBackup => 'स्वचालित बैकअप';

  @override
  String get backup_dailyAutoBackup => 'दैनिक ऑटो बैकअप';

  @override
  String get backup_changeFolder => 'फ़ोल्डर बदलें';

  @override
  String get budget_budgetsAndGoals => 'बजट और लक्ष्य';

  @override
  String get onboarding_restoreGreenStash =>
      'ग्रीनस्टैश (.json) से पुनर्स्थापित करें';

  @override
  String get savings_goalNotFound => 'लक्ष्य नहीं मिला';

  @override
  String get savings_savedSoFar => 'अब तक सहेजा गया';

  @override
  String get savings_target => 'लक्ष्य';

  @override
  String savings_targetDate(String date) {
    return 'लक्ष्य तिथि: $date';
  }

  @override
  String get savings_contribute => 'योगदान दें';

  @override
  String get savings_withdraw => 'वापस लेना';

  @override
  String get savings_noAccounts =>
      'कोई खाता उपलब्ध नहीं. कृपया पहले एक खाता जोड़ें.';

  @override
  String get settings_budgetAlerts => 'बजट अलर्ट';

  @override
  String get settings_budgetAlertsSub =>
      'बजट या लक्ष्य पूरा होने पर सूचित करें';

  @override
  String get settings_dailyReminder => 'दैनिक अनुस्मारक';

  @override
  String get settings_dailyReminderSub =>
      'प्रतिदिन लेन-देन लॉग करने की याद दिलाएँ';

  @override
  String get settings_reminderTime => 'अनुस्मारक समय';

  @override
  String get settings_hapticFeedback => 'हैप्टिक राय';

  @override
  String get settings_hapticFeedbackSub => 'बातचीत पर कंपन';

  @override
  String get savings_saveGoal => 'लक्ष्य सहेजें';

  @override
  String get more_loans => 'ऋण';

  @override
  String more_loansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय ऋण',
      one: '1 सक्रिय ऋण',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'ऋण';

  @override
  String get loans_addLoan => 'ऋण जोड़ें';

  @override
  String get loans_editLoan => 'ऋण संपादित करें';

  @override
  String get loans_loanName => 'ऋण का नाम';

  @override
  String get loans_amount => 'राशि';

  @override
  String get loans_startDate => 'प्रारंभ तिथि';

  @override
  String get loans_endDate => 'समाप्ति तिथि';

  @override
  String get loans_interestRateOptional => 'ब्याज दर (वैकल्पिक)';

  @override
  String get loans_account => 'लिंक किया गया खाता';

  @override
  String get loans_monthlyPayment => 'मासिक किस्त';

  @override
  String get loans_totalPayable => 'कुल देय राशि';

  @override
  String get loans_remaining => 'शेष';

  @override
  String get loans_paid => 'भुगतान किया गया';

  @override
  String get loans_logPayment => 'भुगतान दर्ज करें';

  @override
  String get loans_paymentReminder => 'भुगतान अनुस्मारक';

  @override
  String get loans_reminderDay => 'अनुस्मारक दिन';

  @override
  String get loans_notes => 'नोट्स';

  @override
  String get loans_saveLoan => 'ऋण सहेजें';

  @override
  String get loans_deleteLoan => 'ऋण हटाएं';

  @override
  String get loans_settled => 'चुकता';

  @override
  String loans_durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '1 महीना',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'भुगतान इतिहास';

  @override
  String get loans_noPayments => 'अभी तक कोई भुगतान दर्ज नहीं किया गया';

  @override
  String get loans_outstandingDebt => 'बकाया ऋण';

  @override
  String get loans_monthlyObligation => 'मासिक दायित्व';

  @override
  String get backup_loans => 'ऋण';

  @override
  String get backup_loanPayments => 'ऋण भुगतान';

  @override
  String get more_yearlyAnalysis => 'वार्षिक विश्लेषण';

  @override
  String get more_yearlyAnalysisSub => 'माह-दर-माह कैश फ्लो पूर्वानुमान';

  @override
  String get yearly_title => 'वार्षिक विश्लेषण';

  @override
  String get yearly_recurringExp => 'आवर्ती खर्च';

  @override
  String get yearly_recurringInc => 'आवर्ती आय';

  @override
  String get yearly_loans => 'ऋण भुगतान';

  @override
  String get yearly_borrowed => 'देय ऋण';

  @override
  String get yearly_lentDue => 'प्राप्य धन';

  @override
  String get yearly_inflow => 'आवक';

  @override
  String get yearly_outflow => 'जावक';

  @override
  String get yearly_netFlow => 'शुद्ध प्रवाह';

  @override
  String get yearly_totalInflow => 'कुल आवक';

  @override
  String get yearly_totalOutflow => 'कुल जावक';

  @override
  String get yearly_netCashFlow => 'शुद्ध कैश फ्लो';

  @override
  String get yearly_noData => 'अभी तक कोई अनुमानित गतिविधि नहीं';

  @override
  String get yearly_noDataSub =>
      'पूर्वानुमान देखने के लिए आवर्ती भुगतान, ऋण या नियत तिथि वाले उधार जोड़ें';

  @override
  String get budget_addBudget => 'बजट जोड़ें';

  @override
  String get budget_addGoal => 'बचत लक्ष्य जोड़ें';

  @override
  String get add_transaction_possibleDuplicate => 'संभावित डुप्लिकेट';

  @override
  String get add_transaction_goBack => 'वापस जाएं';

  @override
  String get add_transaction_saveAnyway => 'फिर भी सहेजें';

  @override
  String get loans_confirmDeleteLoan =>
      'क्या आप वाकई इस ऋण और इसके सभी भुगतानों को हटाना चाहते हैं?';

  @override
  String get loans_confirmDeletePayment =>
      'क्या आप वाकई इस भुगतान रिकॉर्ड को हटाना चाहते हैं?';

  @override
  String get split_transactions_title => 'श्रेणियां विभाजित करें';

  @override
  String get split_transactions_addSplit => 'विभाजन जोड़ें';

  @override
  String get split_transactions_removeSplit => 'विभाजन हटाएं';

  @override
  String get split_transactions_allocated => 'आवंटित';

  @override
  String get split_transactions_remaining => 'शेष';

  @override
  String get split_transactions_fillRemaining => 'शेष भरें';

  @override
  String get split_transactions_breakdown => 'विभाजन विवरण';

  @override
  String get split_transactions_mismatchError =>
      'विभाजन राशि कुल राशि के बराबर होनी चाहिए।';

  @override
  String get netWorth_title => 'कुल संपत्ति';

  @override
  String get netWorth_subtitle =>
      'समय के साथ कुल संपत्ति, देनदारियों और संपत्ति को ट्रैक करें';

  @override
  String get netWorth_current => 'वर्तमान कुल संपत्ति';

  @override
  String get netWorth_trend => 'कुल संपत्ति का रुझान';

  @override
  String get netWorth_totalAssets => 'कुल संपत्ति';

  @override
  String get netWorth_totalLiabilities => 'कुल देनदारियां';

  @override
  String get netWorth_liquidCash => 'नकद और बैंक खाते';

  @override
  String get netWorth_goldValuation => 'भौतिक सोना';

  @override
  String get netWorth_fixedAssets => 'संपत्ति और निवेश';

  @override
  String get netWorth_moneyLent => 'उधार दिया गया धन (प्राप्य)';

  @override
  String get netWorth_creditDebt => 'क्रेडिट कार्ड और ओवरड्राफ्ट';

  @override
  String get netWorth_loanDebt => 'देय ऋण';

  @override
  String get netWorth_moneyBorrowed => 'उधार लिया गया धन (देय)';

  @override
  String get netWorth_assetBreakdown => 'संपत्ति का विवरण';

  @override
  String get netWorth_liabilityBreakdown => 'देनदारियों का विवरण';

  @override
  String get netWorth_noHistory =>
      'दैनिक स्नैपशॉट रिकॉर्ड होने पर कुल संपत्ति का इतिहास स्वतः बन जाएगा।';

  @override
  String get netWorth_debtRatio => 'ऋण अनुपात';

  @override
  String get netWorth_history => 'स्नैपशॉट इतिहास';

  @override
  String get creditCard_utilization => 'क्रेडिट उपयोग';

  @override
  String get creditCard_availableCredit => 'उपलब्ध';

  @override
  String get creditCard_limit => 'सीमा';

  @override
  String get creditCard_statementBalance => 'स्टेटमेंट शेष';

  @override
  String get creditCard_unbilledBalance => 'गैर-बिलित शेष';

  @override
  String get creditCard_payBill => 'कार्ड बिल का भुगतान करें';

  @override
  String get creditCard_allCaughtUp => 'सब चुकता है! कोई देय राशि नहीं';

  @override
  String get creditCard_payBillTitle => 'क्रेडिट कार्ड बिल भरें';

  @override
  String get creditCard_payFromAccount => 'खाते से भुगतान करें';

  @override
  String get creditCard_paymentAmount => 'भुगतान राशि';

  @override
  String get creditCard_fullStatement => 'स्टेटमेंट शेष';

  @override
  String get creditCard_fullBalance => 'कुल शेष';

  @override
  String get creditCard_minPayment => 'न्यूनतम भुगतान';

  @override
  String get creditCard_customAmount => 'कस्टम राशि';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '$cardName को $amount का भुगतान किया गया';
  }

  @override
  String get creditCard_insufficientFunds => 'राशि उपलब्ध शेष से अधिक है';

  @override
  String get creditCard_invalidAmount => 'कृपया एक मान्य भुगतान राशि दर्ज करें';

  @override
  String get onboarding_skipForNow => 'अभी के लिए छोड़ें';

  @override
  String get accounts_cardHolderOptional => 'कार्डधारक का नाम (वैकल्पिक)';

  @override
  String get accounts_last4Digits => 'अंतिम 4 अंक';

  @override
  String get accounts_expiryDate => 'समाप्ति तिथि (MM/YY)';

  @override
  String get accounts_creditLimitOptional => 'क्रेडिट सीमा (वैकल्पिक)';

  @override
  String get accounts_minPaymentOptional => 'न्यूनतम भुगतान (वैकल्पिक)';

  @override
  String get accounts_statementDayOptional => 'स्टेटमेंट दिन (वैकल्पिक)';

  @override
  String get accounts_statementDayExample => 'उदा. 20';

  @override
  String get accounts_dueDayOptional => 'नियत दिन (वैकल्पिक)';

  @override
  String get accounts_dueDayExample => 'उदा. 10';

  @override
  String get accounts_linkedAccountOptional =>
      'लिंक किया गया बैंक खाता (वैकल्पिक)';

  @override
  String get accounts_cardHolderHeader => 'कार्ड धारक';

  @override
  String get accounts_expHeader => 'समाप्ति';

  @override
  String get accounts_notifyOnDueDate => 'आपको नियत तिथि पर सूचित किया जाएगा';

  @override
  String get accounts_notifyWhenDue => 'भुगतान देय होने पर सूचना प्राप्त करें';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'नियत तिथि से 2 दिन पहले अग्रिम सूचना प्राप्त करें';

  @override
  String transactions_selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चयनित',
      one: '1 चयनित',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'श्रेणी बदलें';

  @override
  String get transactions_deleteSelected => 'चयनित हटाएं';

  @override
  String get transactions_advancedFilters => 'उन्नत फ़िल्टर';

  @override
  String get transactions_clearAll => 'सभी साफ़ करें';

  @override
  String get transactions_amountRange => 'राशि सीमा';

  @override
  String get transactions_minAmount => 'न्यूनतम राशि';

  @override
  String get transactions_maxAmount => 'अधिकतम राशि';

  @override
  String get transactions_applyFilters => 'फ़िल्टर लागू करें';

  @override
  String get presets_presetName => 'प्रीसेट नाम (उदा. सुबह की कॉफी)';

  @override
  String get presets_defaultAmount => 'डिफ़ॉल्ट राशि';

  @override
  String get savings_goalName => 'लक्ष्य का नाम';

  @override
  String get savings_goalNameHint => 'उदा. नई कार, छुट्टियां';

  @override
  String get savings_targetAmount => 'लक्ष्य राशि';

  @override
  String get savings_targetDateOptional => 'लक्ष्य तिथि (वैकल्पिक)';

  @override
  String get savings_selectDate => 'तिथि चुनें';

  @override
  String get savings_amountRequired => 'राशि आवश्यक है';

  @override
  String get savings_noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get loans_skipInstallment => 'अगली ऋण किस्त छोड़ें?';

  @override
  String get recurring_confirmDelete =>
      'क्या आप वाकई इस आवर्ती भुगतान को हटाना चाहते हैं?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF रिपोर्ट';

  @override
  String get export_pdfNoTransactions =>
      'इस तिथि सीमा के भीतर कोई लेनदेन दर्ज नहीं किया गया।';

  @override
  String get savings_saved => 'बचत की गई';

  @override
  String get export_pdfDate => 'दिनांक';

  @override
  String get export_pdfDescription => 'विवरण';

  @override
  String get accounts_noCardsYet => 'कोई कार्ड नहीं';

  @override
  String get accounts_tapToAddCard =>
      'अपना पहला कार्ड जोड़ने के लिए + पर टैप करें';

  @override
  String get savings_noGoalsYet => 'कोई बचत लक्ष्य नहीं';

  @override
  String get savings_tapToAddGoal =>
      'नया लक्ष्य निर्धारित करने के लिए + पर टैप करें';

  @override
  String get netWorth_recordSnapshot => 'स्नैपशॉट रिकॉर्ड करें';

  @override
  String get netWorth_snapshotRecorded => 'स्नैपशॉट रिकॉर्ड किया गया';

  @override
  String get savings_noContributionsYet => 'अभी तक कोई योगदान नहीं';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'वर्तमान विवरण बिलिंग चक्र बंद करता है';

  @override
  String get creditCard_clearsTotalDebt => 'कार्ड का कुल ऋण पूरी तरह चुकाता है';

  @override
  String get creditCard_requiredMinPayment => 'न्यूनतम आवश्यक भुगतान';

  @override
  String get creditCard_specifyCustomAmount =>
      'कस्टम भुगतान राशि निर्दिष्ट करें';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" हटा दिया गया';
  }

  @override
  String get common_accountDeleted => 'खाता हटा दिया गया';

  @override
  String get common_cardDeleted => 'कार्ड हटा दिया गया';

  @override
  String get common_transactionDeleted => 'लेन-देन हटा दिया गया';

  @override
  String get common_recordDeleted => 'रिकॉर्ड हटा दिया गया';

  @override
  String get loans_skippedInstallment => 'ऋण किस्त छोड़ दी गई';

  @override
  String loans_loggedPayment(String amount) {
    return '$amount का भुगतान दर्ज किया गया';
  }

  @override
  String get loans_notificationsPermissionRequired => 'सूचना अनुमति आवश्यक है';

  @override
  String get creditCard_selectFundingAccount => 'कृपया एक फंडिंग खाता चुनें';

  @override
  String get presets_presetUpdated => 'प्रीसेट अपडेट किया गया';

  @override
  String get presets_presetAdded => 'प्रीसेट जोड़ा गया';

  @override
  String get presets_presetDeleted => 'प्रीसेट हटा दिया गया';

  @override
  String transactions_deletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम हटाए गए',
      one: '1 आइटम हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'विभाजन के लिए कम से कम 2 श्रेणियां आवश्यक हैं।';

  @override
  String get split_categoryAndAmountRequired =>
      'प्रत्येक विभाजित मद में एक श्रेणी और राशि > 0 होनी चाहिए।';

  @override
  String get presets_addQuickPresets => '1-टैप त्वरित प्रीसेट जोड़ें';

  @override
  String get presets_quickPresetsDesc =>
      'एक टैप से लगातार कॉफी, यात्रा या भोजन व्यय दर्ज करें';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '$title ($amount) दर्ज किया गया';
  }

  @override
  String get presets_createPreset => 'प्रीसेट बनाएं';

  @override
  String get presets_editQuickPreset => 'त्वरित प्रीसेट संपादित करें';

  @override
  String get presets_newQuickPreset => 'नया त्वरित प्रीसेट';

  @override
  String get savings_addContribution => 'योगदान जोड़ें';

  @override
  String get savings_withdrawFromGoal => 'लक्ष्य से निकालें';

  @override
  String get savings_contribution => 'योगदान';

  @override
  String get savings_withdrawal => 'निकासी';

  @override
  String get savings_unknownAccount => 'अज्ञात खाता';

  @override
  String get savings_fromAccount => 'खाते से';

  @override
  String get savings_toAccount => 'खाते में';

  @override
  String get presets_quickLog => 'त्वरित लॉग';

  @override
  String accounts_dueOnDay(int day) {
    return '$day को देय';
  }

  @override
  String get accounts_cannotDeleteAccount => 'खाता हटाया नहीं जा सकता';

  @override
  String get common_ok => 'ठीक है';

  @override
  String get certificates_title => 'मियादी जमा और प्रमाण पत्र';

  @override
  String get certificates_addCertificate => 'प्रमाण पत्र जोड़ें';

  @override
  String get certificates_editCertificate => 'प्रमाण पत्र संपादित करें';

  @override
  String get certificates_noCertificates => 'अभी कोई प्रमाण पत्र नहीं है';

  @override
  String get certificates_active => 'सक्रिय';

  @override
  String get certificates_matured => 'परिपक्व';

  @override
  String get certificates_amount => 'मूल राशि';

  @override
  String get certificates_collectionType => 'ब्याज संग्रह';

  @override
  String get certificates_collectedSoFar => 'अब तक प्राप्त';

  @override
  String get certificates_expectedTotal => 'कुल अपेक्षित रिटर्न';

  @override
  String get certificates_startDate => 'शुरुआती तारीख';

  @override
  String get certificates_endDate => 'परिपक्वता तारीख';

  @override
  String get certificates_redeem => 'प्रमाण पत्र भुनाएं';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'क्या आप निश्चित रूप से \"$name\" भुनाना चाहते हैं? $amount की मूल राशि आपके बैंक खाते में वापस आ जाएगी।';
  }

  @override
  String get certificates_redeemedSuccess =>
      'प्रमाण पत्र सफलतापूर्वक भुनाया गया और मूल राशि वापस कर दी गई।';

  @override
  String get certificates_name => 'प्रमाण पत्र का नाम';

  @override
  String get certificates_interestRate => 'वार्षिक ब्याज दर (%)';

  @override
  String get certificates_linkedBankAccount => 'लिंक किया गया बैंक खाता';

  @override
  String get certificates_periodicYield => 'आवधिक ब्याज रिटर्न';

  @override
  String get certificates_paymentReminder => 'भुगतान अनुस्मारक अधिसूचना';

  @override
  String get certificates_reminderTime => 'अनुस्मारक समय';

  @override
  String get certificates_reminder2DaysBefore => '2 दिन पहले अनुस्मारक';

  @override
  String get certificates_deleteCertificate => 'प्रमाण पत्र हटाएं';

  @override
  String get certificates_confirmDeleteCertificate =>
      'क्या आप निश्चित रूप से इस प्रमाण पत्र को हटाना चाहते हैं? सभी संबंधित लेन-देन हटा दिए जाएंगे और राशि आपके खाते में वापस आ जाएगी।';

  @override
  String get certificates_deleted => 'प्रमाण पत्र हटा दिया गया';

  @override
  String get onboarding_stayOnTopOfFinances => 'अपने वित्त पर नियंत्रण रखें';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'समय पर अनुस्मारक सक्षम करें ताकि आप कोई भुगतान, देय बिल या बजट सीमा न चूकें।';

  @override
  String get onboarding_featureBillTitle => 'बिल और देय तिथि अनुस्मारक';

  @override
  String get onboarding_featureBillDesc =>
      'क्रेडिट कार्ड स्टेटमेंट और ऋण किश्तों की देय तिथि से पहले सूचना प्राप्त करें।';

  @override
  String get onboarding_featureBudgetTitle => 'बजट ट्रैकिंग अलर्ट';

  @override
  String get onboarding_featureBudgetDesc =>
      'अपनी खर्च सीमा के 80% या 100% पर पहुंचने पर अलर्ट प्राप्त करें।';

  @override
  String get onboarding_featureRecurringTitle => 'आवर्ती सदस्यताएं';

  @override
  String get onboarding_featureRecurringDesc =>
      'सदस्यता स्वतः नवीनीकृत होने से पहले सूचित रहें।';

  @override
  String get onboarding_allowNotifications => 'सूचनाओं की अनुमति दें';

  @override
  String get onboarding_maybeLater => 'शायद बाद में';

  @override
  String get categories_subcategories => 'उप-श्रेणियां';

  @override
  String get categories_addSubcategory => 'उप-श्रेणी जोड़ें';

  @override
  String get categories_parentCategory => 'मुख्य श्रेणी';

  @override
  String get categories_noneRoot => 'कोई नहीं (मुख्य श्रेणी)';

  @override
  String get categories_ignoredBadge => 'अनदेखी';

  @override
  String get categories_excludeFromTotals => 'कुल राशि से बाहर रखें';

  @override
  String get categories_excludeFromTotalsSub =>
      'बजट और दैनिक खर्च के कुल योग से छिपाएँ';

  @override
  String get statistics_byCategory => 'श्रेणी के अनुसार';

  @override
  String get statistics_bySubcategory => 'उप-श्रेणी के अनुसार';

  @override
  String get backup_importFromTrackWallet => 'TrackWallet से आयात करें (.csv)';

  @override
  String backup_importedTransactions(int count) {
    return '$count लेनदेन सफलतापूर्वक आयात किए गए!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'TrackWallet से आयात करें (.csv)';

  @override
  String get transfer_categoryLocked => 'ट्रांसफर (डिफ़ॉल्ट और एकमात्र श्रेणी)';

  @override
  String get loans_noLoans => 'अभी तक कोई ऋण ट्रैक नहीं किया गया';

  @override
  String get loans_noLoansSub =>
      'होम लोन, व्यक्तिगत ऋण या किस्तें जोड़ने के लिए + टैप करें';

  @override
  String get certificates_noCertificatesSub =>
      'बैंक प्रमाणपत्र और सावधि जमा ट्रैक करने के लिए + टैप करें';

  @override
  String get common_undo => 'पूर्ववत करें';

  @override
  String get common_close => 'बंद करें';

  @override
  String get common_required => 'आवश्यक';

  @override
  String get common_invalid => 'अमान्य';

  @override
  String get common_none => 'कोई नहीं';

  @override
  String common_enabledAt(String time) {
    return 'सक्षम ($time)';
  }

  @override
  String get common_disabled => 'अक्षम';

  @override
  String get freq_daily => 'दैनिक';

  @override
  String get freq_yearly => 'वार्षिक';

  @override
  String recurring_transfers(Object count) {
    return 'ट्रांसफर ($count)';
  }

  @override
  String get recurring_transfer => 'ट्रांसफर';

  @override
  String get recurring_transferCaps => 'ट्रांसफर';

  @override
  String get recurring_noRecurringTransfers => 'कोई आवर्ती ट्रांसफर नहीं';

  @override
  String recurring_subtitleCount(int count) {
    return '$count सदस्यताएं और आवर्ती भुगतान';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / सप्ताह';
  }

  @override
  String get recurring_perMonth => '/ माह';

  @override
  String get recurring_fromAccount => 'खाते से';

  @override
  String get recurring_toAccount => 'खाते में';

  @override
  String recurring_targetAmount(String currency) {
    return 'लक्ष्य राशि ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'ऑटो भुगतान समय';

  @override
  String get recurring_autoPayOnDueDate => 'देय तिथि पर ऑटो भुगतान';

  @override
  String get recurring_autoPayEnabledSub => 'देय तिथि पर स्वतः दर्ज हो जाएगा';

  @override
  String get recurring_autoPayDisabledSub =>
      'देय होने पर इस भुगतान को स्वतः दर्ज करें';

  @override
  String get recurring_autoPayTime => 'ऑटो भुगतान का समय';

  @override
  String get recurring_reminderEnabledSub =>
      'देय तिथि पर आपको सूचित किया जाएगा';

  @override
  String get recurring_reminderDisabledSub => 'भुगतान देय होने पर सूचना पाएं';

  @override
  String get recurring_earlyReminderEnabledSub =>
      '2 दिन पहले उसी समय अतिरिक्त अनुस्मारक';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'देय तिथि से 2 दिन पहले भी सूचित करें';

  @override
  String get recurring_addRecurringBtn => 'आवर्ती जोड़ें';

  @override
  String get recurring_paymentDetails => 'भुगतान विवरण';

  @override
  String get recurring_linkedAccount => 'जुड़ा खाता';

  @override
  String get recurring_deletedAccount => 'हटाया गया खाता';

  @override
  String get recurring_frequency => 'आवृत्ति';

  @override
  String get recurring_type => 'प्रकार';

  @override
  String get recurring_startDate => 'आरंभ तिथि';

  @override
  String get recurring_nextDueDate => 'अगली देय तिथि';

  @override
  String get recurring_autoPay => 'ऑटो भुगतान';

  @override
  String get recurring_reminder => 'अनुस्मारक';

  @override
  String get recurring_endDate => 'समाप्ति तिथि';

  @override
  String get recurring_totalValue => 'कुल मूल्य';

  @override
  String get recurring_notes => 'नोट्स';

  @override
  String get recurring_upcomingPayments => 'आगामी भुगतान';

  @override
  String recurring_remainingCount(int count) {
    return '$count शेष';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'सभी किस्तें पूर्ण हुईं';

  @override
  String recurring_installmentOf(int num, int total) {
    return '#$num / $total';
  }

  @override
  String get recurring_paymentPaid => 'भुगतान पूर्ण';

  @override
  String get recurring_paymentSkipped => 'भुगतान छोड़ा गया';

  @override
  String get presets_transfer => 'ट्रांसफर';

  @override
  String get presets_selectDifferentAccounts =>
      'कृपया अलग-अलग स्रोत और गंतव्य खाते चुनें।';

  @override
  String presets_targetAmountOptional(String currency) {
    return '$currency में लक्ष्य राशि (वैकल्पिक)';
  }

  @override
  String get transactions_transfers => 'ट्रांसफर';

  @override
  String transactions_selectedItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम चयनित',
      one: '1 आइटम चयनित',
    );
    return '$_temp0';
  }

  @override
  String transactions_entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रविष्टियां',
      one: '1 प्रविष्टि',
    );
    return '$_temp0';
  }

  @override
  String get transactions_clearSelection => 'चयन साफ़ करें';

  @override
  String get transactions_transferTitle => 'ट्रांसफर लेनदेन';

  @override
  String get transactions_transferBody =>
      'यह लेनदेन खाता ट्रांसफर का हिस्सा है। बैलेंस की शुद्धता के लिए एक भाग को अलग से बदला नहीं जा सकता। क्या आप यह ट्रांसफर हटाना चाहते हैं?';

  @override
  String get transactions_deleteTransfer => 'ट्रांसफर हटाएं';

  @override
  String get transactions_transferDeleted => 'ट्रांसफर हटाया गया';

  @override
  String get transactions_certTitle => 'प्रमाणपत्र लेनदेन';

  @override
  String get transactions_certBody =>
      'यह लेनदेन सावधि जमा / प्रमाणपत्र से जुड़ा है। मूलधन और ब्याज को सही रखने के लिए इसे प्रमाणपत्र स्क्रीन से प्रबंधित करें।';

  @override
  String get transactions_viewCertificate => 'प्रमाणपत्र देखें';

  @override
  String get transactions_openCertificates => 'प्रमाणपत्र खोलें';

  @override
  String get transactions_loanFallback => 'ऋण';

  @override
  String get transactions_loanPayment => 'ऋण भुगतान';

  @override
  String get transactions_goalContribution => 'लक्ष्य योगदान';

  @override
  String get transactions_goalWithdrawal => 'लक्ष्य निकासी';

  @override
  String get calendar_repayment => 'पुनर्भुगतान';

  @override
  String accounts_subtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खाते',
      one: '1 खाता',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'खाते';

  @override
  String get accounts_tabCards => 'कार्ड';

  @override
  String get accounts_addCardBtn => 'कार्ड जोड़ें';

  @override
  String get accounts_addNewCardBtn => 'नया कार्ड जोड़ें';

  @override
  String get accounts_editCard => 'कार्ड संपादित करें';

  @override
  String get accounts_cardNameHint => 'कार्ड का नाम (जैसे Visa Platinum)';

  @override
  String get accounts_debitCard => 'डेबिट कार्ड';

  @override
  String get accounts_prepaidCard => 'प्रीपेड कार्ड';

  @override
  String get accounts_pinToWidget => 'विजेट पर पिन करें';

  @override
  String get accounts_unpinFromWidget => 'विजेट से हटाएं';

  @override
  String get accounts_maxPinnedWarning => 'आप 3 से अधिक खाते पिन नहीं कर सकते';

  @override
  String get accounts_selectLinkedBank =>
      'कृपया इस डेबिट कार्ड के लिए जुड़ा बैंक खाता चुनें।';

  @override
  String get accounts_debitSharesBalance =>
      'डेबिट कार्ड अपने जुड़े बैंक खाते का शेष साझा करते हैं।';

  @override
  String get accounts_linkedBankRequired => 'जुड़ा हुआ बैंक खाता (आवश्यक)';

  @override
  String get accounts_amountCurrentlyOwed => 'वर्तमान बकाया राशि';

  @override
  String get accounts_initialAmountOwed => 'प्रारंभिक बकाया राशि';

  @override
  String get accounts_cardDebtHint =>
      'इस कार्ड पर वर्तमान बकाया राशि दर्ज करें (ऋण के रूप में सहेजा जाएगा)';

  @override
  String accounts_nextCycleCloses(int day) {
    return 'अगला बिलिंग चक्र $day तारीख के आसपास बंद होगा';
  }

  @override
  String accounts_spotPriceLabel(int karat) {
    return 'स्पॉट मूल्य (${karat}k सोना/ग्राम)';
  }

  @override
  String get accounts_weightTimesPurity => 'वजन × शुद्धता';

  @override
  String accounts_blockDeleteRecurring(int count) {
    return 'इस खाते में $count सक्रिय आवर्ती भुगतान हैं। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeleteLoans(int count) {
    return 'इस खाते में $count सक्रिय ऋण हैं। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeleteCertificates(int count) {
    return 'इस खाते में $count सक्रिय प्रमाणपत्र हैं। कृपया पहले उन्हें भुनाएं या हटाएं।';
  }

  @override
  String accounts_blockDeleteLended(int count) {
    return 'इस खाते में $count अनसुलझे उधार रिकॉर्ड हैं। कृपया पहले उनका निपटान करें।';
  }

  @override
  String accounts_blockDeleteSavings(int count) {
    return 'इस खाते का उपयोग $count बचत योगदानों द्वारा किया जाता है। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeletePresets(int count) {
    return 'इस खाते का उपयोग $count प्रीसेट में किया जाता है। कृपया पहले उन्हें बदलें या हटाएं।';
  }

  @override
  String accounts_blockDeleteCards(int count) {
    return 'यह खाता $count कार्ड से जुड़ा है। कृपया पहले लिंक हटाएं या कार्ड मिटाएं।';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'कृपया एक खाता या कार्ड चुनें।';

  @override
  String get add_transaction_balanced => 'संतुलित';

  @override
  String add_transaction_similarExists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ऐसे ही $count लेनदेन पहले से मौजूद हैं:',
      one: 'ऐसा ही एक लेनदेन पहले से मौजूद है:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(int budgets, int goals) {
    return '$budgets बजट · $goals लक्ष्य';
  }

  @override
  String get budget_savingsGoalsCaps => 'बचत लक्ष्य';

  @override
  String budget_percentSaved(String percent) {
    return '$percent% बचत हुई';
  }

  @override
  String budget_ofTarget(String amount) {
    return '$amount लक्ष्य का';
  }

  @override
  String get budget_goalsTab => 'लक्ष्य';

  @override
  String get budget_completed => 'पूर्ण';

  @override
  String get savings_newGoal => 'नया बचत लक्ष्य';

  @override
  String get savings_editGoal => 'बचत लक्ष्य संपादित करें';

  @override
  String get certificates_activePrincipal => 'सक्रिय मूलधन';

  @override
  String get certificates_activeCount => 'सक्रिय संख्या';

  @override
  String certificates_linkedBank(String name) {
    return 'जुड़ा हुआ: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'प्रतिफल: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'परिपक्वता: $date';
  }

  @override
  String get certificates_settledCaps => 'निपटान';

  @override
  String get certificates_activeCaps => 'सक्रिय';

  @override
  String get certificates_annualRate => 'वार्षिक दर';

  @override
  String get certificates_periodicYieldLabel => 'आवधिक प्रतिफल';

  @override
  String get certificates_maturedAndSettled => 'परिपक्व और निपटाया गया';

  @override
  String get certificates_payoutOverride => 'भुगतान (कस्टम)';

  @override
  String get certificates_dayRange => 'दिन (1-31)';

  @override
  String get certificates_noBankAccounts =>
      'कोई बैंक खाता उपलब्ध नहीं है। भुगतान पाने के लिए पहले एक बैंक खाता बनाएं।';

  @override
  String get certificates_selectLinkedBank =>
      'कृपया एक जुड़ा हुआ बैंक खाता चुनें।';

  @override
  String get creditCard_noFundingAccounts =>
      'भुगतान के लिए कोई बैंक या नकद खाता उपलब्ध नहीं है।';

  @override
  String get creditCard_processing => 'प्रक्रिया जारी है...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return '$amount भुगतान करें';
  }

  @override
  String get insights_loanPaymentsThisMonth => 'इस महीने के ऋण / कर्ज भुगतान';

  @override
  String get insights_spendingForecast => 'खर्च का पूर्वानुमान';

  @override
  String get insights_forecastPrefix => 'इस गति से आप खर्च करेंगे ';

  @override
  String insights_forecastSuffix(String month, int days) {
    return ' $month के अंत तक — $days दिन शेष।';
  }

  @override
  String get insights_forecastDisclaimer =>
      'अब तक के खर्च के आधार पर अनुमान, इसमें आगामी आवर्ती बिल शामिल नहीं हैं।';

  @override
  String insights_forecastAccuracy(int days) {
    return 'पहले $days दिनों के आधार पर — महीना बढ़ने पर सटीकता बढ़ती है।';
  }

  @override
  String insights_projAmount(String amount) {
    return 'अनुमान: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' (बजट का $percent%)';
  }

  @override
  String get insights_outstanding => 'बकाया';

  @override
  String get insights_monthlyObligation => 'मासिक किस्त';

  @override
  String get loans_principal => 'मूलधन';

  @override
  String get loans_interestRate => 'ब्याज दर';

  @override
  String get loans_duration => 'अवधि';

  @override
  String get loans_transferTo => 'ऋण राशि इसमें स्थानांतरित करें';

  @override
  String get loans_payFrom => 'किस्त भुगतान खाता';

  @override
  String loans_dueDayTime(int day, String time) {
    return 'देय: दिन $day @ $time';
  }

  @override
  String more_activeCount(int count) {
    return '$count सक्रिय';
  }

  @override
  String more_toolsSubtitle(int count) {
    return '$count वित्तीय उपकरण और प्राथमिकताएं';
  }

  @override
  String get more_totalWealthCaps => 'कुल संपत्ति';

  @override
  String get more_liveNetWorthSub => 'सभी होल्डिंग्स का लाइव शुद्ध मूल्य';

  @override
  String more_assetsAmount(String amount) {
    return 'संपत्ति: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'देनदारियां: $amount';
  }

  @override
  String get netWorth_debtFree => 'कर्ज-मुक्त';

  @override
  String get netWorth_showLess => 'कम दिखाएं';

  @override
  String netWorth_showAll(int count) {
    return 'सभी दिखाएं ($count)';
  }

  @override
  String get netWorth_zeroLiabilities =>
      'शून्य देनदारियां दर्ज! बकाया कर्ज ₹0.00 है।';

  @override
  String get netWorth_lentDebts => 'उधार / कर्ज';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'संपत्ति: $assets · खाते: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'नाम आवश्यक है';

  @override
  String get onboarding_popularCurrencies => 'लोकप्रिय मुद्राएं';

  @override
  String get onboarding_debitCardNextStep =>
      'आप अगले चरण में इस बैंक खाते के लिए एक डेबिट कार्ड जोड़ सकते हैं';

  @override
  String get onboarding_addDebitCardTitle => 'डेबिट कार्ड जोड़ें';

  @override
  String get onboarding_addDebitCardDesc =>
      'आसान खर्च ट्रैकिंग के लिए अपने नए बैंक खाते से डेबिट कार्ड लिंक करें।';

  @override
  String get onboarding_cardName => 'कार्ड का नाम';

  @override
  String get onboarding_cardholderName => 'कार्डधारक का नाम';

  @override
  String get onboarding_last4Digits => 'अंतिम 4 अंक';

  @override
  String get onboarding_cardColor => 'कार्ड का रंग';

  @override
  String wrapped_zeroSpendOfDays(int total) {
    return 'कुल $total दिनों में से बिना खर्च के';
  }

  @override
  String get wrapped_savingsRateLabel => 'बचत दर';

  @override
  String get wrapped_topCategoryLabel => 'शीर्ष श्रेणी';

  @override
  String get wrapped_zeroSpendDaysLabel => 'शून्य-खर्च दिन';

  @override
  String get wrapped_footerTag => '★ निजी और ऑफ़लाइन वित्तीय प्रबंधन ★';

  @override
  String get yearly_tapToExpand => 'विस्तार के लिए टैप करें';

  @override
  String get yearly_noDataBadge => 'कोई डेटा नहीं';

  @override
  String get export_formatHeader => 'निर्यात प्रारूप';

  @override
  String export_pdfPeriod(String range) {
    return 'अवधि: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'मुद्रा: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'निर्मित: $date';
  }

  @override
  String export_pdfPageOf(int page, int total) {
    return 'पृष्ठ $page / $total';
  }

  @override
  String get export_pdfTotalAssets => 'कुल संपत्ति';

  @override
  String get export_pdfTotalLiabilities => 'कुल देनदारियां';

  @override
  String get export_pdfCurrentNetWorth => 'वर्तमान शुद्ध मूल्य';

  @override
  String get export_pdfCategory => 'श्रेणी';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'राशि ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => 'कुल खर्च का %';

  @override
  String get backup_encryptedTitle => 'एन्क्रिप्टेड बैकअप';

  @override
  String get backup_encryptedPrompt =>
      'इस बैकअप फ़ाइल को एन्क्रिप्ट करने के लिए उपयोग किया गया पासवर्ड दर्ज करें:';

  @override
  String get backup_password => 'पासवर्ड';

  @override
  String get backup_confirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get backup_decryptContinue => 'डिक्रिप्ट करें और जारी रखें';

  @override
  String get backup_chooseRestoreMode => 'पुनर्स्थापना मोड चुनें';

  @override
  String get backup_chooseRestoreModeDesc =>
      'चुनें कि आप पूरा बैकअप पुनर्स्थापित करना चाहते हैं या केवल विशिष्ट डेटा।';

  @override
  String get backup_selectiveRestore => 'चयनात्मक पुनर्स्थापना';

  @override
  String get backup_selectiveRestoreDesc =>
      'अपना बाकी डेटा हटाए बिना केवल चुनिंदा डेटा पुनर्स्थापित करें।';

  @override
  String get backup_fullRestore => 'पूर्ण पुनर्स्थापना';

  @override
  String get backup_fullRestoreDesc =>
      'सभी वर्तमान डेटा और सेटिंग्स को बैकअप डेटा से पूरी तरह बदल देता है।';

  @override
  String get backup_selectiveBackup => 'चयनात्मक बैकअप';

  @override
  String get backup_selectiveBackupBtn => 'चयनात्मक बैकअप...';

  @override
  String get backup_selectiveBackupDesc =>
      'उन वित्तीय डेटा को चुनें जिन्हें आप बैकअप आर्काइव में निर्यात करना चाहते हैं।';

  @override
  String get backup_selectedRestoredSuccess =>
      'चुने गए डेटा सफलतापूर्वक पुनर्स्थापित हो गए!';

  @override
  String get backup_savingsGoals => 'बचत लक्ष्य';

  @override
  String get backup_savingsContributions => 'बचत योगदान';

  @override
  String get backup_encryptionDisabled => 'बैकअप एन्क्रिप्शन अक्षम किया गया';

  @override
  String get backup_encryptionEnabled => 'बैकअप एन्क्रिप्शन सक्षम किया गया';

  @override
  String backup_encryptionFailed(String error) {
    return 'एन्क्रिप्शन विफल: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'ऑटो बैकअप एन्क्रिप्ट करें';

  @override
  String get backup_encryptAutoDesc =>
      'AES-GCM-256 एन्क्रिप्शन से सुरक्षित करें। पासवर्ड भूलने पर बैकअप पुनर्स्थापित नहीं होगा।';

  @override
  String get backup_passwordEmpty => 'पासवर्ड खाली नहीं हो सकता';

  @override
  String get backup_passwordsMismatch => 'पासवर्ड मेल नहीं खाते';

  @override
  String get backup_setPassword => 'पासवर्ड सेट करें';

  @override
  String backup_autoCreated(String file) {
    return 'ऑटो बैकअप बन गया: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'ऑटो बैकअप विफल: $error';
  }

  @override
  String get backup_nightlySchedule => 'रात लगभग 2:00 बजे चयनित फ़ोल्डर में';

  @override
  String get backup_noFolderSelected => 'कोई फ़ोल्डर चयनित नहीं';

  @override
  String get backup_keepCopies => 'कॉपी रखें:';

  @override
  String get backup_encryptAes => 'बैकअप एन्क्रिप्ट करें (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'विफल: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'अंतिम: $date ($kb KB)';
  }

  @override
  String get backup_backingUp => 'बैकअप बन रहा है...';

  @override
  String get backup_backUpNow => 'अभी बैकअप लें';

  @override
  String get backup_androidIdleNote =>
      'लगभग 2:00 AM बजे चलता है। फोन निष्क्रिय होने पर Android देरी कर सकता है।';

  @override
  String get backup_selectAll => 'सभी चुनें';

  @override
  String get backup_deselectAll => 'सभी हटाएं';

  @override
  String get backup_selectiveSaved => 'चयनात्मक बैकअप सहेजा गया!';

  @override
  String backup_exportFailed(String error) {
    return 'निर्यात विफल: $error';
  }

  @override
  String backup_exportSelected(int count) {
    return 'चयनित ($count) निर्यात करें';
  }

  @override
  String backup_restoreSelected(int count) {
    return 'चयनित ($count) पुनर्स्थापित करें';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'केवल चयनित आइटम पुनर्स्थापित किए जाएंगे। अन्य डेटा सुरक्षित रहेगा।';

  @override
  String backup_countInBackup(int count) {
    return 'बैकअप में $count';
  }

  @override
  String get backup_entityTxSplitsPresets => 'लेनदेन, विभाजन और प्रीसेट';

  @override
  String get backup_entityRecurringHistory => 'आवर्ती भुगतान और इतिहास';

  @override
  String get backup_entityLoansPayments => 'ऋण और भुगतान';

  @override
  String get backup_entityLentContacts => 'उधार लेनदेन और संपर्क';

  @override
  String get backup_entityAssetsValuables => 'संपत्ति और मूल्यवान वस्तुएं';

  @override
  String get backup_entityWishlistGoals => 'विशलिस्ट और बचत लक्ष्य';

  @override
  String get common_perDay => '/ दिन';

  @override
  String common_daysShort(int count) {
    return '$count दिन';
  }

  @override
  String get common_splitCaps => 'विभाजित';

  @override
  String budget_deletedCategory(String name) {
    return '$name हटाया गया';
  }

  @override
  String get loans_paymentDeleted => 'भुगतान हटाया गया';

  @override
  String certificates_collectionDayLabel(String frequency, int day) {
    return '$frequency (दिन $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $date को $amount$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'क्रेडिट कार्ड बिल भुगतान — $name';
  }

  @override
  String get onboarding_defaultBankName => 'मुख्य बैंक';

  @override
  String get onboarding_defaultCardholder => 'EXPENSY सदस्य';

  @override
  String get onboarding_defaultUser => 'उपयोगकर्ता';

  @override
  String get export_excelSheetName => 'लेन-देन';

  @override
  String get export_headerDate => 'तारीख';

  @override
  String get export_headerDescription => 'विवरण';

  @override
  String get export_headerType => 'प्रकार';

  @override
  String get export_headerAmount => 'राशि';

  @override
  String get export_headerCurrency => 'मुद्रा';

  @override
  String get export_headerAccount => 'खाता';

  @override
  String get export_headerCategory => 'श्रेणी';

  @override
  String get export_headerSubcategory => 'उप-श्रेणी';

  @override
  String get export_headerNote => 'नोट';

  @override
  String get cat_food_exp => 'भोजन और डाइनिंग';

  @override
  String get cat_transport => 'परिवहन';

  @override
  String get cat_shopping => 'खरीदारी';

  @override
  String get cat_bills => 'बिल और उपयोगिताएँ';

  @override
  String get cat_health => 'स्वास्थ्य';

  @override
  String get cat_entertainment => 'मनोरंजन';

  @override
  String get cat_education => 'शिक्षा';

  @override
  String get cat_personal => 'व्यक्तिगत देखभाल';

  @override
  String get cat_salary => 'वेतन';

  @override
  String get cat_freelance => 'फ्रीलांस';

  @override
  String get cat_investments => 'निवेश';

  @override
  String get cat_gifts => 'उपहार';

  @override
  String get cat_other_inc => 'अन्य आय';

  @override
  String get cat_other_exp => 'अन्य व्यय';

  @override
  String get cat_sys_transfer => 'स्थानांतरण';

  @override
  String get cat_sys_investment => 'निवेश';

  @override
  String get sub_groceries => 'किराना';

  @override
  String get sub_restaurants => 'रेस्तरां';

  @override
  String get sub_delivery => 'डिलीवरी';

  @override
  String get sub_coffee_tea => 'कॉफी और चाय';

  @override
  String get sub_fuel => 'ईंधन';

  @override
  String get sub_public_transit => 'सार्वजनिक परिवहन';

  @override
  String get sub_taxi_ride => 'टैक्सी और राइड';

  @override
  String get sub_maintenance => 'रखरखाव';

  @override
  String get sub_parking_tolls => 'पार्किंग और टोल';

  @override
  String get sub_clothing => 'कपड़े';

  @override
  String get sub_electronics => 'इलेक्ट्रॉनिक्स';

  @override
  String get sub_home_furniture => 'घर और फर्नीचर';

  @override
  String get sub_gifts => 'उपहार';

  @override
  String get sub_electricity => 'बिजली';

  @override
  String get sub_internet => 'इंटरनेट';

  @override
  String get sub_water => 'पानी';

  @override
  String get sub_phone => 'फ़ोन';

  @override
  String get sub_medicine => 'दवाइयाँ';

  @override
  String get sub_doctor => 'डॉक्टर';

  @override
  String get sub_movies => 'फ़िल्में';

  @override
  String get sub_games => 'गेम्स';

  @override
  String get sub_subscriptions => 'सदस्यताएँ';

  @override
  String get notif_overBudgetTitle => '🚨 बजट से अधिक';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — आपकी $period सीमा से $amount अधिक';
  }

  @override
  String get notif_goalReachedTitle => '🎉 लक्ष्य पूरा हुआ';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'आपने $name के लिए $amount का लक्ष्य पूरा कर लिया है!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 प्रमाणपत्र भुगतान देय';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 आगामी प्रमाणपत्र भुगतान';

  @override
  String notif_certPayoutBody(String name) {
    return '$name का ब्याज भुगतान आज देय है।';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return '$name का ब्याज भुगतान 2 दिनों में देय है।';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 बिल आज देय है';

  @override
  String get notif_creditBillDueSoonTitle => '💳 बिल जल्द देय है';

  @override
  String get notif_dailyReminderTitle => '📝 दैनिक अनुस्मारक';

  @override
  String get notif_dailyReminderBody => 'आज के खर्च दर्ज करना न भूलें।';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji देय: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 ऋण किस्त देय';

  @override
  String notif_loanPaymentDueBody(String name) {
    return '$name की किस्त आज देय है।';
  }

  @override
  String get notif_autoBackupFailedTitle => 'ऑटो बैकअप विफल';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy आपका शेड्यूल किया गया बैकअप नहीं बना सका: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return '$amount का स्थानांतरण देय है';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return '$amount की आय देय है';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return '$amount का भुगतान देय है';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'आपका $name बिल आज देय है।';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'आपका $name बिल 2 दिनों में देय है।';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return 'आपने $name को जो $amount उधार दिया था वह आज देय है';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return 'आपने $name से जो $amount उधार लिया था वह आज देय है';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return '$amount का ट्रांसफर 2 दिनों में देय है';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '$amount 2 दिनों में अपेक्षित है';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount 2 दिनों में देय है';
  }

  @override
  String get currency_USD => 'अमेरिकी डॉलर';

  @override
  String get currency_EUR => 'यूरो';

  @override
  String get currency_GBP => 'ब्रिटिश पाउंड';

  @override
  String get currency_BRL => 'ब्राज़ीली रियाल';

  @override
  String get currency_PEN => 'पेरूवियन सोल';

  @override
  String get currency_MXN => 'मेक्सिकन पेसो';

  @override
  String get currency_COP => 'कोलंबियाई पेसो';

  @override
  String get currency_CLP => 'चिली पेसो';

  @override
  String get currency_ARS => 'अर्जेंटीनी पेसो';

  @override
  String get currency_CAD => 'कनाडाई डॉलर';

  @override
  String get currency_AUD => 'ऑस्ट्रेलियाई डॉलर';

  @override
  String get currency_EGP => 'मिस्री पाउंड';

  @override
  String get currency_SAR => 'सऊदी रियाल';

  @override
  String get currency_AED => 'यूएई दिरहम';

  @override
  String get currency_KWD => 'कुवैती दिनार';

  @override
  String get currency_QAR => 'क़तरी रियाल';

  @override
  String get currency_BHD => 'बहरीनी दिनार';

  @override
  String get currency_OMR => 'ओमानी रियाल';

  @override
  String get currency_JOD => 'जॉर्डनी दिनार';

  @override
  String get currency_MAD => 'मोरक्कन दिरहम';

  @override
  String get currency_TND => 'ट्यूनीशियाई दिनार';

  @override
  String get currency_LYD => 'लीबियाई दिनार';

  @override
  String get currency_DZD => 'अल्जीरियाई दिनार';

  @override
  String get currency_SDG => 'सूडानी पाउंड';

  @override
  String get currency_NGN => 'नाइजीरियाई नाइरा';

  @override
  String get currency_GHS => 'घानायन सेडी';

  @override
  String get currency_KES => 'केन्याई शिलिंग';

  @override
  String get currency_ZAR => 'दक्षिण अफ़्रीकी रैंड';

  @override
  String get currency_ETB => 'इथियोपियाई बिर';

  @override
  String get currency_TZS => 'तंजानियाई शिलिंग';

  @override
  String get currency_UGX => 'युगांडाई शिलिंग';

  @override
  String get currency_RWF => 'रवांडाई फ्रैंक';

  @override
  String get currency_XOF => 'पश्चिम अफ़्रीकी सीएफए';

  @override
  String get currency_XAF => 'मध्य अफ़्रीकी सीएफए';

  @override
  String get currency_MZN => 'मोज़ाम्बिकन मेटिकल';

  @override
  String get currency_ZMW => 'ज़ाम्बियाई क्वाचा';

  @override
  String get currency_JPY => 'जापानी येन';

  @override
  String get currency_CNY => 'चीनी युआन';

  @override
  String get currency_INR => 'भारतीय रुपया';

  @override
  String get currency_KRW => 'दक्षिण कोरियाई वॉन';

  @override
  String get currency_IDR => 'इंडोनेशियाई रुपिया';

  @override
  String get currency_MYR => 'मलेशियाई रिंगिट';

  @override
  String get currency_SGD => 'सिंगापुर डॉलर';

  @override
  String get currency_THB => 'थाई बाट';

  @override
  String get currency_VND => 'वियतनामी डोंग';

  @override
  String get currency_PHP => 'फ़िलीपीनी पेसो';

  @override
  String get currency_PKR => 'पाकिस्तानी रुपया';

  @override
  String get currency_BDT => 'बांग्लादेशी टका';

  @override
  String get currency_LKR => 'श्रीलंकाई रुपया';

  @override
  String get currency_NPR => 'नेपाली रुपया';

  @override
  String get currency_MMK => 'म्यांमार क्यात';

  @override
  String get currency_TWD => 'ताइवानी डॉलर';

  @override
  String get currency_HKD => 'हांगकांग डॉलर';

  @override
  String get currency_ILS => 'इज़राइली शेकेल';

  @override
  String get currency_TRY => 'तुर्की लीरा';

  @override
  String get currency_CHF => 'स्विस फ्रैंक';

  @override
  String get currency_SEK => 'स्वीडिश क्रोना';

  @override
  String get currency_NOK => 'नॉर्वेजियन क्रोन';

  @override
  String get currency_DKK => 'डेनिश क्रोन';

  @override
  String get currency_PLN => 'पोलिश ज़्लॉटी';

  @override
  String get currency_CZK => 'चेक कोरुना';

  @override
  String get currency_HUF => 'हंगेरियाई फ़ोरिंट';

  @override
  String get currency_RON => 'रोमानियाई ल्यू';

  @override
  String get currency_BGN => 'बुल्गारियाई लेव';

  @override
  String get currency_RUB => 'रूसी रूबल';

  @override
  String get currency_UAH => 'यूक्रेनी रिव्निया';

  @override
  String get currency_GEL => 'जॉर्जियाई लारी';

  @override
  String get currency_AFN => 'अफ़ग़ान अफ़ग़ानी';

  @override
  String get currency_ALL => 'अल्बानियाई लेक';

  @override
  String get currency_AMD => 'आर्मेनियाई ड्राम';

  @override
  String get currency_AOA => 'अंगोलाई क्वांज़ा';

  @override
  String get currency_AWG => 'अरूबाई फ़्लोरिन';

  @override
  String get currency_AZN => 'अज़रबैजानी मनात';

  @override
  String get currency_BAM => 'बोस्निया-हर्ज़ेगोविना परिवर्तनीय मार्क';

  @override
  String get currency_BBD => 'बार्बाडियन डॉलर';

  @override
  String get currency_BIF => 'बुरुंडियाई फ्रैंक';

  @override
  String get currency_BMD => 'बरमूडा डॉलर';

  @override
  String get currency_BND => 'ब्रुनेई डॉलर';

  @override
  String get currency_BOB => 'बोलिवियाई बोलिवियानो';

  @override
  String get currency_BSD => 'बहामियाई डॉलर';

  @override
  String get currency_BTN => 'भूटानी न्गुल्ट्रम';

  @override
  String get currency_BWP => 'बोत्स्वाना पुला';

  @override
  String get currency_BYN => 'बेलारूसी रूबल';

  @override
  String get currency_BZD => 'बेलीज़ डॉलर';

  @override
  String get currency_CDF => 'कांगोली फ्रैंक';

  @override
  String get currency_CRC => 'कोस्टा रिकन कोलोन';

  @override
  String get currency_CUP => 'क्यूबाई पेसो';

  @override
  String get currency_CVE => 'केप वर्ड एस्कूडो';

  @override
  String get currency_DJF => 'जिबूती फ्रैंक';

  @override
  String get currency_DOP => 'डोमिनिकन पेसो';

  @override
  String get currency_ERN => 'इरिट्रियाई नाक्फ़ा';

  @override
  String get currency_FJD => 'फ़िजी डॉलर';

  @override
  String get currency_GIP => 'जिब्राल्टर पाउंड';

  @override
  String get currency_GMD => 'गाम्बियाई दलासी';

  @override
  String get currency_GNF => 'गिनी फ्रैंक';

  @override
  String get currency_GTQ => 'ग्वाटेमाला क्वेटज़ल';

  @override
  String get currency_GYD => 'गुयाना डॉलर';

  @override
  String get currency_HNL => 'होंडुरास लेम्पिरा';

  @override
  String get currency_HTG => 'हैतियाई गोर्ड';

  @override
  String get currency_IQD => 'इराकी दिनार';

  @override
  String get currency_IRR => 'ईरानी रियाल';

  @override
  String get currency_ISK => 'आइसलैंडिक क्रोना';

  @override
  String get currency_JMD => 'जमैकन डॉलर';

  @override
  String get currency_KGS => 'किर्गिस्तानी सोम';

  @override
  String get currency_KHR => 'कंबोडियाई रियल';

  @override
  String get currency_KMF => 'कोमोरियाई फ्रैंक';

  @override
  String get currency_KYD => 'केमैन द्वीप समूह डॉलर';

  @override
  String get currency_KZT => 'कज़ाख़स्तानी टेंगे';

  @override
  String get currency_LAK => 'लाओ किप';

  @override
  String get currency_LBP => 'लेबनानी पाउंड';

  @override
  String get currency_LRD => 'लाइबेरियाई डॉलर';

  @override
  String get currency_LSL => 'लेसोथो लोटी';

  @override
  String get currency_MDL => 'मोलदोवन ल्यू';

  @override
  String get currency_MGA => 'मालागासी अरीअरी';

  @override
  String get currency_MKD => 'मकदूनियाई दिनार';

  @override
  String get currency_MNT => 'मंगोलियाई टोगरोग';

  @override
  String get currency_MOP => 'मकाऊ पटाका';

  @override
  String get currency_MRU => 'मॉरिटानियाई उगुइया';

  @override
  String get currency_MUR => 'मॉरीशस रुपया';

  @override
  String get currency_MVR => 'मालदीव रुफ़िया';

  @override
  String get currency_MWK => 'मलावी क्वाचा';

  @override
  String get currency_NAD => 'नामीबियाई डॉलर';

  @override
  String get currency_NIO => 'निकारागुआई कॉर्डोबा';

  @override
  String get currency_NZD => 'न्यूज़ीलैंड डॉलर';

  @override
  String get currency_PAB => 'पनामेनियन बाल्बोआ';

  @override
  String get currency_PGK => 'पापुआ न्यू गिनी किना';

  @override
  String get currency_PYG => 'पराग्वे गुआरानी';

  @override
  String get currency_RSD => 'सर्बियाई दिनार';

  @override
  String get currency_SBD => 'सोलोमन द्वीप समूह डॉलर';

  @override
  String get currency_SCR => 'सेशेल्स रुपया';

  @override
  String get currency_SHP => 'सेंट हेलेना पाउंड';

  @override
  String get currency_SLE => 'सिएरा लियोन लियोन';

  @override
  String get currency_SOS => 'सोमाली शिलिंग';

  @override
  String get currency_SRD => 'सूरीनामी डॉलर';

  @override
  String get currency_SSP => 'दक्षिण सूडानी पाउंड';

  @override
  String get currency_STN => 'साओ टोमे और प्रिंसिपे डोब्रा';

  @override
  String get currency_SYP => 'सीरियाई पाउंड';

  @override
  String get currency_SZL => 'स्वाज़ी लिलांगिनी';

  @override
  String get currency_TJS => 'ताजिकिस्तानी सोमोनी';

  @override
  String get currency_TMT => 'तुर्कमेनिस्तानी मनात';

  @override
  String get currency_TOP => 'टोंगन पांगा';

  @override
  String get currency_TTD => 'त्रिनिदाद और टोबैगो डॉलर';

  @override
  String get currency_UYU => 'उरुग्वे पेसो';

  @override
  String get currency_UZS => 'उज़्बेकिस्तानी सोम';

  @override
  String get currency_VES => 'वेनेज़ुएलाई बोलिवर';

  @override
  String get currency_VUV => 'वानुआतु वातु';

  @override
  String get currency_WST => 'समोआई ताला';

  @override
  String get currency_XCD => 'पूर्वी कैरेबियाई डॉलर';

  @override
  String get currency_XCG => 'कैरेबियाई गिल्डर';

  @override
  String get currency_XPF => 'सीएफपी फ्रैंक';

  @override
  String get currency_YER => 'यमनी रियाल';

  @override
  String get currency_ZWG => 'ज़िम्बाब्वे गोल्ड';

  @override
  String get seed_violet => 'बैंगनी';

  @override
  String get seed_blue => 'नीला';

  @override
  String get seed_green => 'हरा';

  @override
  String get seed_rose => 'गुलाब';

  @override
  String get seed_amber => 'एम्बर';

  @override
  String get seed_teal => 'टीअल';

  @override
  String get seed_orange => 'नारंगी';

  @override
  String get seed_indigo => 'नील';

  @override
  String get seed_cyan => 'सियान';

  @override
  String get seed_pink => 'गुलाबी';

  @override
  String get seed_lime => 'लाइम';

  @override
  String get seed_deep_purple => 'गहरा बैंगनी';

  @override
  String get seed_crimson => 'किरमिजी';

  @override
  String get seed_midnight => 'आधी रात';

  @override
  String get seed_forest => 'वन हरा';

  @override
  String get seed_mint => 'पुदीना';

  @override
  String get seed_olive => 'जैतून';

  @override
  String get seed_sage => 'सेज';

  @override
  String get seed_sky => 'आसमानी';

  @override
  String get seed_navy => 'नेवी ब्लू';

  @override
  String get seed_cobalt => 'कोबाल्ट';

  @override
  String get seed_ocean => 'महासागर';

  @override
  String get seed_coral => 'मूंगा';

  @override
  String get seed_gold => 'सुनहरा';

  @override
  String get seed_slate => 'स्लेटी';

  @override
  String get seed_magenta => 'मैजेंटा';

  @override
  String get seed_turquoise => 'फ़िरोज़ी';

  @override
  String get seed_brown => 'भूरा';

  @override
  String get seed_lavender => 'लैवेंडर';

  @override
  String get catIcon_bank => 'बैंक';

  @override
  String get catIcon_cash => 'नकद';

  @override
  String get catIcon_card => 'कार्ड';

  @override
  String get catIcon_savings => 'बचत';

  @override
  String get catIcon_investment => 'निवेश';

  @override
  String get catIcon_exchange => 'विनिमय';

  @override
  String get catIcon_wallet => 'वॉलेट';

  @override
  String get catIcon_money => 'पैसा';

  @override
  String get catIcon_receipt => 'रसीद';

  @override
  String get catIcon_bill => 'बिल';

  @override
  String get catIcon_dollar => 'डॉलर';

  @override
  String get catIcon_gift => 'उपहार';

  @override
  String get catIcon_food => 'भोजन';

  @override
  String get catIcon_coffee => 'कॉफ़ी';

  @override
  String get catIcon_fastFood => 'फ़ास्ट फ़ूड';

  @override
  String get catIcon_grocery => 'किराना';

  @override
  String get catIcon_home => 'घर';

  @override
  String get catIcon_house => 'मकान';

  @override
  String get catIcon_electricity => 'बिजली';

  @override
  String get catIcon_water => 'पानी';

  @override
  String get catIcon_internet => 'इंटरनेट';

  @override
  String get catIcon_gas => 'ईंधन';

  @override
  String get catIcon_car => 'कार';

  @override
  String get catIcon_bus => 'बस';

  @override
  String get catIcon_flight => 'उड़ान';

  @override
  String get catIcon_taxi => 'टैक्सी';

  @override
  String get catIcon_bike => 'साइकिल';

  @override
  String get catIcon_train => 'ट्रेन';

  @override
  String get catIcon_shopping => 'खरीदारी';

  @override
  String get catIcon_cart => 'कार्ट';

  @override
  String get catIcon_clothes => 'कपड़े';

  @override
  String get catIcon_electronics => 'इलेक्ट्रॉनिक्स';

  @override
  String get catIcon_health => 'स्वास्थ्य';

  @override
  String get catIcon_medical => 'चिकित्सा';

  @override
  String get catIcon_hospital => 'अस्पताल';

  @override
  String get catIcon_gym => 'जिम';

  @override
  String get catIcon_spa => 'स्पा';

  @override
  String get catIcon_movie => 'फ़िल्म';

  @override
  String get catIcon_gaming => 'गेमिंग';

  @override
  String get catIcon_music => 'संगीत';

  @override
  String get catIcon_book => 'किताब';

  @override
  String get catIcon_school => 'स्कूल';

  @override
  String get catIcon_sports => 'खेल';

  @override
  String get catIcon_travel => 'यात्रा';

  @override
  String get catIcon_work => 'काम';

  @override
  String get catIcon_business => 'व्यापार';

  @override
  String get catIcon_laptop => 'लैपटॉप';

  @override
  String get catIcon_people => 'लोग';

  @override
  String get catIcon_handshake => 'समझौता';

  @override
  String get catIcon_label => 'लेबल';

  @override
  String get catIcon_star => 'सितारा';

  @override
  String get catIcon_trophy => 'ट्रॉफ़ी';

  @override
  String get catIcon_category => 'श्रेणी';

  @override
  String get catIcon_pets => 'पालतू जानवर';

  @override
  String get catIcon_child => 'बच्चा';

  @override
  String get catIcon_phone => 'फ़ोन';

  @override
  String get catIcon_subscription => 'सदस्यता';

  @override
  String get catIcon_insurance => 'बीमा';

  @override
  String get catIcon_tax => 'कर';

  @override
  String get catIcon_rent => 'किराया';

  @override
  String get catIcon_salary => 'वेतन';

  @override
  String get catIcon_charity => 'दान';

  @override
  String get catIcon_laundry => 'लॉन्ड्री';

  @override
  String get catIcon_parking => 'पार्किंग';

  @override
  String get catIcon_ev => 'ईवी';

  @override
  String get catIcon_repairs => 'मरम्मत';

  @override
  String get catIcon_salon => 'सैलून';

  @override
  String get catIcon_bakery => 'बेकरी';

  @override
  String get catIcon_drinks => 'पेय';

  @override
  String get catIcon_pharmacy => 'फ़ार्मेसी';

  @override
  String get catIcon_dentist => 'दंत चिकित्सक';

  @override
  String get catIcon_streaming => 'स्ट्रीमिंग';

  @override
  String get catIcon_camera => 'कैमरा';

  @override
  String get catIcon_cloud => 'क्लाउड';

  @override
  String get catIcon_shipping => 'शिपिंग';

  @override
  String get catIcon_cleaning => 'सफ़ाई';

  @override
  String get catIcon_garden => 'बगीचा';

  @override
  String get catIcon_furniture => 'फ़र्नीचर';

  @override
  String get catIcon_hotel => 'होटल';

  @override
  String get catIcon_beach => 'समुद्र तट';

  @override
  String get catIcon_security => 'सुरक्षा';

  @override
  String get catIcon_certificate => 'प्रमाणपत्र';

  @override
  String get catIcon_hobby => 'शौक़';

  @override
  String get catIcon_news => 'समाचार';

  @override
  String get catIcon_family => 'परिवार';

  @override
  String get catIcon_emergency => 'आपातकाल';

  @override
  String get catIcon_refund => 'धनवापसी';

  @override
  String get notifChannel_recurring_name => 'आवर्ती भुगतान रिमाइंडर';

  @override
  String get notifChannel_recurring_desc =>
      'बिलों और आवर्ती खर्चों के लिए रिमाइंडर';

  @override
  String get notifChannel_lended_name => 'उधार लेन-देन रिमाइंडर';

  @override
  String get notifChannel_lended_desc =>
      'दिए और लिए गए उधार की देय तिथियों के लिए रिमाइंडर';

  @override
  String get notifChannel_budget_name => 'बजट और लक्ष्य अलर्ट';

  @override
  String get notifChannel_budget_desc =>
      'अधिक बजट खर्च और पूरे हुए लक्ष्यों के लिए तुरंत अलर्ट।';

  @override
  String get notifChannel_daily_name => 'दैनिक लेनदेन रिमाइंडर';

  @override
  String get notifChannel_daily_desc =>
      'दैनिक खर्च दर्ज करने के लिए रात का रिमाइंडर।';

  @override
  String get notifChannel_loans_name => 'ऋण भुगतान रिमाइंडर';

  @override
  String get notifChannel_loans_desc => 'ऋण की किश्त देय होने पर रिमाइंडर';

  @override
  String get notifChannel_credit_name => 'क्रेडिट कार्ड रिमाइंडर';

  @override
  String get notifChannel_credit_desc =>
      'क्रेडिट कार्ड बिल चुकाने के लिए रिमाइंडर';

  @override
  String get notifChannel_certificates_name => 'सावधि जमा रिमाइंडर';

  @override
  String get notifChannel_certificates_desc =>
      'सर्टिफिकेट या जमा भुगतान देय होने पर रिमाइंडर';

  @override
  String get notifChannel_invoices_name => 'वारंटी रिमाइंडर';

  @override
  String get notifChannel_invoices_desc =>
      'खरीदी गई वस्तुओं की वारंटी समाप्त होने से पहले रिमाइंडर';

  @override
  String get notifChannel_backup_name => 'स्वचालित बैकअप अलर्ट';

  @override
  String get notifChannel_backup_desc =>
      'स्वचालित बैकअप स्थिति और त्रुटि अलर्ट की सूचनाएँ';

  @override
  String notif_budgetWarningTitle(int percent) {
    return 'बजट चेतावनी: $percent% उपयोग हुआ';
  }

  @override
  String notif_budgetWarningBody(
      int percent, String period, String category, String remaining) {
    return 'आपने अपने $period $category बजट का $percent% उपयोग कर लिया है ($remaining शेष)।';
  }

  @override
  String notif_warrantyExpiresTodayTitle(String title) {
    return 'वारंटी आज समाप्त हो रही है: $title';
  }

  @override
  String notif_warrantyExpiresTodayVendorBody(String vendor) {
    return '$vendor से आपकी वारंटी आज समाप्त होती है।';
  }

  @override
  String get notif_warrantyExpiresTodayBody =>
      'आपकी वारंटी अवधि आज समाप्त होती है।';

  @override
  String notif_warrantyExpiringSoonTitle(String title) {
    return 'वारंटी जल्द समाप्त होगी: $title';
  }

  @override
  String notif_warrantyExpiringSoonBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपकी वारंटी में $count दिन शेष हैं।',
      one: 'आपकी वारंटी में 1 दिन शेष है।',
    );
    return '$_temp0';
  }

  @override
  String get common_clear => 'साफ़ करें';

  @override
  String get common_delete => 'हटाएँ';

  @override
  String get common_share => 'साझा करें';

  @override
  String common_karatUnit(int karat) {
    return '${karat}k';
  }

  @override
  String common_gramUnit(String grams) {
    return '$grams ग्रा';
  }

  @override
  String common_goldSpec(int karat, String grams) {
    return '${karat}k · $grams ग्रा';
  }

  @override
  String get common_paused => 'रुका हुआ';

  @override
  String get common_pausedCaps => 'रुका हुआ';

  @override
  String get common_completedCaps => 'पूर्ण';

  @override
  String get common_pause => 'रोकें';

  @override
  String get common_resume => 'जारी रखें';

  @override
  String get common_sort => 'क्रमबद्ध करें';

  @override
  String get keypad_showTooltip => 'कीपैड दिखाएँ';

  @override
  String get keypad_hideTooltip => 'कीपैड छिपाएँ';

  @override
  String get settings_securityAppLock => 'सुरक्षा और ऐप लॉक';

  @override
  String get settings_appLockTitle => 'ऐप लॉक (PIN / बायोमेट्रिक)';

  @override
  String get settings_appLockProtectedSub => 'PIN से सुरक्षित';

  @override
  String get settings_appLockProtectedBiometricSub =>
      'PIN और बायोमेट्रिक से सुरक्षित';

  @override
  String get settings_appLockDisabledSub =>
      'Expensy खोलते समय प्रमाणीकरण आवश्यक करें';

  @override
  String get settings_pinSaveFailed =>
      'PIN सहेजा नहीं जा सका। 4–6 अंकों का उपयोग करें।';

  @override
  String get settings_changePin => 'PIN बदलें';

  @override
  String get settings_pinUpdated => 'PIN अपडेट किया गया।';

  @override
  String get settings_biometricUnlock => 'बायोमेट्रिक अनलॉक';

  @override
  String get settings_hideInRecentApps => 'हाल के ऐप्स में छिपाएँ';

  @override
  String get settings_hideInRecentAppsSub =>
      'ऐप स्विचर में स्क्रीन पूर्वावलोकन खाली करता है';

  @override
  String get settings_autoLockTimeout => 'ऑटो-लॉक समय';

  @override
  String get settings_timeoutImmediately => 'तुरंत';

  @override
  String get settings_timeout1Min => '1 मिनट';

  @override
  String get settings_timeout5Min => '5 मिनट';

  @override
  String get settings_timeout15Min => '15 मिनट';

  @override
  String get settings_compactLists => 'संक्षिप्त सूची घनत्व';

  @override
  String get settings_compactListsSub => 'लेनदेन और आवर्ती में सघन पंक्तियाँ';

  @override
  String get settings_smartCategorySuggestions => 'स्मार्ट श्रेणी सुझाव';

  @override
  String get settings_smartCategorySuggestionsSub =>
      'विवरण टाइप करते समय पिछली श्रेणी सुझाएँ';

  @override
  String get settings_displayFinancialCycle => 'प्रदर्शन और वित्तीय चक्र';

  @override
  String get settings_monthlyCycleStartDay => 'मासिक चक्र प्रारंभ दिन';

  @override
  String settings_monthlyCycleStartDaySub(int day) {
    return 'बजट को वेतन दिवस से संरेखित करें (दिन $day)';
  }

  @override
  String settings_dayNumber(int day) {
    return 'दिन $day';
  }

  @override
  String get settings_numberFormatting => 'संख्या फ़ॉर्मेटिंग';

  @override
  String get settings_compactFormatExample => '1.3 हज़ार';

  @override
  String get settings_defaultStartTab => 'डिफ़ॉल्ट प्रारंभ टैब';

  @override
  String get settings_budgetAlertThreshold => 'बजट अलर्ट सीमा';

  @override
  String get settings_rateSyncPolicy => 'दर सिंक नीति';

  @override
  String get settings_rateSyncAppOpen => 'ऐप खोलने पर';

  @override
  String get settings_rateSyncWifiOnly => 'केवल Wi-Fi';

  @override
  String get settings_rateSyncManual => 'मैनुअल';

  @override
  String get settings_reminderControls => 'रिमाइंडर नियंत्रण';

  @override
  String get settings_recurringBills => 'आवर्ती बिल';

  @override
  String get settings_creditCardDueDates => 'क्रेडिट कार्ड देय तिथियाँ';

  @override
  String get settings_loanInstallments => 'ऋण किश्तें';

  @override
  String get settings_certificatePayouts => 'सर्टिफिकेट भुगतान';

  @override
  String get settings_lentBorrowedDues => 'उधार देय तिथियाँ';

  @override
  String get settings_invoiceWarranties => 'चालान वारंटी';

  @override
  String get settings_dangerZone => 'खतरा क्षेत्र';

  @override
  String get settings_resetAllData => 'सभी डेटा रीसेट करें';

  @override
  String get settings_resetAllDataSub =>
      'सभी रिकॉर्ड और चालान स्कैन मिटा देता है (पहले एक स्थानीय सुरक्षा स्नैपशॉट सहेजता है)';

  @override
  String get settings_resetAllDataConfirmTitle => 'सभी डेटा रीसेट करें?';

  @override
  String get settings_resetAllDataConfirmBody =>
      'यह सभी खातों, लेनदेनों, बजट, ऋण, सर्टिफिकेट, उधार रिकॉर्ड, चालानों और सेटिंग्स को स्थायी रूप से मिटा देगा। पहले एक स्थानीय सुरक्षा स्नैपशॉट बनाया जाएगा।';

  @override
  String get settings_resetEverything => 'सब कुछ रीसेट करें';

  @override
  String get settings_confirmFactoryReset => 'फ़ैक्टरी रीसेट की पुष्टि करें';

  @override
  String get settings_confirmFactoryResetSub =>
      'Expensy का सारा डेटा मिटाने के लिए प्रमाणीकरण करें';

  @override
  String get settings_allDataReset => 'सभी डेटा रीसेट कर दिया गया है।';

  @override
  String get settings_enterPinToConfirm => 'PIN दर्ज करें';

  @override
  String get settings_enterPinHint => 'अपने PIN से पुष्टि करें';

  @override
  String settings_pinCooldown(int seconds) {
    return 'बहुत अधिक प्रयास। $seconds सेकंड प्रतीक्षा करें।';
  }

  @override
  String get settings_incorrectPin => 'गलत PIN';

  @override
  String get settings_verify => 'सत्यापित करें';

  @override
  String get appLock_unlockTitle => 'Expensy अनलॉक करें';

  @override
  String get appLock_biometricSubtitle =>
      'अपने वित्त तक पहुँचने के लिए बायोमेट्रिक का उपयोग करें';

  @override
  String get appLock_authContinue => 'जारी रखने के लिए प्रमाणीकरण करें';

  @override
  String get appLock_usePin => 'PIN का उपयोग करें';

  @override
  String get auth_revealBalancesTitle => 'बैलेंस दिखाएँ';

  @override
  String get auth_revealBalancesSub =>
      'छिपी हुई राशियाँ देखने के लिए प्रमाणीकरण करें';

  @override
  String get appLock_useBiometrics => 'बायोमेट्रिक का उपयोग करें';

  @override
  String get appLock_lockedTitle => 'Expensy लॉक है';

  @override
  String appLock_tooManyAttempts(int seconds) {
    return 'बहुत अधिक प्रयास। $seconds सेकंड में पुनः प्रयास करें';
  }

  @override
  String appLock_incorrectPinAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'गलत PIN ($count असफल प्रयास)',
      one: 'गलत PIN (1 असफल प्रयास)',
    );
    return '$_temp0';
  }

  @override
  String get appLock_enterPinToContinue =>
      'जारी रखने के लिए अपना PIN दर्ज करें';

  @override
  String get appLock_submitPin => 'PIN सबमिट करें';

  @override
  String get appLock_deleteLastDigit => 'अंतिम अंक हटाएँ';

  @override
  String get appLock_setPinTitle => 'ऐप लॉक PIN सेट करें';

  @override
  String get appLock_newPinLabel => 'नया PIN (4–6 अंक)';

  @override
  String get appLock_confirmPinLabel => 'PIN की पुष्टि करें';

  @override
  String get appLock_pinLengthError => 'PIN 4–6 अंकों का होना चाहिए';

  @override
  String get appLock_pinMismatchError => 'PIN मेल नहीं खाते';

  @override
  String get appLock_savePin => 'PIN सहेजें';

  @override
  String get invoices_title => 'चालान तिजोरी';

  @override
  String get invoices_navLabel => 'चालान';

  @override
  String invoices_navSub(int count) {
    return '$count सहेजे गए';
  }

  @override
  String invoices_scanError(String error) {
    return 'चालान स्कैन नहीं किया जा सका: $error';
  }

  @override
  String get invoices_scannerUnavailable =>
      'कैमरा स्कैनर उपलब्ध नहीं है। आप इसके बजाय गैलरी या PDF से आयात कर सकते हैं।';

  @override
  String get invoices_sortNewest => 'नवीनतम पहले';

  @override
  String get invoices_sortWarrantyAsc => 'वारंटी जल्द समाप्त होने वाली';

  @override
  String get invoices_sortAmountDesc => 'अधिकतम राशि';

  @override
  String get invoices_sortBy => 'चालान क्रमबद्ध करें';

  @override
  String get invoices_searchTooltip => 'चालान खोजें';

  @override
  String get invoices_closeSearchTooltip => 'खोज बंद करें';

  @override
  String get invoices_sortTooltip => 'चालान क्रमबद्ध करें';

  @override
  String get invoices_searchHint => 'शीर्षक, दुकान, टैग या नोट्स खोजें…';

  @override
  String get invoices_clearSearchTooltip => 'खोज साफ़ करें';

  @override
  String get invoices_warranties => 'वारंटी';

  @override
  String get invoices_expiringSoon => '≤30 दिन में समाप्त';

  @override
  String get invoices_filterExpired => 'समाप्त';

  @override
  String get invoices_emptyTitle => 'अभी कोई चालान सहेजा नहीं गया';

  @override
  String get invoices_noMatches => 'कोई मेल खाने वाला चालान नहीं';

  @override
  String get invoices_emptySub =>
      'कैमरे से रसीद स्कैन करने या फ़ोटो / PDF आयात करने के लिए + पर टैप करें।';

  @override
  String get invoices_noMatchesSub => 'कोई अन्य शीर्षक, दुकान या टैग आज़माएँ।';

  @override
  String get invoices_scanInvoice => 'चालान स्कैन करें';

  @override
  String get invoices_fromGallery => 'गैलरी से';

  @override
  String get invoices_importPdf => 'PDF आयात करें';

  @override
  String invoices_warrantyDaysLeft(int days) {
    return 'वारंटी: $days दिन शेष';
  }

  @override
  String get invoices_warrantyExpired => 'वारंटी समाप्त';

  @override
  String get invoices_editInvoice => 'चालान संपादित करें';

  @override
  String get invoices_deleteInvoice => 'चालान हटाएँ';

  @override
  String get invoices_deleteConfirm =>
      'क्या यह चालान और इसका सहेजा गया स्कैन हटाएँ?';

  @override
  String get invoices_pdfDocument => 'PDF चालान दस्तावेज़';

  @override
  String get invoices_pdfDocumentAttached => 'PDF दस्तावेज़ संलग्न है';

  @override
  String get invoices_pdfMissing => 'डिवाइस पर PDF फ़ाइल नहीं मिली';

  @override
  String get invoices_pdfOpenFailed => 'PDF चालान नहीं खोला जा सका।';

  @override
  String get invoices_openPrint => 'खोलें / प्रिंट करें';

  @override
  String get invoices_pdfShareFailed => 'PDF चालान साझा नहीं किया जा सका।';

  @override
  String get invoices_vendor => 'दुकान / विक्रेता';

  @override
  String get invoices_purchaseDate => 'खरीद तिथि';

  @override
  String invoices_purchaseDateValue(String date) {
    return 'खरीद तिथि: $date';
  }

  @override
  String get invoices_tag => 'टैग';

  @override
  String get invoices_warrantyStatus => 'वारंटी स्थिति';

  @override
  String invoices_daysRemaining(int days) {
    return '$days दिन शेष';
  }

  @override
  String invoices_validUntil(String date) {
    return '$date तक वैध';
  }

  @override
  String get invoices_titleRequiredError =>
      'कृपया इस चालान के लिए एक शीर्षक दर्ज करें।';

  @override
  String get invoices_priceInvalidError =>
      'कृपया एक मान्य गैर-ऋणात्मक मूल्य दर्ज करें।';

  @override
  String invoices_saveFailed(String error) {
    return 'चालान सहेजने में विफल: $error';
  }

  @override
  String get invoices_saveInvoice => 'चालान सहेजें';

  @override
  String get invoices_ocrAutoFilled =>
      'ऑफ़लाइन OCR से स्वतः भरा गया — सहेजने से पहले कृपया जांच लें।';

  @override
  String get invoices_itemTitleLabel => 'वस्तु / चालान शीर्षक *';

  @override
  String get invoices_totalPriceLabel => 'कुल मूल्य';

  @override
  String get invoices_warrantyHeader => 'वारंटी';

  @override
  String get invoices_warranty6Months => '6 महीने';

  @override
  String get invoices_warranty1Year => '1 वर्ष';

  @override
  String get invoices_warranty2Years => '2 वर्ष';

  @override
  String get invoices_warranty3Years => '3 वर्ष';

  @override
  String get invoices_warrantyReminderTitle => 'वारंटी समाप्ति रिमाइंडर';

  @override
  String invoices_warrantyReminderSub(String date) {
    return '$date को समाप्त (7 दिन पहले और उसी दिन अलर्ट)';
  }

  @override
  String get invoices_categoryTagLabel => 'श्रेणी टैग (वैकल्पिक)';

  @override
  String get invoices_categoryTagHint => 'इलेक्ट्रॉनिक्स, उपकरण, कार...';

  @override
  String get invoices_notesSerialLabel => 'नोट्स / सीरियल नंबर';

  @override
  String get invoices_removePage => 'पृष्ठ हटाएँ';

  @override
  String get backup_csvNeedsRows =>
      'CSV फ़ाइल में एक हेडर पंक्ति और डेटा पंक्तियाँ होनी चाहिए।';

  @override
  String backup_csvImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'CSV से $count लेनदेन आयात किए गए।',
      one: 'CSV से 1 लेनदेन आयात किया गया।',
    );
    return '$_temp0';
  }

  @override
  String backup_csvReadFailed(String error) {
    return 'CSV पढ़ने में विफल: $error';
  }

  @override
  String get backup_csvTemplateSaved => 'CSV टेम्पलेट सहेजा गया।';

  @override
  String backup_csvTemplateFailed(String error) {
    return 'टेम्पलेट सहेजने में विफल: $error';
  }

  @override
  String get backup_lentRepayments => 'उधार चुकौती';

  @override
  String get backup_invoicesVault => 'चालान तिजोरी';

  @override
  String get backup_encryptEnc => 'बैकअप एन्क्रिप्ट करें (.enc)';

  @override
  String get backup_importGenericCsv => 'सामान्य CSV आयात करें';

  @override
  String get backup_csvTemplateHeader => 'CSV टेम्पलेट';

  @override
  String get backup_csvTemplateDesc =>
      'आसान आयात के लिए उदाहरण पंक्तियों के साथ भरने के लिए तैयार CSV सहेजें।';

  @override
  String get backup_downloadCsvTemplate => 'CSV टेम्पलेट डाउनलोड करें';

  @override
  String get backup_saveCsvTemplateTitle => 'CSV टेम्पलेट सहेजें';

  @override
  String get backup_mapperSkip => '— छोड़ें —';

  @override
  String backup_mapperColumn(int index) {
    return 'कॉलम $index';
  }

  @override
  String get backup_mapperTab => 'TAB';

  @override
  String get backup_mapperTitle => 'CSV कॉलम मैप करें';

  @override
  String backup_mapperSubtitle(String fileName, int count, String delimiter) {
    return '$fileName · $count पंक्तियाँ (विभाजक: \"$delimiter\")';
  }

  @override
  String get backup_mapperTypeLabel => 'प्रकार (आय/व्यय)';

  @override
  String get backup_mapperRequiredError =>
      'कृपया दिनांक और राशि दोनों कॉलम मैप करें।';

  @override
  String backup_mapperImportFailed(String error) {
    return 'आयात विफल: $error';
  }

  @override
  String backup_mapperImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पंक्तियाँ आयात करें',
      one: '1 पंक्ति आयात करें',
    );
    return '$_temp0';
  }

  @override
  String get backup_zipEncodeFailed => 'बैकअप ZIP संग्रह एन्कोड करने में विफल।';

  @override
  String get backup_zipMissingJson =>
      'अमान्य बैकअप संग्रह: ZIP के अंदर backup.json नहीं मिला।';

  @override
  String get backup_zipReadJsonFailed =>
      'अमान्य बैकअप संग्रह: backup.json पढ़ा नहीं जा सका।';

  @override
  String get backup_encFileTooShort => 'फ़ाइल क्षतिग्रस्त है या बहुत छोटी है।';

  @override
  String get backup_encInvalidFormat => 'अमान्य या अपरिचित बैकअप फ़ॉर्मेट।';

  @override
  String get backup_encCorrupted => 'क्षतिग्रस्त एन्क्रिप्टेड बैकअप।';

  @override
  String get backup_encWrongPassword =>
      'गलत पासवर्ड या क्षतिग्रस्त बैकअप फ़ाइल।';

  @override
  String backup_valNewerVersion(int version, int currentVersion) {
    return 'बैकअप संस्करण ($version) वर्तमान ऐप संस्करण ($currentVersion) से नया है।';
  }

  @override
  String backup_valOrphanPayments(int count) {
    return 'मूल उधार प्रविष्टि के बिना $count आंशिक चुकौती रिकॉर्ड मिले।';
  }

  @override
  String backup_valOrphanSplits(int count) {
    return 'मूल लेनदेन के बिना $count विभाजित लेनदेन मिले।';
  }

  @override
  String backup_valOrphanHistory(int count) {
    return 'मूल आवर्ती भुगतान के बिना $count आवर्ती इतिहास रिकॉर्ड मिले।';
  }

  @override
  String backup_valMissingTxAccounts(int count) {
    return '$count लेनदेन उन खातों का संदर्भ देते हैं जो इस बैकअप में नहीं हैं।';
  }

  @override
  String backup_valMissingRecAccounts(int count) {
    return '$count आवर्ती नियम उन खातों का संदर्भ देते हैं जो इस बैकअप में नहीं हैं।';
  }

  @override
  String backup_valMissingPresetAccounts(int count) {
    return '$count प्रीसेट उन खातों का संदर्भ देते हैं जो इस बैकअप में नहीं हैं।';
  }

  @override
  String backup_valOrphanSubcategories(int count) {
    return '$count उप-श्रेणियाँ एक गुम मूल श्रेणी का संदर्भ देती हैं और पुनर्स्थापना पर मुख्य श्रेणी बन जाएंगी।';
  }

  @override
  String get export_asCsv => 'CSV के रूप में निर्यात करें';

  @override
  String get export_formatCsv => 'अल्पविराम से अलग किए गए मान (.csv)';

  @override
  String get export_formatCsvOption => 'CSV';

  @override
  String get export_typeHeader => 'प्रकार';

  @override
  String get export_noTransactionsInRange => 'इस तिथि सीमा में कोई लेनदेन नहीं';

  @override
  String get export_excelEncodeFailed => 'Excel एन्कोडिंग विफल';

  @override
  String get recurring_sortDueAsc => 'अगली देय तिथि (निकटतम पहले)';

  @override
  String get recurring_sortDueDesc => 'अगली देय तिथि (अंतिम पहले)';

  @override
  String get recurring_sortAmountDesc => 'राशि (अधिक → कम)';

  @override
  String get recurring_sortAmountAsc => 'राशि (कम → अधिक)';

  @override
  String get recurring_sortFrequency => 'आवृत्ति (दैनिक → वार्षिक)';

  @override
  String get recurring_sortNameAsc => 'नाम (A → Z)';

  @override
  String get recurring_sortTitle => 'आवर्ती भुगतान क्रमबद्ध करें';

  @override
  String get recurring_payCustomAmount => 'कस्टम राशि चुकाएँ';

  @override
  String recurring_amountWithCurrency(String currency) {
    return 'राशि ($currency)';
  }

  @override
  String get recurring_invalidPositiveAmount =>
      'एक मान्य धनात्मक राशि दर्ज करें';

  @override
  String get recurring_payNow => 'अभी भुगतान करें';

  @override
  String recurring_paidAmount(String amount) {
    return '$amount का भुगतान किया';
  }

  @override
  String get recurring_accountRequired => 'कृपया एक खाता चुनें।';

  @override
  String get recurring_frequencyMinError => 'आवृत्ति कम से कम 1 होनी चाहिए।';

  @override
  String get recurring_categoryRequired => 'कृपया एक श्रेणी चुनें।';

  @override
  String get recurring_skippedRestored =>
      'छोड़ा गया भुगतान पुनर्स्थापित किया गया।';

  @override
  String get recurring_undoPaidTitle => 'भुगतान किया गया रिकॉर्ड वापस लें?';

  @override
  String get recurring_undoPaidConfirm =>
      'इससे जुड़ा हुआ लेनदेन (यदि कोई हो) हट जाएगा, खाते का बैलेंस वापस आ जाएगा और अगली देय तिथि पीछे चली जाएगी।';

  @override
  String get recurring_paidRestored =>
      'भुगतान किया गया रिकॉर्ड पुनर्स्थापित किया गया।';

  @override
  String get installment_congratulations => 'बधाई हो! 🎉';

  @override
  String installment_completedMessage(String name) {
    return 'आपने \"$name\" की सभी किश्तें पूरी कर ली हैं।';
  }

  @override
  String get installment_totalPaidCaps => 'कुल भुगतान';

  @override
  String get installment_paymentsCaps => 'भुगतान';

  @override
  String get installment_completedFooter =>
      'यह किश्त आपकी सक्रिय आवर्ती सूची से हटा दी गई है। सभी पिछले लेनदेन आपके इतिहास में सुरक्षित रहेंगे।';

  @override
  String get installment_awesome => 'शानदार!';

  @override
  String get transactions_sortTooltip => 'लेनदेन क्रमबद्ध करें';

  @override
  String get transactions_sortTitle => 'लेनदेन क्रमबद्ध करें';

  @override
  String get transactions_sortNewest => 'नवीनतम पहले';

  @override
  String get transactions_sortOldest => 'सबसे पुराना पहले';

  @override
  String get transactions_sortHighest => 'अधिकतम राशि';

  @override
  String get transactions_sortLowest => 'न्यूनतम राशि';

  @override
  String get transactions_presetAllTime => 'संपूर्ण अवधि';

  @override
  String get transactions_presetThisMonth => 'इस माह';

  @override
  String get transactions_presetLastMonth => 'पिछला माह';

  @override
  String get transactions_presetLast30 => 'पिछले 30 दिन';

  @override
  String get transactions_presetCustomRange => 'कस्टम अवधि';

  @override
  String get transactions_certificateProtected =>
      'सर्टिफिकेट लेनदेन सुरक्षित हैं और यहाँ नहीं हटाए जा सकते।';

  @override
  String transactions_deletedSkippedCerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सर्टिफिकेट लेनदेन छोड़े गए',
      one: '1 सर्टिफिकेट लेनदेन छोड़ा गया',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_duplicateAction => 'डुप्लिकेट (फिर से दर्ज करें)';

  @override
  String get add_transaction_saveAsPreset => 'प्रीसेट के रूप में सहेजें';

  @override
  String get add_transaction_makeRecurring => 'आवर्ती बनाएँ';

  @override
  String add_transaction_useSuggestedCategory(String category) {
    return '$category का उपयोग करें';
  }

  @override
  String get home_showBalancesTooltip => 'बैलेंस दिखाएँ';

  @override
  String get home_hideBalancesTooltip => 'बैलेंस छिपाएँ';

  @override
  String get more_backupNudgeNeverTitle => 'अपने डेटा का बैकअप लें';

  @override
  String get more_backupNudgeOldTitle => 'बैकअप 30 दिनों से पुराना है';

  @override
  String get more_backupNudgeBody =>
      'आपका वित्तीय डेटा केवल इस डिवाइस पर है। इसे सुरक्षित रखने के लिए एक स्थानीय बैकअप सहेजें।';

  @override
  String get more_dismiss => 'बंद करें';

  @override
  String get accounts_amountOwedToggle => 'देय राशि';

  @override
  String get accounts_overpaidToggle => 'अधिक भुगतान (+)';

  @override
  String get accounts_creditOverpaymentBalance =>
      'क्रेडिट / अधिक भुगतान बैलेंस';

  @override
  String get accounts_creditOverpaymentHelper =>
      'इस कार्ड पर धनात्मक क्रेडिट बैलेंस के रूप में सहेजा गया।';

  @override
  String get budget_refundGoalTitle => 'सहेजा गया बैलेंस वापस करें?';

  @override
  String budget_refundGoalBody(String amount) {
    return 'इस लक्ष्य में अभी भी $amount है। राशि वापस करने के लिए एक खाता चुनें:';
  }

  @override
  String get budget_refundToAccount => 'खाते में वापस करें';

  @override
  String get budget_discardFunds => 'राशि छोड़ दें';

  @override
  String get budget_refundAndDelete => 'वापस करें और हटाएँ';

  @override
  String savings_exceedsBalance(String amount) {
    return 'सहेजे गए बैलेंस ($amount) से अधिक है';
  }

  @override
  String lended_paidAmountLabel(String amount) {
    return 'भुगतान: $amount';
  }

  @override
  String lended_leftAmountLabel(String amount) {
    return 'शेष: $amount';
  }

  @override
  String lended_repaymentsHeader(int count) {
    return 'चुकौतियाँ ($count)';
  }

  @override
  String get lended_deleteRepaymentTooltip => 'चुकौती हटाएँ';

  @override
  String get lended_deleteRepaymentConfirm => 'क्या यह आंशिक चुकौती हटाएँ?';

  @override
  String get lended_repaymentDeleted => 'चुकौती हटाई गई';

  @override
  String get lended_payPart => 'आंशिक भुगतान';

  @override
  String get lended_settleConfirm =>
      'क्या इस रिकॉर्ड को पूरी तरह चुकता चिह्नित करें?';

  @override
  String get lended_deleteRecordConfirm => 'क्या यह रिकॉर्ड हटाएँ?';

  @override
  String lended_amountBelowPaid(String amount) {
    return 'भुगतान की गई राशि ($amount) से कम नहीं हो सकता';
  }

  @override
  String get lended_clearDueDateTooltip => 'देय तिथि हटाएँ';

  @override
  String get lended_recordPartialPayment => 'आंशिक भुगतान दर्ज करें';

  @override
  String lended_remainingAmountLabel(String amount) {
    return 'शेष: $amount';
  }

  @override
  String lended_paymentAmountLabel(String currency) {
    return 'भुगतान राशि ($currency)';
  }

  @override
  String get lended_accountOptional => 'खाता (वैकल्पिक)';

  @override
  String get lended_noAccountLinked => 'कोई खाता लिंक नहीं';

  @override
  String get lended_positiveAmountError => 'धनात्मक राशि दर्ज करें';

  @override
  String lended_exceedsRemainingError(String amount) {
    return 'शेष $amount से अधिक नहीं हो सकता';
  }

  @override
  String lended_paymentRecorded(String amount) {
    return '$amount का भुगतान दर्ज किया गया';
  }

  @override
  String get lended_savePayment => 'भुगतान सहेजें';

  @override
  String get loans_skippedEntry => 'छोड़ा गया';

  @override
  String loans_overpaymentWarning(String amount) {
    return 'राशि शेष बैलेंस ($amount) से अधिक है।';
  }

  @override
  String certificates_percentPerAnnum(String rate) {
    return '$rate% वार्षिक';
  }

  @override
  String certificates_earlyRedeemBanner(String date) {
    return 'यह सर्टिफिकेट $date को परिपक्व होता है। समय से पहले भुनाने पर बैंक जुर्माना या शेष ब्याज का नुकसान हो सकता है।';
  }

  @override
  String certificates_earlyRedeemWarning(String date) {
    return 'चेतावनी: परिपक्वता ($date) से पहले भुनाने पर समय-पूर्व जुर्माना लग सकता है।';
  }

  @override
  String get wishlist_useLinkedGoalFunds =>
      'लिंक किए गए लक्ष्य की राशि का उपयोग करें';

  @override
  String wishlist_useLinkedGoalFundsSub(String amount, String goalName) {
    return 'दोहरे शुल्क से बचें ($goalName में $amount सहेजे गए)';
  }

  @override
  String wishlist_convertedPreview(String amount, String accountName) {
    return '≈ $accountName से $amount';
  }

  @override
  String wishlist_rateUnavailable(String fromCurrency, String toCurrency) {
    return '$fromCurrency → $toCurrency के लिए विनिमय दर उपलब्ध नहीं है';
  }

  @override
  String get assets_deleteConfirm => 'क्या यह संपत्ति हटाएँ?';

  @override
  String categories_usageSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count उप-श्रेणियाँ',
      one: '1 उप-श्रेणी',
    );
    return '$_temp0';
  }

  @override
  String categories_usageBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बजट',
      one: '1 बजट',
    );
    return '$_temp0';
  }

  @override
  String categories_usageRecurring(int count) {
    return '$count आवर्ती';
  }

  @override
  String categories_usagePresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रीसेट',
      one: '1 प्रीसेट',
    );
    return '$_temp0';
  }

  @override
  String categories_usageTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लेनदेन',
      one: '1 लेनदेन',
    );
    return '$_temp0';
  }

  @override
  String categories_usageSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विभाजन',
      one: '1 विभाजन',
    );
    return '$_temp0';
  }

  @override
  String get categories_deleteConfirm => 'क्या यह श्रेणी हटाएँ?';

  @override
  String categories_deleteUsedConfirm(String details) {
    return 'इनके द्वारा उपयोग: $details। इस श्रेणी के बजट हटा दिए जाएंगे।';
  }

  @override
  String get categories_deleteSubConfirm => 'क्या यह उप-श्रेणी हटाएँ?';

  @override
  String categories_deleteSubUsedConfirm(String details) {
    return 'इनके द्वारा उपयोग: $details। इस उप-श्रेणी के बजट हटा दिए जाएंगे।';
  }

  @override
  String get onboarding_accountNameRequired =>
      'एक खाता नाम दर्ज करें या अभी के लिए छोड़ें पर टैप करें।';

  @override
  String creditCard_crossCurrencyDeduction(String amount, String accountName) {
    return '≈ $accountName से $amount काटे जाएंगे';
  }

  @override
  String get netWorth_range7D => '7दि';

  @override
  String get netWorth_range30D => '30दि';

  @override
  String get netWorth_range90D => '90दि';

  @override
  String get netWorth_range1Y => '1व';

  @override
  String get netWorth_rangeAll => 'सभी';

  @override
  String get calendar_certMaturity => 'परिपक्वता';

  @override
  String get calendar_certPayout => 'भुगतान';

  @override
  String get calendar_creditCardsDue => 'क्रेडिट कार्ड देय';

  @override
  String get wrapped_saveReceiptDialogTitle => 'Wrapped रसीद सहेजें';

  @override
  String get wrapped_receiptSaved => 'रसीद छवि सहेजी गई।';

  @override
  String wrapped_receiptSaveFailed(String error) {
    return 'रसीद सहेजने में विफल: $error';
  }

  @override
  String get wrapped_saveReceiptPng => 'रसीद PNG सहेजें';

  @override
  String get currency_converter_logExpense => 'खर्च दर्ज करें';

  @override
  String get backup_createEncTitle => 'बैकअप एन्क्रिप्ट करें';

  @override
  String get backup_createEncDesc =>
      'AES-GCM-256 एन्क्रिप्शन से इस बैकअप को सुरक्षित रखने के लिए पासवर्ड सेट करें। इसे भूलने पर बैकअप पुनर्स्थापित नहीं किया जा सकेगा।';

  @override
  String get backup_createEncAction => 'एन्क्रिप्ट और सहेजें';

  @override
  String get backup_wrongPasswordRetry =>
      'गलत पासवर्ड। कृपया पुनः प्रयास करें।';

  @override
  String get backup_mergeRestore => 'मर्ज पुनर्स्थापना';

  @override
  String get backup_mergeRestoreDesc =>
      'मौजूदा स्थानीय डेटा और बैलेंस को बदले बिना बैकअप से नए रिकॉर्ड जोड़ता है।';

  @override
  String backup_mergeRestoredSummary(int inserted, int skipped) {
    return 'मर्ज पूर्ण: $inserted नए जोड़े गए, $skipped मौजूदा छोड़े गए।';
  }

  @override
  String backup_missingPrereqWarning(String deps) {
    return 'बैकअप में अनुपलब्ध: $deps। इनके बिना पुनर्स्थापित करने से कुछ रिकॉर्ड असंबद्ध रह सकते हैं।';
  }

  @override
  String get backup_emptyBackupMessage =>
      'इस बैकअप में कोई पुनर्स्थापित करने योग्य रिकॉर्ड नहीं है।';

  @override
  String get backup_undoAvailableBanner =>
      'पिछला डेटा सहेजा गया — आप अंतिम पुनर्स्थापना पूर्ववत कर सकते हैं।';

  @override
  String get backup_undoRestoreBtn => 'पुनर्स्थापना पूर्ववत करें';

  @override
  String get backup_confirmDisableAutoTitle => 'ऑटो बैकअप बंद करें?';

  @override
  String get backup_confirmDisableAutoBody =>
      'इससे चयनित बैकअप फ़ोल्डर हट जाएगा और एन्क्रिप्शन पासवर्ड मिट जाएगा। दोबारा चालू करने पर इन्हें फिर से सेट करना होगा।';

  @override
  String get backup_confirmDisableEncTitle => 'ऑटो-बैकअप एन्क्रिप्शन बंद करें?';

  @override
  String get backup_confirmDisableEncBody =>
      'भविष्य के ऑटो-बैकअप बिना एन्क्रिप्शन के सहेजे जाएंगे और सहेजा गया पासवर्ड हटा दिया जाएगा।';

  @override
  String get backup_disableAction => 'बंद करें';

  @override
  String get backup_autoPending => 'अभी तक कोई ऑटो-बैकअप नहीं चला है।';

  @override
  String backup_autoNextRun(String time) {
    return 'अगला निर्धारित रन: $time';
  }

  @override
  String backup_autoSkipped(String reason) {
    return 'ऑटो-बैकअप छोड़ा गया: $reason';
  }

  @override
  String backup_folderSelectFailed(String error) {
    return 'फ़ोल्डर नहीं चुना जा सका: $error';
  }

  @override
  String get backup_csvDateFormat => 'तिथि प्रारूप';

  @override
  String get backup_csvDateAuto => 'ऑटो';

  @override
  String get backup_csvDateDmy => 'DD/MM/YYYY';

  @override
  String get backup_csvDateMdy => 'MM/DD/YYYY';

  @override
  String get backup_csvDateYmd => 'YYYY-MM-DD';

  @override
  String get backup_csvFallbackAccount => 'डिफ़ॉल्ट खाता';

  @override
  String get backup_csvDuplicateColError =>
      'प्रत्येक आवश्यक फ़ील्ड को अलग कॉलम से मैप किया जाना चाहिए।';

  @override
  String backup_csvPreviewHeader(int valid, int skipped, int duplicates) {
    return 'पूर्वावलोकन · $valid मान्य, $skipped छोड़े गए, $duplicates डुप्लीकेट';
  }

  @override
  String backup_csvImportSummary(int imported, int skipped, int duplicates) {
    return '$imported पंक्तियाँ आयात हुईं ($skipped छोड़ी गईं, $duplicates डुप्लीकेट)।';
  }

  @override
  String backup_greenStashImportedSummary(int count, int contributions) {
    return 'GreenStash से $count लक्ष्य और $contributions योगदान आयात हुए।';
  }

  @override
  String backup_trackWalletImportedSummary(
      int imported, int skipped, int duplicates) {
    return 'TrackWallet से $imported लेनदेन आयात हुए ($skipped छोड़े गए, $duplicates डुप्लीकेट)।';
  }

  @override
  String get backup_csvEncodingHint =>
      'फ़ाइल टेक्स्ट डिकोड नहीं हो सका। कृपया CSV को UTF-8 के रूप में सहेजें और पुनः प्रयास करें।';

  @override
  String get backup_csvNoAccountError =>
      'CSV लेनदेन आयात करने से पहले कृपया एक गैर-गोल्ड खाता बनाएं।';

  @override
  String get export_csvRoundTripNote =>
      'स्प्रेडशीट और सामान्य री-इम्पोर्ट के लिए CSV उपयुक्त है। पूर्ण लॉसलेस बैकअप के लिए (.zip / .enc) उपयोग करें।';

  @override
  String get export_asCsvLabel => 'CSV के रूप में निर्यात करें (.csv)';
}
