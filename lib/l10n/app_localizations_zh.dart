// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get settings_title => '设置';

  @override
  String get settings_appearance => '外观';

  @override
  String get settings_theme => '主题';

  @override
  String get settings_system => '系统';

  @override
  String get settings_light => '浅色';

  @override
  String get settings_dark => '深色';

  @override
  String get settings_amoledTitle => '纯黑 (AMOLED)';

  @override
  String get settings_amoledSubtitle => '在黑暗模式下强制使用黑色背景';

  @override
  String get settings_systemDefault => '系统默认';

  @override
  String get settings_dynamicColor => '动态色彩';

  @override
  String get settings_dynamicColorSubtitle => '使用系统壁纸颜色';

  @override
  String get settings_accentColor => '强调色';

  @override
  String get settings_appFont => '应用程序字体';

  @override
  String get settings_currency => '货币';

  @override
  String get settings_defaultCurrency => '默认货币';

  @override
  String get settings_preferences => '偏好';

  @override
  String get settings_weekStartsOn => '一周开始于';

  @override
  String get settings_monday => '星期一';

  @override
  String get settings_sunday => '周日';

  @override
  String get settings_hideBalance => '隐藏余额';

  @override
  String get settings_hideBalanceSubtitle => '显示••••• 而不是金额';

  @override
  String get settings_language => '语言';

  @override
  String get settings_profile => '简介';

  @override
  String get settings_displayName => '显示名称';

  @override
  String get settings_notSet => '未设置';

  @override
  String get settings_about => '关于';

  @override
  String get settings_version => '版本';

  @override
  String get settings_privacy => '隐私';

  @override
  String get settings_privacySubtitle => '所有数据存储在本地 — 100% 离线';

  @override
  String get settings_github => 'GitHub';

  @override
  String get settings_githubSubtitle => '查看源代码';

  @override
  String get settings_developer => '开发商';

  @override
  String get settings_developerSubtitle => '发现 Mina Android 的更多项目';

  @override
  String get settings_githubProfile => 'GitHub 简介';

  @override
  String get settings_developerWebsite => '开发者网站';

  @override
  String get settings_close => '关闭';

  @override
  String get settings_yourName => '你的名字';

  @override
  String get settings_cancel => '取消';

  @override
  String get settings_save => '保存';

  @override
  String recurring_expenses(Object count) {
    return '费用 ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return '收入 ($count)';
  }

  @override
  String get recurring_monthly => '每月';

  @override
  String get recurring_weekly => '每周';

  @override
  String get recurring_noRecurringExpenses => '无经常性费用';

  @override
  String get recurring_noRecurringIncome => '没有经常性收入';

  @override
  String get recurring_tapPlusToAddOne => '点击 + 添加一个';

  @override
  String recurring_fromOngoing(Object date) {
    return '自 $date 起 · 持续中';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '已付 $paid/$total 期';
  }

  @override
  String get recurring_overdue => '逾期了！';

  @override
  String get recurring_dueToday => '今天到期';

  @override
  String recurring_dueInDays(Object days) {
    return '${days}d 后到期';
  }

  @override
  String get recurring_edit => '编辑';

  @override
  String get recurring_skipBtn => '跳过';

  @override
  String recurring_nextDate(Object date) {
    return '下次：$date';
  }

  @override
  String get recurring_pay => '支付';

  @override
  String get recurring_paymentHistory => '付款历史';

  @override
  String get recurring_notificationPermissionDenied =>
      '通知权限被拒绝。在“设置”→“应用程序”→“费用”→“通知”中启用它。';

  @override
  String get recurring_remindMeAt => '提醒我';

  @override
  String get recurring_editRecurring => '编辑重复';

  @override
  String get recurring_addRecurring => '添加定期付款';

  @override
  String get recurring_name => '姓名';

  @override
  String get recurring_amountPerPayment => '每次付款金额';

  @override
  String recurring_firstDate(Object date) {
    return '首次：$date';
  }

  @override
  String recurring_lastDate(Object date) {
    return '末次：$date';
  }

  @override
  String get recurring_noLastPaymentOngoing => '没有最后付款（正在进行中）';

  @override
  String get accounts_refreshExchangeRates => '刷新汇率';

  @override
  String get accounts_noAccounts => '没有账户';

  @override
  String get accounts_tapPlusToAddYourFirst => '点击 + 添加您的第一个帐户';

  @override
  String get accounts_fetchingExchangeRates => '正在获取汇率...';

  @override
  String get accounts_exchangeRatesUnavailable => '汇率不可用（离线）。余额以本国货币显示。';

  @override
  String get accounts_unknown => '未知';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return '费率已更新 $timeStr · 点击 ↺ 刷新';
  }

  @override
  String get accounts_goldCaps => '黄金';

  @override
  String get accounts_balance => '平衡';

  @override
  String get accounts_income => '收入';

  @override
  String get accounts_expense => '费用';

  @override
  String get accounts_txs => '发送';

  @override
  String get accounts_value => '价值';

  @override
  String get accounts_karat => '克拉';

  @override
  String accounts_pure(Object percentage) {
    return '纯度 $percentage%';
  }

  @override
  String get accounts_weightLabel => '重量';

  @override
  String get accounts_perGram => '每克';

  @override
  String get accounts_bank => '银行';

  @override
  String get accounts_cash => '现金';

  @override
  String get accounts_savings => '储蓄';

  @override
  String get accounts_creditCard => '信用卡';

  @override
  String get accounts_eWallet => '电子钱包';

  @override
  String get accounts_gold => '黄金';

  @override
  String get accounts_editAccount => '编辑帐户';

  @override
  String get accounts_addAccount => '添加新帐户';

  @override
  String get accounts_accountName => '帐户名称';

  @override
  String get accounts_weightInGrams => '重量（克）';

  @override
  String get accounts_initialBalance => '初始余额';

  @override
  String get accounts_wontCountTowardYourHome => '不会计入您的主屏幕总数';

  @override
  String get accounts_saveChanges => '保存更改';

  @override
  String get accounts_fetchingGoldPrice => '获取黄金价格...';

  @override
  String get accounts_goldPriceUnavailable => '黄金价格不可用 — 检查您的连接';

  @override
  String lended_person_owesYou(Object name) {
    return '$name欠你';
  }

  @override
  String lended_person_youOwe(Object name) {
    return '你欠$name';
  }

  @override
  String get lended_person_allSettledUp => '一切都安排好了';

  @override
  String get lended_person_noRecordsYet => '还没有记录';

  @override
  String get lended_person_tapPlusToLog => '点击 + 记录借出或借入的资金';

  @override
  String get lended_person_notesOptional => '注释（可选）';

  @override
  String get lended_person_lent => '四旬期';

  @override
  String get lended_person_borrowed => '借用';

  @override
  String get lended_person_overdue => '逾期了！';

  @override
  String lended_person_due(Object date) {
    return '到期日 $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return '$time 发送提醒';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      '通知权限被拒绝。在“设置”→“应用程序”→“费用”→“通知”中启用它。';

  @override
  String get lended_person_remindMeAtPrompt => '提醒我';

  @override
  String get lended_person_editRecord => '编辑记录';

  @override
  String get lended_person_addRecord => '添加记录';

  @override
  String get lended_person_amount => '数量';

  @override
  String lended_person_dueColon(Object date) {
    return '到期日：$date';
  }

  @override
  String get lended_person_noDueDate => '没有截止日期';

  @override
  String get lended_person_setDueFirst => '首先设定截止日期';

  @override
  String get lended_person_notifiedOnDue => '您将在截止日期收到通知';

  @override
  String get lended_person_getNotifiedWhenDue => '到期时收到通知';

  @override
  String get lended_person_thatTimePassed => '今天的时间已经过去了——您很快就会收到通知。';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return '通知于 $date $time 触发。';
  }

  @override
  String get lended_person_saveChangesBtn => '保存更改';

  @override
  String get lended_person_addRecordBtn => '添加记录';

  @override
  String get transactions_searchTransactions => '搜索交易...';

  @override
  String get transactions_all => '全部';

  @override
  String get transactions_income => '收入';

  @override
  String get transactions_expenses => '费用';

  @override
  String get transactions_lent => '四旬期';

  @override
  String get transactions_borrowed => '借用';

  @override
  String get transactions_noTransactions => '没有交易';

  @override
  String get transactions_tapPlusToAddOne => '点击 + 添加一个';

  @override
  String get transactions_today => '今天';

  @override
  String get transactions_yesterday => '昨天';

  @override
  String transactions_lentTo(Object name) {
    return '借给$name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return '借自$name';
  }

  @override
  String get transactions_unknown => '未知';

  @override
  String transactions_due(Object date) {
    return '到期 $date';
  }

  @override
  String get transactions_unsettled => '未定';

  @override
  String get onboarding_restoreFailed => '恢复失败：文件可能已损坏或不是昂贵的备份。';

  @override
  String get onboarding_continue => '继续';

  @override
  String get onboarding_yourPersonalTracker =>
      '您的个人 100% 离线财务追踪器。\n已经有其他设备的备份或之前的安装？';

  @override
  String get onboarding_restoring => '正在恢复...';

  @override
  String get onboarding_chooseBackupFile => '选择备份文件';

  @override
  String get onboarding_letsGetYouSetUp => '让我们帮您设置';

  @override
  String get onboarding_yourName => '你的名字';

  @override
  String get onboarding_accountName => '帐户名称';

  @override
  String get onboarding_bank => '银行';

  @override
  String get onboarding_cash => '现金';

  @override
  String get onboarding_savings => '节省';

  @override
  String get onboarding_wallet => '钱包';

  @override
  String get onboarding_startingBalance => '起始余额';

  @override
  String get backup_replaceDataWarning =>
      '这将用备份替换您当前的所有数据。\n系统会保存安全快照，以便您撤销此次恢复。';

  @override
  String get backup_whatsIncluded => '包含什么';

  @override
  String get backup_backupDescription =>
      '每个备份都包含您的所有数据 - 帐户、交易、定期付款及其付款/跳过历史记录、预算、愿望清单项目、借出和借入人员和记录、资产、类别和应用程序设置。';

  @override
  String get backup_saving => '正在保存...';

  @override
  String get backup_saveBackup => '保存备份';

  @override
  String get backup_restoring => '正在恢复...';

  @override
  String get backup_restoreBackupBtn => '恢复备份';

  @override
  String get backup_restoreWarningText => '与任何应用程序版本的备份兼容。缺失的字段将使用安全默认值进行填充。';

  @override
  String get backup_included => '包括';

  @override
  String get backup_accounts => '账户';

  @override
  String get backup_transactions => '交易';

  @override
  String get backup_recurringPayments => '定期付款';

  @override
  String get backup_recurringHistory => '重复出现的历史';

  @override
  String get backup_budgets => '预算';

  @override
  String get backup_wishlist => '愿望清单';

  @override
  String get backup_lentPeople => '借出/借用 — 人';

  @override
  String get backup_lentRecords => '借出/借用 — 记录';

  @override
  String get backup_assets => '资产';

  @override
  String get backup_categories => '类别';

  @override
  String get backup_settings => '设置';

  @override
  String backup_backupSavedSuccessfully(String savedPath) {
    return '备份保存成功：\n$savedPath';
  }

  @override
  String backup_backupFailed(String error) {
    return '备份失败：$error';
  }

  @override
  String backup_upgradedFrom(String originalVersion, String schemaVersion) {
    return '（从 v$originalVersion → v$schemaVersion 升级）';
  }

  @override
  String backup_dataRestoredSuccessfully(String vLabel) {
    return '数据恢复成功！$vLabel';
  }

  @override
  String backup_restoreFailed(String error) {
    return '恢复失败：$error';
  }

  @override
  String get backup_restoreFailedCorrupted => '恢复失败：文件可能已损坏或不是昂贵的备份。';

  @override
  String get budget_noBudgetsYet => '还没有预算';

  @override
  String get budget_tapToAddBudget => '点击 + 设置每个类别的支出限额';

  @override
  String get budget_budgeted => '预算';

  @override
  String get budget_leftToSpend => '剩余可用额度';

  @override
  String get budget_spent => '已用';

  @override
  String get budget_overLimit => '超过限制';

  @override
  String get budget_unknown => '未知';

  @override
  String get budget_weeklyLabel => '每周';

  @override
  String get budget_monthlyLabel => '每月';

  @override
  String budget_overAmount(String amount) {
    return '超出 $amount';
  }

  @override
  String budget_leftAmount(String amount) {
    return '剩余 $amount';
  }

  @override
  String budget_percentUsed(String percent) {
    return '使用了 $percent%';
  }

  @override
  String get budget_editBudget => '编辑预算';

  @override
  String get budget_setBudget => '添加新预算';

  @override
  String get budget_budgetAmount => '预算金额';

  @override
  String budget_previewFor(String catName) {
    return '“$catName”的预览';
  }

  @override
  String budget_spentAmount(String amount) {
    return '已支出：$amount';
  }

  @override
  String budget_ofAmount(String amount) {
    return '共 $amount';
  }

  @override
  String get budget_saveChanges => '保存更改';

  @override
  String get budget_budget => '预算';

  @override
  String get budget_rollover => '滚存 (信封预算)';

  @override
  String get budget_rolloverDesc => '将未使用的结余或超支顺延至下一周期';

  @override
  String get budget_rolloverBadge => '滚存';

  @override
  String budget_base(Object amount) {
    return '基础: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return '滚存 ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return '总可用: $amount';
  }

  @override
  String get budget_lastWeek => '上周';

  @override
  String get pacing_dailyBudget => '每日安全消费';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return '安全消费额度：每天 $amount（剩余 $days 天）';
  }

  @override
  String pacing_caution(Object amount) {
    return '消费节奏偏快 — 建议控制在每天 $amount';
  }

  @override
  String get pacing_overPaced => '节奏预警 — 请放缓开支以保持在预算内';

  @override
  String get pacing_budgetExhausted => '预算已达上限 — 无剩余每日额度';

  @override
  String get pacing_onTrack => '节奏良好';

  @override
  String get pacing_fast => '节奏偏快';

  @override
  String get pacing_alert => '节奏预警';

  @override
  String pacing_daysLeft(Object days) {
    return '剩余 $days 天';
  }

  @override
  String get pacing_setBudgetPrompt => '点击设置预算限额 →';

  @override
  String get pacing_dailyAvgPace => '每日节奏';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / 天';
  }

  @override
  String get calendar_title => '财务日历';

  @override
  String get calendar_subtitle => '每日支出热力图与到期提醒';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count 个零支出日';
  }

  @override
  String get calendar_zeroSpendDayTitle => '零支出日达成！ 🎉';

  @override
  String get calendar_zeroSpendDayDesc => '非常棒的自律表现，今天没有任何支出。';

  @override
  String get calendar_billsDue => '到期账单与订阅';

  @override
  String get calendar_loansDue => '到期贷款还款';

  @override
  String get calendar_lendedDue => '预计收到的还款';

  @override
  String calendar_dayTransactions(Object count) {
    return '交易明细 ($count)';
  }

  @override
  String get calendar_noActivity => '该日期无交易或待办事项';

  @override
  String get calendar_today => '今天';

  @override
  String get wrapped_title => 'Expensy 年度总结';

  @override
  String wrapped_bannerTitle(Object month) {
    return '您的 $month 月度账单已生成！';
  }

  @override
  String get wrapped_bannerSub => '点击查看您的月度财务回顾';

  @override
  String get wrapped_theBigPicture => '总体概况';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return '以下是您在 $month 的资金流动';
  }

  @override
  String get wrapped_totalInflow => '总收入';

  @override
  String get wrapped_totalOutflow => '总支出';

  @override
  String get wrapped_netSavings => '净结余';

  @override
  String wrapped_savingsRate(Object rate) {
    return '储蓄率: $rate%';
  }

  @override
  String get wrapped_topCategoryTitle => '钱花在哪了？';

  @override
  String wrapped_topCategorySub(Object category) {
    return '您的最高支出类别是 $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '占总支出的 $percent%';
  }

  @override
  String get wrapped_biggestSplurgeTitle => '最大单笔支出';

  @override
  String get wrapped_biggestSplurgeSub => '本月单笔最高支出';

  @override
  String get wrapped_noSplurge => '无大额支出！本月没有支出记录。';

  @override
  String get wrapped_heroHabitTitle => '优秀习惯';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count 天零支出';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return '您达成了 $count 天零支出记录。财务自律非常出色！';
  }

  @override
  String get wrapped_receiptTitle => '月度账单';

  @override
  String get wrapped_obscureToggle => '隐藏金额以便分享';

  @override
  String get wrapped_showToggle => '显示金额';

  @override
  String get wrapped_replay => '重播回顾';

  @override
  String get insights_other => '其他';

  @override
  String get insights_noDataYet => '还没有数据';

  @override
  String get insights_addSomeTransactions => '添加一些交易以查看见解';

  @override
  String get insights_thisMonthVsLastMonth => '本月与上个月';

  @override
  String get insights_dailyAverage => '每日平均';

  @override
  String insights_perDayBasedOn(String days) {
    return '每天 · 基于本月 $days 天';
  }

  @override
  String get insights_incomeVsExpenses => '收入与支出';

  @override
  String insights_incomeAmount(String amount) {
    return '收入 $amount';
  }

  @override
  String insights_expensesAmount(String amount) {
    return '支出 $amount';
  }

  @override
  String insights_percentSaved(String percent) {
    return '本月节省了 $percent%';
  }

  @override
  String get insights_topSpendingCategories => '最高支出类别';

  @override
  String insights_percentOfTotal(String percent) {
    return '占总数的 $percent%';
  }

  @override
  String get insights_biggestExpenseThisMonth => '本月最大开支';

  @override
  String get insights_categoryTrends => '类别趋势（与上个月相比）';

  @override
  String get insights_12MonthTrend => '12 个月趋势';

  @override
  String get insights_incomeLabel => '收入';

  @override
  String get insights_expensesLabel => '费用';

  @override
  String get categories_expenseLabel => '费用';

  @override
  String get categories_incomeLabel => '收入';

  @override
  String get categories_editCategory => '编辑类别';

  @override
  String get categories_addCategory => '添加类别';

  @override
  String get categories_categoryName => '类别名称';

  @override
  String get categories_saveChanges => '保存更改';

  @override
  String get statistics_other => '其他';

  @override
  String get statistics_allAccounts => '所有帐户';

  @override
  String get statistics_income => '收入';

  @override
  String get statistics_expenses => '费用';

  @override
  String get statistics_expense => '费用';

  @override
  String get statistics_net => '净';

  @override
  String statistics_6MonthOverviewAccount(String accountName) {
    return '6 个月概览 · $accountName';
  }

  @override
  String get statistics_6MonthOverview => '6 个月概述';

  @override
  String get add_transaction_editTransaction => '编辑交易';

  @override
  String get add_transaction_addTransaction => '输入交易';

  @override
  String get add_transaction_amount => '金额';

  @override
  String add_transaction_conversionPreview(String amount, String accountName) {
    return '≈ $amount 将从 $accountName 中扣除';
  }

  @override
  String get add_transaction_accountFallback => '帐户';

  @override
  String get add_transaction_descriptionOptional => '描述（可选）';

  @override
  String get add_transaction_noteOptional => '注意（可选）';

  @override
  String get add_transaction_saveChanges => '保存更改';

  @override
  String get more_statistics => '统计';

  @override
  String get more_statisticsSub => '图表和每月摘要';

  @override
  String get more_insights => '见解';

  @override
  String get more_insightsSub => '趋势、平均值和类别分析';

  @override
  String get more_currencyConverter => '货币转换器';

  @override
  String get more_currencyConverterSub => '货币之间即时转换';

  @override
  String get more_wishlist => '愿望清单';

  @override
  String more_wishlistSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => '借钱';

  @override
  String more_lentMoneySub(int count) {
    return '$count 未完成';
  }

  @override
  String get more_assets => '资产';

  @override
  String more_assetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 项资产',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => '类别';

  @override
  String more_categoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个分类',
    );
    return '$_temp0';
  }

  @override
  String get more_exportTransactions => '出口交易';

  @override
  String get more_exportTransactionsSub => '另存为 Excel (.xlsx)';

  @override
  String get more_backupRestore => '备份与恢复';

  @override
  String get more_backupRestoreSub => '保存或加载您的数据';

  @override
  String get more_settings => '设置';

  @override
  String get more_sectionTools => '金融工具';

  @override
  String get more_sectionAnalytics => '分析与洞察';

  @override
  String get more_sectionPreferences => '偏好与数据';

  @override
  String get home_income => '收入';

  @override
  String get home_expenses => '费用';

  @override
  String get wishlist_noItems => '没有愿望清单项目';

  @override
  String get wishlist_noItemsSub => '点击 + 添加您要保存的项目';

  @override
  String get wishlist_editItem => '编辑项目';

  @override
  String get wishlist_addWishlistItem => '添加愿望清单项目';

  @override
  String get wishlist_itemName => '商品名称';

  @override
  String get wishlist_targetPrice => '目标价格';

  @override
  String get wishlist_priorityLow => '低';

  @override
  String get wishlist_priorityMedium => '中等';

  @override
  String get wishlist_priorityHigh => '高';

  @override
  String get wishlist_notesOptional => '注释（可选）';

  @override
  String get wishlist_saveChanges => '保存更改';

  @override
  String get wishlist_addItem => '添加项目';

  @override
  String get wishlist_fundThisItem => '为心愿存钱';

  @override
  String wishlist_funded(int percent, String saved, String target) {
    return '已完成 $percent% ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => '目标已达成 — 可以购买啦！';

  @override
  String get wishlist_buyNow => '立即购买';

  @override
  String get wishlist_purchaseTitle => '购买心愿单物品';

  @override
  String get wishlist_purchasePrompt => '是否要记录一笔支出交易并从账户扣除该金额？';

  @override
  String get wishlist_recordAndDeduct => '记账并扣款';

  @override
  String get wishlist_markPurchasedOnly => '仅标记为已购买';

  @override
  String wishlist_itemPurchased(String name) {
    return '已将「$name」标记为已购买！';
  }

  @override
  String savings_linkedWishlist(String item) {
    return '已关联心愿单物品: $item';
  }

  @override
  String get lended_theyOweMe => '他们欠我';

  @override
  String get lended_iOweThem => '我欠他们';

  @override
  String get lended_net => '净';

  @override
  String get lended_noOneYet => '还没有人';

  @override
  String get lended_noOneYetSub => '点击 + 添加您借出或借出的人';

  @override
  String get lended_owesYou => '欠你的';

  @override
  String get lended_youOwe => '你欠';

  @override
  String get lended_settledUp => '已安顿';

  @override
  String get lended_noActiveRecords => '没有活动记录';

  @override
  String lended_activeRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条未结清记录',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => '编辑人物';

  @override
  String get lended_addPerson => '添加人员';

  @override
  String get lended_name => '姓名';

  @override
  String get lended_notesOptional => '注释（可选）';

  @override
  String get lended_saveChanges => '保存更改';

  @override
  String get assets_totalAssets => '总资产';

  @override
  String get assets_items => '项目';

  @override
  String get assets_noAssetsYet => '还没有资产';

  @override
  String get assets_noAssetsYetSub => '点击 + 添加产品或资产';

  @override
  String get assets_editAsset => '编辑资产';

  @override
  String get assets_addAsset => '添加资产';

  @override
  String get assets_productAssetName => '产品/资产名称';

  @override
  String get assets_value => '价值';

  @override
  String get assets_notesOptional => '注释（可选）';

  @override
  String get assets_saveChanges => '保存更改';

  @override
  String get currency_converter_loadingRates => '正在加载汇率...';

  @override
  String get currency_converter_ratesUnavailable => '汇率不可用。连接到互联网并同步。';

  @override
  String get currency_converter_rateAgeJustNow => '刚才';

  @override
  String currency_converter_rateAgeMins(int minutes) {
    return '$minutes 分钟前';
  }

  @override
  String currency_converter_rateAgeHours(int hours) {
    return '$hours 小时前';
  }

  @override
  String currency_converter_rateAgeDays(int days) {
    return '$days 天前';
  }

  @override
  String currency_converter_commonConversions(String fromCurrency) {
    return '$fromCurrency';
  }

  @override
  String transfer_fromAcc(String currency) {
    return '转出 ($currency)';
  }

  @override
  String transfer_toAcc(String currency) {
    return '转入 ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded => '汇率未加载 — 金额将按原样转移';

  @override
  String get transfer_noteOptional => '注意（可选）';

  @override
  String get export_from => '来自';

  @override
  String get export_to => '到';

  @override
  String export_txCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '范围内共有 $count 笔交易',
    );
    return '$_temp0';
  }

  @override
  String export_saved(String path) {
    return '已保存：$path';
  }

  @override
  String get export_exporting => '正在导出...';

  @override
  String get export_exportAsExcel => '导出为 Excel';

  @override
  String shared_widgets_deleteConfirm(String name) {
    return '删除“$name”？此操作无法撤消。';
  }

  @override
  String get shared_widgets_searchByCode => '按代码或名称搜索...';

  @override
  String get accounts_accounts => '账户';

  @override
  String get accounts_totalBalance => '总余额';

  @override
  String get accounts_excluded => '已排除';

  @override
  String get accounts_goldPriceNotYetLoade => '黄金价格尚未加载。请稍等片刻再试。';

  @override
  String get accounts_accountType => '账户类型';

  @override
  String get accounts_currency => '货币';

  @override
  String get accounts_goldPurityKarat => '黄金纯度（K金）';

  @override
  String get accounts_weight => '重量';

  @override
  String get accounts_excludeFromTotalBala => '从总余额中排除';

  @override
  String get accounts_color => '颜色';

  @override
  String get accounts_liveGoldValue => '实时黄金价值';

  @override
  String get accounts_enterWeightAboveToSe => '在上方输入重量以查看价值';

  @override
  String get add_transaction_expense => '支出';

  @override
  String get add_transaction_income => '收入';

  @override
  String get add_transaction_account => '账户';

  @override
  String get add_transaction_category => '类别';

  @override
  String get assets_assets => '资产';

  @override
  String get backup_restoreBackup => '恢复备份？';

  @override
  String get backup_cancel => '取消';

  @override
  String get backup_replaceData => '替换数据';

  @override
  String get backup_backupRestore => '备份与恢复';

  @override
  String get backup_everythingAlways => '一切，永远';

  @override
  String get backup_createBackup => '创建备份';

  @override
  String get backup_saveAsJson => '保存为 ZIP 压缩包';

  @override
  String get backup_exportsAllAppDataToA => '将所有应用数据导出到便携文件';

  @override
  String get backup_restoreBackup_ => '恢复备份';

  @override
  String get backup_loadFromJson => '从备份恢复';

  @override
  String get backup_picksABackupFileAndR => '选择备份文件并恢复';

  @override
  String get backup_thisOverwritesAllCur => '这将覆盖所有当前数据。';

  @override
  String get budget_budgets => '预算';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => '超出预算';

  @override
  String get budget_thisCategoryAlreadyH => '该类别已有预算。点击编辑。';

  @override
  String get budget_period => '周期';

  @override
  String get budget_monthly => '每月';

  @override
  String get budget_weekly => '每周';

  @override
  String get budget_category => '类别';

  @override
  String get categories_categories => '类别';

  @override
  String get categories_expense => '支出';

  @override
  String get categories_income => '收入';

  @override
  String get categories_color => '颜色';

  @override
  String get categories_icon => '图标';

  @override
  String get categories_autoBasedOnName => '自动 (基于名称)';

  @override
  String get categories_expenseCategories => '支出类别';

  @override
  String get categories_incomeCategories => '收入类别';

  @override
  String get currency_converter_currencyConverter => '货币转换器';

  @override
  String get currency_converter_amount => '金额';

  @override
  String get currency_converter_convertedTo => '转换为';

  @override
  String get export_exportTransactions => '导出交易';

  @override
  String get export_dateRange => '日期范围';

  @override
  String get export_formatExcelXlsx => '格式：Excel (.xlsx)';

  @override
  String get export_exportAsPdf => '导出为 PDF 报告';

  @override
  String get export_formatPdf => '格式: PDF 财务报告 (.pdf)';

  @override
  String get export_pdfGenerating => '正在生成 PDF...';

  @override
  String get export_pdfTitle => '财务报告';

  @override
  String get export_pdfSummary => '财务摘要';

  @override
  String get export_pdfInflow => '总收入';

  @override
  String get export_pdfOutflow => '总支出';

  @override
  String get export_pdfNet => '净结余';

  @override
  String get export_pdfSavingsRate => '储蓄率';

  @override
  String get export_pdfCategoryBreakdown => '分类支出明细';

  @override
  String get export_pdfTransactions => '交易流水明细';

  @override
  String get export_pdfNetWorthBreakdown => '资产与负债概览';

  @override
  String get export_pdfShare => '分享报告';

  @override
  String get export_pdfPrint => '打印 / 预览';

  @override
  String get export_pdfGeneratedBy => '由 Expensy 生成 • 私密且离线';

  @override
  String get home_totalBalance => '总余额';

  @override
  String get home_accounts => '账户';

  @override
  String get home_recentTransactions => '近期交易';

  @override
  String get home_noTransactionsYet => '暂无交易';

  @override
  String get home_add => '添加';

  @override
  String get home_goodMorning => '早上好';

  @override
  String get home_goodAfternoon => '下午好';

  @override
  String get home_goodEvening => '晚上好';

  @override
  String get home_converterAction => '换算';

  @override
  String get home_calendarAction => '日历';

  @override
  String get home_forecastAction => '预测';

  @override
  String get home_manage => '管理';

  @override
  String get home_seeAll => '查看全部';

  @override
  String get home_addAccount => '添加账户';

  @override
  String get home_cards => '卡片';

  @override
  String get home_addCard => '添加卡片';

  @override
  String get home_monthlyOverview => '月度概览';

  @override
  String get home_savingsRate => '储蓄率';

  @override
  String get insights_insights => '洞察';

  @override
  String get lended_person_deletePerson => '删除人员';

  @override
  String get lended_person_saveChanges => '保存更改';

  @override
  String get lended_person_settled => '已结清';

  @override
  String get lended_person_settle => '结清';

  @override
  String get lended_person_setADueDateFirstToEn => '请先设置到期日期以启用提醒。';

  @override
  String get lended_person_iLent => '我借出';

  @override
  String get lended_person_iBorrowed => '我借入';

  @override
  String get lended_person_accountOptional => '账户 (可选)';

  @override
  String get lended_person_dueDateReminder => '到期提醒';

  @override
  String get lended_person_remindMeAt => '提醒我于';

  @override
  String get lended_person_active => '活跃';

  @override
  String get lended_person_settled_ => '已结清';

  @override
  String get lended_lentMoney => '借出的钱';

  @override
  String get lended_overdue => '逾期';

  @override
  String get lended_color => '颜色';

  @override
  String get more_more => '更多';

  @override
  String get onboarding_back => '返回';

  @override
  String get onboarding_welcomeToExpensy => '欢迎使用 Expensy！';

  @override
  String get onboarding_restoreABackup => '恢复备份';

  @override
  String get onboarding_loadAPreviouslySaved => '加载之前保存的 Expensy 备份文件';

  @override
  String get onboarding_or => '或';

  @override
  String get onboarding_startFresh => '重新开始';

  @override
  String get onboarding_firstWhatShouldWeCal => '首先，我们怎么称呼您？';

  @override
  String get onboarding_defaultCurrency => '默认货币';

  @override
  String get onboarding_thisWillBeUsedAcross => '这将在整个应用中使用。\n您以后可以在设置中更改。';

  @override
  String get onboarding_searchAllCurrencies => '搜索所有货币';

  @override
  String get onboarding_yourFirstAccount => '您的第一个账户';

  @override
  String get onboarding_setUpYourMainAccount => '设置您的主账户以开始跟踪。';

  @override
  String get onboarding_accountType => '账户类型';

  @override
  String get onboarding_currency => '货币';

  @override
  String get onboarding_color => '颜色';

  @override
  String get recurring_recurring => '定期';

  @override
  String get recurring_income => '收入';

  @override
  String get recurring_2D => '−2天';

  @override
  String get recurring_skipNextPayment => '跳过下一次付款？';

  @override
  String get recurring_cancel => '取消';

  @override
  String get recurring_skip => '跳过';

  @override
  String get recurring_noHistoryYet => '暂无历史记录';

  @override
  String get recurring_expense => '支出';

  @override
  String get recurring_income_ => '收入';

  @override
  String get recurring_every => '每 ';

  @override
  String get recurring_days => '天';

  @override
  String get recurring_weeks => '周';

  @override
  String get recurring_months => '月';

  @override
  String get recurring_years => '年';

  @override
  String get recurring_payments => '付款';

  @override
  String get recurring_totalCost => '总费用';

  @override
  String get recurring_account => '账户';

  @override
  String get recurring_category => '类别';

  @override
  String get recurring_paymentReminder => '付款提醒';

  @override
  String get recurring_notificationWillFire => '通知将于下一次到期日在这个时间触发。';

  @override
  String get recurring_remind2DaysBefore => '提前 2 天提醒';

  @override
  String get statistics_statistics => '统计';

  @override
  String get statistics_expensesByCategory => '按类别支出';

  @override
  String get transactions_transactions => '交易';

  @override
  String get transactions_settled => '已结清';

  @override
  String get transfer_transfer => '转账';

  @override
  String get transfer_from => '从';

  @override
  String get transfer_to => '到';

  @override
  String get transfer_enterAnAmountToSeeTh => '输入金额以查看转换';

  @override
  String get wishlist_wishlist => '愿望清单';

  @override
  String get wishlist_priority => '优先级';

  @override
  String get shared_widgets_delete => '删除？';

  @override
  String get shared_widgets_cancel => '取消';

  @override
  String get shared_widgets_delete_ => '删除';

  @override
  String get shared_widgets_none => '无';

  @override
  String get shared_widgets_selectCurrency => '选择货币';

  @override
  String get main_home => '首页';

  @override
  String get main_transactions => '交易';

  @override
  String get main_recurring => '重复';

  @override
  String get main_accounts => '账户';

  @override
  String get main_budgets => '预算';

  @override
  String get main_more => '更多';

  @override
  String get onboarding_chooseLanguage => '选择语言';

  @override
  String get error_required => '此字段为必填项';

  @override
  String recurring_subscriptions(Object count) {
    return '订阅 ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return '分期付款 ($count)';
  }

  @override
  String get recurring_subscription => '订阅';

  @override
  String get recurring_installment => '分期付款';

  @override
  String get recurring_installmentsRequireEndDate => '分期付款必须有最终付款日期。';

  @override
  String get backup_importFromOtherApps => '从其他应用程序导入';

  @override
  String get backup_importDescription => '从支持的应用程序导入数据';

  @override
  String get backup_importFromGreenStash => '从 GreenStash (.json) 导入';

  @override
  String get backup_automaticBackup => '自动备份';

  @override
  String get backup_dailyAutoBackup => '每日自动备份';

  @override
  String get backup_changeFolder => '更改文件夹';

  @override
  String get budget_budgetsAndGoals => '预算和目标';

  @override
  String get onboarding_restoreGreenStash => '从 GreenStash (.json) 恢复';

  @override
  String get savings_goalNotFound => '未找到目标';

  @override
  String get savings_savedSoFar => '到目前为止已保存';

  @override
  String get savings_target => '目标';

  @override
  String savings_targetDate(String date) {
    return '目标日期：$date';
  }

  @override
  String get savings_contribute => '贡献';

  @override
  String get savings_withdraw => '提取';

  @override
  String get savings_noAccounts => '没有可用的帐户。请先添加一个帐户。';

  @override
  String get settings_budgetAlerts => '预算提醒';

  @override
  String get settings_budgetAlertsSub => '达到预算或目标时通知';

  @override
  String get settings_dailyReminder => '每日提醒';

  @override
  String get settings_dailyReminderSub => '每天提醒记录交易';

  @override
  String get settings_reminderTime => '提醒时间';

  @override
  String get settings_hapticFeedback => '触觉反馈';

  @override
  String get settings_hapticFeedbackSub => '互动时振动';

  @override
  String get savings_saveGoal => '保存目标';

  @override
  String get more_loans => '贷款';

  @override
  String more_loansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔活跃贷款',
      one: '1 笔活跃贷款',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => '贷款';

  @override
  String get loans_addLoan => '添加贷款';

  @override
  String get loans_editLoan => '编辑贷款';

  @override
  String get loans_loanName => '贷款名称';

  @override
  String get loans_amount => '金额';

  @override
  String get loans_startDate => '开始日期';

  @override
  String get loans_endDate => '结束日期';

  @override
  String get loans_interestRateOptional => '利率（可选）';

  @override
  String get loans_account => '关联账户';

  @override
  String get loans_monthlyPayment => '每月还款';

  @override
  String get loans_totalPayable => '应还总额';

  @override
  String get loans_remaining => '剩余';

  @override
  String get loans_paid => '已还';

  @override
  String get loans_logPayment => '记录还款';

  @override
  String get loans_paymentReminder => '还款提醒';

  @override
  String get loans_reminderDay => '提醒日期';

  @override
  String get loans_notes => '备注';

  @override
  String get loans_saveLoan => '保存贷款';

  @override
  String get loans_deleteLoan => '删除贷款';

  @override
  String get loans_settled => '已结清';

  @override
  String loans_durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月',
      one: '1 个月',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => '还款记录';

  @override
  String get loans_noPayments => '暂无还款记录';

  @override
  String get loans_outstandingDebt => '未还债务';

  @override
  String get loans_monthlyObligation => '每月应还';

  @override
  String get backup_loans => '贷款';

  @override
  String get backup_loanPayments => '贷款还款';

  @override
  String get more_yearlyAnalysis => '年度分析';

  @override
  String get more_yearlyAnalysisSub => '逐月现金流预测';

  @override
  String get yearly_title => '年度分析';

  @override
  String get yearly_recurringExp => '定期支出';

  @override
  String get yearly_recurringInc => '定期收入';

  @override
  String get yearly_loans => '贷款还款';

  @override
  String get yearly_borrowed => '借入到期';

  @override
  String get yearly_lentDue => '借出到期';

  @override
  String get yearly_inflow => '流入';

  @override
  String get yearly_outflow => '流出';

  @override
  String get yearly_netFlow => '净流量';

  @override
  String get yearly_totalInflow => '总流入';

  @override
  String get yearly_totalOutflow => '总流出';

  @override
  String get yearly_netCashFlow => '净现金流';

  @override
  String get yearly_noData => '暂无预测活动';

  @override
  String get yearly_noDataSub => '添加定期付款或贷款以查看预测';

  @override
  String get budget_addBudget => '添加预算';

  @override
  String get budget_addGoal => '添加储蓄目标';

  @override
  String get add_transaction_possibleDuplicate => '可能是重复交易';

  @override
  String get add_transaction_goBack => '返回';

  @override
  String get add_transaction_saveAnyway => '仍然保存';

  @override
  String get loans_confirmDeleteLoan => '确定要删除此贷款及其所有还款记录吗？';

  @override
  String get loans_confirmDeletePayment => '确定要删除此还款记录吗？';

  @override
  String get split_transactions_title => '拆分分类';

  @override
  String get split_transactions_addSplit => '添加拆分';

  @override
  String get split_transactions_removeSplit => '删除拆分';

  @override
  String get split_transactions_allocated => '已分配';

  @override
  String get split_transactions_remaining => '剩余';

  @override
  String get split_transactions_fillRemaining => '填满剩余';

  @override
  String get split_transactions_breakdown => '拆分明细';

  @override
  String get split_transactions_mismatchError => '拆分金额必须等于总金额。';

  @override
  String get netWorth_title => '净资产';

  @override
  String get netWorth_subtitle => '跟踪总资产、负债和财富随时间的变化';

  @override
  String get netWorth_current => '当前净资产';

  @override
  String get netWorth_trend => '净资产走势';

  @override
  String get netWorth_totalAssets => '总资产';

  @override
  String get netWorth_totalLiabilities => '总负债';

  @override
  String get netWorth_liquidCash => '现金与银行账户';

  @override
  String get netWorth_goldValuation => '实物黄金';

  @override
  String get netWorth_fixedAssets => '房产与投资';

  @override
  String get netWorth_moneyLent => '借出款项（应收款）';

  @override
  String get netWorth_creditDebt => '信用卡与透支';

  @override
  String get netWorth_loanDebt => '应付贷款';

  @override
  String get netWorth_moneyBorrowed => '借入款项（应付款）';

  @override
  String get netWorth_assetBreakdown => '资产分布';

  @override
  String get netWorth_liabilityBreakdown => '负债分布';

  @override
  String get netWorth_noHistory => '随着记录每日快照，净资产历史将随时间自动建立。';

  @override
  String get netWorth_debtRatio => '负债率';

  @override
  String get netWorth_history => '快照历史';

  @override
  String get creditCard_utilization => '额度使用率';

  @override
  String get creditCard_availableCredit => '可用额度';

  @override
  String get creditCard_limit => '信用额度';

  @override
  String get creditCard_statementBalance => '账单金额';

  @override
  String get creditCard_unbilledBalance => '未出账单';

  @override
  String get creditCard_payBill => '偿还信用卡';

  @override
  String get creditCard_allCaughtUp => '已全额还清！暂无待还账单';

  @override
  String get creditCard_payBillTitle => '还款信用卡账单';

  @override
  String get creditCard_payFromAccount => '扣款账户';

  @override
  String get creditCard_paymentAmount => '还款金额';

  @override
  String get creditCard_fullStatement => '账单金额';

  @override
  String get creditCard_fullBalance => '总欠款';

  @override
  String get creditCard_minPayment => '最低还款额';

  @override
  String get creditCard_customAmount => '自定义金额';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return '已向 $cardName 还款 $amount';
  }

  @override
  String get creditCard_insufficientFunds => '还款金额超过可用余额';

  @override
  String get creditCard_invalidAmount => '请输入有效的还款金额';

  @override
  String get onboarding_skipForNow => '暂时跳过';

  @override
  String get accounts_cardHolderOptional => '持卡人姓名（可选）';

  @override
  String get accounts_last4Digits => '卡号后4位';

  @override
  String get accounts_expiryDate => '到期日 (MM/YY)';

  @override
  String get accounts_creditLimitOptional => '信用额度（可选）';

  @override
  String get accounts_minPaymentOptional => '最低还款额（可选）';

  @override
  String get accounts_statementDayOptional => '账单日（可选）';

  @override
  String get accounts_statementDayExample => '例如：20';

  @override
  String get accounts_dueDayOptional => '还款日（可选）';

  @override
  String get accounts_dueDayExample => '例如：10';

  @override
  String get accounts_linkedAccountOptional => '关联银行账户（可选）';

  @override
  String get accounts_cardHolderHeader => '持卡人';

  @override
  String get accounts_expHeader => '到期';

  @override
  String get accounts_notifyOnDueDate => '将在还款日向您发送提醒';

  @override
  String get accounts_notifyWhenDue => '在还款到期时接收提醒';

  @override
  String get accounts_remind2DaysBeforeDesc => '在还款到期前 2 天接收提前提醒';

  @override
  String transactions_selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $count 项',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => '更改分类';

  @override
  String get transactions_deleteSelected => '删除选中项';

  @override
  String get transactions_advancedFilters => '高级筛选';

  @override
  String get transactions_clearAll => '清空全部';

  @override
  String get transactions_amountRange => '金额范围';

  @override
  String get transactions_minAmount => '最小金额';

  @override
  String get transactions_maxAmount => '最大金额';

  @override
  String get transactions_applyFilters => '应用筛选';

  @override
  String get presets_presetName => '预设名称（例如：早晨咖啡）';

  @override
  String get presets_defaultAmount => '默认金额';

  @override
  String get savings_goalName => '目标名称';

  @override
  String get savings_goalNameHint => '例如：新车、度假';

  @override
  String get savings_targetAmount => '目标金额';

  @override
  String get savings_targetDateOptional => '目标日期（可选）';

  @override
  String get savings_selectDate => '选择日期';

  @override
  String get savings_amountRequired => '金额不能为空';

  @override
  String get savings_noteOptional => '备注（可选）';

  @override
  String get loans_skipInstallment => '跳过下一次贷款还款？';

  @override
  String get recurring_confirmDelete => '确定要删除此周期性付款吗？';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'PDF 财务报告';

  @override
  String get export_pdfNoTransactions => '在所选日期范围内未记录任何交易。';

  @override
  String get savings_saved => '已存';

  @override
  String get export_pdfDate => '日期';

  @override
  String get export_pdfDescription => '描述';

  @override
  String get accounts_noCardsYet => '无卡片';

  @override
  String get accounts_tapToAddCard => '点击 + 添加第一张卡片';

  @override
  String get savings_noGoalsYet => '暂无储蓄目标';

  @override
  String get savings_tapToAddGoal => '点击 + 设定新目标';

  @override
  String get netWorth_recordSnapshot => '记录快照';

  @override
  String get netWorth_snapshotRecorded => '快照已记录';

  @override
  String get savings_noContributionsYet => '暂无存入记录';

  @override
  String get creditCard_closesStatementBillingCycle => '结清当期对账单计费周期';

  @override
  String get creditCard_clearsTotalDebt => '全额还清卡片所有欠款';

  @override
  String get creditCard_requiredMinPayment => '最低还款额';

  @override
  String get creditCard_specifyCustomAmount => '指定自定义还款金额';

  @override
  String common_itemDeleted(String name) {
    return '已删除 \"$name\"';
  }

  @override
  String get common_accountDeleted => '账户已删除';

  @override
  String get common_cardDeleted => '卡片已删除';

  @override
  String get common_transactionDeleted => '交易已删除';

  @override
  String get common_recordDeleted => '记录已删除';

  @override
  String get loans_skippedInstallment => '已跳过本期贷款分期';

  @override
  String loans_loggedPayment(String amount) {
    return '已记录 $amount 的还款';
  }

  @override
  String get loans_notificationsPermissionRequired => '需要通知权限';

  @override
  String get creditCard_selectFundingAccount => '请选择扣款账户';

  @override
  String get presets_presetUpdated => '预设已更新';

  @override
  String get presets_presetAdded => '预设已添加';

  @override
  String get presets_presetDeleted => '预设已删除';

  @override
  String transactions_deletedCount(int count) {
    return '已删除 $count 个项目';
  }

  @override
  String get split_atLeastTwoCategories => '拆分至少需要 2 个类别。';

  @override
  String get split_categoryAndAmountRequired => '每个拆分项必须有类别且金额大于 0。';

  @override
  String get presets_addQuickPresets => '添加一键快捷预设';

  @override
  String get presets_quickPresetsDesc => '一键记录日常咖啡、通勤或用餐';

  @override
  String presets_loggedPreset(String title, String amount) {
    return '已记录 $title ($amount)';
  }

  @override
  String get presets_createPreset => '创建预设';

  @override
  String get presets_editQuickPreset => '编辑快捷预设';

  @override
  String get presets_newQuickPreset => '新建快捷预设';

  @override
  String get savings_addContribution => '存入资金';

  @override
  String get savings_withdrawFromGoal => '从目标取出';

  @override
  String get savings_contribution => '存入';

  @override
  String get savings_withdrawal => '取款';

  @override
  String get savings_unknownAccount => '未知账户';

  @override
  String get savings_fromAccount => '转出账户';

  @override
  String get savings_toAccount => '转入账户';

  @override
  String get presets_quickLog => '快捷记录';

  @override
  String accounts_dueOnDay(int day) {
    return '到期日：$day号';
  }

  @override
  String get accounts_cannotDeleteAccount => '无法删除账户';

  @override
  String get common_ok => '确定';

  @override
  String get certificates_title => '定期存款与大额存单';

  @override
  String get certificates_addCertificate => '添加存单';

  @override
  String get certificates_editCertificate => '编辑存单';

  @override
  String get certificates_noCertificates => '暂无存单';

  @override
  String get certificates_active => '进行中';

  @override
  String get certificates_matured => '已到期';

  @override
  String get certificates_amount => '本金金额';

  @override
  String get certificates_collectionType => '付息方式';

  @override
  String get certificates_collectedSoFar => '已收利息';

  @override
  String get certificates_expectedTotal => '预计总收益';

  @override
  String get certificates_startDate => '起息日';

  @override
  String get certificates_endDate => '到期日';

  @override
  String get certificates_redeem => '支取 / 赎回存单';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return '确定要提前赎回 \"$name\" 吗？本金 $amount 将原路退回至您的银行账户。';
  }

  @override
  String get certificates_redeemedSuccess => '存单已赎回，本金已成功退回。';

  @override
  String get certificates_name => '存单名称';

  @override
  String get certificates_interestRate => '年化利率 (%)';

  @override
  String get certificates_linkedBankAccount => '关联银行账户';

  @override
  String get certificates_periodicYield => '每期利息收益';

  @override
  String get certificates_paymentReminder => '利息派发提醒通知';

  @override
  String get certificates_reminderTime => '提醒时间';

  @override
  String get certificates_reminder2DaysBefore => '提前2天提醒';

  @override
  String get certificates_deleteCertificate => '删除存单';

  @override
  String get certificates_confirmDeleteCertificate =>
      '确定要删除此存单吗？所有关联的本金与利息交易都将被清除，资金将退回您的账户。';

  @override
  String get certificates_deleted => '存单已删除';

  @override
  String get onboarding_stayOnTopOfFinances => '随时掌控您的财务';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      '开启准时提醒，不再错过账单还款、还款日或预算超支提醒。';

  @override
  String get onboarding_featureBillTitle => '账单与还款日提醒';

  @override
  String get onboarding_featureBillDesc => '在信用卡账单日与贷款还款日前收到贴心提醒。';

  @override
  String get onboarding_featureBudgetTitle => '预算监控提醒';

  @override
  String get onboarding_featureBudgetDesc => '当类别支出达到预算的80%或100%时即刻收到预警通知。';

  @override
  String get onboarding_featureRecurringTitle => '周期性订阅';

  @override
  String get onboarding_featureRecurringDesc => '在定期账单和会员服务自动续费前提前知晓。';

  @override
  String get onboarding_allowNotifications => '允许通知';

  @override
  String get onboarding_maybeLater => '稍后再说';

  @override
  String get categories_subcategories => '子分类';

  @override
  String get categories_addSubcategory => '添加子分类';

  @override
  String get categories_parentCategory => '父级分类';

  @override
  String get categories_noneRoot => '无（顶级分类）';

  @override
  String get categories_ignoredBadge => '已忽略';

  @override
  String get categories_excludeFromTotals => '不计入总计';

  @override
  String get categories_excludeFromTotalsSub => '在预算和每日支出总计中隐藏';

  @override
  String get statistics_byCategory => '按分类';

  @override
  String get statistics_bySubcategory => '按子分类';

  @override
  String get backup_importFromTrackWallet => '从 TrackWallet 导入 (.csv)';

  @override
  String backup_importedTransactions(int count) {
    return '成功导入 $count 笔交易！';
  }

  @override
  String get onboarding_restoreTrackWallet => '从 TrackWallet 导入 (.csv)';

  @override
  String get transfer_categoryLocked => '转账（唯一默认分类）';

  @override
  String get loans_noLoans => '暂无贷款记录';

  @override
  String get loans_noLoansSub => '点击 + 记录房贷、个人贷款或分期付款';

  @override
  String get certificates_noCertificatesSub => '点击 + 追踪定期存款和存单';

  @override
  String get common_undo => '撤销';

  @override
  String get common_close => '关闭';

  @override
  String get common_required => '必填';

  @override
  String get common_invalid => '无效';

  @override
  String get common_none => '无';

  @override
  String common_enabledAt(String time) {
    return '已启用 ($time)';
  }

  @override
  String get common_disabled => '已禁用';

  @override
  String get freq_daily => '每日';

  @override
  String get freq_yearly => '每年';

  @override
  String recurring_transfers(Object count) {
    return '转账 ($count)';
  }

  @override
  String get recurring_transfer => '转账';

  @override
  String get recurring_transferCaps => '转账';

  @override
  String get recurring_noRecurringTransfers => '暂无定期转账';

  @override
  String recurring_subtitleCount(int count) {
    return '$count 项订阅与定期收支';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / 周';
  }

  @override
  String get recurring_perMonth => '/ 月';

  @override
  String get recurring_fromAccount => '转出账户';

  @override
  String get recurring_toAccount => '转入账户';

  @override
  String recurring_targetAmount(String currency) {
    return '目标金额 ($currency)';
  }

  @override
  String get recurring_autoPayAt => '自动支付时间';

  @override
  String get recurring_autoPayOnDueDate => '到期自动入账';

  @override
  String get recurring_autoPayEnabledSub => '到期时自动记账';

  @override
  String get recurring_autoPayDisabledSub => '到期时自动记录此笔收支';

  @override
  String get recurring_autoPayTime => '自动入账时间';

  @override
  String get recurring_reminderEnabledSub => '将在到期当天提醒您';

  @override
  String get recurring_reminderDisabledSub => '在付款到期时接收提醒';

  @override
  String get recurring_earlyReminderEnabledSub => '提前 2 天在同一时间发送额外提醒';

  @override
  String get recurring_earlyReminderDisabledSub => '在到期前 2 天也发送提醒';

  @override
  String get recurring_addRecurringBtn => '添加定期项目';

  @override
  String get recurring_paymentDetails => '付款详情';

  @override
  String get recurring_linkedAccount => '关联账户';

  @override
  String get recurring_deletedAccount => '已删除的账户';

  @override
  String get recurring_frequency => '频率';

  @override
  String get recurring_type => '类型';

  @override
  String get recurring_startDate => '开始日期';

  @override
  String get recurring_nextDueDate => '下次到期日';

  @override
  String get recurring_autoPay => '自动支付';

  @override
  String get recurring_reminder => '提醒';

  @override
  String get recurring_endDate => '结束日期';

  @override
  String get recurring_totalValue => '总价值';

  @override
  String get recurring_notes => '备注';

  @override
  String get recurring_upcomingPayments => '待付期次';

  @override
  String recurring_remainingCount(int count) {
    return '剩余 $count 期';
  }

  @override
  String get recurring_allInstallmentsCompleted => '全部分期已完成';

  @override
  String recurring_installmentOf(int num, int total) {
    return '第 $num/$total 期';
  }

  @override
  String get recurring_paymentPaid => '已付款';

  @override
  String get recurring_paymentSkipped => '已跳过';

  @override
  String get presets_transfer => '转账';

  @override
  String get presets_selectDifferentAccounts => '请选择不同的转出和转入账户。';

  @override
  String presets_targetAmountOptional(String currency) {
    return '$currency 目标金额（可选）';
  }

  @override
  String get transactions_transfers => '转账';

  @override
  String transactions_selectedItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已选择 $count 项',
    );
    return '$_temp0';
  }

  @override
  String transactions_entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔记录',
    );
    return '$_temp0';
  }

  @override
  String get transactions_clearSelection => '取消选择';

  @override
  String get transactions_transferTitle => '转账交易';

  @override
  String get transactions_transferBody =>
      '此交易属于账户互转，为保持余额一致，不支持单独修改单边记录。是否删除整笔转账？';

  @override
  String get transactions_deleteTransfer => '删除转账';

  @override
  String get transactions_transferDeleted => '转账已删除';

  @override
  String get transactions_certTitle => '存单交易';

  @override
  String get transactions_certBody => '此交易关联了定期存款/存单。为保持本金和收益账目同步，请前往存单页面进行管理。';

  @override
  String get transactions_viewCertificate => '查看存单';

  @override
  String get transactions_openCertificates => '打开存单';

  @override
  String get transactions_loanFallback => '贷款';

  @override
  String get transactions_loanPayment => '贷款还款';

  @override
  String get transactions_goalContribution => '目标存入';

  @override
  String get transactions_goalWithdrawal => '目标取出';

  @override
  String get calendar_repayment => '还款';

  @override
  String accounts_subtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个账户',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => '账户';

  @override
  String get accounts_tabCards => '银行卡';

  @override
  String get accounts_addCardBtn => '添加银行卡';

  @override
  String get accounts_addNewCardBtn => '添加新银行卡';

  @override
  String get accounts_editCard => '编辑银行卡';

  @override
  String get accounts_cardNameHint => '卡片名称（如 Visa 白金卡）';

  @override
  String get accounts_debitCard => '借记卡';

  @override
  String get accounts_prepaidCard => '预付卡';

  @override
  String get accounts_pinToWidget => '固定到小组件';

  @override
  String get accounts_unpinFromWidget => '从小组件取消固定';

  @override
  String get accounts_maxPinnedWarning => '最多只能固定 3 个账户';

  @override
  String get accounts_selectLinkedBank => '请为此借记卡选择关联的银行账户。';

  @override
  String get accounts_debitSharesBalance => '借记卡与其关联的银行账户共享余额。';

  @override
  String get accounts_linkedBankRequired => '关联银行账户（必填）';

  @override
  String get accounts_amountCurrentlyOwed => '当前待还金额';

  @override
  String get accounts_initialAmountOwed => '初始待还金额';

  @override
  String get accounts_cardDebtHint => '输入此卡当前欠款金额（将记录为负债）';

  @override
  String accounts_nextCycleCloses(int day) {
    return '下个账单周期约在每月 $day 日结算';
  }

  @override
  String accounts_spotPriceLabel(int karat) {
    return '现货金价（${karat}K黄金/克）';
  }

  @override
  String get accounts_weightTimesPurity => '重量 × 纯度';

  @override
  String accounts_blockDeleteRecurring(int count) {
    return '此账户有 $count 个活跃的定期收支，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeleteLoans(int count) {
    return '此账户有 $count 个活跃贷款，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeleteCertificates(int count) {
    return '此账户有 $count 份未结存单，请先赎回或删除。';
  }

  @override
  String accounts_blockDeleteLended(int count) {
    return '此账户有 $count 条未结清借贷记录，请先结清。';
  }

  @override
  String accounts_blockDeleteSavings(int count) {
    return '此账户被 $count 笔储蓄供款引用，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeletePresets(int count) {
    return '此账户被 $count 个快捷预设使用，请先重新分配或删除。';
  }

  @override
  String accounts_blockDeleteCards(int count) {
    return '此账户关联了 $count 张银行卡，请先取消关联或删除。';
  }

  @override
  String get add_transaction_selectAccountOrCard => '请选择账户或银行卡。';

  @override
  String get add_transaction_balanced => '已平衡';

  @override
  String add_transaction_similarExists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已存在 $count 笔相似交易：',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(int budgets, int goals) {
    return '$budgets 个预算 · $goals 个目标';
  }

  @override
  String get budget_savingsGoalsCaps => '储蓄目标';

  @override
  String budget_percentSaved(String percent) {
    return '已存 $percent%';
  }

  @override
  String budget_ofTarget(String amount) {
    return '目标 $amount';
  }

  @override
  String get budget_goalsTab => '目标';

  @override
  String get budget_completed => '已完成';

  @override
  String get savings_newGoal => '新建储蓄目标';

  @override
  String get savings_editGoal => '编辑储蓄目标';

  @override
  String get certificates_activePrincipal => '在投本金';

  @override
  String get certificates_activeCount => '持有数量';

  @override
  String certificates_linkedBank(String name) {
    return '关联账户：$name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return '收益：$amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return '到期日：$date';
  }

  @override
  String get certificates_settledCaps => '已结清';

  @override
  String get certificates_activeCaps => '持有中';

  @override
  String get certificates_annualRate => '年利率';

  @override
  String get certificates_periodicYieldLabel => '每期收益';

  @override
  String get certificates_maturedAndSettled => '已到期并结清';

  @override
  String get certificates_payoutOverride => '收益（手动覆盖）';

  @override
  String get certificates_dayRange => '日期（1-31日）';

  @override
  String get certificates_noBankAccounts => '没有可用的银行账户，请先创建一个银行账户以接收收益。';

  @override
  String get certificates_selectLinkedBank => '请选择关联的银行账户。';

  @override
  String get creditCard_noFundingAccounts => '没有可用于还款的银行或现金账户。';

  @override
  String get creditCard_processing => '处理中...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return '还款 $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth => '本月贷款/债务还款';

  @override
  String get insights_spendingForecast => '支出预测';

  @override
  String get insights_forecastPrefix => '按此速度，您还将支出 ';

  @override
  String insights_forecastSuffix(String month, int days) {
    return '，至$month月底（剩余 $days 天）。';
  }

  @override
  String get insights_forecastDisclaimer => '基于当前已发生的支出估算，不含未到期的定期账单。';

  @override
  String insights_forecastAccuracy(int days) {
    return '基于本月前 $days 天数据 — 越到月末越准确。';
  }

  @override
  String insights_projAmount(String amount) {
    return '预计：$amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return '（占预算的 $percent%）';
  }

  @override
  String get insights_outstanding => '待还本息';

  @override
  String get insights_monthlyObligation => '每月还款';

  @override
  String get loans_principal => '贷款本金';

  @override
  String get loans_interestRate => '利率';

  @override
  String get loans_duration => '期限';

  @override
  String get loans_transferTo => '放款入账账户';

  @override
  String get loans_payFrom => '还款扣款账户';

  @override
  String loans_dueDayTime(int day, String time) {
    return '到期：每月 $day 日 $time';
  }

  @override
  String more_activeCount(int count) {
    return '$count 个活跃';
  }

  @override
  String more_toolsSubtitle(int count) {
    return '$count 项实用工具与偏好设置';
  }

  @override
  String get more_totalWealthCaps => '总资产净值';

  @override
  String get more_liveNetWorthSub => '汇总所有账户与资产的实时净资产';

  @override
  String more_assetsAmount(String amount) {
    return '资产：$amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return '负债：$amount';
  }

  @override
  String get netWorth_debtFree => '无负债';

  @override
  String get netWorth_showLess => '收起';

  @override
  String netWorth_showAll(int count) {
    return '查看全部 ($count)';
  }

  @override
  String get netWorth_zeroLiabilities => '暂无负债记录！当前总欠款为 0.00。';

  @override
  String get netWorth_lentDebts => '借出 / 借款';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return '资产：$assets · 账户：$accounts';
  }

  @override
  String get onboarding_nameRequired => '请输入名称';

  @override
  String get onboarding_popularCurrencies => '常用货币';

  @override
  String get onboarding_debitCardNextStep => '您可以在下一步为此银行账户添加一张借记卡';

  @override
  String get onboarding_addDebitCardTitle => '添加借记卡';

  @override
  String get onboarding_addDebitCardDesc => '将借记卡关联到您的新银行账户，轻松记录日常消费。';

  @override
  String get onboarding_cardName => '卡片名称';

  @override
  String get onboarding_cardholderName => '持卡人姓名';

  @override
  String get onboarding_last4Digits => '卡号后四位';

  @override
  String get onboarding_cardColor => '卡片颜色';

  @override
  String wrapped_zeroSpendOfDays(int total) {
    return '共 $total 天中零消费天数';
  }

  @override
  String get wrapped_savingsRateLabel => '储蓄率';

  @override
  String get wrapped_topCategoryLabel => '最高支出分类';

  @override
  String get wrapped_zeroSpendDaysLabel => '零消费日';

  @override
  String get wrapped_footerTag => '★ 私密离线 · 财务尽在掌握 ★';

  @override
  String get yearly_tapToExpand => '点击展开';

  @override
  String get yearly_noDataBadge => '暂无数据';

  @override
  String get export_formatHeader => '导出格式';

  @override
  String export_pdfPeriod(String range) {
    return '周期：$range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return '货币：$currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return '生成日期：$date';
  }

  @override
  String export_pdfPageOf(int page, int total) {
    return '第 $page 页，共 $total 页';
  }

  @override
  String get export_pdfTotalAssets => '总资产';

  @override
  String get export_pdfTotalLiabilities => '总负债';

  @override
  String get export_pdfCurrentNetWorth => '当前净资产';

  @override
  String get export_pdfCategory => '分类';

  @override
  String export_pdfAmountHeader(String currency) {
    return '金额 ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '占总支出比例';

  @override
  String get backup_encryptedTitle => '加密备份';

  @override
  String get backup_encryptedPrompt => '请输入加密此备份文件所用的密码：';

  @override
  String get backup_password => '密码';

  @override
  String get backup_confirmPassword => '确认密码';

  @override
  String get backup_decryptContinue => '解密并继续';

  @override
  String get backup_chooseRestoreMode => '选择恢复模式';

  @override
  String get backup_chooseRestoreModeDesc => '选择恢复全部备份数据，还是仅恢复指定的财务数据。';

  @override
  String get backup_selectiveRestore => '选择性恢复';

  @override
  String get backup_selectiveRestoreDesc => '仅恢复所选数据项，保留您现有的其他账户和设置不变。';

  @override
  String get backup_fullRestore => '完整恢复';

  @override
  String get backup_fullRestoreDesc => '用备份文件完全替换当前所有数据库表与设置。';

  @override
  String get backup_selectiveBackup => '选择性备份';

  @override
  String get backup_selectiveBackupBtn => '选择性备份...';

  @override
  String get backup_selectiveBackupDesc => '选择要导出到备份压缩包的财务数据项。';

  @override
  String get backup_selectedRestoredSuccess => '所选数据恢复成功！';

  @override
  String get backup_savingsGoals => '储蓄目标';

  @override
  String get backup_savingsContributions => '储蓄供款';

  @override
  String get backup_encryptionDisabled => '备份加密已禁用';

  @override
  String get backup_encryptionEnabled => '备份加密已启用';

  @override
  String backup_encryptionFailed(String error) {
    return '启用加密失败：$error';
  }

  @override
  String get backup_encryptAutoTitle => '加密自动备份';

  @override
  String get backup_encryptAutoDesc => '使用 AES-GCM-256 加密自动备份。若忘记密码，备份将无法恢复。';

  @override
  String get backup_passwordEmpty => '密码不能为空';

  @override
  String get backup_passwordsMismatch => '两次输入的密码不一致';

  @override
  String get backup_setPassword => '设置密码';

  @override
  String backup_autoCreated(String file) {
    return '自动备份已创建：$file';
  }

  @override
  String backup_autoFailed(String error) {
    return '自动备份失败：$error';
  }

  @override
  String get backup_nightlySchedule => '每晚约凌晨 2:00 备份至所选文件夹';

  @override
  String get backup_noFolderSelected => '未选择文件夹';

  @override
  String get backup_keepCopies => '保留备份数：';

  @override
  String get backup_encryptAes => '加密备份 (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return '失败：$error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return '上次：$date ($kb KB)';
  }

  @override
  String get backup_backingUp => '正在备份...';

  @override
  String get backup_backUpNow => '立即备份';

  @override
  String get backup_androidIdleNote => '约于凌晨 2:00 运行。设备休眠时 Android 可能会延迟执行。';

  @override
  String get backup_selectAll => '全选';

  @override
  String get backup_deselectAll => '取消全选';

  @override
  String get backup_selectiveSaved => '选择性备份已保存！';

  @override
  String backup_exportFailed(String error) {
    return '导出失败：$error';
  }

  @override
  String backup_exportSelected(int count) {
    return '导出已选 ($count) 项';
  }

  @override
  String backup_restoreSelected(int count) {
    return '恢复已选 ($count) 项';
  }

  @override
  String get backup_selectiveRestoreNote => '仅恢复选定项目，其余账户、交易与设置保持不变。';

  @override
  String backup_countInBackup(int count) {
    return '备份中含 $count 条';
  }

  @override
  String get backup_entityTxSplitsPresets => '交易、拆分与快捷预设';

  @override
  String get backup_entityRecurringHistory => '定期收支与历史记录';

  @override
  String get backup_entityLoansPayments => '贷款与还款记录';

  @override
  String get backup_entityLentContacts => '借贷记录与联系人';

  @override
  String get backup_entityAssetsValuables => '资产与贵重物品';

  @override
  String get backup_entityWishlistGoals => '愿望清单与储蓄目标';

  @override
  String get common_perDay => '/ 天';

  @override
  String common_daysShort(int count) {
    return '$count天';
  }

  @override
  String get common_splitCaps => '拆分';

  @override
  String budget_deletedCategory(String name) {
    return '已删除 $name';
  }

  @override
  String get loans_paymentDeleted => '已删除付款';

  @override
  String certificates_collectionDayLabel(String frequency, int day) {
    return '$frequency (第$day天)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $date $amount$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return '信用卡账单还款 — $name';
  }

  @override
  String get onboarding_defaultBankName => '主银行卡';

  @override
  String get onboarding_defaultCardholder => 'EXPENSY 会员';

  @override
  String get onboarding_defaultUser => '用户';

  @override
  String get export_excelSheetName => '交易记录';

  @override
  String get export_headerDate => '日期';

  @override
  String get export_headerDescription => '描述';

  @override
  String get export_headerType => '类型';

  @override
  String get export_headerAmount => '金额';

  @override
  String get export_headerCurrency => '货币';

  @override
  String get export_headerAccount => '账户';

  @override
  String get export_headerCategory => '类别';

  @override
  String get export_headerSubcategory => '子类别';

  @override
  String get export_headerNote => '备注';

  @override
  String get cat_food_exp => '餐饮美食';

  @override
  String get cat_transport => '交通出行';

  @override
  String get cat_shopping => '购物消费';

  @override
  String get cat_bills => '账单水电';

  @override
  String get cat_health => '医疗健康';

  @override
  String get cat_entertainment => '休闲娱乐';

  @override
  String get cat_education => '教育学习';

  @override
  String get cat_personal => '个人护理';

  @override
  String get cat_salary => '工资收入';

  @override
  String get cat_freelance => '自由职业';

  @override
  String get cat_investments => '投资收益';

  @override
  String get cat_gifts => '礼金礼品';

  @override
  String get cat_other_inc => '其他收入';

  @override
  String get cat_other_exp => '其他支出';

  @override
  String get cat_sys_transfer => '转账';

  @override
  String get cat_sys_investment => '理财投资';

  @override
  String get sub_groceries => '生鲜杂货';

  @override
  String get sub_restaurants => '餐厅堂食';

  @override
  String get sub_delivery => '外卖配送';

  @override
  String get sub_coffee_tea => '咖啡茶饮';

  @override
  String get sub_fuel => '燃油充电';

  @override
  String get sub_public_transit => '公共交通';

  @override
  String get sub_taxi_ride => '打车出行';

  @override
  String get sub_maintenance => '车辆保养';

  @override
  String get sub_parking_tolls => '停车过路费';

  @override
  String get sub_clothing => '服饰鞋包';

  @override
  String get sub_electronics => '数码电子';

  @override
  String get sub_home_furniture => '家居家具';

  @override
  String get sub_gifts => '礼品礼物';

  @override
  String get sub_electricity => '电费';

  @override
  String get sub_internet => '宽带网络';

  @override
  String get sub_water => '水费';

  @override
  String get sub_phone => '话费通讯';

  @override
  String get sub_medicine => '药品';

  @override
  String get sub_doctor => '诊疗挂号';

  @override
  String get sub_movies => '电影';

  @override
  String get sub_games => '游戏';

  @override
  String get sub_subscriptions => '会员订阅';

  @override
  String get notif_overBudgetTitle => '🚨 超出预算';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — 超出您的$period限额 $amount';
  }

  @override
  String get notif_goalReachedTitle => '🎉 目标已达成';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return '您已达成「$name」的目标 $amount！';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 存单收益到期';

  @override
  String get notif_certPayoutUpcomingTitle => '📈 即将到期的存单收益';

  @override
  String notif_certPayoutBody(String name) {
    return '$name 的利息收益今日到期。';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return '$name 的利息收益将于 2 天后到期。';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 账单今日到期';

  @override
  String get notif_creditBillDueSoonTitle => '💳 账单即将到期';

  @override
  String get notif_dailyReminderTitle => '📝 每日记账提醒';

  @override
  String get notif_dailyReminderBody => '别忘了记录今天的消费。';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji 到期: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 贷款还款到期';

  @override
  String notif_loanPaymentDueBody(String name) {
    return '$name 的分期付款今日到期。';
  }

  @override
  String get notif_autoBackupFailedTitle => '自动备份失败';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy 无法创建计划备份: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return '有 $amount 转账到期';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return '有 $amount 收入到期';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return '有 $amount 付款到期';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return '您的 $name 账单今日到期。';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return '您的 $name 账单将在 2 天后到期。';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '您借给 $name 的 $amount 今日到期';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '您向 $name 借入的 $amount 今日到期';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return '$amount 转账将在 2 天后到期';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return '预计 2 天后收入 $amount';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return '$amount 将在 2 天后到期';
  }

  @override
  String get currency_USD => '美元';

  @override
  String get currency_EUR => '欧元';

  @override
  String get currency_GBP => '英镑';

  @override
  String get currency_BRL => '巴西雷亚尔';

  @override
  String get currency_PEN => '秘鲁索尔';

  @override
  String get currency_MXN => '墨西哥比索';

  @override
  String get currency_COP => '哥伦比亚比索';

  @override
  String get currency_CLP => '智利比索';

  @override
  String get currency_ARS => '阿根廷比索';

  @override
  String get currency_CAD => '加拿大元';

  @override
  String get currency_AUD => '澳大利亚元';

  @override
  String get currency_EGP => '埃及镑';

  @override
  String get currency_SAR => '沙特里亚尔';

  @override
  String get currency_AED => '阿联酋迪拉姆';

  @override
  String get currency_KWD => '科威特第纳尔';

  @override
  String get currency_QAR => '卡塔尔里亚尔';

  @override
  String get currency_BHD => '巴林第纳尔';

  @override
  String get currency_OMR => '阿曼里亚尔';

  @override
  String get currency_JOD => '约旦第纳尔';

  @override
  String get currency_MAD => '摩洛哥迪拉姆';

  @override
  String get currency_TND => '突尼斯第纳尔';

  @override
  String get currency_LYD => '利比亚第纳尔';

  @override
  String get currency_DZD => '阿尔及利亚第纳尔';

  @override
  String get currency_SDG => '苏丹镑';

  @override
  String get currency_NGN => '尼日利亚奈拉';

  @override
  String get currency_GHS => '加纳塞地';

  @override
  String get currency_KES => '肯尼亚先令';

  @override
  String get currency_ZAR => '南非兰特';

  @override
  String get currency_ETB => '埃塞俄比亚比尔';

  @override
  String get currency_TZS => '坦桑尼亚先令';

  @override
  String get currency_UGX => '乌干达先令';

  @override
  String get currency_RWF => '卢旺达法郎';

  @override
  String get currency_XOF => '西非法郎';

  @override
  String get currency_XAF => '中非法郎';

  @override
  String get currency_MZN => '莫桑比克梅蒂卡尔';

  @override
  String get currency_ZMW => '赞比亚克瓦查';

  @override
  String get currency_JPY => '日元';

  @override
  String get currency_CNY => '人民币';

  @override
  String get currency_INR => '印度卢比';

  @override
  String get currency_KRW => '韩元';

  @override
  String get currency_IDR => '印尼盾';

  @override
  String get currency_MYR => '马来西亚林吉特';

  @override
  String get currency_SGD => '新加坡元';

  @override
  String get currency_THB => '泰铢';

  @override
  String get currency_VND => '越南盾';

  @override
  String get currency_PHP => '菲律宾比索';

  @override
  String get currency_PKR => '巴基斯坦卢比';

  @override
  String get currency_BDT => '孟加拉塔卡';

  @override
  String get currency_LKR => '斯里兰卡卢比';

  @override
  String get currency_NPR => '尼泊尔卢比';

  @override
  String get currency_MMK => '缅甸元';

  @override
  String get currency_TWD => '新台币';

  @override
  String get currency_HKD => '港元';

  @override
  String get currency_ILS => '以色列新谢克尔';

  @override
  String get currency_TRY => '土耳其里拉';

  @override
  String get currency_CHF => '瑞士法郎';

  @override
  String get currency_SEK => '瑞典克朗';

  @override
  String get currency_NOK => '挪威克朗';

  @override
  String get currency_DKK => '丹麦克朗';

  @override
  String get currency_PLN => '波兰兹罗提';

  @override
  String get currency_CZK => '捷克克朗';

  @override
  String get currency_HUF => '匈牙利福林';

  @override
  String get currency_RON => '罗马尼亚列伊';

  @override
  String get currency_BGN => '保加利亚列弗';

  @override
  String get currency_RUB => '俄罗斯卢布';

  @override
  String get currency_UAH => '乌克兰格里夫纳';

  @override
  String get currency_GEL => '格鲁吉亚拉里';

  @override
  String get currency_AFN => '阿富汗尼';

  @override
  String get currency_ALL => '阿尔巴尼亚列克';

  @override
  String get currency_AMD => '亚美尼亚德拉姆';

  @override
  String get currency_AOA => '安哥拉宽扎';

  @override
  String get currency_AWG => '阿鲁巴弗罗林';

  @override
  String get currency_AZN => '阿塞拜疆马纳特';

  @override
  String get currency_BAM => '波黑可兑换马克';

  @override
  String get currency_BBD => '巴巴多斯元';

  @override
  String get currency_BIF => '布隆迪法郎';

  @override
  String get currency_BMD => '百慕大元';

  @override
  String get currency_BND => '文莱元';

  @override
  String get currency_BOB => '玻利维亚诺';

  @override
  String get currency_BSD => '巴哈马元';

  @override
  String get currency_BTN => '不丹努尔特鲁姆';

  @override
  String get currency_BWP => '博茨瓦纳普拉';

  @override
  String get currency_BYN => '白俄罗斯卢布';

  @override
  String get currency_BZD => '伯利兹元';

  @override
  String get currency_CDF => '刚果法郎';

  @override
  String get currency_CRC => '哥斯达黎加科朗';

  @override
  String get currency_CUP => '古巴比索';

  @override
  String get currency_CVE => '佛得角埃斯库多';

  @override
  String get currency_DJF => '吉布提法郎';

  @override
  String get currency_DOP => '多米尼加比索';

  @override
  String get currency_ERN => '厄立特里亚纳克法';

  @override
  String get currency_FJD => '斐济元';

  @override
  String get currency_GIP => '直布罗陀镑';

  @override
  String get currency_GMD => '冈比亚达拉西';

  @override
  String get currency_GNF => '几内亚法郎';

  @override
  String get currency_GTQ => '危地马拉格查尔';

  @override
  String get currency_GYD => '圭亚那元';

  @override
  String get currency_HNL => '洪都拉斯伦皮拉';

  @override
  String get currency_HTG => '海地古德';

  @override
  String get currency_IQD => '伊拉克第纳尔';

  @override
  String get currency_IRR => '伊朗里亚尔';

  @override
  String get currency_ISK => '冰岛克朗';

  @override
  String get currency_JMD => '牙买加元';

  @override
  String get currency_KGS => '吉尔吉斯斯坦索姆';

  @override
  String get currency_KHR => '柬埔寨瑞尔';

  @override
  String get currency_KMF => '科摩罗法郎';

  @override
  String get currency_KYD => '开曼群岛元';

  @override
  String get currency_KZT => '哈萨克斯坦坚戈';

  @override
  String get currency_LAK => '老挝基普';

  @override
  String get currency_LBP => '黎巴嫩镑';

  @override
  String get currency_LRD => '利比里亚元';

  @override
  String get currency_LSL => '莱索托洛蒂';

  @override
  String get currency_MDL => '摩尔多瓦列伊';

  @override
  String get currency_MGA => '马达加斯加阿里亚里';

  @override
  String get currency_MKD => '马其顿第纳尔';

  @override
  String get currency_MNT => '蒙古图格里克';

  @override
  String get currency_MOP => '澳门元';

  @override
  String get currency_MRU => '毛里塔尼亚乌吉亚';

  @override
  String get currency_MUR => '毛里求斯卢比';

  @override
  String get currency_MVR => '马尔代夫拉菲亚';

  @override
  String get currency_MWK => '马拉维克瓦查';

  @override
  String get currency_NAD => '纳米比亚元';

  @override
  String get currency_NIO => '尼加拉瓜科多巴';

  @override
  String get currency_NZD => '新西兰元';

  @override
  String get currency_PAB => '巴拿马巴波亚';

  @override
  String get currency_PGK => '巴布亚新几内亚基那';

  @override
  String get currency_PYG => '巴拉圭瓜拉尼';

  @override
  String get currency_RSD => '塞尔维亚第纳尔';

  @override
  String get currency_SBD => '所罗门群岛元';

  @override
  String get currency_SCR => '塞舌尔卢比';

  @override
  String get currency_SHP => '圣赫勒拿镑';

  @override
  String get currency_SLE => '塞拉利昂利昂';

  @override
  String get currency_SOS => '索马里先令';

  @override
  String get currency_SRD => '苏里南元';

  @override
  String get currency_SSP => '南苏丹镑';

  @override
  String get currency_STN => '圣多美和普林西比多布拉';

  @override
  String get currency_SYP => '叙利亚镑';

  @override
  String get currency_SZL => '斯威士兰里兰吉尼';

  @override
  String get currency_TJS => '塔吉克斯坦索莫尼';

  @override
  String get currency_TMT => '土库曼斯坦马纳特';

  @override
  String get currency_TOP => '汤加潘加';

  @override
  String get currency_TTD => '特立尼达和多巴哥元';

  @override
  String get currency_UYU => '乌拉圭比索';

  @override
  String get currency_UZS => '乌兹别克斯坦苏姆';

  @override
  String get currency_VES => '委内瑞拉玻利瓦尔';

  @override
  String get currency_VUV => '瓦努阿图瓦图';

  @override
  String get currency_WST => '萨摩亚塔拉';

  @override
  String get currency_XCD => '东加勒比元';

  @override
  String get currency_XCG => '加勒比盾';

  @override
  String get currency_XPF => '太平洋法郎';

  @override
  String get currency_YER => '也门里亚尔';

  @override
  String get currency_ZWG => '津巴布韦金';

  @override
  String get seed_violet => '紫罗兰';

  @override
  String get seed_blue => '蓝色';

  @override
  String get seed_green => '绿色';

  @override
  String get seed_rose => '玫红';

  @override
  String get seed_amber => '琥珀';

  @override
  String get seed_teal => '青绿';

  @override
  String get seed_orange => '橙色';

  @override
  String get seed_indigo => '靛蓝';

  @override
  String get seed_cyan => '青色';

  @override
  String get seed_pink => '粉色';

  @override
  String get seed_lime => '青柠';

  @override
  String get seed_deep_purple => '深紫';

  @override
  String get seed_crimson => '绯红';

  @override
  String get seed_midnight => '午夜蓝';

  @override
  String get seed_forest => '森林绿';

  @override
  String get seed_mint => '薄荷绿';

  @override
  String get seed_olive => '橄榄绿';

  @override
  String get seed_sage => '鼠尾草绿';

  @override
  String get seed_sky => '天蓝';

  @override
  String get seed_navy => '藏青';

  @override
  String get seed_cobalt => '钴蓝';

  @override
  String get seed_ocean => '海洋蓝';

  @override
  String get seed_coral => '珊瑚色';

  @override
  String get seed_gold => '金色';

  @override
  String get seed_slate => '石板灰';

  @override
  String get seed_magenta => '品红';

  @override
  String get seed_turquoise => '绿松石';

  @override
  String get seed_brown => '棕色';

  @override
  String get seed_lavender => '薰衣草紫';

  @override
  String get catIcon_bank => '银行';

  @override
  String get catIcon_cash => '现金';

  @override
  String get catIcon_card => '卡片';

  @override
  String get catIcon_savings => '储蓄';

  @override
  String get catIcon_investment => '投资';

  @override
  String get catIcon_exchange => '兑换';

  @override
  String get catIcon_wallet => '钱包';

  @override
  String get catIcon_money => '资金';

  @override
  String get catIcon_receipt => '收据';

  @override
  String get catIcon_bill => '账单';

  @override
  String get catIcon_dollar => '美元符号';

  @override
  String get catIcon_gift => '礼物';

  @override
  String get catIcon_food => '餐饮';

  @override
  String get catIcon_coffee => '咖啡';

  @override
  String get catIcon_fastFood => '快餐';

  @override
  String get catIcon_grocery => '生鲜杂货';

  @override
  String get catIcon_home => '家庭';

  @override
  String get catIcon_house => '住宅';

  @override
  String get catIcon_electricity => '电费';

  @override
  String get catIcon_water => '水费';

  @override
  String get catIcon_internet => '网络';

  @override
  String get catIcon_gas => '燃气';

  @override
  String get catIcon_car => '汽车';

  @override
  String get catIcon_bus => '公交';

  @override
  String get catIcon_flight => '航班';

  @override
  String get catIcon_taxi => '出租车';

  @override
  String get catIcon_bike => '自行车';

  @override
  String get catIcon_train => '火车';

  @override
  String get catIcon_shopping => '购物';

  @override
  String get catIcon_cart => '购物车';

  @override
  String get catIcon_clothes => '服饰';

  @override
  String get catIcon_electronics => '电子产品';

  @override
  String get catIcon_health => '健康';

  @override
  String get catIcon_medical => '医疗';

  @override
  String get catIcon_hospital => '医院';

  @override
  String get catIcon_gym => '健身房';

  @override
  String get catIcon_spa => '水疗';

  @override
  String get catIcon_movie => '电影';

  @override
  String get catIcon_gaming => '游戏';

  @override
  String get catIcon_music => '音乐';

  @override
  String get catIcon_book => '书籍';

  @override
  String get catIcon_school => '学校';

  @override
  String get catIcon_sports => '运动';

  @override
  String get catIcon_travel => '旅行';

  @override
  String get catIcon_work => '工作';

  @override
  String get catIcon_business => '商务';

  @override
  String get catIcon_laptop => '笔记本电脑';

  @override
  String get catIcon_people => '人际';

  @override
  String get catIcon_handshake => '合作';

  @override
  String get catIcon_label => '标签';

  @override
  String get catIcon_star => '星标';

  @override
  String get catIcon_trophy => '奖杯';

  @override
  String get catIcon_category => '分类';

  @override
  String get catIcon_pets => '宠物';

  @override
  String get catIcon_child => '儿童';

  @override
  String get catIcon_phone => '手机';

  @override
  String get catIcon_subscription => '订阅';

  @override
  String get catIcon_insurance => '保险';

  @override
  String get catIcon_tax => '税费';

  @override
  String get catIcon_rent => '房租';

  @override
  String get catIcon_salary => '工资';

  @override
  String get catIcon_charity => '慈善';

  @override
  String get catIcon_laundry => '洗衣';

  @override
  String get catIcon_parking => '停车';

  @override
  String get catIcon_ev => '电动车';

  @override
  String get catIcon_repairs => '维修';

  @override
  String get catIcon_salon => '美容美发';

  @override
  String get catIcon_bakery => '烘焙';

  @override
  String get catIcon_drinks => '饮品';

  @override
  String get catIcon_pharmacy => '药店';

  @override
  String get catIcon_dentist => '牙科';

  @override
  String get catIcon_streaming => '流媒体';

  @override
  String get catIcon_camera => '相机';

  @override
  String get catIcon_cloud => '云服务';

  @override
  String get catIcon_shipping => '快递';

  @override
  String get catIcon_cleaning => '清洁';

  @override
  String get catIcon_garden => '园艺';

  @override
  String get catIcon_furniture => '家具';

  @override
  String get catIcon_hotel => '酒店';

  @override
  String get catIcon_beach => '海滩';

  @override
  String get catIcon_security => '安全';

  @override
  String get catIcon_certificate => '存单';

  @override
  String get catIcon_hobby => '爱好';

  @override
  String get catIcon_news => '新闻';

  @override
  String get catIcon_family => '家人';

  @override
  String get catIcon_emergency => '应急';

  @override
  String get catIcon_refund => '退款';

  @override
  String get notifChannel_recurring_name => '定期付款提醒';

  @override
  String get notifChannel_recurring_desc => '账单和定期支出的提醒';

  @override
  String get notifChannel_lended_name => '借出与借入提醒';

  @override
  String get notifChannel_lended_desc => '借出与借入款项到期提醒';

  @override
  String get notifChannel_budget_name => '预算与目标提醒';

  @override
  String get notifChannel_budget_desc => '超出预算和完成目标的即时提醒。';

  @override
  String get notifChannel_daily_name => '每日记账提醒';

  @override
  String get notifChannel_daily_desc => '每晚提醒您记录当日支出。';

  @override
  String get notifChannel_loans_name => '贷款还款提醒';

  @override
  String get notifChannel_loans_desc => '贷款分期到期时提醒';

  @override
  String get notifChannel_credit_name => '信用卡提醒';

  @override
  String get notifChannel_credit_desc => '提醒偿还信用卡账单';

  @override
  String get notifChannel_certificates_name => '定期存款提醒';

  @override
  String get notifChannel_certificates_desc => '存款证或定期收益发放到期提醒';

  @override
  String get notifChannel_invoices_name => '保修提醒';

  @override
  String get notifChannel_invoices_desc => '所购商品保修到期前提醒';

  @override
  String get notifChannel_backup_name => '自动备份提醒';

  @override
  String get notifChannel_backup_desc => '自动备份状态与错误提醒通知';

  @override
  String notif_budgetWarningTitle(int percent) {
    return '预算警告：已使用 $percent%';
  }

  @override
  String notif_budgetWarningBody(
      int percent, String period, String category, String remaining) {
    return '您已使用 $period $category 预算的 $percent%（剩余 $remaining）。';
  }

  @override
  String notif_warrantyExpiresTodayTitle(String title) {
    return '保修今天到期：$title';
  }

  @override
  String notif_warrantyExpiresTodayVendorBody(String vendor) {
    return '您在 $vendor 的保修今天结束。';
  }

  @override
  String get notif_warrantyExpiresTodayBody => '您的保修期今天结束。';

  @override
  String notif_warrantyExpiringSoonTitle(String title) {
    return '保修即将到期：$title';
  }

  @override
  String notif_warrantyExpiringSoonBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '您的保修还剩 $count 天。',
      one: '您的保修还剩 1 天。',
    );
    return '$_temp0';
  }

  @override
  String get common_clear => '清除';

  @override
  String get common_delete => '删除';

  @override
  String get common_share => '分享';

  @override
  String common_karatUnit(int karat) {
    return '${karat}K';
  }

  @override
  String common_gramUnit(String grams) {
    return '$grams 克';
  }

  @override
  String common_goldSpec(int karat, String grams) {
    return '${karat}K · $grams 克';
  }

  @override
  String get common_paused => '已暂停';

  @override
  String get common_pausedCaps => '已暂停';

  @override
  String get common_completedCaps => '已完成';

  @override
  String get common_pause => '暂停';

  @override
  String get common_resume => '恢复';

  @override
  String get common_sort => '排序';

  @override
  String get keypad_showTooltip => '显示键盘';

  @override
  String get keypad_hideTooltip => '隐藏键盘';

  @override
  String get settings_securityAppLock => '安全与应用锁';

  @override
  String get settings_appLockTitle => '应用锁（PIN / 生物识别）';

  @override
  String get settings_appLockProtectedSub => '已使用 PIN 保护';

  @override
  String get settings_appLockProtectedBiometricSub => '已使用 PIN 和生物识别保护';

  @override
  String get settings_appLockDisabledSub => '打开 Expensy 时需要身份验证';

  @override
  String get settings_pinSaveFailed => '无法保存 PIN，请使用 4–6 位数字。';

  @override
  String get settings_changePin => '修改 PIN';

  @override
  String get settings_pinUpdated => 'PIN 已更新。';

  @override
  String get settings_biometricUnlock => '生物识别解锁';

  @override
  String get settings_hideInRecentApps => '在最近任务中隐藏';

  @override
  String get settings_hideInRecentAppsSub => '在多任务视图中隐藏应用预览';

  @override
  String get settings_autoLockTimeout => '自动锁定超时';

  @override
  String get settings_timeoutImmediately => '立即';

  @override
  String get settings_timeout1Min => '1 分钟';

  @override
  String get settings_timeout5Min => '5 分钟';

  @override
  String get settings_timeout15Min => '15 分钟';

  @override
  String get settings_compactLists => '紧凑列表密度';

  @override
  String get settings_compactListsSub => '在交易与定期列表中显示更紧凑的行';

  @override
  String get settings_smartCategorySuggestions => '智能分类建议';

  @override
  String get settings_smartCategorySuggestionsSub => '输入备注时推荐历史分类';

  @override
  String get settings_displayFinancialCycle => '显示与财务周期';

  @override
  String get settings_monthlyCycleStartDay => '月度周期开始日';

  @override
  String settings_monthlyCycleStartDaySub(int day) {
    return '使预算与发薪日对齐（每月第 $day 天）';
  }

  @override
  String settings_dayNumber(int day) {
    return '第 $day 天';
  }

  @override
  String get settings_numberFormatting => '数字格式';

  @override
  String get settings_compactFormatExample => '1.3K';

  @override
  String get settings_defaultStartTab => '默认启动标签页';

  @override
  String get settings_budgetAlertThreshold => '预算提醒阈值';

  @override
  String get settings_rateSyncPolicy => '汇率同步策略';

  @override
  String get settings_rateSyncAppOpen => '打开应用时';

  @override
  String get settings_rateSyncWifiOnly => '仅 Wi-Fi';

  @override
  String get settings_rateSyncManual => '手动';

  @override
  String get settings_reminderControls => '提醒控制';

  @override
  String get settings_recurringBills => '定期账单';

  @override
  String get settings_creditCardDueDates => '信用卡还款日';

  @override
  String get settings_loanInstallments => '贷款分期';

  @override
  String get settings_certificatePayouts => '存款证收益发放';

  @override
  String get settings_lentBorrowedDues => '借出 / 借入到期';

  @override
  String get settings_invoiceWarranties => '发票保修';

  @override
  String get settings_dangerZone => '危险区域';

  @override
  String get settings_resetAllData => '重置所有数据';

  @override
  String get settings_resetAllDataSub => '清空所有记录和发票扫描件（会先保存本地安全快照）';

  @override
  String get settings_resetAllDataConfirmTitle => '重置所有数据？';

  @override
  String get settings_resetAllDataConfirmBody =>
      '这将永久清除所有账户、交易、预算、贷款、存款证、借贷记录、发票和设置。操作前将先创建本地安全快照。';

  @override
  String get settings_resetEverything => '全部重置';

  @override
  String get settings_confirmFactoryReset => '确认恢复出厂设置';

  @override
  String get settings_confirmFactoryResetSub => '请验证身份以清除所有 Expensy 数据';

  @override
  String get settings_allDataReset => '所有数据已重置。';

  @override
  String get settings_enterPinToConfirm => '输入 PIN';

  @override
  String get settings_enterPinHint => '使用您的 PIN 确认';

  @override
  String settings_pinCooldown(int seconds) {
    return '尝试次数过多，请等待 $seconds 秒。';
  }

  @override
  String get settings_incorrectPin => 'PIN 不正确';

  @override
  String get settings_verify => '验证';

  @override
  String get appLock_unlockTitle => '解锁 Expensy';

  @override
  String get appLock_biometricSubtitle => '使用生物识别访问您的财务数据';

  @override
  String get appLock_authContinue => '请验证身份以继续';

  @override
  String get appLock_usePin => '使用 PIN';

  @override
  String get auth_revealBalancesTitle => '显示余额';

  @override
  String get auth_revealBalancesSub => '验证身份以显示隐藏的金额';

  @override
  String get appLock_useBiometrics => '使用生物识别';

  @override
  String get appLock_lockedTitle => 'Expensy 已锁定';

  @override
  String appLock_tooManyAttempts(int seconds) {
    return '尝试次数过多，请在 $seconds 秒后重试';
  }

  @override
  String appLock_incorrectPinAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PIN 不正确（已失败 $count 次）',
      one: 'PIN 不正确（已失败 1 次）',
    );
    return '$_temp0';
  }

  @override
  String get appLock_enterPinToContinue => '请输入您的 PIN 以继续';

  @override
  String get appLock_submitPin => '提交 PIN';

  @override
  String get appLock_deleteLastDigit => '删除最后一位数字';

  @override
  String get appLock_setPinTitle => '设置应用锁 PIN';

  @override
  String get appLock_newPinLabel => '新 PIN（4–6 位数字）';

  @override
  String get appLock_confirmPinLabel => '确认 PIN';

  @override
  String get appLock_pinLengthError => 'PIN 必须为 4–6 位数字';

  @override
  String get appLock_pinMismatchError => '两次输入的 PIN 不一致';

  @override
  String get appLock_savePin => '保存 PIN';

  @override
  String get invoices_title => '发票保险库';

  @override
  String get invoices_navLabel => '发票';

  @override
  String invoices_navSub(int count) {
    return '已保存 $count 份';
  }

  @override
  String invoices_scanError(String error) {
    return '无法扫描发票：$error';
  }

  @override
  String get invoices_scannerUnavailable => '相机扫描不可用，您可以改从相册或 PDF 导入。';

  @override
  String get invoices_sortNewest => '最新优先';

  @override
  String get invoices_sortWarrantyAsc => '保修即将到期';

  @override
  String get invoices_sortAmountDesc => '金额最高';

  @override
  String get invoices_sortBy => '排序发票';

  @override
  String get invoices_searchTooltip => '搜索发票';

  @override
  String get invoices_closeSearchTooltip => '关闭搜索';

  @override
  String get invoices_sortTooltip => '排序发票';

  @override
  String get invoices_searchHint => '搜索标题、商家、标签或备注…';

  @override
  String get invoices_clearSearchTooltip => '清除搜索';

  @override
  String get invoices_warranties => '有保修';

  @override
  String get invoices_expiringSoon => '≤30 天到期';

  @override
  String get invoices_filterExpired => '已过期';

  @override
  String get invoices_emptyTitle => '尚未保存任何发票';

  @override
  String get invoices_noMatches => '没有匹配的发票';

  @override
  String get invoices_emptySub => '点击 + 使用相机扫描小票，或导入图片 / PDF。';

  @override
  String get invoices_noMatchesSub => '请尝试其他标题、商家或标签。';

  @override
  String get invoices_scanInvoice => '扫描发票';

  @override
  String get invoices_fromGallery => '从相册选择';

  @override
  String get invoices_importPdf => '导入 PDF';

  @override
  String invoices_warrantyDaysLeft(int days) {
    return '保修：剩 $days 天';
  }

  @override
  String get invoices_warrantyExpired => '保修已过期';

  @override
  String get invoices_editInvoice => '编辑发票';

  @override
  String get invoices_deleteInvoice => '删除发票';

  @override
  String get invoices_deleteConfirm => '删除此发票及其保存的扫描件？';

  @override
  String get invoices_pdfDocument => 'PDF 发票文档';

  @override
  String get invoices_pdfDocumentAttached => '已附加 PDF 文档';

  @override
  String get invoices_pdfMissing => '设备上未找到 PDF 文件';

  @override
  String get invoices_pdfOpenFailed => '无法打开 PDF 发票。';

  @override
  String get invoices_openPrint => '打开 / 打印';

  @override
  String get invoices_pdfShareFailed => '无法分享 PDF 发票。';

  @override
  String get invoices_vendor => '商家 / 供应商';

  @override
  String get invoices_purchaseDate => '购买日期';

  @override
  String invoices_purchaseDateValue(String date) {
    return '购买日期：$date';
  }

  @override
  String get invoices_tag => '标签';

  @override
  String get invoices_warrantyStatus => '保修状态';

  @override
  String invoices_daysRemaining(int days) {
    return '剩余 $days 天';
  }

  @override
  String invoices_validUntil(String date) {
    return '有效期至 $date';
  }

  @override
  String get invoices_titleRequiredError => '请输入此发票的标题。';

  @override
  String get invoices_priceInvalidError => '请输入有效的非负金额。';

  @override
  String invoices_saveFailed(String error) {
    return '保存发票失败：$error';
  }

  @override
  String get invoices_saveInvoice => '保存发票';

  @override
  String get invoices_ocrAutoFilled => '已通过离线 OCR 自动填充 — 请在保存前核对。';

  @override
  String get invoices_itemTitleLabel => '商品 / 发票标题 *';

  @override
  String get invoices_totalPriceLabel => '总价';

  @override
  String get invoices_warrantyHeader => '保修';

  @override
  String get invoices_warranty6Months => '6 个月';

  @override
  String get invoices_warranty1Year => '1 年';

  @override
  String get invoices_warranty2Years => '2 年';

  @override
  String get invoices_warranty3Years => '3 年';

  @override
  String get invoices_warrantyReminderTitle => '保修到期提醒';

  @override
  String invoices_warrantyReminderSub(String date) {
    return '$date 到期（提前 7 天及当天提醒）';
  }

  @override
  String get invoices_categoryTagLabel => '分类标签（可选）';

  @override
  String get invoices_categoryTagHint => '电子产品、家电、汽车...';

  @override
  String get invoices_notesSerialLabel => '备注 / 序列号';

  @override
  String get invoices_removePage => '移除页面';

  @override
  String get backup_csvNeedsRows => 'CSV 文件需要包含标题行和数据行。';

  @override
  String backup_csvImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已从 CSV 导入 $count 笔交易。',
      one: '已从 CSV 导入 1 笔交易。',
    );
    return '$_temp0';
  }

  @override
  String backup_csvReadFailed(String error) {
    return '读取 CSV 失败：$error';
  }

  @override
  String get backup_csvTemplateSaved => 'CSV 模板已保存。';

  @override
  String backup_csvTemplateFailed(String error) {
    return '保存模板失败：$error';
  }

  @override
  String get backup_lentRepayments => '借贷还款';

  @override
  String get backup_invoicesVault => '发票保险库';

  @override
  String get backup_encryptEnc => '加密备份 (.enc)';

  @override
  String get backup_importGenericCsv => '导入通用 CSV';

  @override
  String get backup_csvTemplateHeader => 'CSV 模板';

  @override
  String get backup_csvTemplateDesc => '保存带示例行的 CSV 文件，方便填写并导入。';

  @override
  String get backup_downloadCsvTemplate => '下载 CSV 模板';

  @override
  String get backup_saveCsvTemplateTitle => '保存 CSV 模板';

  @override
  String get backup_mapperSkip => '— 跳过 —';

  @override
  String backup_mapperColumn(int index) {
    return '第 $index 列';
  }

  @override
  String get backup_mapperTab => 'TAB';

  @override
  String get backup_mapperTitle => '映射 CSV 列';

  @override
  String backup_mapperSubtitle(String fileName, int count, String delimiter) {
    return '$fileName · $count 行（分隔符：\"$delimiter\"）';
  }

  @override
  String get backup_mapperTypeLabel => '类型（收入/支出）';

  @override
  String get backup_mapperRequiredError => '请同时映射日期和金额列。';

  @override
  String backup_mapperImportFailed(String error) {
    return '导入失败：$error';
  }

  @override
  String backup_mapperImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 行',
      one: '导入 1 行',
    );
    return '$_temp0';
  }

  @override
  String get backup_zipEncodeFailed => '编码备份 ZIP 归档失败。';

  @override
  String get backup_zipMissingJson => '无效的备份归档：ZIP 中未找到 backup.json。';

  @override
  String get backup_zipReadJsonFailed => '无效的备份归档：无法读取 backup.json。';

  @override
  String get backup_encFileTooShort => '文件已损坏或过短。';

  @override
  String get backup_encInvalidFormat => '无效或无法识别的备份格式。';

  @override
  String get backup_encCorrupted => '加密备份已损坏。';

  @override
  String get backup_encWrongPassword => '密码错误或备份文件已损坏。';

  @override
  String backup_valNewerVersion(int version, int currentVersion) {
    return '备份版本 $version 高于当前应用版本（$currentVersion）。';
  }

  @override
  String backup_valOrphanPayments(int count) {
    return '发现 $count 条没有对应借贷记录的部分还款记录。';
  }

  @override
  String backup_valOrphanSplits(int count) {
    return '发现 $count 条没有对应主交易的拆分记录。';
  }

  @override
  String backup_valOrphanHistory(int count) {
    return '发现 $count 条没有对应定期付款的历史记录。';
  }

  @override
  String backup_valMissingTxAccounts(int count) {
    return '$count 笔交易引用了不在此备份中的账户。';
  }

  @override
  String backup_valMissingRecAccounts(int count) {
    return '$count 条定期规则引用了不在此备份中的账户。';
  }

  @override
  String backup_valMissingPresetAccounts(int count) {
    return '$count 个预设引用了不在此备份中的账户。';
  }

  @override
  String backup_valOrphanSubcategories(int count) {
    return '$count 个子分类引用了缺失的父分类，恢复时将提升为顶级分类。';
  }

  @override
  String get export_asCsv => '导出为 CSV';

  @override
  String get export_formatCsv => '逗号分隔值 (.csv)';

  @override
  String get export_formatCsvOption => 'CSV';

  @override
  String get export_typeHeader => '类型';

  @override
  String get export_noTransactionsInRange => '此日期范围内没有交易';

  @override
  String get export_excelEncodeFailed => 'Excel 编码失败';

  @override
  String get recurring_sortDueAsc => '下次到期（最近优先）';

  @override
  String get recurring_sortDueDesc => '下次到期（最远优先）';

  @override
  String get recurring_sortAmountDesc => '金额（高 → 低）';

  @override
  String get recurring_sortAmountAsc => '金额（低 → 高）';

  @override
  String get recurring_sortFrequency => '频率（每日 → 每年）';

  @override
  String get recurring_sortNameAsc => '名称（A → Z）';

  @override
  String get recurring_sortTitle => '排序定期付款';

  @override
  String get recurring_payCustomAmount => '支付自定义金额';

  @override
  String recurring_amountWithCurrency(String currency) {
    return '金额 ($currency)';
  }

  @override
  String get recurring_invalidPositiveAmount => '请输入有效的正数金额';

  @override
  String get recurring_payNow => '立即支付';

  @override
  String recurring_paidAmount(String amount) {
    return '已支付 $amount';
  }

  @override
  String get recurring_accountRequired => '请选择一个账户。';

  @override
  String get recurring_frequencyMinError => '频率必须至少为 1。';

  @override
  String get recurring_categoryRequired => '请选择一个分类。';

  @override
  String get recurring_skippedRestored => '已恢复跳过的付款。';

  @override
  String get recurring_undoPaidTitle => '撤销已付款记录？';

  @override
  String get recurring_undoPaidConfirm => '这将删除关联的交易（如有），恢复账户余额，并将下次到期日回退。';

  @override
  String get recurring_paidRestored => '已还原该笔付款。';

  @override
  String get installment_congratulations => '恭喜！🎉';

  @override
  String installment_completedMessage(String name) {
    return '您已完成「$name」的全部期数。';
  }

  @override
  String get installment_totalPaidCaps => '已付总额';

  @override
  String get installment_paymentsCaps => '付款次数';

  @override
  String get installment_completedFooter => '此分期已从活跃定期列表中移除，所有历史交易仍安全保留在您的记录中。';

  @override
  String get installment_awesome => '太棒了！';

  @override
  String get transactions_sortTooltip => '排序交易';

  @override
  String get transactions_sortTitle => '排序交易';

  @override
  String get transactions_sortNewest => '最新优先';

  @override
  String get transactions_sortOldest => '最早优先';

  @override
  String get transactions_sortHighest => '金额最高';

  @override
  String get transactions_sortLowest => '金额最低';

  @override
  String get transactions_presetAllTime => '全部时间';

  @override
  String get transactions_presetThisMonth => '本月';

  @override
  String get transactions_presetLastMonth => '上月';

  @override
  String get transactions_presetLast30 => '近 30 天';

  @override
  String get transactions_presetCustomRange => '自定义范围';

  @override
  String get transactions_certificateProtected => '存款证交易受保护，无法在此处删除。';

  @override
  String transactions_deletedSkippedCerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已跳过 $count 笔存款证交易',
      one: '已跳过 1 笔存款证交易',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_duplicateAction => '复制（再次记录）';

  @override
  String get add_transaction_saveAsPreset => '保存为预设';

  @override
  String get add_transaction_makeRecurring => '设为定期';

  @override
  String add_transaction_useSuggestedCategory(String category) {
    return '使用 $category';
  }

  @override
  String get home_showBalancesTooltip => '显示余额';

  @override
  String get home_hideBalancesTooltip => '隐藏余额';

  @override
  String get more_backupNudgeNeverTitle => '备份您的数据';

  @override
  String get more_backupNudgeOldTitle => '备份已超过 30 天';

  @override
  String get more_backupNudgeBody => '您的财务数据仅存储在此设备上，请保存本地备份以确保安全。';

  @override
  String get more_dismiss => '忽略';

  @override
  String get accounts_amountOwedToggle => '应还金额';

  @override
  String get accounts_overpaidToggle => '溢缴 (+)';

  @override
  String get accounts_creditOverpaymentBalance => '信用 / 溢缴余额';

  @override
  String get accounts_creditOverpaymentHelper => '作为正信用余额保存在此卡中。';

  @override
  String get budget_refundGoalTitle => '退还已存余额？';

  @override
  String budget_refundGoalBody(String amount) {
    return '此目标仍保留 $amount，请选择要退回资金的账户：';
  }

  @override
  String get budget_refundToAccount => '退回至账户';

  @override
  String get budget_discardFunds => '放弃资金';

  @override
  String get budget_refundAndDelete => '退款并删除';

  @override
  String savings_exceedsBalance(String amount) {
    return '超过已存余额（$amount）';
  }

  @override
  String lended_paidAmountLabel(String amount) {
    return '已付 $amount';
  }

  @override
  String lended_leftAmountLabel(String amount) {
    return '剩余 $amount';
  }

  @override
  String lended_repaymentsHeader(int count) {
    return '还款记录（$count）';
  }

  @override
  String get lended_deleteRepaymentTooltip => '删除还款记录';

  @override
  String get lended_deleteRepaymentConfirm => '删除此部分还款记录？';

  @override
  String get lended_repaymentDeleted => '还款记录已删除';

  @override
  String get lended_payPart => '部分还款';

  @override
  String get lended_settleConfirm => '将此记录标记为已结清？';

  @override
  String get lended_deleteRecordConfirm => '删除此记录？';

  @override
  String lended_amountBelowPaid(String amount) {
    return '不能小于已付金额（$amount）';
  }

  @override
  String get lended_clearDueDateTooltip => '清除到期日';

  @override
  String get lended_recordPartialPayment => '记录部分还款';

  @override
  String lended_remainingAmountLabel(String amount) {
    return '剩余：$amount';
  }

  @override
  String lended_paymentAmountLabel(String currency) {
    return '还款金额 ($currency)';
  }

  @override
  String get lended_accountOptional => '账户（可选）';

  @override
  String get lended_noAccountLinked => '未关联账户';

  @override
  String get lended_positiveAmountError => '请输入正数金额';

  @override
  String lended_exceedsRemainingError(String amount) {
    return '不能超过剩余金额 $amount';
  }

  @override
  String lended_paymentRecorded(String amount) {
    return '已记录 $amount 还款';
  }

  @override
  String get lended_savePayment => '保存还款';

  @override
  String get loans_skippedEntry => '已跳过';

  @override
  String loans_overpaymentWarning(String amount) {
    return '金额超过剩余本金（$amount）。';
  }

  @override
  String certificates_percentPerAnnum(String rate) {
    return '年利率 $rate%';
  }

  @override
  String certificates_earlyRedeemBanner(String date) {
    return '此存款证将于 $date 到期。提前支取可能会产生银行违约金或损失剩余利息。';
  }

  @override
  String certificates_earlyRedeemWarning(String date) {
    return '警告：在到期日（$date）前提前支取可能产生违约金。';
  }

  @override
  String get wishlist_useLinkedGoalFunds => '使用关联目标资金';

  @override
  String wishlist_useLinkedGoalFundsSub(String amount, String goalName) {
    return '避免重复扣款（$goalName 中已存 $amount）';
  }

  @override
  String wishlist_convertedPreview(String amount, String accountName) {
    return '从 $accountName 扣除 ≈ $amount';
  }

  @override
  String wishlist_rateUnavailable(String fromCurrency, String toCurrency) {
    return '暂无 $fromCurrency → $toCurrency 的汇率';
  }

  @override
  String get assets_deleteConfirm => '删除此资产？';

  @override
  String categories_usageSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个子分类',
      one: '1 个子分类',
    );
    return '$_temp0';
  }

  @override
  String categories_usageBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预算',
      one: '1 个预算',
    );
    return '$_temp0';
  }

  @override
  String categories_usageRecurring(int count) {
    return '$count 个定期';
  }

  @override
  String categories_usagePresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个预设',
      one: '1 个预设',
    );
    return '$_temp0';
  }

  @override
  String categories_usageTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔交易',
      one: '1 笔交易',
    );
    return '$_temp0';
  }

  @override
  String categories_usageSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条拆分',
      one: '1 条拆分',
    );
    return '$_temp0';
  }

  @override
  String get categories_deleteConfirm => '删除此分类？';

  @override
  String categories_deleteUsedConfirm(String details) {
    return '正在使用：$details。此分类的预算将被移除。';
  }

  @override
  String get categories_deleteSubConfirm => '删除此子分类？';

  @override
  String categories_deleteSubUsedConfirm(String details) {
    return '正在使用：$details。此子分类的预算将被移除。';
  }

  @override
  String get onboarding_accountNameRequired => '请输入账户名称，或点击暂时跳过。';

  @override
  String creditCard_crossCurrencyDeduction(String amount, String accountName) {
    return '将从 $accountName 扣除 ≈ $amount';
  }

  @override
  String get netWorth_range7D => '7天';

  @override
  String get netWorth_range30D => '30天';

  @override
  String get netWorth_range90D => '90天';

  @override
  String get netWorth_range1Y => '1年';

  @override
  String get netWorth_rangeAll => '全部';

  @override
  String get calendar_certMaturity => '到期';

  @override
  String get calendar_certPayout => '付息';

  @override
  String get calendar_creditCardsDue => '待还信用卡';

  @override
  String get wrapped_saveReceiptDialogTitle => '保存年度总结小票';

  @override
  String get wrapped_receiptSaved => '小票图片已保存。';

  @override
  String wrapped_receiptSaveFailed(String error) {
    return '保存小票失败：$error';
  }

  @override
  String get wrapped_saveReceiptPng => '保存小票 PNG';

  @override
  String get currency_converter_logExpense => '记录支出';

  @override
  String get backup_createEncTitle => '加密备份';

  @override
  String get backup_createEncDesc =>
      '设置密码以使用 AES-GCM-256 加密保护此备份压缩包。如果忘记密码，将无法恢复。';

  @override
  String get backup_createEncAction => '加密并保存';

  @override
  String get backup_wrongPasswordRetry => '密码错误，请重试。';

  @override
  String get backup_mergeRestore => '合并恢复';

  @override
  String get backup_mergeRestoreDesc => '从备份添加新记录，同时保留现有本地数据和余额不变。';

  @override
  String backup_mergeRestoredSummary(int inserted, int skipped) {
    return '合并完成：新增 $inserted 条，跳过 $skipped 条现有记录。';
  }

  @override
  String backup_missingPrereqWarning(String deps) {
    return '备份中缺少：$deps。缺少这些数据恢复可能会导致记录未关联。';
  }

  @override
  String get backup_emptyBackupMessage => '此备份不包含任何可恢复的记录。';

  @override
  String get backup_undoAvailableBanner => '先前数据已保存 — 您可以撤销上次恢复。';

  @override
  String get backup_undoRestoreBtn => '撤销恢复';

  @override
  String get backup_confirmDisableAutoTitle => '关闭自动备份？';

  @override
  String get backup_confirmDisableAutoBody =>
      '这将移除所选备份文件夹并清除自动备份加密密码。重新启用时需要重新设置。';

  @override
  String get backup_confirmDisableEncTitle => '禁用自动备份加密？';

  @override
  String get backup_confirmDisableEncBody => '以后的自动备份将以未加密方式保存，并清除已保存的加密密码。';

  @override
  String get backup_disableAction => '禁用';

  @override
  String get backup_autoPending => '尚未运行任何自动备份。';

  @override
  String backup_autoNextRun(String time) {
    return '下次计划运行：$time';
  }

  @override
  String backup_autoSkipped(String reason) {
    return '自动备份已跳过：$reason';
  }

  @override
  String backup_folderSelectFailed(String error) {
    return '无法选择文件夹：$error';
  }

  @override
  String get backup_csvDateFormat => '日期格式';

  @override
  String get backup_csvDateAuto => '自动';

  @override
  String get backup_csvDateDmy => 'DD/MM/YYYY';

  @override
  String get backup_csvDateMdy => 'MM/DD/YYYY';

  @override
  String get backup_csvDateYmd => 'YYYY-MM-DD';

  @override
  String get backup_csvFallbackAccount => '默认账户';

  @override
  String get backup_csvDuplicateColError => '每个必填字段必须映射到不同的列。';

  @override
  String backup_csvPreviewHeader(int valid, int skipped, int duplicates) {
    return '预览 · $valid 条有效，$skipped 条跳过，$duplicates 条重复';
  }

  @override
  String backup_csvImportSummary(int imported, int skipped, int duplicates) {
    return '已导入 $imported 行（跳过 $skipped，重复 $duplicates）。';
  }

  @override
  String backup_greenStashImportedSummary(int count, int contributions) {
    return '已从 GreenStash 导入 $count 个目标和 $contributions 条存入记录。';
  }

  @override
  String backup_trackWalletImportedSummary(
      int imported, int skipped, int duplicates) {
    return '已从 TrackWallet 导入 $imported 笔交易（跳过 $skipped，重复 $duplicates）。';
  }

  @override
  String get backup_csvEncodingHint => '无法解码文件内容。请将 CSV 另存为 UTF-8 编码后重试。';

  @override
  String get backup_csvNoAccountError => '导入 CSV 交易前，请先创建一个非黄金账户。';

  @override
  String get export_csvRoundTripNote =>
      'CSV 适合电子表格和基础重新导入。如需完整无损备份，请使用备份（.zip / .enc）。';

  @override
  String get export_asCsvLabel => '导出为 CSV (.csv)';
}
