// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get settings_title => 'الإعدادات';

  @override
  String get settings_appearance => 'المظهر';

  @override
  String get settings_theme => 'السمة';

  @override
  String get settings_system => 'النظام';

  @override
  String get settings_light => 'فاتح';

  @override
  String get settings_dark => 'داكن';

  @override
  String get settings_amoledTitle => 'أسود نقي (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'فرض خلفيات سوداء في الوضع الداكن';

  @override
  String get settings_systemDefault => 'الافتراضي للنظام';

  @override
  String get settings_dynamicColor => 'اللون الديناميكي';

  @override
  String get settings_dynamicColorSubtitle => 'استخدام ألوان خلفية النظام';

  @override
  String get settings_accentColor => 'لون التمييز';

  @override
  String get settings_appFont => 'خط التطبيق';

  @override
  String get settings_currency => 'العملة';

  @override
  String get settings_defaultCurrency => 'العملة الافتراضية';

  @override
  String get settings_preferences => 'التفضيلات';

  @override
  String get settings_weekStartsOn => 'يبدأ الأسبوع في';

  @override
  String get settings_monday => 'الاثنين';

  @override
  String get settings_sunday => 'الأحد';

  @override
  String get settings_hideBalance => 'إخفاء الرصيد';

  @override
  String get settings_hideBalanceSubtitle => 'إظهار ••••• بدلاً من المبالغ';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_profile => 'الملف الشخصي';

  @override
  String get settings_displayName => 'اسم العرض';

  @override
  String get settings_notSet => 'لم يتم التعيين';

  @override
  String get settings_about => 'حول';

  @override
  String get settings_version => 'الإصدار';

  @override
  String get settings_privacy => 'الخصوصية';

  @override
  String get settings_privacySubtitle =>
      'يتم تخزين جميع البيانات محليًا — 100% بدون إنترنت';

  @override
  String get settings_github => 'جيثب';

  @override
  String get settings_githubSubtitle => 'عرض الكود المصدري';

  @override
  String get settings_developer => 'المطور';

  @override
  String get settings_developerSubtitle =>
      'اكتشف المزيد من المشاريع بواسطة Mina Android';

  @override
  String get settings_githubProfile => 'ملف GitHub';

  @override
  String get settings_developerWebsite => 'موقع المطور';

  @override
  String get settings_close => 'إغلاق';

  @override
  String get settings_yourName => 'اسمك';

  @override
  String get settings_cancel => 'إلغاء';

  @override
  String get settings_save => 'حفظ';

  @override
  String recurring_expenses(Object count) {
    return 'المصروفات ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'الدخل ($count)';
  }

  @override
  String get recurring_monthly => 'شهرياً';

  @override
  String get recurring_weekly => 'أسبوعياً';

  @override
  String get recurring_noRecurringExpenses => 'لا توجد مصروفات متكررة';

  @override
  String get recurring_noRecurringIncome => 'لا يوجد دخل متكرر';

  @override
  String get recurring_tapPlusToAddOne => 'انقر على + لإضافة واحد';

  @override
  String recurring_fromOngoing(Object date) {
    return 'من $date · مستمر';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return 'تَمَّ سداد $paid/$total';
  }

  @override
  String get recurring_overdue => 'متأخر!';

  @override
  String get recurring_dueToday => 'مستحق اليوم';

  @override
  String recurring_dueInDays(Object days) {
    return 'مستحق خلال $days أيام';
  }

  @override
  String get recurring_edit => 'تعديل';

  @override
  String get recurring_skipBtn => 'تخطي';

  @override
  String recurring_nextDate(Object date) {
    return 'التالي: $date';
  }

  @override
  String get recurring_pay => 'دفع';

  @override
  String get recurring_paymentHistory => 'سجل الدفعات';

  @override
  String get recurring_notificationPermissionDenied =>
      'تم رفض إذن الإشعارات. قم بتمكينه في الإعدادات → التطبيقات → Expensy → الإشعارات.';

  @override
  String get recurring_remindMeAt => 'ذكرني في';

  @override
  String get recurring_editRecurring => 'تعديل المتكرر';

  @override
  String get recurring_addRecurring => 'إضافة دفعة متكررة';

  @override
  String get recurring_name => 'الاسم';

  @override
  String get recurring_amountPerPayment => 'المبلغ لكل دفعة';

  @override
  String recurring_firstDate(Object date) {
    return 'الأول: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'الأخير: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing => 'لا توجد دفعة أخيرة (مستمر)';

  @override
  String get accounts_refreshExchangeRates => 'تحديث أسعار الصرف';

  @override
  String get accounts_noAccounts => 'لا توجد حسابات';

  @override
  String get accounts_tapPlusToAddYourFirst => 'انقر على + لإضافة حسابك الأول';

  @override
  String get accounts_fetchingExchangeRates => 'جاري جلب أسعار الصرف...';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'أسعار الصرف غير متوفرة (غير متصل). تُعرض الأرصدة بالعملة المحلية.';

  @override
  String get accounts_unknown => 'غير معروف';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'تم تحديث الأسعار $timeStr · انقر ↺ للتحديث';
  }

  @override
  String get accounts_goldCaps => 'ذهب';

  @override
  String get accounts_balance => 'الرصيد';

  @override
  String get accounts_income => 'الدخل';

  @override
  String get accounts_expense => 'المصروفات';

  @override
  String get accounts_txs => 'المعاملات';

  @override
  String get accounts_value => 'القيمة';

  @override
  String get accounts_karat => 'عيار';

  @override
  String accounts_pure(Object percentage) {
    return 'نقي بنسبة $percentage%';
  }

  @override
  String get accounts_weightLabel => 'الوزن';

  @override
  String get accounts_perGram => 'لكل جرام';

  @override
  String get accounts_bank => 'بنك';

  @override
  String get accounts_cash => 'نقدي';

  @override
  String get accounts_savings => 'مدخرات';

  @override
  String get accounts_creditCard => 'بطاقة ائتمان';

  @override
  String get accounts_eWallet => 'محفظة إلكترونية';

  @override
  String get accounts_gold => 'ذهب';

  @override
  String get accounts_editAccount => 'تعديل الحساب';

  @override
  String get accounts_addAccount => 'إضافة حساب جديد';

  @override
  String get accounts_accountName => 'اسم الحساب';

  @override
  String get accounts_weightInGrams => 'الوزن بالجرام';

  @override
  String get accounts_initialBalance => 'الرصيد الافتتاحي';

  @override
  String get accounts_wontCountTowardYourHome =>
      'لن يُحسب ضمن إجمالي الشاشة الرئيسية';

  @override
  String get accounts_saveChanges => 'حفظ التغييرات';

  @override
  String get accounts_fetchingGoldPrice => 'جاري جلب سعر الذهب...';

  @override
  String get accounts_goldPriceUnavailable =>
      'سعر الذهب غير متوفر — تحقق من اتصالك';

  @override
  String lended_person_owesYou(Object name) {
    return '$name مدين لك';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'أنت مدين لـ $name';
  }

  @override
  String get lended_person_allSettledUp => 'سُددت بالكامل';

  @override
  String get lended_person_noRecordsYet => 'لا توجد سجلات بعد';

  @override
  String get lended_person_tapPlusToLog =>
      'انقر على + لتسجيل الأموال التي أقرضتها أو اقترضتها';

  @override
  String get lended_person_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get lended_person_lent => 'أقرضت';

  @override
  String get lended_person_borrowed => 'اقترضت';

  @override
  String get lended_person_overdue => 'متأخر!';

  @override
  String lended_person_due(Object date) {
    return 'مستحق في $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'تذكير في $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'تم رفض إذن الإشعارات. قم بتمكينه في الإعدادات → التطبيقات → Expensy → الإشعارات.';

  @override
  String get lended_person_remindMeAtPrompt => 'ذكرني في';

  @override
  String get lended_person_editRecord => 'تعديل السجل';

  @override
  String get lended_person_addRecord => 'إضافة سجل';

  @override
  String get lended_person_amount => 'المبلغ';

  @override
  String lended_person_dueColon(Object date) {
    return 'الاستحقاق: $date';
  }

  @override
  String get lended_person_noDueDate => 'لا يوجد تاريخ استحقاق';

  @override
  String get lended_person_setDueFirst => 'قم بتعيين تاريخ استحقاق أولاً';

  @override
  String get lended_person_notifiedOnDue => 'سيتم إعلامك في تاريخ الاستحقاق';

  @override
  String get lended_person_getNotifiedWhenDue => 'احصل على إشعار عند الاستحقاق';

  @override
  String get lended_person_thatTimePassed =>
      'لقد مر هذا الوقت اليوم — سيتم إعلامك قريبًا بدلاً من ذلك.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'يتم إطلاق الإشعار في $date الساعة $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'حفظ التغييرات';

  @override
  String get lended_person_addRecordBtn => 'إضافة سجل';

  @override
  String get transactions_searchTransactions => 'البحث في المعاملات...';

  @override
  String get transactions_all => 'الكل';

  @override
  String get transactions_income => 'الدخل';

  @override
  String get transactions_expenses => 'المصروفات';

  @override
  String get transactions_lent => 'أقرضت';

  @override
  String get transactions_borrowed => 'اقترضت';

  @override
  String get transactions_noTransactions => 'لا توجد معاملات';

  @override
  String get transactions_tapPlusToAddOne => 'انقر على + لإضافة واحدة';

  @override
  String get transactions_today => 'اليوم';

  @override
  String get transactions_yesterday => 'أمس';

  @override
  String transactions_lentTo(Object name) {
    return 'أقرضت إلى $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'اقترضت من $name';
  }

  @override
  String get transactions_unknown => 'غير معروف';

  @override
  String transactions_due(Object date) {
    return 'مستحق في $date';
  }

  @override
  String get transactions_unsettled => 'غير مُسَوّى';

  @override
  String get onboarding_restoreFailed =>
      'فشلت الاستعادة: قد يكون الملف تالفًا أو ليس نسخة احتياطية من Expensy.';

  @override
  String get onboarding_continue => 'متابعة';

  @override
  String get onboarding_yourPersonalTracker =>
      'متتبع أموالك الشخصي وبدون إنترنت بنسبة 100%.\nهل لديك بالفعل نسخة احتياطية من جهاز آخر أو تثبيت سابق؟';

  @override
  String get onboarding_restoring => 'جاري الاستعادة...';

  @override
  String get onboarding_chooseBackupFile => 'اختيار ملف النسخ الاحتياطي';

  @override
  String get onboarding_letsGetYouSetUp => 'لنقم بإعداد حسابك';

  @override
  String get onboarding_yourName => 'اسمك';

  @override
  String get onboarding_accountName => 'اسم الحساب';

  @override
  String get onboarding_bank => 'بنك';

  @override
  String get onboarding_cash => 'نقدي';

  @override
  String get onboarding_savings => 'مدخرات';

  @override
  String get onboarding_wallet => 'محفظة';

  @override
  String get onboarding_startingBalance => 'الرصيد الافتتاحي';

  @override
  String get backup_replaceDataWarning =>
      'سيؤدي هذا إلى استبدال كافة بياناتك الحالية بالنسخة الاحتياطية.\nيتم حفظ لقطة أمان لتتمكن من التراجع عن هذه الاستعادة.';

  @override
  String get backup_whatsIncluded => 'ما الذي يتضمنه';

  @override
  String get backup_backupDescription =>
      'تتضمن كل نسخة احتياطية جميع بياناتك — الحسابات، المعاملات، الدفعات المتكررة وسجل الدفع/التخطي الخاص بها، الميزانيات، عناصر قائمة الرغبات، الأشخاص والسجلات الخاصة بالإقراض والاقتراض، الأصول، الفئات، وإعدادات التطبيق.';

  @override
  String get backup_saving => 'جاري الحفظ...';

  @override
  String get backup_saveBackup => 'حفظ نسخة احتياطية';

  @override
  String get backup_restoring => 'جاري الاستعادة...';

  @override
  String get backup_restoreBackupBtn => 'استعادة نسخة احتياطية';

  @override
  String get backup_restoreWarningText =>
      'متوافق مع النسخ الاحتياطية من أي إصدار للتطبيق. يتم ملء الحقول المفقودة بالقيم الافتراضية الآمنة.';

  @override
  String get backup_included => 'مشمول';

  @override
  String get backup_accounts => 'الحسابات';

  @override
  String get backup_transactions => 'المعاملات';

  @override
  String get backup_recurringPayments => 'الدفعات المتكررة';

  @override
  String get backup_recurringHistory => 'سجل التكرار';

  @override
  String get backup_budgets => 'الميزانيات';

  @override
  String get backup_wishlist => 'قائمة الرغبات';

  @override
  String get backup_lentPeople => 'الأشخاص — الإقراض/الاقتراض';

  @override
  String get backup_lentRecords => 'السجلات — الإقراض/الاقتراض';

  @override
  String get backup_assets => 'الأصول';

  @override
  String get backup_categories => 'الفئات';

  @override
  String get backup_settings => 'الإعدادات';

  @override
  String backup_backupSavedSuccessfully(String savedPath) {
    return 'تم حفظ النسخة الاحتياطية بنجاح:\n$savedPath';
  }

  @override
  String backup_backupFailed(String error) {
    return 'فشل النسخ الاحتياطي: $error';
  }

  @override
  String backup_upgradedFrom(String originalVersion, String schemaVersion) {
    return ' (تم الترقية من v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(String vLabel) {
    return 'تمت استعادة البيانات بنجاح!$vLabel';
  }

  @override
  String backup_restoreFailed(String error) {
    return 'فشلت الاستعادة: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'فشلت الاستعادة: قد يكون الملف تالفًا أو ليس نسخة احتياطية من Expensy.';

  @override
  String get budget_noBudgetsYet => 'لا توجد ميزانيات بعد';

  @override
  String get budget_tapToAddBudget => 'انقر على + لتعيين حد للإنفاق لكل فئة';

  @override
  String get budget_budgeted => 'الميزانية المحددة';

  @override
  String get budget_leftToSpend => 'متبقي للإنفاق';

  @override
  String get budget_spent => 'ما تم إنفاقه';

  @override
  String get budget_overLimit => 'تجاوز الحد';

  @override
  String get budget_unknown => 'غير معروف';

  @override
  String get budget_weeklyLabel => 'أسبوعياً';

  @override
  String get budget_monthlyLabel => 'شهرياً';

  @override
  String budget_overAmount(String amount) {
    return 'تجاوز بـ $amount';
  }

  @override
  String budget_leftAmount(String amount) {
    return 'متبقي $amount';
  }

  @override
  String budget_percentUsed(String percent) {
    return 'تم استخدام $percent%';
  }

  @override
  String get budget_editBudget => 'تعديل الميزانية';

  @override
  String get budget_setBudget => 'إضافة ميزانية جديدة';

  @override
  String get budget_budgetAmount => 'مبلغ الميزانية';

  @override
  String budget_previewFor(String catName) {
    return 'معاينة لـ \"$catName\"';
  }

  @override
  String budget_spentAmount(String amount) {
    return 'المنفق: $amount';
  }

  @override
  String budget_ofAmount(String amount) {
    return 'من $amount';
  }

  @override
  String get budget_saveChanges => 'حفظ التغييرات';

  @override
  String get budget_budget => 'الميزانية';

  @override
  String get budget_rollover => 'ترحيل الفائض (المظاريف)';

  @override
  String get budget_rolloverDesc =>
      'ترحيل الفائض أو العجز غير المستخدم إلى الفترة التالية';

  @override
  String get budget_rolloverBadge => 'ترحيل';

  @override
  String budget_base(Object amount) {
    return 'الأساس: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'ترحيل ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'الإجمالي المتاح: $amount';
  }

  @override
  String get budget_lastWeek => 'الأسبوع الماضي';

  @override
  String get pacing_dailyBudget => 'معدل الصرف الآمن';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'الصرف الآمن: $amount/يوم (متبقي $days أيام)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'صرف متسارع — اضبط الصرف إلى $amount/يوم';
  }

  @override
  String get pacing_overPaced =>
      'تنبيه سرعة الصرف — خفف الصرف للبقاء ضمن الميزانية';

  @override
  String get pacing_budgetExhausted =>
      'استُنفدت الميزانية — لا يوجد مخصص يومي متبقٍ';

  @override
  String get pacing_onTrack => 'ضمن المعدل';

  @override
  String get pacing_fast => 'صرف متسارع';

  @override
  String get pacing_alert => 'تنبيه الصرف';

  @override
  String pacing_daysLeft(Object days) {
    return 'متبقي $days أيام';
  }

  @override
  String get pacing_setBudgetPrompt => 'انقر لتعيين حدود الميزانية ←';

  @override
  String get pacing_dailyAvgPace => 'المعدل اليومي';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / يوم';
  }

  @override
  String get calendar_title => 'التقويم المالي';

  @override
  String get calendar_subtitle => 'خريطة المصروفات اليومية ومواعيد الاستحقاق';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count أيام بدون إنفاق';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'يوم بلا إنفاق! 🎉';

  @override
  String get calendar_zeroSpendDayDesc =>
      'أحسنت! انضباط مالي رائع بدون أي مصروفات اليوم.';

  @override
  String get calendar_billsDue => 'الفواتير والاشتراكات المستحقة';

  @override
  String get calendar_loansDue => 'أقساط القروض المستحقة';

  @override
  String get calendar_lendedDue => 'المستحقات المتوقع استردادها';

  @override
  String calendar_dayTransactions(Object count) {
    return 'المعاملات ($count)';
  }

  @override
  String get calendar_noActivity =>
      'لا توجد معاملات أو التزامات في هذا التاريخ';

  @override
  String get calendar_today => 'اليوم';

  @override
  String get wrapped_title => 'ملخص إكسبنسي';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'ملخصك لشهر $month جاهز!';
  }

  @override
  String get wrapped_bannerSub => 'انقر لاستكشاف قصتك المالية الشهرية';

  @override
  String get wrapped_theBigPicture => 'الصورة الكبرى';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'إليك حركة أموالك في $month';
  }

  @override
  String get wrapped_totalInflow => 'إجمالي الدخل';

  @override
  String get wrapped_totalOutflow => 'إجمالي المصروفات';

  @override
  String get wrapped_netSavings => 'صافي المدخرات';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'معدل الادخار: $rate%';
  }

  @override
  String get wrapped_topCategoryTitle => 'أين ذهبت أموالك؟';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'أكبر فئة إنفاق كانت $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent% من إجمالي إنفاقك';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'أكبر عملية شراء';

  @override
  String get wrapped_biggestSplurgeSub => 'أكبر مصروف فردي قمت به هذا الشهر';

  @override
  String get wrapped_noSplurge =>
      'لا يوجد إنفاق! لم تسجل أي مصروفات هذا الشهر.';

  @override
  String get wrapped_heroHabitTitle => 'عادتك البطولية';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count أيام بدون إنفاق';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'حققت $count يوماً بدون أي مصروفات. انضباط مالي استثنائي!';
  }

  @override
  String get wrapped_receiptTitle => 'البيان الشهري';

  @override
  String get wrapped_obscureToggle => 'إخفاء المبالغ للمشاركة';

  @override
  String get wrapped_showToggle => 'إظهار المبالغ';

  @override
  String get wrapped_replay => 'إعادة عرض القصة';

  @override
  String get insights_other => 'أخرى';

  @override
  String get insights_noDataYet => 'لا توجد بيانات بعد';

  @override
  String get insights_addSomeTransactions => 'أضف بعض المعاملات لرؤية الرؤى';

  @override
  String get insights_thisMonthVsLastMonth => 'هذا الشهر مقابل الشهر الماضي';

  @override
  String get insights_dailyAverage => 'المتوسط اليومي';

  @override
  String insights_perDayBasedOn(String days) {
    return 'يوميًا · استنادًا إلى $days يومًا هذا الشهر';
  }

  @override
  String get insights_incomeVsExpenses => 'الدخل مقابل المصروفات';

  @override
  String insights_incomeAmount(String amount) {
    return 'الدخل $amount';
  }

  @override
  String insights_expensesAmount(String amount) {
    return 'المصروفات $amount';
  }

  @override
  String insights_percentSaved(String percent) {
    return 'تم توفير $percent% هذا الشهر';
  }

  @override
  String get insights_topSpendingCategories => 'أعلى فئات الإنفاق';

  @override
  String insights_percentOfTotal(String percent) {
    return '$percent% من الإجمالي';
  }

  @override
  String get insights_biggestExpenseThisMonth => 'أكبر مصروف هذا الشهر';

  @override
  String get insights_categoryTrends => 'اتجاهات الفئات (مقابل الشهر الماضي)';

  @override
  String get insights_12MonthTrend => 'اتجاه الـ 12 شهرًا';

  @override
  String get insights_incomeLabel => 'الدخل';

  @override
  String get insights_expensesLabel => 'المصروفات';

  @override
  String get categories_expenseLabel => 'المصروفات';

  @override
  String get categories_incomeLabel => 'الدخل';

  @override
  String get categories_editCategory => 'تعديل الفئة';

  @override
  String get categories_addCategory => 'إضافة فئة';

  @override
  String get categories_categoryName => 'اسم الفئة';

  @override
  String get categories_saveChanges => 'حفظ التغييرات';

  @override
  String get statistics_other => 'أخرى';

  @override
  String get statistics_allAccounts => 'جميع الحسابات';

  @override
  String get statistics_income => 'الدخل';

  @override
  String get statistics_expenses => 'المصروفات';

  @override
  String get statistics_expense => 'المصروفات';

  @override
  String get statistics_net => 'الصافي';

  @override
  String statistics_6MonthOverviewAccount(String accountName) {
    return 'نظرة عامة على 6 أشهر · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'نظرة عامة على 6 أشهر';

  @override
  String get add_transaction_editTransaction => 'تعديل المعاملة';

  @override
  String get add_transaction_addTransaction => 'إدخال معاملة';

  @override
  String get add_transaction_amount => 'المبلغ';

  @override
  String add_transaction_conversionPreview(String amount, String accountName) {
    return '≈ سيتم خصم $amount من $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'الحساب';

  @override
  String get add_transaction_descriptionOptional => 'الوصف (اختياري)';

  @override
  String get add_transaction_noteOptional => 'ملاحظة (اختياري)';

  @override
  String get add_transaction_saveChanges => 'حفظ التغييرات';

  @override
  String get more_statistics => 'الإحصائيات';

  @override
  String get more_statisticsSub => 'المخططات والملخص الشهري';

  @override
  String get more_insights => 'الرؤى';

  @override
  String get more_insightsSub => 'الاتجاهات والمتوسطات وتحليل الفئات';

  @override
  String get more_currencyConverter => 'محول العملات';

  @override
  String get more_currencyConverterSub => 'التحويل بين العملات على الفور';

  @override
  String get more_wishlist => 'قائمة الرغبات';

  @override
  String more_wishlistSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'الأموال المقرضة';

  @override
  String more_lentMoneySub(int count) {
    return '$count معلقة';
  }

  @override
  String get more_assets => 'الأصول';

  @override
  String more_assetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أصول',
      one: 'أصل واحد',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'الفئات';

  @override
  String more_categoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئات',
      one: 'فئة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get more_exportTransactions => 'تصدير المعاملات';

  @override
  String get more_exportTransactionsSub => 'حفظ كـ Excel (.xlsx)';

  @override
  String get more_backupRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get more_backupRestoreSub => 'حفظ أو تحميل بياناتك';

  @override
  String get more_settings => 'الإعدادات';

  @override
  String get more_sectionTools => 'الأدوات المالية';

  @override
  String get more_sectionAnalytics => 'التحليلات والرؤى';

  @override
  String get more_sectionPreferences => 'التفضيلات والبيانات';

  @override
  String get home_income => 'الدخل';

  @override
  String get home_expenses => 'المصروفات';

  @override
  String get wishlist_noItems => 'لا توجد عناصر في قائمة الرغبات';

  @override
  String get wishlist_noItemsSub => 'انقر على + لإضافة عناصر تدخر من أجلها';

  @override
  String get wishlist_editItem => 'تعديل العنصر';

  @override
  String get wishlist_addWishlistItem => 'إضافة عنصر لقائمة الرغبات';

  @override
  String get wishlist_itemName => 'اسم العنصر';

  @override
  String get wishlist_targetPrice => 'السعر المستهدف';

  @override
  String get wishlist_priorityLow => 'منخفضة';

  @override
  String get wishlist_priorityMedium => 'متوسطة';

  @override
  String get wishlist_priorityHigh => 'عالية';

  @override
  String get wishlist_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get wishlist_saveChanges => 'حفظ التغييرات';

  @override
  String get wishlist_addItem => 'إضافة عنصر';

  @override
  String get wishlist_fundThisItem => 'تمويل العنصر';

  @override
  String wishlist_funded(int percent, String saved, String target) {
    return 'تم تمويل $percent% ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'تم تحقيق الهدف — جاهز للشراء!';

  @override
  String get wishlist_buyNow => 'شراء الآن';

  @override
  String get wishlist_purchaseTitle => 'شراء عنصر من قائمة الرغبات';

  @override
  String get wishlist_purchasePrompt =>
      'هل تريد تسجيل معاملة مصروف وخصم المبلغ من أحد الحسابات؟';

  @override
  String get wishlist_recordAndDeduct => 'تسجيل وخصم';

  @override
  String get wishlist_markPurchasedOnly => 'تحديد كمشترى فقط';

  @override
  String wishlist_itemPurchased(String name) {
    return 'تم تحديد \"$name\" كمشترى!';
  }

  @override
  String savings_linkedWishlist(String item) {
    return 'مرتبط بقائمة الرغبات: $item';
  }

  @override
  String get lended_theyOweMe => 'هم مدينون لي';

  @override
  String get lended_iOweThem => 'أنا مدين لهم';

  @override
  String get lended_net => 'الصافي';

  @override
  String get lended_noOneYet => 'لا أحد بعد';

  @override
  String get lended_noOneYetSub => 'انقر على + لإضافة شخص تقرضه أو تقترض منه';

  @override
  String get lended_owesYou => 'مدين لك';

  @override
  String get lended_youOwe => 'أنت مدين';

  @override
  String get lended_settledUp => 'سُددت';

  @override
  String get lended_noActiveRecords => 'لا توجد سجلات نشطة';

  @override
  String lended_activeRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجلات نشطة',
      one: 'سجل نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'تعديل الشخص';

  @override
  String get lended_addPerson => 'إضافة شخص';

  @override
  String get lended_name => 'الاسم';

  @override
  String get lended_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get lended_saveChanges => 'حفظ التغييرات';

  @override
  String get assets_totalAssets => 'إجمالي الأصول';

  @override
  String get assets_items => 'العناصر';

  @override
  String get assets_noAssetsYet => 'لا توجد أصول بعد';

  @override
  String get assets_noAssetsYetSub => 'انقر على + لإضافة منتج أو أصل';

  @override
  String get assets_editAsset => 'تعديل الأصل';

  @override
  String get assets_addAsset => 'إضافة أصل';

  @override
  String get assets_productAssetName => 'اسم المنتج / الأصل';

  @override
  String get assets_value => 'القيمة';

  @override
  String get assets_notesOptional => 'ملاحظات (اختياري)';

  @override
  String get assets_saveChanges => 'حفظ التغييرات';

  @override
  String get currency_converter_loadingRates => 'جاري تحميل أسعار الصرف...';

  @override
  String get currency_converter_ratesUnavailable =>
      'أسعار الصرف غير متوفرة. اتصل بالإنترنت للمزامنة.';

  @override
  String get currency_converter_rateAgeJustNow => 'الآن';

  @override
  String currency_converter_rateAgeMins(int minutes) {
    return 'منذ $minutes دقيقة';
  }

  @override
  String currency_converter_rateAgeHours(int hours) {
    return 'منذ $hours ساعة';
  }

  @override
  String currency_converter_rateAgeDays(int days) {
    return 'منذ $days يوم';
  }

  @override
  String currency_converter_commonConversions(String fromCurrency) {
    return 'التحويلات الشائعة من $fromCurrency';
  }

  @override
  String transfer_fromAcc(String currency) {
    return 'من ($currency)';
  }

  @override
  String transfer_toAcc(String currency) {
    return 'إلى ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'لم يتم تحميل أسعار الصرف — سيتم تحويل المبلغ كما هو';

  @override
  String get transfer_noteOptional => 'ملاحظة (اختياري)';

  @override
  String get export_from => 'من';

  @override
  String get export_to => 'إلى';

  @override
  String export_txCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملات في النطاق',
      one: 'معاملة واحدة في النطاق',
    );
    return '$_temp0';
  }

  @override
  String export_saved(String path) {
    return 'تم الحفظ: $path';
  }

  @override
  String get export_exporting => 'جاري التصدير...';

  @override
  String get export_exportAsExcel => 'تصدير كـ Excel';

  @override
  String shared_widgets_deleteConfirm(String name) {
    return 'هل تريد حذف \"$name\"؟ لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get shared_widgets_searchByCode => 'البحث بالرمز أو الاسم...';

  @override
  String get accounts_accounts => 'الحسابات';

  @override
  String get accounts_totalBalance => 'إجمالي الرصيد';

  @override
  String get accounts_excluded => 'مستبعد';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'لم يتم تحميل سعر الذهب بعد. انتظر لحظة وحاول مرة أخرى.';

  @override
  String get accounts_accountType => 'نوع الحساب';

  @override
  String get accounts_currency => 'العملة';

  @override
  String get accounts_goldPurityKarat => 'نقاء الذهب (عيار)';

  @override
  String get accounts_weight => 'الوزن';

  @override
  String get accounts_excludeFromTotalBala => 'استبعاد من إجمالي الرصيد';

  @override
  String get accounts_color => 'اللون';

  @override
  String get accounts_liveGoldValue => 'قيمة الذهب المباشرة';

  @override
  String get accounts_enterWeightAboveToSe => 'أدخل الوزن أعلاه لمعرفة القيمة';

  @override
  String get add_transaction_expense => 'مصروف';

  @override
  String get add_transaction_income => 'دخل';

  @override
  String get add_transaction_account => 'الحساب';

  @override
  String get add_transaction_category => 'الفئة';

  @override
  String get assets_assets => 'الأصول';

  @override
  String get backup_restoreBackup => 'استعادة النسخة الاحتياطية؟';

  @override
  String get backup_cancel => 'إلغاء';

  @override
  String get backup_replaceData => 'استبدال البيانات';

  @override
  String get backup_backupRestore => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backup_everythingAlways => 'كل شيء، دائمًا';

  @override
  String get backup_createBackup => 'إنشاء نسخة احتياطية';

  @override
  String get backup_saveAsJson => 'حفظ كأرشيف ZIP';

  @override
  String get backup_exportsAllAppDataToA =>
      'يصدر كل بيانات التطبيق إلى ملف محمول';

  @override
  String get backup_restoreBackup_ => 'استعادة النسخة الاحتياطية';

  @override
  String get backup_loadFromJson => 'استعادة من نسخة احتياطية';

  @override
  String get backup_picksABackupFileAndR => 'يختار ملف نسخة احتياطية ويستعيده';

  @override
  String get backup_thisOverwritesAllCur =>
      'هذا سيكتب فوق جميع البيانات الحالية.';

  @override
  String get budget_budgets => 'الميزانيات';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'تجاوز الميزانية';

  @override
  String get budget_thisCategoryAlreadyH =>
      'هذه الفئة لديها ميزانية بالفعل. اضغط للتعديل.';

  @override
  String get budget_period => 'الفترة';

  @override
  String get budget_monthly => 'شهريًا';

  @override
  String get budget_weekly => 'أسبوعيًا';

  @override
  String get budget_category => 'الفئة';

  @override
  String get categories_categories => 'الفئات';

  @override
  String get categories_expense => 'مصروف';

  @override
  String get categories_income => 'دخل';

  @override
  String get categories_color => 'اللون';

  @override
  String get categories_icon => 'الأيقونة';

  @override
  String get categories_autoBasedOnName => 'تلقائي (بناءً على الاسم)';

  @override
  String get categories_expenseCategories => 'فئات المصروفات';

  @override
  String get categories_incomeCategories => 'فئات الدخل';

  @override
  String get currency_converter_currencyConverter => 'محول العملات';

  @override
  String get currency_converter_amount => 'المبلغ';

  @override
  String get currency_converter_convertedTo => 'تم التحويل إلى';

  @override
  String get export_exportTransactions => 'تصدير المعاملات';

  @override
  String get export_dateRange => 'نطاق التاريخ';

  @override
  String get export_formatExcelXlsx => 'التنسيق: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'تصدير كتقرير PDF';

  @override
  String get export_formatPdf => 'الصيغة: تقرير مالي PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'جارٍ إنشاء ملف PDF...';

  @override
  String get export_pdfTitle => 'التقرير المالي';

  @override
  String get export_pdfSummary => 'الملخص التنفيذي';

  @override
  String get export_pdfInflow => 'إجمالي الدخل';

  @override
  String get export_pdfOutflow => 'إجمالي المصروفات';

  @override
  String get export_pdfNet => 'صافي المدخرات';

  @override
  String get export_pdfSavingsRate => 'معدل الادخار';

  @override
  String get export_pdfCategoryBreakdown => 'تفصيل الفئات';

  @override
  String get export_pdfTransactions => 'المعاملات المفصلة';

  @override
  String get export_pdfNetWorthBreakdown => 'الأصول والالتزامات';

  @override
  String get export_pdfShare => 'مشاركة التقرير';

  @override
  String get export_pdfPrint => 'طباعة / معاينة';

  @override
  String get export_pdfGeneratedBy =>
      'تم الإنشاء بواسطة إكسبنسي • خاص وبدون إنترنت';

  @override
  String get home_totalBalance => 'إجمالي الرصيد';

  @override
  String get home_accounts => 'الحسابات';

  @override
  String get home_recentTransactions => 'أحدث المعاملات';

  @override
  String get home_noTransactionsYet => 'لا توجد معاملات بعد';

  @override
  String get home_add => 'إضافة';

  @override
  String get home_goodMorning => 'صباح الخير';

  @override
  String get home_goodAfternoon => 'مساء الخير';

  @override
  String get home_goodEvening => 'مساء الخير';

  @override
  String get home_converterAction => 'محول';

  @override
  String get home_calendarAction => 'التقويم';

  @override
  String get home_forecastAction => 'التوقعات';

  @override
  String get home_manage => 'إدارة';

  @override
  String get home_seeAll => 'عرض الكل';

  @override
  String get home_addAccount => 'إضافة حساب';

  @override
  String get home_cards => 'البطاقات';

  @override
  String get home_addCard => 'إضافة بطاقة';

  @override
  String get home_monthlyOverview => 'نظرة شهرية عامة';

  @override
  String get home_savingsRate => 'معدل الادخار';

  @override
  String get insights_insights => 'الرؤى';

  @override
  String get lended_person_deletePerson => 'حذف الشخص';

  @override
  String get lended_person_saveChanges => 'حفظ التغييرات';

  @override
  String get lended_person_settled => 'تمت التسوية';

  @override
  String get lended_person_settle => 'تسوية';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'حدد تاريخ استحقاق أولاً لتفعيل التذكيرات.';

  @override
  String get lended_person_iLent => 'أنا أقرضت';

  @override
  String get lended_person_iBorrowed => 'أنا اقترضت';

  @override
  String get lended_person_accountOptional => 'الحساب (اختياري)';

  @override
  String get lended_person_dueDateReminder => 'تذكير تاريخ الاستحقاق';

  @override
  String get lended_person_remindMeAt => 'ذكرني في';

  @override
  String get lended_person_active => 'نشط';

  @override
  String get lended_person_settled_ => 'تمت التسوية';

  @override
  String get lended_lentMoney => 'المال المقرض';

  @override
  String get lended_overdue => 'متأخر';

  @override
  String get lended_color => 'اللون';

  @override
  String get more_more => 'المزيد';

  @override
  String get onboarding_back => 'رجوع';

  @override
  String get onboarding_welcomeToExpensy => 'مرحبًا بك في Expensy!';

  @override
  String get onboarding_restoreABackup => 'استعادة نسخة احتياطية';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'تحميل ملف نسخة احتياطية محفوظ مسبقاً من Expensy';

  @override
  String get onboarding_or => 'أو';

  @override
  String get onboarding_startFresh => 'ابدأ من جديد';

  @override
  String get onboarding_firstWhatShouldWeCal => 'أولاً، ماذا يجب أن نسميك؟';

  @override
  String get onboarding_defaultCurrency => 'العملة الافتراضية';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'سيتم استخدام هذا في جميع أنحاء التطبيق.\nيمكنك تغييره لاحقًا في الإعدادات.';

  @override
  String get onboarding_searchAllCurrencies => 'البحث في جميع العملات';

  @override
  String get onboarding_yourFirstAccount => 'حسابك الأول';

  @override
  String get onboarding_setUpYourMainAccount =>
      'قم بإعداد حسابك الرئيسي لبدء التتبع.';

  @override
  String get onboarding_accountType => 'نوع الحساب';

  @override
  String get onboarding_currency => 'العملة';

  @override
  String get onboarding_color => 'اللون';

  @override
  String get recurring_recurring => 'متكرر';

  @override
  String get recurring_income => 'دخل';

  @override
  String get recurring_2D => '−2ي';

  @override
  String get recurring_skipNextPayment => 'تخطي الدفعة القادمة؟';

  @override
  String get recurring_cancel => 'إلغاء';

  @override
  String get recurring_skip => 'تخطي';

  @override
  String get recurring_noHistoryYet => 'لا يوجد سجل بعد';

  @override
  String get recurring_expense => 'مصروف';

  @override
  String get recurring_income_ => 'دخل';

  @override
  String get recurring_every => 'كل ';

  @override
  String get recurring_days => 'أيام';

  @override
  String get recurring_weeks => 'أسابيع';

  @override
  String get recurring_months => 'أشهر';

  @override
  String get recurring_years => 'سنوات';

  @override
  String get recurring_payments => 'دفعات';

  @override
  String get recurring_totalCost => 'التكلفة الإجمالية';

  @override
  String get recurring_account => 'الحساب';

  @override
  String get recurring_category => 'الفئة';

  @override
  String get recurring_paymentReminder => 'تذكير بالدفع';

  @override
  String get recurring_notificationWillFire =>
      'سيتم إطلاق الإشعار في تاريخ الاستحقاق القادم في هذا الوقت.';

  @override
  String get recurring_remind2DaysBefore => 'ذكرني قبل يومين';

  @override
  String get statistics_statistics => 'الإحصائيات';

  @override
  String get statistics_expensesByCategory => 'المصروفات حسب الفئة';

  @override
  String get transactions_transactions => 'المعاملات';

  @override
  String get transactions_settled => 'تمت التسوية';

  @override
  String get transfer_transfer => 'تحويل';

  @override
  String get transfer_from => 'من';

  @override
  String get transfer_to => 'إلى';

  @override
  String get transfer_enterAnAmountToSeeTh => 'أدخل مبلغًا لرؤية التحويل';

  @override
  String get wishlist_wishlist => 'قائمة الرغبات';

  @override
  String get wishlist_priority => 'الأولوية';

  @override
  String get shared_widgets_delete => 'حذف؟';

  @override
  String get shared_widgets_cancel => 'إلغاء';

  @override
  String get shared_widgets_delete_ => 'حذف';

  @override
  String get shared_widgets_none => 'لا شيء';

  @override
  String get shared_widgets_selectCurrency => 'اختر العملة';

  @override
  String get main_home => 'الرئيسية';

  @override
  String get main_transactions => 'المعاملات';

  @override
  String get main_recurring => 'المتكررة';

  @override
  String get main_accounts => 'الحسابات';

  @override
  String get main_budgets => 'الميزانيات';

  @override
  String get main_more => 'المزيد';

  @override
  String get onboarding_chooseLanguage => 'اختر اللغة';

  @override
  String get error_required => 'هذا الحقل مطلوب';

  @override
  String recurring_subscriptions(Object count) {
    return 'الاشتراكات ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'الأقساط ($count)';
  }

  @override
  String get recurring_subscription => 'اشتراك';

  @override
  String get recurring_installment => 'قسط';

  @override
  String get recurring_installmentsRequireEndDate =>
      'يجب أن تحتوي الأقساط على تاريخ دفع نهائي.';

  @override
  String get backup_importFromOtherApps => 'استيراد من تطبيقات أخرى';

  @override
  String get backup_importDescription =>
      'استيراد البيانات من التطبيقات المدعومة';

  @override
  String get backup_importFromGreenStash => 'استيراد من GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'النسخ الاحتياطي التلقائي';

  @override
  String get backup_dailyAutoBackup => 'النسخ الاحتياطي التلقائي اليومي';

  @override
  String get backup_changeFolder => 'تغيير المجلد';

  @override
  String get budget_budgetsAndGoals => 'الميزانيات والأهداف';

  @override
  String get onboarding_restoreGreenStash => 'استعادة من GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'لم يتم العثور على الهدف';

  @override
  String get savings_savedSoFar => 'تم الحفظ حتى الآن';

  @override
  String get savings_target => 'هدف';

  @override
  String savings_targetDate(String date) {
    return 'التاريخ المستهدف: $date';
  }

  @override
  String get savings_contribute => 'ساهم';

  @override
  String get savings_withdraw => 'انسحاب';

  @override
  String get savings_noAccounts =>
      'لا توجد حسابات متاحة. الرجاء إضافة حساب أولا.';

  @override
  String get settings_budgetAlerts => 'تنبيهات الميزانية';

  @override
  String get settings_budgetAlertsSub =>
      'إعلام عند الوصول إلى الميزانية أو الهدف';

  @override
  String get settings_dailyReminder => 'التذكير اليومي';

  @override
  String get settings_dailyReminderSub => 'تذكير بتسجيل المعاملات يوميا';

  @override
  String get settings_reminderTime => 'وقت التذكير';

  @override
  String get settings_hapticFeedback => 'ردود الفعل اللمسية';

  @override
  String get settings_hapticFeedbackSub => 'اهتزاز عند التفاعلات';

  @override
  String get savings_saveGoal => 'حفظ الهدف';

  @override
  String get more_loans => 'القروض';

  @override
  String more_loansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قروض نشطة',
      one: 'قرض نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'القروض';

  @override
  String get loans_addLoan => 'إضافة قرض';

  @override
  String get loans_editLoan => 'تعديل القرض';

  @override
  String get loans_loanName => 'اسم القرض';

  @override
  String get loans_amount => 'المبلغ';

  @override
  String get loans_startDate => 'تاريخ البدء';

  @override
  String get loans_endDate => 'تاريخ الانتهاء';

  @override
  String get loans_interestRateOptional => 'نسبة الفائدة (اختياري)';

  @override
  String get loans_account => 'الحساب المرتبط';

  @override
  String get loans_monthlyPayment => 'القسط الشهري';

  @override
  String get loans_totalPayable => 'إجمالي المستحق';

  @override
  String get loans_remaining => 'المتبقي';

  @override
  String get loans_paid => 'المدفوع';

  @override
  String get loans_logPayment => 'تسجيل دفعة';

  @override
  String get loans_paymentReminder => 'تذكير الدفع';

  @override
  String get loans_reminderDay => 'يوم التذكير';

  @override
  String get loans_notes => 'ملاحظات';

  @override
  String get loans_saveLoan => 'حفظ القرض';

  @override
  String get loans_deleteLoan => 'حذف القرض';

  @override
  String get loans_settled => 'تم تسديده';

  @override
  String loans_durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أشهر',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'سجل الدفعات';

  @override
  String get loans_noPayments => 'لم يتم تسجيل أي دفعات بعد';

  @override
  String get loans_outstandingDebt => 'الديون المستحقة';

  @override
  String get loans_monthlyObligation => 'الالتزام الشهري';

  @override
  String get backup_loans => 'القروض';

  @override
  String get backup_loanPayments => 'دفعات القروض';

  @override
  String get more_yearlyAnalysis => 'التحليل السنوي';

  @override
  String get more_yearlyAnalysisSub => 'توقعات التدفق النقدي شهرياً';

  @override
  String get yearly_title => 'التحليل السنوي';

  @override
  String get yearly_recurringExp => 'المصروفات المتكررة';

  @override
  String get yearly_recurringInc => 'الدخل المتكرر';

  @override
  String get yearly_loans => 'أقساط القروض';

  @override
  String get yearly_borrowed => 'ديون مستحقة';

  @override
  String get yearly_lentDue => 'أموال مستردة';

  @override
  String get yearly_inflow => 'التدفقات الداخلة';

  @override
  String get yearly_outflow => 'التدفقات الخارجة';

  @override
  String get yearly_netFlow => 'صافي التدفق';

  @override
  String get yearly_totalInflow => 'إجمالي الداخل';

  @override
  String get yearly_totalOutflow => 'إجمالي الخارج';

  @override
  String get yearly_netCashFlow => 'صافي التدفق النقدي';

  @override
  String get yearly_noData => 'لا يوجد نشاط متوقع حتى الآن';

  @override
  String get yearly_noDataSub =>
      'أضف مدفوعات متكررة أو قروض أو أموالاً مسبقة بتاريخ استحقاق لرؤية التوقعات';

  @override
  String get budget_addBudget => 'إضافة ميزانية';

  @override
  String get budget_addGoal => 'إضافة هدف إدّخار';

  @override
  String get add_transaction_possibleDuplicate => 'معاملة مكررة محتملة';

  @override
  String get add_transaction_goBack => 'رجوع';

  @override
  String get add_transaction_saveAnyway => 'حفظ على أي حال';

  @override
  String get loans_confirmDeleteLoan =>
      'هل أنت متأكد من حذف هذا القرض وجميع دفعاته؟';

  @override
  String get loans_confirmDeletePayment =>
      'هل أنت متأكد من حذف سجل هذه الدفعة؟';

  @override
  String get split_transactions_title => 'تقسيم الفئات';

  @override
  String get split_transactions_addSplit => 'إضافة تقسيم';

  @override
  String get split_transactions_removeSplit => 'حذف التقسيم';

  @override
  String get split_transactions_allocated => 'المخصص';

  @override
  String get split_transactions_remaining => 'المتبقي';

  @override
  String get split_transactions_fillRemaining => 'تعبئة المتبقي';

  @override
  String get split_transactions_breakdown => 'تفاصيل التقسيم';

  @override
  String get split_transactions_mismatchError =>
      'يجب أن يتطابق مجموع المبالغ المقسمة مع المبلغ الإجمالي.';

  @override
  String get netWorth_title => 'صافي الثروة';

  @override
  String get netWorth_subtitle =>
      'تتبع إجمالي الأصول والالتزامات والثروة عبر الوقت';

  @override
  String get netWorth_current => 'صافي الثروة الحالي';

  @override
  String get netWorth_trend => 'مخطط صافي الثروة';

  @override
  String get netWorth_totalAssets => 'إجمالي الأصول';

  @override
  String get netWorth_totalLiabilities => 'إجمالي الالتزامات';

  @override
  String get netWorth_liquidCash => 'النقد والحسابات البنكية';

  @override
  String get netWorth_goldValuation => 'الذهب الفعلي';

  @override
  String get netWorth_fixedAssets => 'الممتلكات والاستثمارات';

  @override
  String get netWorth_moneyLent => 'أموال مُقرضة (مستحقات)';

  @override
  String get netWorth_creditDebt => 'بطاقات الائتمان والسحب على المكشوف';

  @override
  String get netWorth_loanDebt => 'قروض مستحقة الدفع';

  @override
  String get netWorth_moneyBorrowed => 'أموال مقترضة (ديون)';

  @override
  String get netWorth_assetBreakdown => 'تفصيل الأصول';

  @override
  String get netWorth_liabilityBreakdown => 'تفصيل الالتزامات';

  @override
  String get netWorth_noHistory =>
      'سيتم بناء سجل صافي الثروة تلقائيًا بمرور الوقت مع تسجيل اللقطات اليومية.';

  @override
  String get netWorth_debtRatio => 'نسبة الديون';

  @override
  String get netWorth_history => 'سجل اللقطات';

  @override
  String get creditCard_utilization => 'نسبة استخدام الائتمان';

  @override
  String get creditCard_availableCredit => 'المتاح';

  @override
  String get creditCard_limit => 'الحد الائتماني';

  @override
  String get creditCard_statementBalance => 'رصيد كشف الحساب';

  @override
  String get creditCard_unbilledBalance => 'غير مفوتر';

  @override
  String get creditCard_payBill => 'سداد فاتورة البطاقة';

  @override
  String get creditCard_allCaughtUp =>
      'تم السداد بالكامل! لا توجد مبالغ مستحقة';

  @override
  String get creditCard_payBillTitle => 'سداد فاتورة بطاقة الائتمان';

  @override
  String get creditCard_payFromAccount => 'السداد من حساب';

  @override
  String get creditCard_paymentAmount => 'مبلغ السداد';

  @override
  String get creditCard_fullStatement => 'رصيد كشف الحساب';

  @override
  String get creditCard_fullBalance => 'إجمالي الرصيد';

  @override
  String get creditCard_minPayment => 'الحد الأدنى للدفع';

  @override
  String get creditCard_customAmount => 'مبلغ مخصص';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'تم دفع $amount لـ $cardName';
  }

  @override
  String get creditCard_insufficientFunds => 'المبلغ يتجاوز الرصيد المتاح';

  @override
  String get creditCard_invalidAmount => 'يرجى إدخال مبلغ سداد صحيح';

  @override
  String get onboarding_skipForNow => 'التخطي الآن';

  @override
  String get accounts_cardHolderOptional => 'اسم حامل البطاقة (اختياري)';

  @override
  String get accounts_last4Digits => 'آخر 4 أرقام';

  @override
  String get accounts_expiryDate => 'تاريخ الانتهاء (شهر/سنة)';

  @override
  String get accounts_creditLimitOptional => 'الحد الائتماني (اختياري)';

  @override
  String get accounts_minPaymentOptional => 'الحد الأدنى للدفع (اختياري)';

  @override
  String get accounts_statementDayOptional => 'يوم كشف الحساب (اختياري)';

  @override
  String get accounts_statementDayExample => 'مثال: 20';

  @override
  String get accounts_dueDayOptional => 'يوم الاستحقاق (اختياري)';

  @override
  String get accounts_dueDayExample => 'مثال: 10';

  @override
  String get accounts_linkedAccountOptional =>
      'الحساب البنكي المرتبط (اختياري)';

  @override
  String get accounts_cardHolderHeader => 'حامل البطاقة';

  @override
  String get accounts_expHeader => 'الانتهاء';

  @override
  String get accounts_notifyOnDueDate => 'سيتم إشعارك في تاريخ الاستحقاق';

  @override
  String get accounts_notifyWhenDue => 'تلقي إشعار عند استحقاق الدفع';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'تلقي تنبيه مسبق قبل يومين من تاريخ الاستحقاق';

  @override
  String transactions_selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count',
      one: 'تم تحديد 1',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'تغيير الفئة';

  @override
  String get transactions_deleteSelected => 'حذف المحدد';

  @override
  String get transactions_advancedFilters => 'تصفية متقدمة';

  @override
  String get transactions_clearAll => 'مسح الكل';

  @override
  String get transactions_amountRange => 'نطاق المبلغ';

  @override
  String get transactions_minAmount => 'الحد الأدنى';

  @override
  String get transactions_maxAmount => 'الحد الأقصى';

  @override
  String get transactions_applyFilters => 'تطبيق التصفية';

  @override
  String get presets_presetName => 'اسم القالب (مثال: قهوة الصباح)';

  @override
  String get presets_defaultAmount => 'المبلغ الافتراضي';

  @override
  String get savings_goalName => 'اسم الهدف';

  @override
  String get savings_goalNameHint => 'مثال: سيارة جديدة، إجازة';

  @override
  String get savings_targetAmount => 'المبلغ المستهدف';

  @override
  String get savings_targetDateOptional => 'تاريخ الهدف (اختياري)';

  @override
  String get savings_selectDate => 'اختر التاريخ';

  @override
  String get savings_amountRequired => 'المبلغ مطلوب';

  @override
  String get savings_noteOptional => 'ملاحظة (اختياري)';

  @override
  String get loans_skipInstallment => 'تخطي قسط القرض القادم؟';

  @override
  String get recurring_confirmDelete =>
      'هل أنت متأكد من حذف هذه المعاملة المتكررة؟';

  @override
  String get export_formatExcelOption => 'إكسل (.xlsx)';

  @override
  String get export_formatPdfOption => 'تقرير PDF';

  @override
  String get export_pdfNoTransactions =>
      'لا توجد معاملات مسجلة ضمن هذا النطاق الزمني.';

  @override
  String get savings_saved => 'المدخر';

  @override
  String get export_pdfDate => 'التاريخ';

  @override
  String get export_pdfDescription => 'الوصف';

  @override
  String get accounts_noCardsYet => 'لا توجد بطاقات';

  @override
  String get accounts_tapToAddCard => 'اضغط على + لإضافة بطاقتك الأولى';

  @override
  String get savings_noGoalsYet => 'لا توجد أهداف ادخار';

  @override
  String get savings_tapToAddGoal => 'اضغط على + لإنشاء هدف جديد';

  @override
  String get netWorth_recordSnapshot => 'تسجيل لقطة';

  @override
  String get netWorth_snapshotRecorded => 'تم تسجيل اللقطة';

  @override
  String get savings_noContributionsYet => 'لا توجد مساهمات حتى الآن';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'إغلاق دورة الفوترة الحالية للكشف';

  @override
  String get creditCard_clearsTotalDebt =>
      'سداد إجمالي مديونية البطاقة بالكامل';

  @override
  String get creditCard_requiredMinPayment => 'الحد الأدنى المطلوب للسداد';

  @override
  String get creditCard_specifyCustomAmount => 'تحديد مبلغ سداد مخصص';

  @override
  String common_itemDeleted(String name) {
    return 'تم حذف \"$name\"';
  }

  @override
  String get common_accountDeleted => 'تم حذف الحساب';

  @override
  String get common_cardDeleted => 'تم حذف البطاقة';

  @override
  String get common_transactionDeleted => 'تم حذف المعاملة';

  @override
  String get common_recordDeleted => 'تم حذف السجل';

  @override
  String get loans_skippedInstallment => 'تم تخطي قسط القرض';

  @override
  String loans_loggedPayment(String amount) {
    return 'تم تسجيل دفعة بقيمة $amount';
  }

  @override
  String get loans_notificationsPermissionRequired => 'إذن الإشعارات مطلوب';

  @override
  String get creditCard_selectFundingAccount => 'يرجى تحديد حساب التمويل';

  @override
  String get presets_presetUpdated => 'تم تحديث النموذج';

  @override
  String get presets_presetAdded => 'تمت إضافة النموذج';

  @override
  String get presets_presetDeleted => 'تم حذف النموذج';

  @override
  String transactions_deletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حذف $count عنصر',
      many: 'تم حذف $count عنصراً',
      few: 'تم حذف $count عناصر',
      two: 'تم حذف عنصرين',
      one: 'تم حذف عنصر واحد',
      zero: 'لم يتم حذف عناصر',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'يلزم فئتان على الأقل لتقسيم المعاملة.';

  @override
  String get split_categoryAndAmountRequired =>
      'يجب أن يحتوي كل بند مقسم على فئة ومبلغ أكبر من 0.';

  @override
  String get presets_addQuickPresets => 'إضافة نماذج سريعة بضغطة واحدة';

  @override
  String get presets_quickPresetsDesc =>
      'سجّل قهوتك أو مواصلاتك أو وجباتك المتكررة بضغطة واحدة';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'تم تسجيل $title ($amount)';
  }

  @override
  String get presets_createPreset => 'إنشاء نموذج';

  @override
  String get presets_editQuickPreset => 'تعديل النموذج السريع';

  @override
  String get presets_newQuickPreset => 'نموذج سريع جديد';

  @override
  String get savings_addContribution => 'إضافة مساهمة';

  @override
  String get savings_withdrawFromGoal => 'سحب من الهدف';

  @override
  String get savings_contribution => 'مساهمة';

  @override
  String get savings_withdrawal => 'سحب';

  @override
  String get savings_unknownAccount => 'حساب غير معروف';

  @override
  String get savings_fromAccount => 'من حساب';

  @override
  String get savings_toAccount => 'إلى حساب';

  @override
  String get presets_quickLog => 'تسجيل سريع';

  @override
  String accounts_dueOnDay(int day) {
    return 'الاستحقاق يوم $day';
  }

  @override
  String get accounts_cannotDeleteAccount => 'لا يمكن حذف الحساب';

  @override
  String get common_ok => 'موافق';

  @override
  String get certificates_title => 'الودائع لأجل والشهادات';

  @override
  String get certificates_addCertificate => 'إضافة شهادة';

  @override
  String get certificates_editCertificate => 'تعديل الشهادة';

  @override
  String get certificates_noCertificates => 'لا توجد شهادات حتى الآن';

  @override
  String get certificates_active => 'نشطة';

  @override
  String get certificates_matured => 'مستحقة';

  @override
  String get certificates_amount => 'المبلغ الأصلي';

  @override
  String get certificates_collectionType => 'دورية صرف الفائدة';

  @override
  String get certificates_collectedSoFar => 'المحصل حتى الآن';

  @override
  String get certificates_expectedTotal => 'إجمالي العائد المتوقع';

  @override
  String get certificates_startDate => 'تاريخ البدء';

  @override
  String get certificates_endDate => 'تاريخ الاستحقاق';

  @override
  String get certificates_redeem => 'استرداد الشهادة';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'هل أنت متأكد من استرداد \"$name\"؟ سيتم استرجاع أصل المبلغ بقيمة $amount إلى حسابك البنكي.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'تم استرداد الشهادة وإرجاع أصل المبلغ بنجاح.';

  @override
  String get certificates_name => 'اسم الشهادة';

  @override
  String get certificates_interestRate => 'معدل الفائدة السنوي (%)';

  @override
  String get certificates_linkedBankAccount => 'الحساب البنكي المرتبط';

  @override
  String get certificates_periodicYield => 'عائد الفائدة الدوري';

  @override
  String get certificates_paymentReminder => 'إشعار تذكير بالأرباح';

  @override
  String get certificates_reminderTime => 'وقت التذكير';

  @override
  String get certificates_reminder2DaysBefore => 'تذكير قبلها بيومين';

  @override
  String get certificates_deleteCertificate => 'حذف الشهادة';

  @override
  String get certificates_confirmDeleteCertificate =>
      'هل أنت متأكد من حذف هذه الشهادة؟ سيتم حذف جميع معاملات الإيداع والأرباح المرتبطة بها واسترجاع المبلغ إلى حسابك.';

  @override
  String get certificates_deleted => 'تم حذف الشهادة';

  @override
  String get onboarding_stayOnTopOfFinances => 'ابقَ مطلعاً على أموالك';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'فعّل التنبيهات حتى لا يفوتك أي موعد سداد أو فاتورة أو تجاوز للميزانية.';

  @override
  String get onboarding_featureBillTitle =>
      'تذكيرات الفواتير وتواريخ الاستحقاق';

  @override
  String get onboarding_featureBillDesc =>
      'احصل على تنبيهات قبل تواريخ كشوفات بطاقات الائتمان وأقساط القروض.';

  @override
  String get onboarding_featureBudgetTitle => 'تنبيهات تتبع الميزانية';

  @override
  String get onboarding_featureBudgetDesc =>
      'تلقَّ تنبيهات عند الوصول إلى 80% أو 100% من حد الإنفاق للفئة.';

  @override
  String get onboarding_featureRecurringTitle => 'الاشتراكات المتكررة';

  @override
  String get onboarding_featureRecurringDesc =>
      'ابقَ على علم قبل تجديد الفواتير والاشتراكات المتكررة تلقائياً.';

  @override
  String get onboarding_allowNotifications => 'السماح بالإشعارات';

  @override
  String get onboarding_maybeLater => 'ربما لاحقاً';

  @override
  String get categories_subcategories => 'الفئات الفرعية';

  @override
  String get categories_addSubcategory => 'إضافة فئة فرعية';

  @override
  String get categories_parentCategory => 'الفئة الرئيسية';

  @override
  String get categories_noneRoot => 'بدون (فئة رئيسية)';

  @override
  String get categories_ignoredBadge => 'متجاهَل';

  @override
  String get categories_excludeFromTotals => 'استبعاد من الإجماليات';

  @override
  String get categories_excludeFromTotalsSub =>
      'إخفاء من الميزانيات وإجماليات الإنفاق اليومي';

  @override
  String get statistics_byCategory => 'حسب الفئة';

  @override
  String get statistics_bySubcategory => 'حسب الفئة الفرعية';

  @override
  String get backup_importFromTrackWallet => 'الاستيراد من TrackWallet (.csv)';

  @override
  String backup_importedTransactions(int count) {
    return 'تم استيراد $count معاملة بنجاح!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'الاستيراد من TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked => 'تحويل (الفئة الافتراضية والوحيدة)';

  @override
  String get loans_noLoans => 'لا توجد قروض مسجلة بعد';

  @override
  String get loans_noLoansSub =>
      'اضغط على + لتتبع القروض العقارية أو الشخصية أو الأقساط';

  @override
  String get certificates_noCertificatesSub =>
      'اضغط على + لتتبع الشهادات البنكية والودائع الثابتة';

  @override
  String get common_undo => 'تراجع';

  @override
  String get common_close => 'إغلاق';

  @override
  String get common_required => 'مطلوب';

  @override
  String get common_invalid => 'غير صالح';

  @override
  String get common_none => 'لا شيء';

  @override
  String common_enabledAt(String time) {
    return 'مفعل ($time)';
  }

  @override
  String get common_disabled => 'معطل';

  @override
  String get freq_daily => 'يومي';

  @override
  String get freq_yearly => 'سنوي';

  @override
  String recurring_transfers(Object count) {
    return 'التحويلات ($count)';
  }

  @override
  String get recurring_transfer => 'تحويل';

  @override
  String get recurring_transferCaps => 'تحويل';

  @override
  String get recurring_noRecurringTransfers => 'لا توجد تحويلات متكررة';

  @override
  String recurring_subtitleCount(int count) {
    return '$count اشتراكات ودفعات متكررة';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / أسبوع';
  }

  @override
  String get recurring_perMonth => '/ شهر';

  @override
  String get recurring_fromAccount => 'من حساب';

  @override
  String get recurring_toAccount => 'إلى حساب';

  @override
  String recurring_targetAmount(String currency) {
    return 'المبلغ المستلم ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'الدفع التلقائي في';

  @override
  String get recurring_autoPayOnDueDate => 'دفع تلقائي في تاريخ الاستحقاق';

  @override
  String get recurring_autoPayEnabledSub =>
      'يتم التسجيل تلقائياً في تاريخ الاستحقاق';

  @override
  String get recurring_autoPayDisabledSub =>
      'سجل هذه الدفعة تلقائياً عند الاستحقاق';

  @override
  String get recurring_autoPayTime => 'وقت الدفع التلقائي';

  @override
  String get recurring_reminderEnabledSub => 'سيتم إشعارك في تاريخ الاستحقاق';

  @override
  String get recurring_reminderDisabledSub =>
      'احصل على إشعار عند استحقاق الدفعة';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'تذكير إضافي قبل يومين في نفس الوقت';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'احصل أيضاً على إشعار قبل يومين من الاستحقاق';

  @override
  String get recurring_addRecurringBtn => 'إضافة متكرر';

  @override
  String get recurring_paymentDetails => 'تفاصيل الدفعة';

  @override
  String get recurring_linkedAccount => 'الحساب المرتبط';

  @override
  String get recurring_deletedAccount => 'حساب محذوف';

  @override
  String get recurring_frequency => 'التكرار';

  @override
  String get recurring_type => 'النوع';

  @override
  String get recurring_startDate => 'تاريخ البدء';

  @override
  String get recurring_nextDueDate => 'الاستحقاق القادم';

  @override
  String get recurring_autoPay => 'الدفع التلقائي';

  @override
  String get recurring_reminder => 'التذكير';

  @override
  String get recurring_endDate => 'تاريخ الانتهاء';

  @override
  String get recurring_totalValue => 'القيمة الإجمالية';

  @override
  String get recurring_notes => 'ملاحظات';

  @override
  String get recurring_upcomingPayments => 'الدفعات القادمة';

  @override
  String recurring_remainingCount(int count) {
    return 'متبقي $count';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'تم إكمال جميع الأقساط';

  @override
  String recurring_installmentOf(int num, int total) {
    return '#$num من $total';
  }

  @override
  String get recurring_paymentPaid => 'تم الدفع';

  @override
  String get recurring_paymentSkipped => 'تم التخطي';

  @override
  String get presets_transfer => 'تحويل';

  @override
  String get presets_selectDifferentAccounts =>
      'يرجى اختيار حسابين مختلفين للمصدر والوجهة.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'المبلغ المستلم بـ $currency (اختياري)';
  }

  @override
  String get transactions_transfers => 'التحويلات';

  @override
  String transactions_selectedItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count عناصر',
      one: 'تم تحديد عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String transactions_entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجلات',
      one: 'سجل واحد',
    );
    return '$_temp0';
  }

  @override
  String get transactions_clearSelection => 'مسح التحديد';

  @override
  String get transactions_transferTitle => 'عملية تحويل';

  @override
  String get transactions_transferBody =>
      'هذه المعاملة جزء من تحويل بين الحسابات. لا يمكن تعديل أحد الطرفين منفرداً للحفاظ على دقة الأرصدة. هل تريد حذف هذا التحويل؟';

  @override
  String get transactions_deleteTransfer => 'حذف التحويل';

  @override
  String get transactions_transferDeleted => 'تم حذف التحويل';

  @override
  String get transactions_certTitle => 'معاملة شهادة ادخار';

  @override
  String get transactions_certBody =>
      'هذه المعاملة مرتبطة بشهادة ادخار أو وديعة. لإبقاء السجلات متزامنة، قم بإدارتها من شاشة الشهادات.';

  @override
  String get transactions_viewCertificate => 'عرض الشهادة';

  @override
  String get transactions_openCertificates => 'فتح الشهادات';

  @override
  String get transactions_loanFallback => 'قرض';

  @override
  String get transactions_loanPayment => 'قسط قرض';

  @override
  String get transactions_goalContribution => 'إيداع في هدف';

  @override
  String get transactions_goalWithdrawal => 'سحب من هدف';

  @override
  String get calendar_repayment => 'سداد';

  @override
  String accounts_subtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حسابات',
      one: 'حساب واحد',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'الحسابات';

  @override
  String get accounts_tabCards => 'البطاقات';

  @override
  String get accounts_addCardBtn => 'إضافة بطاقة';

  @override
  String get accounts_addNewCardBtn => 'إضافة بطاقة جديدة';

  @override
  String get accounts_editCard => 'تعديل البطاقة';

  @override
  String get accounts_cardNameHint => 'اسم البطاقة (مثال: Visa Platinum)';

  @override
  String get accounts_debitCard => 'بطاقة خصم مباشر';

  @override
  String get accounts_prepaidCard => 'بطاقة مسبقة الدفع';

  @override
  String get accounts_pinToWidget => 'تثبيت في الأداة';

  @override
  String get accounts_unpinFromWidget => 'إلغاء التثبيت';

  @override
  String get accounts_maxPinnedWarning => 'لا يمكنك تثبيت أكثر من 3 حسابات';

  @override
  String get accounts_selectLinkedBank =>
      'يرجى اختيار الحساب البنكي المرتبط لبطاقة الخصم هذه.';

  @override
  String get accounts_debitSharesBalance =>
      'بطاقات الخصم تشارك الرصيد مع الحساب البنكي المرتبط بها.';

  @override
  String get accounts_linkedBankRequired => 'الحساب البنكي المرتبط (مطلوب)';

  @override
  String get accounts_amountCurrentlyOwed => 'المبلغ المستحق حالياً';

  @override
  String get accounts_initialAmountOwed => 'المبلغ المستحق المبدئي';

  @override
  String get accounts_cardDebtHint =>
      'أدخل المبلغ المستحق حالياً على هذه البطاقة (يُحفظ كدين)';

  @override
  String accounts_nextCycleCloses(int day) {
    return 'تغلق الدورة القادمة حول يوم $day';
  }

  @override
  String accounts_spotPriceLabel(int karat) {
    return 'السعر الفوري ($karat عيار/جم)';
  }

  @override
  String get accounts_weightTimesPurity => 'الوزن × العيار';

  @override
  String accounts_blockDeleteRecurring(int count) {
    return 'يحتوي الحساب على $count مدفوعات متكررة نشطة. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteLoans(int count) {
    return 'يحتوي الحساب على $count قروض نشطة. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteCertificates(int count) {
    return 'يحتوي الحساب على $count شهادات نشطة. يرجى استردادها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteLended(int count) {
    return 'يحتوي الحساب على $count سجلات ديون غير مسواة. يرجى تسويتها أولاً.';
  }

  @override
  String accounts_blockDeleteSavings(int count) {
    return 'الحساب مرتبط بـ $count مساهمات ادخار. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeletePresets(int count) {
    return 'الحساب مستخدم في $count قوالب سريعة. يرجى إعادة تعيينها أو حذفها أولاً.';
  }

  @override
  String accounts_blockDeleteCards(int count) {
    return 'الحساب مرتبط بـ $count بطاقات. يرجى إلغاء ربطها أو حذفها أولاً.';
  }

  @override
  String get add_transaction_selectAccountOrCard =>
      'يرجى اختيار حساب أو بطاقة.';

  @override
  String get add_transaction_balanced => 'متوازن';

  @override
  String add_transaction_similarExists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'توجد $count معاملات مشابهة بالفعل:',
      one: 'توجد معاملة مشابهة بالفعل:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(int budgets, int goals) {
    return '$budgets ميزانيات · $goals أهداف';
  }

  @override
  String get budget_savingsGoalsCaps => 'أهداف الادخار';

  @override
  String budget_percentSaved(String percent) {
    return 'تم ادخار $percent%';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'من هدف $amount';
  }

  @override
  String get budget_goalsTab => 'الأهداف';

  @override
  String get budget_completed => 'مكتمل';

  @override
  String get savings_newGoal => 'هدف ادخار جديد';

  @override
  String get savings_editGoal => 'تعديل هدف الادخار';

  @override
  String get certificates_activePrincipal => 'رأس المال النشط';

  @override
  String get certificates_activeCount => 'الشهادات النشطة';

  @override
  String certificates_linkedBank(String name) {
    return 'مرتبط بـ: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'العائد: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'تاريخ الاستحقاق: $date';
  }

  @override
  String get certificates_settledCaps => 'مسواة';

  @override
  String get certificates_activeCaps => 'نشطة';

  @override
  String get certificates_annualRate => 'العائد السنوي';

  @override
  String get certificates_periodicYieldLabel => 'العائد الدوري';

  @override
  String get certificates_maturedAndSettled => 'تم استحقاق الشهادة وتسويتها';

  @override
  String get certificates_payoutOverride => 'العائد (تعديل يدوي)';

  @override
  String get certificates_dayRange => 'اليوم (1-31)';

  @override
  String get certificates_noBankAccounts =>
      'لا توجد حسابات بنكية متاحة. يرجى إنشاء حساب بنكي لاستلام العوائد.';

  @override
  String get certificates_selectLinkedBank => 'يرجى اختيار حساب بنكي مرتبط.';

  @override
  String get creditCard_noFundingAccounts =>
      'لا توجد حسابات بنكية أو نقدية متاحة للسداد.';

  @override
  String get creditCard_processing => 'جاري المعالجة...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'سداد $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth => 'مدفوعات القروض هذا الشهر';

  @override
  String get insights_spendingForecast => 'توقعات الإنفاق';

  @override
  String get insights_forecastPrefix => 'بهذا المعدل، ستنفق ';

  @override
  String insights_forecastSuffix(String month, int days) {
    return ' بحلول نهاية $month — متبقي $days يوم.';
  }

  @override
  String get insights_forecastDisclaimer =>
      'التوقع مبني على الإنفاق الحالي، ولا يشمل الفواتير المتكررة القادمة.';

  @override
  String insights_forecastAccuracy(int days) {
    return 'بناءً على أول $days أيام — تتحسن الدقة مع تقدم الشهر.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'المتوقع: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent% من الميزانية)';
  }

  @override
  String get insights_outstanding => 'المتبقي';

  @override
  String get insights_monthlyObligation => 'الالتزام الشهري';

  @override
  String get loans_principal => 'أصل القرض';

  @override
  String get loans_interestRate => 'معدل الفائدة';

  @override
  String get loans_duration => 'المدة';

  @override
  String get loans_transferTo => 'تحويل مبلغ القرض إلى';

  @override
  String get loans_payFrom => 'دفع الأقساط من';

  @override
  String loans_dueDayTime(int day, String time) {
    return 'الاستحقاق: يوم $day الساعة $time';
  }

  @override
  String more_activeCount(int count) {
    return '$count نشط';
  }

  @override
  String more_toolsSubtitle(int count) {
    return '$count أدوات مالية وتفضيلات';
  }

  @override
  String get more_totalWealthCaps => 'إجمالي الثروة';

  @override
  String get more_liveNetWorthSub => 'صافي الثروة المباشر عبر جميع الأصول';

  @override
  String more_assetsAmount(String amount) {
    return 'الأصول: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'الالتزامات: $amount';
  }

  @override
  String get netWorth_debtFree => 'خالٍ من الديون';

  @override
  String get netWorth_showLess => 'عرض أقل';

  @override
  String netWorth_showAll(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get netWorth_zeroLiabilities =>
      'لا توجد التزامات مسجلة! إجمالي الديون 0.00.';

  @override
  String get netWorth_lentDebts => 'الديون';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'الأصول: $assets · الحسابات: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'الاسم مطلوب';

  @override
  String get onboarding_popularCurrencies => 'العملات الشائعة';

  @override
  String get onboarding_debitCardNextStep =>
      'يمكنك إضافة بطاقة خصم لهذا الحساب في الخطوة التالية';

  @override
  String get onboarding_addDebitCardTitle => 'إضافة بطاقة خصم';

  @override
  String get onboarding_addDebitCardDesc =>
      'اربط بطاقة خصم بحسابك البنكي الجديد لتتبع المصروفات بسهولة.';

  @override
  String get onboarding_cardName => 'اسم البطاقة';

  @override
  String get onboarding_cardholderName => 'اسم حامل البطاقة';

  @override
  String get onboarding_last4Digits => 'آخر 4 أرقام';

  @override
  String get onboarding_cardColor => 'لون البطاقة';

  @override
  String wrapped_zeroSpendOfDays(int total) {
    return 'من أصل $total يوم بدون إنفاق';
  }

  @override
  String get wrapped_savingsRateLabel => 'معدل الادخار';

  @override
  String get wrapped_topCategoryLabel => 'أعلى فئة';

  @override
  String get wrapped_zeroSpendDaysLabel => 'أيام بلا إنفاق';

  @override
  String get wrapped_footerTag => '★ إدارة مالية خاصة ودون اتصال ★';

  @override
  String get yearly_tapToExpand => 'اضغط للتوسيع';

  @override
  String get yearly_noDataBadge => 'لا توجد بيانات';

  @override
  String get export_formatHeader => 'صيغة التصدير';

  @override
  String export_pdfPeriod(String range) {
    return 'الفترة: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'العملة: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'تاريخ الإنشاء: $date';
  }

  @override
  String export_pdfPageOf(int page, int total) {
    return 'صفحة $page من $total';
  }

  @override
  String get export_pdfTotalAssets => 'إجمالي الأصول';

  @override
  String get export_pdfTotalLiabilities => 'إجمالي الالتزامات';

  @override
  String get export_pdfCurrentNetWorth => 'صافي الثروة الحالي';

  @override
  String get export_pdfCategory => 'الفئة';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% من إجمالي المصروفات';

  @override
  String get backup_encryptedTitle => 'نسخة احتياطية مشفرة';

  @override
  String get backup_encryptedPrompt =>
      'أدخل كلمة المرور المستخدمة لتشفير ملف النسخة الاحتياطية:';

  @override
  String get backup_password => 'كلمة المرور';

  @override
  String get backup_confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get backup_decryptContinue => 'فك التشفير والمتابعة';

  @override
  String get backup_chooseRestoreMode => 'اختر وضع الاستعادة';

  @override
  String get backup_chooseRestoreModeDesc =>
      'اختر ما إذا كنت تريد استعادة النسخة الاحتياطية بالكامل أو بيانات مالية محددة فقط.';

  @override
  String get backup_selectiveRestore => 'استعادة انتقائية';

  @override
  String get backup_selectiveRestoreDesc =>
      'اختر عناصر محددة دون مسح بياناتك أو إعداداتك الأخرى.';

  @override
  String get backup_fullRestore => 'استعادة كاملة';

  @override
  String get backup_fullRestoreDesc =>
      'يستبدل جميع جداول قاعدة البيانات والإعدادات الحالية بالكامل.';

  @override
  String get backup_selectiveBackup => 'نسخ احتياطي انتقائي';

  @override
  String get backup_selectiveBackupBtn => 'نسخ احتياطي انتقائي...';

  @override
  String get backup_selectiveBackupDesc =>
      'اختر البيانات المالية التي تريد تصديرها إلى أرشيف نسخة احتياطية.';

  @override
  String get backup_selectedRestoredSuccess =>
      'تمت استعادة البيانات المحددة بنجاح!';

  @override
  String get backup_savingsGoals => 'أهداف الادخار';

  @override
  String get backup_savingsContributions => 'مساهمات الادخار';

  @override
  String get backup_encryptionDisabled => 'تم تعطيل تشفير النسخ الاحتياطي';

  @override
  String get backup_encryptionEnabled => 'تم تفعيل تشفير النسخ الاحتياطي';

  @override
  String backup_encryptionFailed(String error) {
    return 'فشل تفعيل التشفير: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'تشفير النسخ التلقائي';

  @override
  String get backup_encryptAutoDesc =>
      'احمِ نسخك الاحتياطية التلقائية بتشفير AES-GCM-256. إذا نسيت كلمة المرور، لا يمكن استعادة النسخ.';

  @override
  String get backup_passwordEmpty => 'لا يمكن أن تكون كلمة المرور فارغة';

  @override
  String get backup_passwordsMismatch => 'كلمات المرور غير متطابقة';

  @override
  String get backup_setPassword => 'تعيين كلمة المرور';

  @override
  String backup_autoCreated(String file) {
    return 'تم إنشاء نسخة تلقائية: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'فشل النسخ التلقائي: $error';
  }

  @override
  String get backup_nightlySchedule =>
      'ليلياً حوالي 2:00 صباحاً إلى المجلد المختار';

  @override
  String get backup_noFolderSelected => 'لم يتم اختيار مجلد';

  @override
  String get backup_keepCopies => 'الاحتفاظ بنسخ:';

  @override
  String get backup_encryptAes => 'تشفير النسخة (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'فشل: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'آخر نسخة: $date ($kb ك.ب)';
  }

  @override
  String get backup_backingUp => 'جاري النسخ...';

  @override
  String get backup_backUpNow => 'نسخ احتياطي الآن';

  @override
  String get backup_androidIdleNote =>
      'يعمل حوالي 2:00 صباحاً. قد يؤخره النظام أثناء خمول الهاتف.';

  @override
  String get backup_selectAll => 'تحديد الكل';

  @override
  String get backup_deselectAll => 'إلغاء تحديد الكل';

  @override
  String get backup_selectiveSaved => 'تم حفظ النسخة الانتقائية بنجاح!';

  @override
  String backup_exportFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String backup_exportSelected(int count) {
    return 'تصدير المحدد ($count)';
  }

  @override
  String backup_restoreSelected(int count) {
    return 'استعادة المحدد ($count)';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'سيتم استعادة العناصر المحددة فقط. ستبقى حساباتك ومعاملاتك وإعداداتك الأخرى دون تغيير.';

  @override
  String backup_countInBackup(int count) {
    return '$count في النسخة';
  }

  @override
  String get backup_entityTxSplitsPresets => 'المعاملات والتقسيمات والقوالب';

  @override
  String get backup_entityRecurringHistory => 'المدفوعات المتكررة والسجل';

  @override
  String get backup_entityLoansPayments => 'القروض والمدفوعات';

  @override
  String get backup_entityLentContacts => 'الديون وجهات الاتصال';

  @override
  String get backup_entityAssetsValuables => 'الأصول والممتلكات';

  @override
  String get backup_entityWishlistGoals => 'قائمة الأمنيات وأهداف الادخار';

  @override
  String get common_perDay => '/ يوم';

  @override
  String common_daysShort(int count) {
    return '$count يوم';
  }

  @override
  String get common_splitCaps => 'مقسم';

  @override
  String budget_deletedCategory(String name) {
    return 'تم حذف $name';
  }

  @override
  String get loans_paymentDeleted => 'تم حذف الدفعة';

  @override
  String certificates_collectionDayLabel(String frequency, int day) {
    return '$frequency (يوم $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount في $date$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'سداد فاتورة البطاقة الائتمانية — $name';
  }

  @override
  String get onboarding_defaultBankName => 'البنك الرئيسي';

  @override
  String get onboarding_defaultCardholder => 'عضو EXPENSY';

  @override
  String get onboarding_defaultUser => 'المستخدم';

  @override
  String get export_excelSheetName => 'المعاملات';

  @override
  String get export_headerDate => 'التاريخ';

  @override
  String get export_headerDescription => 'الوصف';

  @override
  String get export_headerType => 'النوع';

  @override
  String get export_headerAmount => 'المبلغ';

  @override
  String get export_headerCurrency => 'العملة';

  @override
  String get export_headerAccount => 'الحساب';

  @override
  String get export_headerCategory => 'الفئة';

  @override
  String get export_headerSubcategory => 'الفئة الفرعية';

  @override
  String get export_headerNote => 'ملاحظة';

  @override
  String get cat_food_exp => 'الطعام والمطاعم';

  @override
  String get cat_transport => 'المواصلات';

  @override
  String get cat_shopping => 'التسوق';

  @override
  String get cat_bills => 'الفواتير والخدمات';

  @override
  String get cat_health => 'الصحة';

  @override
  String get cat_entertainment => 'الترفيه';

  @override
  String get cat_education => 'التعليم';

  @override
  String get cat_personal => 'العناية الشخصية';

  @override
  String get cat_salary => 'الراتب';

  @override
  String get cat_freelance => 'العمل الحر';

  @override
  String get cat_investments => 'الاستثمارات';

  @override
  String get cat_gifts => 'الهدايا';

  @override
  String get cat_other_inc => 'دخل آخر';

  @override
  String get cat_other_exp => 'مصروفات أخرى';

  @override
  String get cat_sys_transfer => 'تحويل';

  @override
  String get cat_sys_investment => 'استثمار';

  @override
  String get sub_groceries => 'البقالة';

  @override
  String get sub_restaurants => 'المطاعم';

  @override
  String get sub_delivery => 'التوصيل';

  @override
  String get sub_coffee_tea => 'القهوة والشاي';

  @override
  String get sub_fuel => 'الوقود';

  @override
  String get sub_public_transit => 'المواصلات العامة';

  @override
  String get sub_taxi_ride => 'التاكسي والرحلات';

  @override
  String get sub_maintenance => 'الصيانة';

  @override
  String get sub_parking_tolls => 'المواقف والرسوم';

  @override
  String get sub_clothing => 'الملابس';

  @override
  String get sub_electronics => 'الإلكترونيات';

  @override
  String get sub_home_furniture => 'المنزل والأثاث';

  @override
  String get sub_gifts => 'الهدايا';

  @override
  String get sub_electricity => 'الكهرباء';

  @override
  String get sub_internet => 'الإنترنت';

  @override
  String get sub_water => 'المياه';

  @override
  String get sub_phone => 'الهاتف';

  @override
  String get sub_medicine => 'الأدوية';

  @override
  String get sub_doctor => 'الطبيب';

  @override
  String get sub_movies => 'الأفلام';

  @override
  String get sub_games => 'الألعاب';

  @override
  String get sub_subscriptions => 'الاشتراكات';

  @override
  String get notif_overBudgetTitle => '🚨 تجاوز الميزانية';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — تجاوزت حد $period بمقدار $amount';
  }

  @override
  String get notif_goalReachedTitle => '🎉 تم تحقيق الهدف';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'لقد حققت هدفك البالغ $amount لـ $name!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 استحقاق عائد شهادة';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 عائد شهادة قادم';

  @override
  String notif_certPayoutBody(String name) {
    return 'عائد الفائدة لـ $name مستحق اليوم.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'عائد الفائدة لـ $name مستحق خلال يومين.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 الفاتورة مستحقة اليوم';

  @override
  String get notif_creditBillDueSoonTitle => '💳 الفاتورة مستحقة قريباً';

  @override
  String get notif_dailyReminderTitle => '📝 تذكير يومي';

  @override
  String get notif_dailyReminderBody => 'لا تنسَ تسجيل مصروفات اليوم.';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji مستحق: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 قسط قرض مستحق';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'قسط $name مستحق اليوم.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'فشل النسخ الاحتياطي التلقائي';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'تعذر على Expensy إنشاء النسخة الاحتياطية المجدولة: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'تحويل بمبلغ $amount مستحق';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'دخل بمبلغ $amount مستحق';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'دفعة بمبلغ $amount مستحقة';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'فاتورة $name مستحقة اليوم.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'فاتورة $name مستحقة خلال يومين.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return 'مبلغ $amount الذي أقرضته لـ $name مستحق اليوم';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return 'مبلغ $amount الذي اقترضته من $name مستحق اليوم';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'تحويل بقيمة $amount مستحق خلال يومين';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return 'دخل بقيمة $amount متوقع خلال يومين';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return 'دفعة بقيمة $amount مستحقة خلال يومين';
  }

  @override
  String get currency_USD => 'دولار أمريكي';

  @override
  String get currency_EUR => 'يورو';

  @override
  String get currency_GBP => 'جنيه إسترليني';

  @override
  String get currency_BRL => 'ريال برازيلي';

  @override
  String get currency_PEN => 'سول بيروفي';

  @override
  String get currency_MXN => 'بيزو مكسيكي';

  @override
  String get currency_COP => 'بيزو كولومبي';

  @override
  String get currency_CLP => 'بيزو تشيلي';

  @override
  String get currency_ARS => 'بيزو أرجنتيني';

  @override
  String get currency_CAD => 'دولار كندي';

  @override
  String get currency_AUD => 'دولار أسترالي';

  @override
  String get currency_EGP => 'جنيه مصري';

  @override
  String get currency_SAR => 'ريال سعودي';

  @override
  String get currency_AED => 'درهم إماراتي';

  @override
  String get currency_KWD => 'دينار كويتي';

  @override
  String get currency_QAR => 'ريال قطري';

  @override
  String get currency_BHD => 'دينار بحريني';

  @override
  String get currency_OMR => 'ريال عماني';

  @override
  String get currency_JOD => 'دينار أردني';

  @override
  String get currency_MAD => 'درهم مغربي';

  @override
  String get currency_TND => 'دينار تونسي';

  @override
  String get currency_LYD => 'دينار ليبي';

  @override
  String get currency_DZD => 'دينار جزائري';

  @override
  String get currency_SDG => 'جنيه سوداني';

  @override
  String get currency_NGN => 'نايرا نيجيرية';

  @override
  String get currency_GHS => 'سيدي غاني';

  @override
  String get currency_KES => 'شلن كيني';

  @override
  String get currency_ZAR => 'راند جنوب أفريقي';

  @override
  String get currency_ETB => 'بير إثيوبي';

  @override
  String get currency_TZS => 'شلن تنزاني';

  @override
  String get currency_UGX => 'شلن أوغندي';

  @override
  String get currency_RWF => 'فرنك رواندي';

  @override
  String get currency_XOF => 'فرنك غرب أفريقي';

  @override
  String get currency_XAF => 'فرنك وسط أفريقي';

  @override
  String get currency_MZN => 'متكال موزمبيقي';

  @override
  String get currency_ZMW => 'كواتشا زامبية';

  @override
  String get currency_JPY => 'ين ياباني';

  @override
  String get currency_CNY => 'يوان صيني';

  @override
  String get currency_INR => 'روبية هندية';

  @override
  String get currency_KRW => 'وون كوري جنوبي';

  @override
  String get currency_IDR => 'روبية إندونيسية';

  @override
  String get currency_MYR => 'رينغيت ماليزي';

  @override
  String get currency_SGD => 'دولار سنغافوري';

  @override
  String get currency_THB => 'بات تايلاندي';

  @override
  String get currency_VND => 'دونغ فيتنامي';

  @override
  String get currency_PHP => 'بيزو فلبيني';

  @override
  String get currency_PKR => 'روبية باكستانية';

  @override
  String get currency_BDT => 'تاكا بنغلاديشية';

  @override
  String get currency_LKR => 'روبية سريلانكية';

  @override
  String get currency_NPR => 'روبية نيبالية';

  @override
  String get currency_MMK => 'كيات ميانماري';

  @override
  String get currency_TWD => 'دولار تايواني';

  @override
  String get currency_HKD => 'دولار هونغ كونغ';

  @override
  String get currency_ILS => 'شيكل إسرائيلي';

  @override
  String get currency_TRY => 'ليرة تركية';

  @override
  String get currency_CHF => 'فرنك سويسري';

  @override
  String get currency_SEK => 'كرونة سويدية';

  @override
  String get currency_NOK => 'كرونة نرويجية';

  @override
  String get currency_DKK => 'كرونة دنماركية';

  @override
  String get currency_PLN => 'زلوتي بولندي';

  @override
  String get currency_CZK => 'كرونة تشيكية';

  @override
  String get currency_HUF => 'فورنت مجري';

  @override
  String get currency_RON => 'ليو روماني';

  @override
  String get currency_BGN => 'ليف بلغاري';

  @override
  String get currency_RUB => 'روبل روسي';

  @override
  String get currency_UAH => 'هريفنيا أوكرانية';

  @override
  String get currency_GEL => 'لاري جورجي';

  @override
  String get currency_AFN => 'أفغاني أفغاني';

  @override
  String get currency_ALL => 'ليك ألباني';

  @override
  String get currency_AMD => 'درام أرميني';

  @override
  String get currency_AOA => 'كوانزا أنغولي';

  @override
  String get currency_AWG => 'فلورين أروبي';

  @override
  String get currency_AZN => 'مانات أذربيجاني';

  @override
  String get currency_BAM => 'مارك البوسنة والهرسك القابل للتحويل';

  @override
  String get currency_BBD => 'دولار بربادوسي';

  @override
  String get currency_BIF => 'فرنك بوروندي';

  @override
  String get currency_BMD => 'دولار برمودي';

  @override
  String get currency_BND => 'دولار بروناي';

  @override
  String get currency_BOB => 'بوليفيانو بوليفي';

  @override
  String get currency_BSD => 'دولار باهامي';

  @override
  String get currency_BTN => 'نغولتروم بوتاني';

  @override
  String get currency_BWP => 'بولا بوتسواني';

  @override
  String get currency_BYN => 'روبل بيلاروسي';

  @override
  String get currency_BZD => 'دولار بليزي';

  @override
  String get currency_CDF => 'فرنك كونغولي';

  @override
  String get currency_CRC => 'كولون كوستاريكي';

  @override
  String get currency_CUP => 'بيزو كوبي';

  @override
  String get currency_CVE => 'إسكودو الرأس الأخضر';

  @override
  String get currency_DJF => 'فرنك جيبوتي';

  @override
  String get currency_DOP => 'بيزو دومينيكاني';

  @override
  String get currency_ERN => 'ناكفا إريتري';

  @override
  String get currency_FJD => 'دولار فيجي';

  @override
  String get currency_GIP => 'جنيه جبل طارق';

  @override
  String get currency_GMD => 'دالاسي غامبي';

  @override
  String get currency_GNF => 'فرنك غيني';

  @override
  String get currency_GTQ => 'كيتزال غواتيمالي';

  @override
  String get currency_GYD => 'دولار غياني';

  @override
  String get currency_HNL => 'ليمبيرا هندوراسي';

  @override
  String get currency_HTG => 'غورد هايتي';

  @override
  String get currency_IQD => 'دينار عراقي';

  @override
  String get currency_IRR => 'ريال إيراني';

  @override
  String get currency_ISK => 'كرونا آيسلندية';

  @override
  String get currency_JMD => 'دولار جامايكي';

  @override
  String get currency_KGS => 'سوم قيرغيزستاني';

  @override
  String get currency_KHR => 'ريال كمبودي';

  @override
  String get currency_KMF => 'فرنك قمري';

  @override
  String get currency_KYD => 'دولار جزر كايمان';

  @override
  String get currency_KZT => 'تنغي كازاخستاني';

  @override
  String get currency_LAK => 'كيب لاوسي';

  @override
  String get currency_LBP => 'ليرة لبنانية';

  @override
  String get currency_LRD => 'دولار ليبيري';

  @override
  String get currency_LSL => 'لوتي ليسوتو';

  @override
  String get currency_MDL => 'ليو مولدوفي';

  @override
  String get currency_MGA => 'أرياري مدغشقري';

  @override
  String get currency_MKD => 'دينار مقدوني';

  @override
  String get currency_MNT => 'توغريك منغولي';

  @override
  String get currency_MOP => 'باتاكا ماكاوي';

  @override
  String get currency_MRU => 'أوقية موريتانية';

  @override
  String get currency_MUR => 'روبية موريشيوسية';

  @override
  String get currency_MVR => 'روفية مالديفية';

  @override
  String get currency_MWK => 'كواشا ملاوية';

  @override
  String get currency_NAD => 'دولار ناميبي';

  @override
  String get currency_NIO => 'كوردوبا نيكاراغوي';

  @override
  String get currency_NZD => 'دولار نيوزيلندي';

  @override
  String get currency_PAB => 'بالبوا بنمي';

  @override
  String get currency_PGK => 'كينا بابوا غينيا الجديدة';

  @override
  String get currency_PYG => 'غواراني باراغواي';

  @override
  String get currency_RSD => 'دينار صربي';

  @override
  String get currency_SBD => 'دولار جزر سليمان';

  @override
  String get currency_SCR => 'روبية سيشيلية';

  @override
  String get currency_SHP => 'جنيه سانت هيلينا';

  @override
  String get currency_SLE => 'ليون سيراليوني';

  @override
  String get currency_SOS => 'شلن صومالي';

  @override
  String get currency_SRD => 'دولار سورينامي';

  @override
  String get currency_SSP => 'جنيه جنوب سوداني';

  @override
  String get currency_STN => 'دوبرا ساو تومي وبرينسيب';

  @override
  String get currency_SYP => 'ليرة سورية';

  @override
  String get currency_SZL => 'ليلانجيني سوازيلندي';

  @override
  String get currency_TJS => 'سوموني طاجيكستاني';

  @override
  String get currency_TMT => 'مانات تركمانستاني';

  @override
  String get currency_TOP => 'بانغا تونغي';

  @override
  String get currency_TTD => 'دولار ترينيداد وتوباغو';

  @override
  String get currency_UYU => 'بيزو أوروغواي';

  @override
  String get currency_UZS => 'سوم أوزبكستاني';

  @override
  String get currency_VES => 'بوليفار فنزويلي';

  @override
  String get currency_VUV => 'فاتو فانواتي';

  @override
  String get currency_WST => 'تالا ساموي';

  @override
  String get currency_XCD => 'دولار شرق الكاريبي';

  @override
  String get currency_XCG => 'غيلدر كاريبي';

  @override
  String get currency_XPF => 'فرنك سي إف بي';

  @override
  String get currency_YER => 'ريال يمني';

  @override
  String get currency_ZWG => 'ذهب زيمبابوي';

  @override
  String get seed_violet => 'بنفسجي';

  @override
  String get seed_blue => 'أزرق';

  @override
  String get seed_green => 'أخضر';

  @override
  String get seed_rose => 'وردي داكن';

  @override
  String get seed_amber => 'كهرماني';

  @override
  String get seed_teal => 'أزرق مخضر';

  @override
  String get seed_orange => 'برتقالي';

  @override
  String get seed_indigo => 'نيلي';

  @override
  String get seed_cyan => 'سماوي فاتح';

  @override
  String get seed_pink => 'وردي';

  @override
  String get seed_lime => 'ليموني';

  @override
  String get seed_deep_purple => 'أرجواني داكن';

  @override
  String get seed_crimson => 'قرمزي';

  @override
  String get seed_midnight => 'منتصف الليل';

  @override
  String get seed_forest => 'أخضر غابات';

  @override
  String get seed_mint => 'نعناعي';

  @override
  String get seed_olive => 'زيتوني';

  @override
  String get seed_sage => 'مريمية';

  @override
  String get seed_sky => 'أزرق سماوي';

  @override
  String get seed_navy => 'كحلي';

  @override
  String get seed_cobalt => 'كوبالت';

  @override
  String get seed_ocean => 'أزرق محيطي';

  @override
  String get seed_coral => 'مرجاني';

  @override
  String get seed_gold => 'ذهبي';

  @override
  String get seed_slate => 'رمادي أردوازي';

  @override
  String get seed_magenta => 'أرجواني فاقع';

  @override
  String get seed_turquoise => 'فيروزي';

  @override
  String get seed_brown => 'بني';

  @override
  String get seed_lavender => 'خزامى';

  @override
  String get catIcon_bank => 'بنك';

  @override
  String get catIcon_cash => 'نقد';

  @override
  String get catIcon_card => 'بطاقة';

  @override
  String get catIcon_savings => 'مدخرات';

  @override
  String get catIcon_investment => 'استثمار';

  @override
  String get catIcon_exchange => 'صرف';

  @override
  String get catIcon_wallet => 'محفظة';

  @override
  String get catIcon_money => 'مال';

  @override
  String get catIcon_receipt => 'إيصال';

  @override
  String get catIcon_bill => 'فاتورة';

  @override
  String get catIcon_dollar => 'دولار';

  @override
  String get catIcon_gift => 'هدية';

  @override
  String get catIcon_food => 'طعام';

  @override
  String get catIcon_coffee => 'قهوة';

  @override
  String get catIcon_fastFood => 'وجبات سريعة';

  @override
  String get catIcon_grocery => 'بقالة';

  @override
  String get catIcon_home => 'منزل';

  @override
  String get catIcon_house => 'بيت';

  @override
  String get catIcon_electricity => 'كهرباء';

  @override
  String get catIcon_water => 'مياه';

  @override
  String get catIcon_internet => 'إنترنت';

  @override
  String get catIcon_gas => 'غاز';

  @override
  String get catIcon_car => 'سيارة';

  @override
  String get catIcon_bus => 'حافلة';

  @override
  String get catIcon_flight => 'طيران';

  @override
  String get catIcon_taxi => 'تاكسي';

  @override
  String get catIcon_bike => 'دراجة';

  @override
  String get catIcon_train => 'قطار';

  @override
  String get catIcon_shopping => 'تسوق';

  @override
  String get catIcon_cart => 'عربة تسوق';

  @override
  String get catIcon_clothes => 'ملابس';

  @override
  String get catIcon_electronics => 'إلكترونيات';

  @override
  String get catIcon_health => 'صحة';

  @override
  String get catIcon_medical => 'طبي';

  @override
  String get catIcon_hospital => 'مستشفى';

  @override
  String get catIcon_gym => 'نادي رياضي';

  @override
  String get catIcon_spa => 'سبا';

  @override
  String get catIcon_movie => 'سينما';

  @override
  String get catIcon_gaming => 'ألعاب';

  @override
  String get catIcon_music => 'موسيقى';

  @override
  String get catIcon_book => 'كتاب';

  @override
  String get catIcon_school => 'مدرسة';

  @override
  String get catIcon_sports => 'رياضة';

  @override
  String get catIcon_travel => 'سفر';

  @override
  String get catIcon_work => 'عمل';

  @override
  String get catIcon_business => 'أعمال';

  @override
  String get catIcon_laptop => 'حاسوب محمول';

  @override
  String get catIcon_people => 'أشخاص';

  @override
  String get catIcon_handshake => 'صفقة';

  @override
  String get catIcon_label => 'وسم';

  @override
  String get catIcon_star => 'نجمة';

  @override
  String get catIcon_trophy => 'كأس';

  @override
  String get catIcon_category => 'فئة';

  @override
  String get catIcon_pets => 'حيوانات أليفة';

  @override
  String get catIcon_child => 'طفل';

  @override
  String get catIcon_phone => 'هاتف';

  @override
  String get catIcon_subscription => 'اشتراك';

  @override
  String get catIcon_insurance => 'تأمين';

  @override
  String get catIcon_tax => 'ضريبة';

  @override
  String get catIcon_rent => 'إيجار';

  @override
  String get catIcon_salary => 'راتب';

  @override
  String get catIcon_charity => 'صدقة';

  @override
  String get catIcon_laundry => 'غسيل';

  @override
  String get catIcon_parking => 'مواقف';

  @override
  String get catIcon_ev => 'سيارة كهربائية';

  @override
  String get catIcon_repairs => 'إصلاحات';

  @override
  String get catIcon_salon => 'صالون';

  @override
  String get catIcon_bakery => 'مخبز';

  @override
  String get catIcon_drinks => 'مشروبات';

  @override
  String get catIcon_pharmacy => 'صيدلية';

  @override
  String get catIcon_dentist => 'طبيب أسنان';

  @override
  String get catIcon_streaming => 'بث';

  @override
  String get catIcon_camera => 'كاميرا';

  @override
  String get catIcon_cloud => 'سحابة';

  @override
  String get catIcon_shipping => 'شحن';

  @override
  String get catIcon_cleaning => 'تنظيف';

  @override
  String get catIcon_garden => 'حديقة';

  @override
  String get catIcon_furniture => 'أثاث';

  @override
  String get catIcon_hotel => 'فندق';

  @override
  String get catIcon_beach => 'شاطئ';

  @override
  String get catIcon_security => 'أمان';

  @override
  String get catIcon_certificate => 'شهادة';

  @override
  String get catIcon_hobby => 'هواية';

  @override
  String get catIcon_news => 'أخبار';

  @override
  String get catIcon_family => 'عائلة';

  @override
  String get catIcon_emergency => 'طوارئ';

  @override
  String get catIcon_refund => 'استرداد';

  @override
  String get notifChannel_recurring_name => 'تذكيرات المدفوعات المتكررة';

  @override
  String get notifChannel_recurring_desc =>
      'تذكيرات للفواتير والمصروفات المتكررة';

  @override
  String get notifChannel_lended_name => 'تذكيرات الإقراض والاقتراض';

  @override
  String get notifChannel_lended_desc =>
      'تذكيرات بمواعيد استحقاق المبالغ المقرضة والمقترضة';

  @override
  String get notifChannel_budget_name => 'تنبيهات الميزانية والأهداف';

  @override
  String get notifChannel_budget_desc =>
      'تنبيهات فورية عند تجاوز الميزانية أو اكتمال الأهداف.';

  @override
  String get notifChannel_daily_name => 'تذكير المعاملات اليومي';

  @override
  String get notifChannel_daily_desc => 'تذكير مسائي لتسجيل مصروفاتك اليومية.';

  @override
  String get notifChannel_loans_name => 'تذكيرات أقساط القروض';

  @override
  String get notifChannel_loans_desc => 'تذكيرات عند استحقاق قسط قرض';

  @override
  String get notifChannel_credit_name => 'تذكيرات بطاقات الائتمان';

  @override
  String get notifChannel_credit_desc => 'تذكيرات لدفع مستحقات بطاقات الائتمان';

  @override
  String get notifChannel_certificates_name => 'تذكيرات الودائع والشهادات';

  @override
  String get notifChannel_certificates_desc =>
      'تذكيرات عند استحقاق عائد شهادة أو وديعة';

  @override
  String get notifChannel_invoices_name => 'تذكيرات الضمان';

  @override
  String get notifChannel_invoices_desc => 'تذكيرات قبل انتهاء ضمان المشتريات';

  @override
  String get notifChannel_backup_name => 'تنبيهات النسخ الاحتياطي التلقائي';

  @override
  String get notifChannel_backup_desc =>
      'إشعارات حالة النسخ الاحتياطي التلقائي وتنبيهات الأخطاء';

  @override
  String notif_budgetWarningTitle(int percent) {
    return 'تحذير الميزانية: تم استخدام $percent%';
  }

  @override
  String notif_budgetWarningBody(
      int percent, String period, String category, String remaining) {
    return 'لقد استخدمت $percent% من ميزانية $category ($period) والمتبقي $remaining.';
  }

  @override
  String notif_warrantyExpiresTodayTitle(String title) {
    return 'ينتهي الضمان اليوم: $title';
  }

  @override
  String notif_warrantyExpiresTodayVendorBody(String vendor) {
    return 'ينتهي ضمانك من $vendor اليوم.';
  }

  @override
  String get notif_warrantyExpiresTodayBody => 'تنتهي فترة الضمان اليوم.';

  @override
  String notif_warrantyExpiringSoonTitle(String title) {
    return 'الضمان ينتهي قريبًا: $title';
  }

  @override
  String notif_warrantyExpiringSoonBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متبقٍ على انتهاء الضمان.',
      many: '$count يومًا متبقيًا على انتهاء الضمان.',
      few: '$count أيام متبقية على انتهاء الضمان.',
      two: 'يومان متبقيان على انتهاء الضمان.',
      one: 'يوم واحد متبقٍ على انتهاء الضمان.',
    );
    return '$_temp0';
  }

  @override
  String get common_clear => 'مسح';

  @override
  String get common_delete => 'حذف';

  @override
  String get common_share => 'مشاركة';

  @override
  String common_karatUnit(int karat) {
    return 'عيار $karat';
  }

  @override
  String common_gramUnit(String grams) {
    return '$grams جم';
  }

  @override
  String common_goldSpec(int karat, String grams) {
    return 'عيار $karat · $grams جم';
  }

  @override
  String get common_paused => 'متوقف مؤقتًا';

  @override
  String get common_pausedCaps => 'متوقف مؤقتًا';

  @override
  String get common_completedCaps => 'مكتمل';

  @override
  String get common_pause => 'إيقاف مؤقت';

  @override
  String get common_resume => 'استئناف';

  @override
  String get common_sort => 'ترتيب';

  @override
  String get keypad_showTooltip => 'إظهار لوحة المفاتيح';

  @override
  String get keypad_hideTooltip => 'إخفاء لوحة المفاتيح';

  @override
  String get settings_securityAppLock => 'الأمان وقفل التطبيق';

  @override
  String get settings_appLockTitle => 'قفل التطبيق (PIN / البصمة)';

  @override
  String get settings_appLockProtectedSub => 'محمي برمز PIN';

  @override
  String get settings_appLockProtectedBiometricSub => 'محمي برمز PIN والبصمة';

  @override
  String get settings_appLockDisabledSub => 'طلب المصادقة عند فتح Expensy';

  @override
  String get settings_pinSaveFailed => 'تعذر حفظ رمز PIN. استخدم 4–6 أرقام.';

  @override
  String get settings_changePin => 'تغيير رمز PIN';

  @override
  String get settings_pinUpdated => 'تم تحديث رمز PIN.';

  @override
  String get settings_biometricUnlock => 'فتح بالبصمة';

  @override
  String get settings_hideInRecentApps => 'إخفاء في التطبيقات الأخيرة';

  @override
  String get settings_hideInRecentAppsSub =>
      'إخفاء معاينة الشاشة في مبدّل التطبيقات';

  @override
  String get settings_autoLockTimeout => 'مهلة القفل التلقائي';

  @override
  String get settings_timeoutImmediately => 'فورًا';

  @override
  String get settings_timeout1Min => 'دقيقة واحدة';

  @override
  String get settings_timeout5Min => '5 دقائق';

  @override
  String get settings_timeout15Min => '15 دقيقة';

  @override
  String get settings_compactLists => 'كثافة قائمة مضغوطة';

  @override
  String get settings_compactListsSub =>
      'صفوف أضيق في المعاملات والمدفوعات المتكررة';

  @override
  String get settings_smartCategorySuggestions => 'اقتراحات الفئات الذكية';

  @override
  String get settings_smartCategorySuggestionsSub =>
      'اقتراح الفئة السابقة عند كتابة الوصف';

  @override
  String get settings_displayFinancialCycle => 'العرض والدورة المالية';

  @override
  String get settings_monthlyCycleStartDay => 'يوم بداية الدورة الشهرية';

  @override
  String settings_monthlyCycleStartDaySub(int day) {
    return 'مواءمة الميزانيات مع يوم الراتب (يوم $day)';
  }

  @override
  String settings_dayNumber(int day) {
    return 'اليوم $day';
  }

  @override
  String get settings_numberFormatting => 'تنسيق الأرقام';

  @override
  String get settings_compactFormatExample => '1.3K';

  @override
  String get settings_defaultStartTab => 'التبويب الافتراضي عند البدء';

  @override
  String get settings_budgetAlertThreshold => 'حد تنبيه الميزانية';

  @override
  String get settings_rateSyncPolicy => 'سياسة مزامنة أسعار الصرف';

  @override
  String get settings_rateSyncAppOpen => 'عند فتح التطبيق';

  @override
  String get settings_rateSyncWifiOnly => 'عبر Wi-Fi فقط';

  @override
  String get settings_rateSyncManual => 'يدوي';

  @override
  String get settings_reminderControls => 'إعدادات التذكيرات';

  @override
  String get settings_recurringBills => 'الفواتير المتكررة';

  @override
  String get settings_creditCardDueDates => 'مواعيد استحقاق البطاقات';

  @override
  String get settings_loanInstallments => 'أقساط القروض';

  @override
  String get settings_certificatePayouts => 'عوائد الشهادات';

  @override
  String get settings_lentBorrowedDues => 'مستحقات الإقراض والاقتراض';

  @override
  String get settings_invoiceWarranties => 'ضمانات الفواتير';

  @override
  String get settings_dangerZone => 'منطقة الخطر';

  @override
  String get settings_resetAllData => 'إعادة تعيين جميع البيانات';

  @override
  String get settings_resetAllDataSub =>
      'يمسح جميع السجلات وصور الفواتير (يحفظ نسخة احتياطية محلية أولاً)';

  @override
  String get settings_resetAllDataConfirmTitle => 'إعادة تعيين جميع البيانات؟';

  @override
  String get settings_resetAllDataConfirmBody =>
      'سيؤدي هذا إلى مسح جميع الحسابات والمعاملات والميزانيات والقروض والشهادات وسجلات الإقراض والفواتير والإعدادات نهائيًا. سيتم إنشاء لقطة أمان محلية قبل الإعادة.';

  @override
  String get settings_resetEverything => 'إعادة تعيين الكل';

  @override
  String get settings_confirmFactoryReset => 'تأكيد إعادة ضبط المصنع';

  @override
  String get settings_confirmFactoryResetSub =>
      'قم بالمصادقة لمسح جميع بيانات Expensy';

  @override
  String get settings_allDataReset => 'تمت إعادة تعيين جميع البيانات.';

  @override
  String get settings_enterPinToConfirm => 'أدخل رمز PIN';

  @override
  String get settings_enterPinHint => 'أكد برمز PIN الخاص بك';

  @override
  String settings_pinCooldown(int seconds) {
    return 'محاولات كثيرة جدًا. انتظر $seconds ث.';
  }

  @override
  String get settings_incorrectPin => 'رمز PIN غير صحيح';

  @override
  String get settings_verify => 'تحقق';

  @override
  String get appLock_unlockTitle => 'فتح قفل Expensy';

  @override
  String get appLock_biometricSubtitle => 'استخدم البصمة للوصول إلى أموالك';

  @override
  String get appLock_authContinue => 'قم بالمصادقة للمتابعة';

  @override
  String get appLock_usePin => 'استخدام رمز PIN';

  @override
  String get auth_revealBalancesTitle => 'إظهار الأرصدة';

  @override
  String get auth_revealBalancesSub =>
      'قم بالمصادقة لإظهار المبالغ المالية المخفية';

  @override
  String get appLock_useBiometrics => 'استخدام البصمة';

  @override
  String get appLock_lockedTitle => 'تطبيق Expensy مقفل';

  @override
  String appLock_tooManyAttempts(int seconds) {
    return 'محاولات كثيرة جدًا. حاول مجددًا خلال $seconds ث';
  }

  @override
  String appLock_incorrectPinAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'رمز PIN غير صحيح ($count محاولة فاشلة)',
      many: 'رمز PIN غير صحيح ($count محاولة فاشلة)',
      few: 'رمز PIN غير صحيح ($count محاولات فاشلة)',
      two: 'رمز PIN غير صحيح (محاولتان فاشلتان)',
      one: 'رمز PIN غير صحيح (محاولة فاشلة واحدة)',
    );
    return '$_temp0';
  }

  @override
  String get appLock_enterPinToContinue => 'أدخل رمز PIN للمتابعة';

  @override
  String get appLock_submitPin => 'إرسال رمز PIN';

  @override
  String get appLock_deleteLastDigit => 'حذف آخر رقم';

  @override
  String get appLock_setPinTitle => 'تعيين رمز PIN لقفل التطبيق';

  @override
  String get appLock_newPinLabel => 'رمز PIN جديد (4–6 أرقام)';

  @override
  String get appLock_confirmPinLabel => 'تأكيد رمز PIN';

  @override
  String get appLock_pinLengthError => 'يجب أن يتكون رمز PIN من 4–6 أرقام';

  @override
  String get appLock_pinMismatchError => 'رمزا PIN غير متطابقين';

  @override
  String get appLock_savePin => 'حفظ رمز PIN';

  @override
  String get invoices_title => 'خزنة الفواتير';

  @override
  String get invoices_navLabel => 'الفواتير';

  @override
  String invoices_navSub(int count) {
    return '$count محفوظة';
  }

  @override
  String invoices_scanError(String error) {
    return 'تعذر مسح الفاتورة: $error';
  }

  @override
  String get invoices_scannerUnavailable =>
      'ماسح الكاميرا غير متاح. يمكنك الاستيراد من المعرض أو ملف PDF بدلاً من ذلك.';

  @override
  String get invoices_sortNewest => 'الأحدث أولاً';

  @override
  String get invoices_sortWarrantyAsc => 'الأقرب لانتهاء الضمان';

  @override
  String get invoices_sortAmountDesc => 'الأعلى مبلغًا';

  @override
  String get invoices_sortBy => 'ترتيب الفواتير';

  @override
  String get invoices_searchTooltip => 'بحث في الفواتير';

  @override
  String get invoices_closeSearchTooltip => 'إغلاق البحث';

  @override
  String get invoices_sortTooltip => 'ترتيب الفواتير';

  @override
  String get invoices_searchHint =>
      'ابحث بالعنوان أو المتجر أو الوسم أو الملاحظات…';

  @override
  String get invoices_clearSearchTooltip => 'مسح البحث';

  @override
  String get invoices_warranties => 'الضمانات';

  @override
  String get invoices_expiringSoon => 'تنتهي خلال ≤30 يوم';

  @override
  String get invoices_filterExpired => 'منتهية';

  @override
  String get invoices_emptyTitle => 'لا توجد فواتير محفوظة بعد';

  @override
  String get invoices_noMatches => 'لا توجد فواتير مطابقة';

  @override
  String get invoices_emptySub =>
      'اضغط + لمسح إيصال بالكاميرا أو استيراد صورة أو ملف PDF.';

  @override
  String get invoices_noMatchesSub =>
      'جرّب عنوانًا أو متجرًا أو وسمًا مختلفًا.';

  @override
  String get invoices_scanInvoice => 'مسح فاتورة';

  @override
  String get invoices_fromGallery => 'من المعرض';

  @override
  String get invoices_importPdf => 'استيراد PDF';

  @override
  String invoices_warrantyDaysLeft(int days) {
    return 'الضمان: متبقٍ $days يوم';
  }

  @override
  String get invoices_warrantyExpired => 'انتهى الضمان';

  @override
  String get invoices_editInvoice => 'تعديل الفاتورة';

  @override
  String get invoices_deleteInvoice => 'حذف الفاتورة';

  @override
  String get invoices_deleteConfirm => 'حذف هذه الفاتورة ونسختها الممسوحة؟';

  @override
  String get invoices_pdfDocument => 'مستند فاتورة PDF';

  @override
  String get invoices_pdfDocumentAttached => 'مستند PDF مرفق';

  @override
  String get invoices_pdfMissing => 'ملف PDF غير موجود على الجهاز';

  @override
  String get invoices_pdfOpenFailed => 'تعذر فتح فاتورة PDF.';

  @override
  String get invoices_openPrint => 'فتح / طباعة';

  @override
  String get invoices_pdfShareFailed => 'تعذر مشاركة فاتورة PDF.';

  @override
  String get invoices_vendor => 'المتجر / البائع';

  @override
  String get invoices_purchaseDate => 'تاريخ الشراء';

  @override
  String invoices_purchaseDateValue(String date) {
    return 'تاريخ الشراء: $date';
  }

  @override
  String get invoices_tag => 'وسم';

  @override
  String get invoices_warrantyStatus => 'حالة الضمان';

  @override
  String invoices_daysRemaining(int days) {
    return 'متبقٍ $days يوم';
  }

  @override
  String invoices_validUntil(String date) {
    return 'سارٍ حتى $date';
  }

  @override
  String get invoices_titleRequiredError => 'يرجى إدخال عنوان لهذه الفاتورة.';

  @override
  String get invoices_priceInvalidError => 'يرجى إدخال سعر صحيح غير سالب.';

  @override
  String invoices_saveFailed(String error) {
    return 'فشل حفظ الفاتورة: $error';
  }

  @override
  String get invoices_saveInvoice => 'حفظ الفاتورة';

  @override
  String get invoices_ocrAutoFilled =>
      'تمت التعبئة تلقائيًا عبر OCR دون إنترنت — يرجى المراجعة قبل الحفظ.';

  @override
  String get invoices_itemTitleLabel => 'عنوان المنتج / الفاتورة *';

  @override
  String get invoices_totalPriceLabel => 'السعر الإجمالي';

  @override
  String get invoices_warrantyHeader => 'الضمان';

  @override
  String get invoices_warranty6Months => '6 أشهر';

  @override
  String get invoices_warranty1Year => 'سنة واحدة';

  @override
  String get invoices_warranty2Years => 'سنتان';

  @override
  String get invoices_warranty3Years => '3 سنوات';

  @override
  String get invoices_warrantyReminderTitle => 'تذكير انتهاء الضمان';

  @override
  String invoices_warrantyReminderSub(String date) {
    return 'ينتهي $date (تنبيه قبل 7 أيام وفي اليوم نفسه)';
  }

  @override
  String get invoices_categoryTagLabel => 'وسم الفئة (اختياري)';

  @override
  String get invoices_categoryTagHint => 'إلكترونيات، أجهزة، سيارة...';

  @override
  String get invoices_notesSerialLabel => 'ملاحظات / الرقم التسلسلي';

  @override
  String get invoices_removePage => 'إزالة الصفحة';

  @override
  String get backup_csvNeedsRows => 'يحتاج ملف CSV إلى صف عناوين وصفوف بيانات.';

  @override
  String backup_csvImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count معاملة من CSV.',
      many: 'تم استيراد $count معاملة من CSV.',
      few: 'تم استيراد $count معاملات من CSV.',
      two: 'تم استيراد معاملتين من CSV.',
      one: 'تم استيراد معاملة واحدة من CSV.',
    );
    return '$_temp0';
  }

  @override
  String backup_csvReadFailed(String error) {
    return 'فشل قراءة CSV: $error';
  }

  @override
  String get backup_csvTemplateSaved => 'تم حفظ قالب CSV.';

  @override
  String backup_csvTemplateFailed(String error) {
    return 'فشل حفظ القالب: $error';
  }

  @override
  String get backup_lentRepayments => 'سدادات الإقراض';

  @override
  String get backup_invoicesVault => 'خزنة الفواتير';

  @override
  String get backup_encryptEnc => 'تشفير النسخة الاحتياطية (.enc)';

  @override
  String get backup_importGenericCsv => 'استيراد ملف CSV عام';

  @override
  String get backup_csvTemplateHeader => 'قالب CSV';

  @override
  String get backup_csvTemplateDesc =>
      'احفظ ملف CSV جاهزًا للتعبئة مع صفوف مثال لتسهيل الاستيراد.';

  @override
  String get backup_downloadCsvTemplate => 'تنزيل قالب CSV';

  @override
  String get backup_saveCsvTemplateTitle => 'حفظ قالب CSV';

  @override
  String get backup_mapperSkip => '— تخطي —';

  @override
  String backup_mapperColumn(int index) {
    return 'العمود $index';
  }

  @override
  String get backup_mapperTab => 'جدولة';

  @override
  String get backup_mapperTitle => 'مطابقة أعمدة CSV';

  @override
  String backup_mapperSubtitle(String fileName, int count, String delimiter) {
    return '$fileName · $count صفوف (الفاصل: \"$delimiter\")';
  }

  @override
  String get backup_mapperTypeLabel => 'النوع (دخل/مصروف)';

  @override
  String get backup_mapperRequiredError => 'يرجى تحديد عمودي التاريخ والمبلغ.';

  @override
  String backup_mapperImportFailed(String error) {
    return 'فشل الاستيراد: $error';
  }

  @override
  String backup_mapperImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استيراد $count صف',
      many: 'استيراد $count صفًا',
      few: 'استيراد $count صفوف',
      two: 'استيراد صفين',
      one: 'استيراد صف واحد',
    );
    return '$_temp0';
  }

  @override
  String get backup_zipEncodeFailed => 'فشل ترميز أرشيف النسخة الاحتياطية ZIP.';

  @override
  String get backup_zipMissingJson =>
      'أرشيف غير صالح: لم يتم العثور على backup.json داخل ملف ZIP.';

  @override
  String get backup_zipReadJsonFailed =>
      'أرشيف غير صالح: تعذر قراءة backup.json.';

  @override
  String get backup_encFileTooShort => 'الملف تالف أو قصير جدًا.';

  @override
  String get backup_encInvalidFormat =>
      'تنسيق نسخة احتياطية غير صالح أو غير معروف.';

  @override
  String get backup_encCorrupted => 'نسخة احتياطية مشفرة تالفة.';

  @override
  String get backup_encWrongPassword =>
      'كلمة مرور غير صحيحة أو ملف نسخة احتياطية تالف.';

  @override
  String backup_valNewerVersion(int version, int currentVersion) {
    return 'إصدار النسخة الاحتياطية $version أحدث من إصدار التطبيق الحالي ($currentVersion).';
  }

  @override
  String backup_valOrphanPayments(int count) {
    return 'تم العثور على $count سجلات سداد جزئي دون سجل إقراض/اقتراض رئيسي.';
  }

  @override
  String backup_valOrphanSplits(int count) {
    return 'تم العثور على $count تقسيمات معاملات دون معاملة رئيسية.';
  }

  @override
  String backup_valOrphanHistory(int count) {
    return 'تم العثور على $count سجلات سجل متكرر دون دفعة متكررة رئيسية.';
  }

  @override
  String backup_valMissingTxAccounts(int count) {
    return '$count معاملات تشير إلى حسابات غير موجودة في هذه النسخة الاحتياطية.';
  }

  @override
  String backup_valMissingRecAccounts(int count) {
    return '$count قواعد متكررة تشير إلى حسابات غير موجودة في هذه النسخة الاحتياطية.';
  }

  @override
  String backup_valMissingPresetAccounts(int count) {
    return '$count قوالب سريعة تشير إلى حسابات غير موجودة في هذه النسخة الاحتياطية.';
  }

  @override
  String backup_valOrphanSubcategories(int count) {
    return '$count فئات فرعية تشير إلى فئة رئيسية مفقودة وسيتم ترقيتها عند الاستعادة.';
  }

  @override
  String get export_asCsv => 'تصدير كـ CSV';

  @override
  String get export_formatCsv => 'قيم مفصولة بفواصل (.csv)';

  @override
  String get export_formatCsvOption => 'CSV';

  @override
  String get export_typeHeader => 'النوع';

  @override
  String get export_noTransactionsInRange =>
      'لا توجد معاملات في هذا النطاق الزمني';

  @override
  String get export_excelEncodeFailed => 'فشل ترميز ملف Excel';

  @override
  String get recurring_sortDueAsc => 'الاستحقاق القادم (الأقرب أولاً)';

  @override
  String get recurring_sortDueDesc => 'الاستحقاق القادم (الأبعد أولاً)';

  @override
  String get recurring_sortAmountDesc => 'المبلغ (الأعلى ← الأقل)';

  @override
  String get recurring_sortAmountAsc => 'المبلغ (الأقل ← الأعلى)';

  @override
  String get recurring_sortFrequency => 'التكرار (يومي ← سنوي)';

  @override
  String get recurring_sortNameAsc => 'الاسم (أ ← ي)';

  @override
  String get recurring_sortTitle => 'ترتيب المدفوعات المتكررة';

  @override
  String get recurring_payCustomAmount => 'دفع مبلغ مخصص';

  @override
  String recurring_amountWithCurrency(String currency) {
    return 'المبلغ ($currency)';
  }

  @override
  String get recurring_invalidPositiveAmount => 'أدخل مبلغًا موجبًا صحيحًا';

  @override
  String get recurring_payNow => 'ادفع الآن';

  @override
  String recurring_paidAmount(String amount) {
    return 'تم دفع $amount';
  }

  @override
  String get recurring_accountRequired => 'يرجى اختيار حساب.';

  @override
  String get recurring_frequencyMinError => 'يجب أن يكون التكرار 1 على الأقل.';

  @override
  String get recurring_categoryRequired => 'يرجى اختيار فئة.';

  @override
  String get recurring_skippedRestored => 'تمت استعادة الدفعة المتخطاة.';

  @override
  String get recurring_undoPaidTitle => 'التراجع عن الدفعة المدفوعة؟';

  @override
  String get recurring_undoPaidConfirm =>
      'يؤدي ذلك إلى حذف المعاملة المرتبطة (إن وجدت)، واستعادة رصيد الحساب، وإرجاع تاريخ الاستحقاق القادم.';

  @override
  String get recurring_paidRestored => 'تمت استعادة الدفعة المدفوعة.';

  @override
  String get installment_congratulations => 'تهانينا! 🎉';

  @override
  String installment_completedMessage(String name) {
    return 'لقد أكملت جميع أقساط \"$name\".';
  }

  @override
  String get installment_totalPaidCaps => 'إجمالي المدفوع';

  @override
  String get installment_paymentsCaps => 'الدفعات';

  @override
  String get installment_completedFooter =>
      'تمت إزالة هذا القسط من قائمتك المتكررة النشطة. تبقى جميع معاملاتك السابقة محفوظة بأمان في السجل.';

  @override
  String get installment_awesome => 'رائع!';

  @override
  String get transactions_sortTooltip => 'ترتيب المعاملات';

  @override
  String get transactions_sortTitle => 'ترتيب المعاملات';

  @override
  String get transactions_sortNewest => 'الأحدث أولاً';

  @override
  String get transactions_sortOldest => 'الأقدم أولاً';

  @override
  String get transactions_sortHighest => 'الأعلى مبلغًا';

  @override
  String get transactions_sortLowest => 'الأقل مبلغًا';

  @override
  String get transactions_presetAllTime => 'كل الوقت';

  @override
  String get transactions_presetThisMonth => 'هذا الشهر';

  @override
  String get transactions_presetLastMonth => 'الشهر الماضي';

  @override
  String get transactions_presetLast30 => 'آخر 30 يومًا';

  @override
  String get transactions_presetCustomRange => 'نطاق مخصص';

  @override
  String get transactions_certificateProtected =>
      'معاملات الشهادات محمية ولا يمكن حذفها من هنا.';

  @override
  String transactions_deletedSkippedCerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تخطي $count معاملة شهادة',
      many: 'تم تخطي $count معاملة شهادة',
      few: 'تم تخطي $count معاملات شهادات',
      two: 'تم تخطي معاملتي شهادة',
      one: 'تم تخطي معاملة شهادة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_duplicateAction => 'تكرار (تسجيل مجددًا)';

  @override
  String get add_transaction_saveAsPreset => 'حفظ كقالب سريع';

  @override
  String get add_transaction_makeRecurring => 'جعلها متكررة';

  @override
  String add_transaction_useSuggestedCategory(String category) {
    return 'استخدام $category';
  }

  @override
  String get home_showBalancesTooltip => 'إظهار الأرصدة';

  @override
  String get home_hideBalancesTooltip => 'إخفاء الأرصدة';

  @override
  String get more_backupNudgeNeverTitle => 'احفظ نسخة احتياطية لبياناتك';

  @override
  String get more_backupNudgeOldTitle =>
      'مرّ أكثر من 30 يومًا على آخر نسخة احتياطية';

  @override
  String get more_backupNudgeBody =>
      'بياناتك المالية موجودة على هذا الجهاز فقط. احفظ نسخة محلية لإبقائها آمنة.';

  @override
  String get more_dismiss => 'تجاهل';

  @override
  String get accounts_amountOwedToggle => 'المبلغ المستحق';

  @override
  String get accounts_overpaidToggle => 'رصيد فائض (+)';

  @override
  String get accounts_creditOverpaymentBalance => 'رصيد ائتمان / دفع فائض';

  @override
  String get accounts_creditOverpaymentHelper =>
      'يُحفظ كرصيد دائن موجب على هذه البطاقة.';

  @override
  String get budget_refundGoalTitle => 'استرداد الرصيد المدخر؟';

  @override
  String budget_refundGoalBody(String amount) {
    return 'لا يزال هذا الهدف يحتوي على $amount. اختر حسابًا لاسترداد الأموال إليه:';
  }

  @override
  String get budget_refundToAccount => 'استرداد إلى حساب';

  @override
  String get budget_discardFunds => 'تجاهل الأموال';

  @override
  String get budget_refundAndDelete => 'استرداد وحذف';

  @override
  String savings_exceedsBalance(String amount) {
    return 'يتجاوز الرصيد المدخر ($amount)';
  }

  @override
  String lended_paidAmountLabel(String amount) {
    return 'مدفوع $amount';
  }

  @override
  String lended_leftAmountLabel(String amount) {
    return 'متبقٍ $amount';
  }

  @override
  String lended_repaymentsHeader(int count) {
    return 'السدادات ($count)';
  }

  @override
  String get lended_deleteRepaymentTooltip => 'حذف السداد';

  @override
  String get lended_deleteRepaymentConfirm => 'حذف هذا السداد الجزئي؟';

  @override
  String get lended_repaymentDeleted => 'تم حذف السداد';

  @override
  String get lended_payPart => 'دفع جزء';

  @override
  String get lended_settleConfirm => 'تحديد هذا السجل كمسدّد بالكامل؟';

  @override
  String get lended_deleteRecordConfirm => 'حذف هذا السجل؟';

  @override
  String lended_amountBelowPaid(String amount) {
    return 'لا يمكن أن يكون أقل من المدفوع ($amount)';
  }

  @override
  String get lended_clearDueDateTooltip => 'مسح تاريخ الاستحقاق';

  @override
  String get lended_recordPartialPayment => 'تسجيل دفعة جزئية';

  @override
  String lended_remainingAmountLabel(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String lended_paymentAmountLabel(String currency) {
    return 'مبلغ الدفعة ($currency)';
  }

  @override
  String get lended_accountOptional => 'الحساب (اختياري)';

  @override
  String get lended_noAccountLinked => 'لا يوجد حساب مرتبط';

  @override
  String get lended_positiveAmountError => 'أدخل مبلغًا موجبًا';

  @override
  String lended_exceedsRemainingError(String amount) {
    return 'لا يمكن تجاوز المتبقي $amount';
  }

  @override
  String lended_paymentRecorded(String amount) {
    return 'تم تسجيل دفعة بمبلغ $amount';
  }

  @override
  String get lended_savePayment => 'حفظ الدفعة';

  @override
  String get loans_skippedEntry => 'تم التخطي';

  @override
  String loans_overpaymentWarning(String amount) {
    return 'المبلغ يتجاوز الرصيد المتبقي ($amount).';
  }

  @override
  String certificates_percentPerAnnum(String rate) {
    return '$rate% سنويًا';
  }

  @override
  String certificates_earlyRedeemBanner(String date) {
    return 'تستحق هذه الشهادة في $date. قد يترتب على الاسترداد المبكر غرامات بنكية أو فقدان العائد المتبقي.';
  }

  @override
  String certificates_earlyRedeemWarning(String date) {
    return 'تحذير: الاسترداد قبل تاريخ الاستحقاق ($date) قد يترتب عليه غرامات كسر الشهادة.';
  }

  @override
  String get wishlist_useLinkedGoalFunds => 'استخدام أموال الهدف المرتبط';

  @override
  String wishlist_useLinkedGoalFundsSub(String amount, String goalName) {
    return 'تجنب الخصم المزدوج ($amount مدخرة في $goalName)';
  }

  @override
  String wishlist_convertedPreview(String amount, String accountName) {
    return '≈ $amount من $accountName';
  }

  @override
  String wishlist_rateUnavailable(String fromCurrency, String toCurrency) {
    return 'سعر الصرف غير متاح لـ $fromCurrency ← $toCurrency';
  }

  @override
  String get assets_deleteConfirm => 'حذف هذا الأصل؟';

  @override
  String categories_usageSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة فرعية',
      many: '$count فئة فرعية',
      few: '$count فئات فرعية',
      two: 'فئتان فرعيتان',
      one: 'فئة فرعية واحدة',
    );
    return '$_temp0';
  }

  @override
  String categories_usageBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ميزانية',
      many: '$count ميزانية',
      few: '$count ميزانيات',
      two: 'ميزانيتان',
      one: 'ميزانية واحدة',
    );
    return '$_temp0';
  }

  @override
  String categories_usageRecurring(int count) {
    return '$count متكرر';
  }

  @override
  String categories_usagePresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قالب',
      many: '$count قالبًا',
      few: '$count قوالب',
      two: 'قالبان',
      one: 'قالب واحد',
    );
    return '$_temp0';
  }

  @override
  String categories_usageTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة',
      many: '$count معاملة',
      few: '$count معاملات',
      two: 'معاملتان',
      one: 'معاملة واحدة',
    );
    return '$_temp0';
  }

  @override
  String categories_usageSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقسيم',
      many: '$count تقسيمًا',
      few: '$count تقسيمات',
      two: 'تقسيمان',
      one: 'تقسيم واحد',
    );
    return '$_temp0';
  }

  @override
  String get categories_deleteConfirm => 'حذف هذه الفئة؟';

  @override
  String categories_deleteUsedConfirm(String details) {
    return 'مستخدمة في: $details. سيتم حذف ميزانيات هذه الفئة.';
  }

  @override
  String get categories_deleteSubConfirm => 'حذف هذه الفئة الفرعية؟';

  @override
  String categories_deleteSubUsedConfirm(String details) {
    return 'مستخدمة في: $details. سيتم حذف ميزانيات هذه الفئة الفرعية.';
  }

  @override
  String get onboarding_accountNameRequired =>
      'أدخل اسم الحساب أو اضغط تخطي حاليًا.';

  @override
  String creditCard_crossCurrencyDeduction(String amount, String accountName) {
    return 'سيتم خصم ≈ $amount من $accountName';
  }

  @override
  String get netWorth_range7D => '7 أيام';

  @override
  String get netWorth_range30D => '30 يومًا';

  @override
  String get netWorth_range90D => '90 يومًا';

  @override
  String get netWorth_range1Y => 'سنة';

  @override
  String get netWorth_rangeAll => 'الكل';

  @override
  String get calendar_certMaturity => 'استحقاق';

  @override
  String get calendar_certPayout => 'عائد';

  @override
  String get calendar_creditCardsDue => 'مستحقات البطاقات';

  @override
  String get wrapped_saveReceiptDialogTitle => 'حفظ إيصال الملخص';

  @override
  String get wrapped_receiptSaved => 'تم حفظ صورة الإيصال.';

  @override
  String wrapped_receiptSaveFailed(String error) {
    return 'فشل حفظ الإيصال: $error';
  }

  @override
  String get wrapped_saveReceiptPng => 'حفظ الإيصال كـ PNG';

  @override
  String get currency_converter_logExpense => 'تسجيل كمصروف';

  @override
  String get backup_createEncTitle => 'تشفير النسخة الاحتياطية';

  @override
  String get backup_createEncDesc =>
      'عيّن كلمة مرور لحماية أرشيف النسخة الاحتياطية بتشفير AES-GCM-256. إذا نسيتها فلن يمكن استعادة النسخة.';

  @override
  String get backup_createEncAction => 'تشفير وحفظ';

  @override
  String get backup_wrongPasswordRetry =>
      'كلمة المرور غير صحيحة. يرجى المحاولة مرة أخرى.';

  @override
  String get backup_mergeRestore => 'استعادة بالدمج';

  @override
  String get backup_mergeRestoreDesc =>
      'يضيف السجلات الجديدة من النسخة الاحتياطية مع الإبقاء على البيانات والأرصدة المحلية الحالية كما هي.';

  @override
  String backup_mergeRestoredSummary(int inserted, int skipped) {
    return 'اكتمل الدمج: تمت إضافة $inserted سجل جديد، وتخطي $skipped سجل موجود.';
  }

  @override
  String backup_missingPrereqWarning(String deps) {
    return 'مفقود في النسخة الاحتياطية: $deps. الاستعادة بدونه قد تترك سجلات غير مرتبطة.';
  }

  @override
  String get backup_emptyBackupMessage =>
      'لا تحتوي هذه النسخة الاحتياطية على أي سجلات قابلة للاستعادة.';

  @override
  String get backup_undoAvailableBanner =>
      'تم حفظ البيانات السابقة — يمكنك التراجع عن آخر استعادة.';

  @override
  String get backup_undoRestoreBtn => 'التراجع عن الاستعادة';

  @override
  String get backup_confirmDisableAutoTitle =>
      'إيقاف النسخ الاحتياطي التلقائي؟';

  @override
  String get backup_confirmDisableAutoBody =>
      'سيؤدي هذا إلى إزالة مجلد النسخ الاحتياطي المحدد ومسح كلمة مرور التشفير. ستحتاج إلى إعدادهما مجددًا عند إعادة التفعيل.';

  @override
  String get backup_confirmDisableEncTitle => 'تعطيل تشفير النسخ التلقائي؟';

  @override
  String get backup_confirmDisableEncBody =>
      'سيتم حفظ النسخ التلقائية القادمة بدون تشفير وسيتم مسح كلمة مرور التشفير المحفوظة.';

  @override
  String get backup_disableAction => 'تعطيل';

  @override
  String get backup_autoPending => 'لم يتم تشغيل أي نسخ احتياطي تلقائي بعد.';

  @override
  String backup_autoNextRun(String time) {
    return 'التشغيل المجدول التالي: $time';
  }

  @override
  String backup_autoSkipped(String reason) {
    return 'تم تخطي النسخ التلقائي: $reason';
  }

  @override
  String backup_folderSelectFailed(String error) {
    return 'تعذر اختيار المجلد: $error';
  }

  @override
  String get backup_csvDateFormat => 'تنسيق التاريخ';

  @override
  String get backup_csvDateAuto => 'تلقائي';

  @override
  String get backup_csvDateDmy => 'DD/MM/YYYY';

  @override
  String get backup_csvDateMdy => 'MM/DD/YYYY';

  @override
  String get backup_csvDateYmd => 'YYYY-MM-DD';

  @override
  String get backup_csvFallbackAccount => 'الحساب الافتراضي';

  @override
  String get backup_csvDuplicateColError =>
      'يجب تعيين كل حقل مطلوب إلى عمود مختلف.';

  @override
  String backup_csvPreviewHeader(int valid, int skipped, int duplicates) {
    return 'معاينة · $valid صالح، $skipped متخطى، $duplicates مكرر';
  }

  @override
  String backup_csvImportSummary(int imported, int skipped, int duplicates) {
    return 'تم استيراد $imported صف (تخطي $skipped، مكرر $duplicates).';
  }

  @override
  String backup_greenStashImportedSummary(int count, int contributions) {
    return 'تم استيراد $count هدف و$contributions مساهمة من GreenStash.';
  }

  @override
  String backup_trackWalletImportedSummary(
      int imported, int skipped, int duplicates) {
    return 'تم استيراد $imported معاملة من TrackWallet (تخطي $skipped، مكرر $duplicates).';
  }

  @override
  String get backup_csvEncodingHint =>
      'تعذر قراءة ترميز الملف. يرجى حفظ ملف CSV بترميز UTF-8 والمحاولة مجددًا.';

  @override
  String get backup_csvNoAccountError =>
      'يرجى إنشاء حساب غير ذهبي قبل استيراد معاملات CSV.';

  @override
  String get export_csvRoundTripNote =>
      'يُعد CSV مثاليًا لجداول البيانات وإعادة الاستيراد الأساسية. استخدم النسخ الاحتياطي (.zip / .enc) لنسخة كاملة بدون فقدان.';

  @override
  String get export_asCsvLabel => 'تصدير كملف CSV (.csv)';
}
