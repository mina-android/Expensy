// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get settings_title => 'Настройки';

  @override
  String get settings_appearance => 'Внешний вид';

  @override
  String get settings_theme => 'Тема';

  @override
  String get settings_system => 'Система';

  @override
  String get settings_light => 'Светлая';

  @override
  String get settings_dark => 'Темная';

  @override
  String get settings_amoledTitle => 'Чистый черный (AMOLED)';

  @override
  String get settings_amoledSubtitle => 'Включает черный фон в темном режиме';

  @override
  String get settings_systemDefault => 'Системный по умолчанию';

  @override
  String get settings_dynamicColor => 'Динамический цвет';

  @override
  String get settings_dynamicColorSubtitle =>
      'Использовать системные цвета обоев';

  @override
  String get settings_accentColor => 'Акцентный цвет';

  @override
  String get settings_appFont => 'Шрифт приложения';

  @override
  String get settings_currency => 'Валюта';

  @override
  String get settings_defaultCurrency => 'Валюта по умолчанию';

  @override
  String get settings_preferences => 'Предпочтения';

  @override
  String get settings_weekStartsOn => 'Неделя начинается';

  @override
  String get settings_monday => 'Понедельник';

  @override
  String get settings_sunday => 'Воскресенье';

  @override
  String get settings_hideBalance => 'Скрыть баланс';

  @override
  String get settings_hideBalanceSubtitle => 'Показывать ••••• вместо сумм';

  @override
  String get settings_language => 'Язык';

  @override
  String get settings_profile => 'Профиль';

  @override
  String get settings_displayName => 'Отображаемое имя';

  @override
  String get settings_notSet => 'Не установлено';

  @override
  String get settings_about => 'О приложении';

  @override
  String get settings_version => 'Версия';

  @override
  String get settings_privacy => 'Конфиденциальность';

  @override
  String get settings_privacySubtitle =>
      'Все данные хранятся локально — 100 % в автономном режиме';

  @override
  String get settings_github => 'Гитхаб';

  @override
  String get settings_githubSubtitle => 'Просмотреть исходный код';

  @override
  String get settings_developer => 'Разработчик';

  @override
  String get settings_developerSubtitle =>
      'Узнайте больше о проектах Mina Android';

  @override
  String get settings_githubProfile => 'Профиль GitHub';

  @override
  String get settings_developerWebsite => 'Веб-сайт разработчика';

  @override
  String get settings_close => 'Закрыть';

  @override
  String get settings_yourName => 'Ваше имя';

  @override
  String get settings_cancel => 'Отменить';

  @override
  String get settings_save => 'Сохранить';

  @override
  String recurring_expenses(Object count) {
    return 'Расходы ($count)';
  }

  @override
  String recurring_incomeList(Object count) {
    return 'Доход ($count)';
  }

  @override
  String get recurring_monthly => 'Ежемесячно';

  @override
  String get recurring_weekly => 'Еженедельно';

  @override
  String get recurring_noRecurringExpenses => 'Никаких периодических расходов';

  @override
  String get recurring_noRecurringIncome => 'Нет постоянного дохода';

  @override
  String get recurring_tapPlusToAddOne => 'Нажмите +, чтобы добавить';

  @override
  String recurring_fromOngoing(Object date) {
    return 'С $date · Продолжается';
  }

  @override
  String recurring_paidPayments(Object paid, Object total) {
    return '$paid из $total оплачено';
  }

  @override
  String get recurring_overdue => 'Просрочено!';

  @override
  String get recurring_dueToday => 'Срок оплаты сегодня';

  @override
  String recurring_dueInDays(Object days) {
    return 'Через $days д.';
  }

  @override
  String get recurring_edit => 'Редактировать';

  @override
  String get recurring_skipBtn => 'Пропустить';

  @override
  String recurring_nextDate(Object date) {
    return 'След.: $date';
  }

  @override
  String get recurring_pay => 'Платить';

  @override
  String get recurring_paymentHistory => 'История платежей';

  @override
  String get recurring_notificationPermissionDenied =>
      'Разрешение на уведомление отклонено. Включите его в «Настройки» → «Приложения» → «Дорогие» → «Уведомления».';

  @override
  String get recurring_remindMeAt => 'Напомните мне';

  @override
  String get recurring_editRecurring => 'Редактировать Повторяющиеся';

  @override
  String get recurring_addRecurring => 'Добавить регулярный платеж';

  @override
  String get recurring_name => 'Имя';

  @override
  String get recurring_amountPerPayment => 'Сумма платежа';

  @override
  String recurring_firstDate(Object date) {
    return 'Первая: $date';
  }

  @override
  String recurring_lastDate(Object date) {
    return 'Последний: $date';
  }

  @override
  String get recurring_noLastPaymentOngoing =>
      'Без последнего платежа (текущий)';

  @override
  String get accounts_refreshExchangeRates => 'Обновить курсы валют';

  @override
  String get accounts_noAccounts => 'Нет аккаунтов';

  @override
  String get accounts_tapPlusToAddYourFirst =>
      'Нажмите +, чтобы добавить свою первую учетную запись';

  @override
  String get accounts_fetchingExchangeRates => 'Получение курсов валют…';

  @override
  String get accounts_exchangeRatesUnavailable =>
      'Курсы валют недоступны (оффлайн). Балансы показаны в национальной валюте.';

  @override
  String get accounts_unknown => 'Неизвестно';

  @override
  String accounts_ratesUpdated(Object timeStr) {
    return 'Цены обновлены $timeStr · Нажмите ↺, чтобы обновить';
  }

  @override
  String get accounts_goldCaps => 'ЗОЛОТО';

  @override
  String get accounts_balance => 'Баланс';

  @override
  String get accounts_income => 'Доход';

  @override
  String get accounts_expense => 'Расход';

  @override
  String get accounts_txs => 'Передача';

  @override
  String get accounts_value => 'Значение';

  @override
  String get accounts_karat => 'Карат';

  @override
  String accounts_pure(Object percentage) {
    return 'Чистота $percentage%';
  }

  @override
  String get accounts_weightLabel => 'Вес';

  @override
  String get accounts_perGram => 'За грамм';

  @override
  String get accounts_bank => 'Банк';

  @override
  String get accounts_cash => 'Наличные';

  @override
  String get accounts_savings => 'Экономия';

  @override
  String get accounts_creditCard => 'Кредитная карта';

  @override
  String get accounts_eWallet => 'Электронный кошелек';

  @override
  String get accounts_gold => 'Золото';

  @override
  String get accounts_editAccount => 'Редактировать учетную запись';

  @override
  String get accounts_addAccount => 'Добавить новую учетную запись';

  @override
  String get accounts_accountName => 'Имя учетной записи';

  @override
  String get accounts_weightInGrams => 'Вес в граммах';

  @override
  String get accounts_initialBalance => 'Начальный баланс';

  @override
  String get accounts_wontCountTowardYourHome =>
      'Не будет учитываться при подсчете общего количества данных на главном экране';

  @override
  String get accounts_saveChanges => 'Сохранить изменения';

  @override
  String get accounts_fetchingGoldPrice => 'Получение цены на золото…';

  @override
  String get accounts_goldPriceUnavailable =>
      'Цена на золото недоступна — проверьте подключение';

  @override
  String lended_person_owesYou(Object name) {
    return '$name должен вам';
  }

  @override
  String lended_person_youOwe(Object name) {
    return 'Вы должны $name';
  }

  @override
  String get lended_person_allSettledUp => 'Все улажено';

  @override
  String get lended_person_noRecordsYet => 'Пока нет записей';

  @override
  String get lended_person_tapPlusToLog =>
      'Нажмите +, чтобы зарегистрировать деньги, одолженные или взятые в долг';

  @override
  String get lended_person_notesOptional => 'Примечания (необязательно)';

  @override
  String get lended_person_lent => 'Великий пост';

  @override
  String get lended_person_borrowed => 'Заимствованный';

  @override
  String get lended_person_overdue => 'Просрочено!';

  @override
  String lended_person_due(Object date) {
    return 'Срок $date';
  }

  @override
  String lended_person_reminderAt(Object time) {
    return 'Напоминание в $time';
  }

  @override
  String get lended_person_notificationPermissionDenied =>
      'Разрешение на уведомление отклонено. Включите его в «Настройки» → «Приложения» → «Дорогие» → «Уведомления».';

  @override
  String get lended_person_remindMeAtPrompt => 'Напомните мне';

  @override
  String get lended_person_editRecord => 'Редактировать запись';

  @override
  String get lended_person_addRecord => 'Добавить запись';

  @override
  String get lended_person_amount => 'Количество';

  @override
  String lended_person_dueColon(Object date) {
    return 'Срок: $date';
  }

  @override
  String get lended_person_noDueDate => 'Нет срока сдачи';

  @override
  String get lended_person_setDueFirst => 'Сначала установите дату сдачи';

  @override
  String get lended_person_notifiedOnDue => 'Вы будете уведомлены о дате сдачи';

  @override
  String get lended_person_getNotifiedWhenDue =>
      'Получите уведомление, когда это наступит';

  @override
  String get lended_person_thatTimePassed =>
      'Сегодняшнее время уже прошло — вскоре вы получите уведомление.';

  @override
  String lended_person_notificationFiresOn(Object date, Object time) {
    return 'Уведомление сработает $date в $time.';
  }

  @override
  String get lended_person_saveChangesBtn => 'Сохранить изменения';

  @override
  String get lended_person_addRecordBtn => 'Добавить запись';

  @override
  String get transactions_searchTransactions => 'Поиск транзакций...';

  @override
  String get transactions_all => 'Все';

  @override
  String get transactions_income => 'Доход';

  @override
  String get transactions_expenses => 'Расходы';

  @override
  String get transactions_lent => 'Великий пост';

  @override
  String get transactions_borrowed => 'Заимствованный';

  @override
  String get transactions_noTransactions => 'Нет транзакций';

  @override
  String get transactions_tapPlusToAddOne => 'Нажмите +, чтобы добавить';

  @override
  String get transactions_today => 'Сегодня';

  @override
  String get transactions_yesterday => 'Вчера';

  @override
  String transactions_lentTo(Object name) {
    return 'Одолжено $name';
  }

  @override
  String transactions_borrowedFrom(Object name) {
    return 'Занято у $name';
  }

  @override
  String get transactions_unknown => 'Неизвестно';

  @override
  String transactions_due(Object date) {
    return 'Срок $date';
  }

  @override
  String get transactions_unsettled => 'Неустроенный';

  @override
  String get onboarding_restoreFailed =>
      'Восстановление не удалось: возможно, файл поврежден или не является дорогой резервной копией.';

  @override
  String get onboarding_continue => 'Продолжить';

  @override
  String get onboarding_yourPersonalTracker =>
      'Ваш личный 100% офлайн-трекер финансов.\nУ вас уже есть резервная копия с другого устройства или предыдущей установки?';

  @override
  String get onboarding_restoring => 'Восстановление...';

  @override
  String get onboarding_chooseBackupFile => 'Выберите файл резервной копии';

  @override
  String get onboarding_letsGetYouSetUp => 'Давайте настроим';

  @override
  String get onboarding_yourName => 'Ваше имя';

  @override
  String get onboarding_accountName => 'Имя учетной записи';

  @override
  String get onboarding_bank => 'Банк';

  @override
  String get onboarding_cash => 'Наличные';

  @override
  String get onboarding_savings => 'Экономия';

  @override
  String get onboarding_wallet => 'Кошелек';

  @override
  String get onboarding_startingBalance => 'Стартовый баланс';

  @override
  String get backup_replaceDataWarning =>
      'Это заменит ВСЕ ваши текущие данные резервной копией.\nСохраняется страховочный снимок, чтобы вы могли отменить восстановление.';

  @override
  String get backup_whatsIncluded => 'Что включено';

  @override
  String get backup_backupDescription =>
      'Каждая резервная копия включает в себя все ваши данные — счета, транзакции, повторяющиеся платежи и историю их платежей/пропусков, бюджеты, элементы списка желаний, людей и записи, одолженных и взятых взаймы, активы, категории и настройки приложения.';

  @override
  String get backup_saving => 'Сохранение...';

  @override
  String get backup_saveBackup => 'Сохранить резервную копию';

  @override
  String get backup_restoring => 'Восстановление...';

  @override
  String get backup_restoreBackupBtn => 'Восстановить резервную копию';

  @override
  String get backup_restoreWarningText =>
      'Совместимо с резервными копиями из любой версии приложения. Отсутствующие поля заполняются безопасными значениями по умолчанию.';

  @override
  String get backup_included => 'включено';

  @override
  String get backup_accounts => 'Счета';

  @override
  String get backup_transactions => 'Транзакции';

  @override
  String get backup_recurringPayments => 'Регулярные платежи';

  @override
  String get backup_recurringHistory => 'Повторяющаяся история';

  @override
  String get backup_budgets => 'Бюджеты';

  @override
  String get backup_wishlist => 'Список желаний';

  @override
  String get backup_lentPeople => 'Одолженное/заимствованное — Люди';

  @override
  String get backup_lentRecords => 'Одолженные/заимствованные — записи';

  @override
  String get backup_assets => 'Активы';

  @override
  String get backup_categories => 'Категории';

  @override
  String get backup_settings => 'Настройки';

  @override
  String backup_backupSavedSuccessfully(String savedPath) {
    return 'Резервная копия успешно сохранена:\n$savedPath';
  }

  @override
  String backup_backupFailed(String error) {
    return 'Ошибка резервного копирования: $error';
  }

  @override
  String backup_upgradedFrom(String originalVersion, String schemaVersion) {
    return '(обновлено с v$originalVersion → v$schemaVersion)';
  }

  @override
  String backup_dataRestoredSuccessfully(String vLabel) {
    return 'Данные успешно восстановлены!$vLabel';
  }

  @override
  String backup_restoreFailed(String error) {
    return 'Ошибка восстановления: $error';
  }

  @override
  String get backup_restoreFailedCorrupted =>
      'Восстановление не удалось: возможно, файл поврежден или не является дорогой резервной копией.';

  @override
  String get budget_noBudgetsYet => 'Бюджетов пока нет';

  @override
  String get budget_tapToAddBudget =>
      'Нажмите +, чтобы установить лимит расходов для каждой категории';

  @override
  String get budget_budgeted => 'В бюджете';

  @override
  String get budget_leftToSpend => 'Остаток на расходы';

  @override
  String get budget_spent => 'Потрачено';

  @override
  String get budget_overLimit => 'Превышение лимита';

  @override
  String get budget_unknown => 'Неизвестно';

  @override
  String get budget_weeklyLabel => 'Еженедельно';

  @override
  String get budget_monthlyLabel => 'Ежемесячно';

  @override
  String budget_overAmount(String amount) {
    return 'Превышение $amount';
  }

  @override
  String budget_leftAmount(String amount) {
    return 'Осталось $amount';
  }

  @override
  String budget_percentUsed(String percent) {
    return '$percent% использовано';
  }

  @override
  String get budget_editBudget => 'Изменить бюджет';

  @override
  String get budget_setBudget => 'Добавить новый бюджет';

  @override
  String get budget_budgetAmount => 'Сумма бюджета';

  @override
  String budget_previewFor(String catName) {
    return 'Предварительный просмотр \\\"$catName\\\"';
  }

  @override
  String budget_spentAmount(String amount) {
    return 'Потрачено: $amount';
  }

  @override
  String budget_ofAmount(String amount) {
    return 'из $amount';
  }

  @override
  String get budget_saveChanges => 'Сохранить изменения';

  @override
  String get budget_budget => 'Бюджет';

  @override
  String get budget_rollover => 'Перенос остатка (Конверты)';

  @override
  String get budget_rolloverDesc =>
      'Переносить неизрасходованный остаток или перерасход на следующий период';

  @override
  String get budget_rolloverBadge => 'Перенос';

  @override
  String budget_base(Object amount) {
    return 'Базовый: $amount';
  }

  @override
  String budget_rolloverFrom(Object period, Object amount) {
    return 'Перенос ($period): $amount';
  }

  @override
  String budget_totalAvailable(Object amount) {
    return 'Всего доступно: $amount';
  }

  @override
  String get budget_lastWeek => 'Прошлая неделя';

  @override
  String get pacing_dailyBudget => 'Безопасный расход';

  @override
  String pacing_safeToSpend(Object amount, Object days) {
    return 'Безопасный расход: $amount/день (осталось $days дн.)';
  }

  @override
  String pacing_caution(Object amount) {
    return 'Быстрый темп — ограничьте до $amount/день';
  }

  @override
  String get pacing_overPaced =>
      'Предупреждение о темпе — снизьте траты, чтобы уложиться в бюджет';

  @override
  String get pacing_budgetExhausted =>
      'Бюджет исчерпан — дневной лимит отсутствует';

  @override
  String get pacing_onTrack => 'По графику';

  @override
  String get pacing_fast => 'Быстрый темп';

  @override
  String get pacing_alert => 'Контроль темпа';

  @override
  String pacing_daysLeft(Object days) {
    return 'Осталось $days дн.';
  }

  @override
  String get pacing_setBudgetPrompt =>
      'Нажмите, чтобы установить лимит бюджета →';

  @override
  String get pacing_dailyAvgPace => 'Дневной темп';

  @override
  String pacing_perDay(Object amount) {
    return '$amount / день';
  }

  @override
  String get calendar_title => 'Финансовый календарь';

  @override
  String get calendar_subtitle => 'Тепловая карта расходов и сроки платежей';

  @override
  String calendar_zeroSpendDays(Object count) {
    return '$count дней без трат';
  }

  @override
  String get calendar_zeroSpendDayTitle => 'День без расходов! 🎉';

  @override
  String get calendar_zeroSpendDayDesc =>
      'Отличная финансовая дисциплина: сегодня расходов нет.';

  @override
  String get calendar_billsDue => 'Предстоящие счета и подписки';

  @override
  String get calendar_loansDue => 'Сроки платежей по кредитам';

  @override
  String get calendar_lendedDue => 'Ожидаемые возвраты долгов';

  @override
  String calendar_dayTransactions(Object count) {
    return 'Транзакции ($count)';
  }

  @override
  String get calendar_noActivity => 'В этот день операций и платежей не было';

  @override
  String get calendar_today => 'Сегодня';

  @override
  String get wrapped_title => 'Итоги Expensy';

  @override
  String wrapped_bannerTitle(Object month) {
    return 'Ваш итог за $month готов!';
  }

  @override
  String get wrapped_bannerSub =>
      'Нажмите, чтобы увидеть вашу финансовую историю';

  @override
  String get wrapped_theBigPicture => 'Общая картина';

  @override
  String wrapped_howMoneyMoved(Object month) {
    return 'Вот как двигались ваши деньги в $month';
  }

  @override
  String get wrapped_totalInflow => 'Всего доходов';

  @override
  String get wrapped_totalOutflow => 'Всего расходов';

  @override
  String get wrapped_netSavings => 'Чистые сбережения';

  @override
  String wrapped_savingsRate(Object rate) {
    return 'Норма сбережений: $rate%';
  }

  @override
  String get wrapped_topCategoryTitle => 'Куда ушли деньги?';

  @override
  String wrapped_topCategorySub(Object category) {
    return 'Главной категорией расходов была $category';
  }

  @override
  String wrapped_topCategoryShare(Object percent) {
    return '$percent% от общих расходов';
  }

  @override
  String get wrapped_biggestSplurgeTitle => 'Крупнейшая трата';

  @override
  String get wrapped_biggestSplurgeSub => 'Ваш самый крупный расход за месяц';

  @override
  String get wrapped_noSplurge =>
      'Без лишних трат! В этом месяце не было расходов.';

  @override
  String get wrapped_heroHabitTitle => 'Геройская привычка';

  @override
  String wrapped_zeroSpendAchieved(Object count) {
    return '$count дней без трат';
  }

  @override
  String wrapped_heroHabitDesc(Object count) {
    return 'Вы провели $count дней с нулевыми тратами. Отличная финансовая дисциплина!';
  }

  @override
  String get wrapped_receiptTitle => 'Месячная выписка';

  @override
  String get wrapped_obscureToggle => 'Скрыть суммы для отправки';

  @override
  String get wrapped_showToggle => 'Показать суммы';

  @override
  String get wrapped_replay => 'Повторить историю';

  @override
  String get insights_other => 'Другое';

  @override
  String get insights_noDataYet => 'Данных пока нет';

  @override
  String get insights_addSomeTransactions =>
      'Добавьте несколько транзакций, чтобы увидеть статистику';

  @override
  String get insights_thisMonthVsLastMonth =>
      'В этом месяце и в прошлом месяце';

  @override
  String get insights_dailyAverage => 'Среднее дневное значение';

  @override
  String insights_perDayBasedOn(String days) {
    return 'в день · исходя из $days дней в этом месяце';
  }

  @override
  String get insights_incomeVsExpenses => 'Доходы и расходы';

  @override
  String insights_incomeAmount(String amount) {
    return 'Доходы $amount';
  }

  @override
  String insights_expensesAmount(String amount) {
    return 'Расходы $amount';
  }

  @override
  String insights_percentSaved(String percent) {
    return '$percent% сэкономлено в этом месяце';
  }

  @override
  String get insights_topSpendingCategories =>
      'Категории с наибольшими расходами';

  @override
  String insights_percentOfTotal(String percent) {
    return '$percent % от общего числа';
  }

  @override
  String get insights_biggestExpenseThisMonth =>
      'Самый большой расход в этом месяце';

  @override
  String get insights_categoryTrends =>
      'Тенденции категорий (по сравнению с прошлым месяцем)';

  @override
  String get insights_12MonthTrend => '12-месячный тренд';

  @override
  String get insights_incomeLabel => 'Доход';

  @override
  String get insights_expensesLabel => 'Расходы';

  @override
  String get categories_expenseLabel => 'Расход';

  @override
  String get categories_incomeLabel => 'Доход';

  @override
  String get categories_editCategory => 'Редактировать категорию';

  @override
  String get categories_addCategory => 'Добавить категорию';

  @override
  String get categories_categoryName => 'Название категории';

  @override
  String get categories_saveChanges => 'Сохранить изменения';

  @override
  String get statistics_other => 'Другое';

  @override
  String get statistics_allAccounts => 'Все аккаунты';

  @override
  String get statistics_income => 'Доход';

  @override
  String get statistics_expenses => 'Расходы';

  @override
  String get statistics_expense => 'Расход';

  @override
  String get statistics_net => 'Чистая';

  @override
  String statistics_6MonthOverviewAccount(String accountName) {
    return 'Обзор за 6 месяцев · $accountName';
  }

  @override
  String get statistics_6MonthOverview => 'Обзор за 6 месяцев';

  @override
  String get add_transaction_editTransaction => 'Редактировать транзакцию';

  @override
  String get add_transaction_addTransaction => 'Введите транзакцию';

  @override
  String get add_transaction_amount => 'Сумма';

  @override
  String add_transaction_conversionPreview(String amount, String accountName) {
    return '≈ $amount будет списано со счёта $accountName';
  }

  @override
  String get add_transaction_accountFallback => 'счет';

  @override
  String get add_transaction_descriptionOptional => 'Описание (необязательно)';

  @override
  String get add_transaction_noteOptional => 'Примечание (необязательно)';

  @override
  String get add_transaction_saveChanges => 'Сохранить изменения';

  @override
  String get more_statistics => 'Статистика';

  @override
  String get more_statisticsSub => 'Графики и ежемесячные сводки';

  @override
  String get more_insights => 'Аналитика';

  @override
  String get more_insightsSub =>
      'Тенденции, средние значения и анализ категорий';

  @override
  String get more_currencyConverter => 'Конвертер валют';

  @override
  String get more_currencyConverterSub =>
      'Конвертируйте между валютами мгновенно';

  @override
  String get more_wishlist => 'Список желаний';

  @override
  String more_wishlistSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пунктов',
      one: '1 пункт',
    );
    return '$_temp0';
  }

  @override
  String get more_lentMoney => 'Деньги в долг';

  @override
  String more_lentMoneySub(int count) {
    return '$count в выдаче';
  }

  @override
  String get more_assets => 'Активы';

  @override
  String more_assetsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активов',
      one: '1 актив',
    );
    return '$_temp0';
  }

  @override
  String get more_categories => 'Категории';

  @override
  String more_categoriesSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count категорий',
      one: '1 категория',
    );
    return '$_temp0';
  }

  @override
  String get more_exportTransactions => 'Экспортные операции';

  @override
  String get more_exportTransactionsSub => 'Сохранить как Excel (.xlsx)';

  @override
  String get more_backupRestore => 'Резервное копирование и восстановление';

  @override
  String get more_backupRestoreSub => 'Сохраните или загрузите данные';

  @override
  String get more_settings => 'Настройки';

  @override
  String get more_sectionTools => 'Финансовые инструменты';

  @override
  String get more_sectionAnalytics => 'Аналитика и отчеты';

  @override
  String get more_sectionPreferences => 'Настройки и данные';

  @override
  String get home_income => 'Доход';

  @override
  String get home_expenses => 'Расходы';

  @override
  String get wishlist_noItems => 'Нет элементов в списке желаний';

  @override
  String get wishlist_noItemsSub =>
      'Нажмите +, чтобы добавить элементы, которые вы сохраняете';

  @override
  String get wishlist_editItem => 'Редактировать элемент';

  @override
  String get wishlist_addWishlistItem => 'Добавить элемент в список желаний';

  @override
  String get wishlist_itemName => 'Название предмета';

  @override
  String get wishlist_targetPrice => 'Целевая цена';

  @override
  String get wishlist_priorityLow => 'Низкий';

  @override
  String get wishlist_priorityMedium => 'Средний';

  @override
  String get wishlist_priorityHigh => 'Высокий';

  @override
  String get wishlist_notesOptional => 'Примечания (необязательно)';

  @override
  String get wishlist_saveChanges => 'Сохранить изменения';

  @override
  String get wishlist_addItem => 'Добавить элемент';

  @override
  String get wishlist_fundThisItem => 'Копить на товар';

  @override
  String wishlist_funded(int percent, String saved, String target) {
    return '$percent% накоплено ($saved / $target)';
  }

  @override
  String get wishlist_goalAchieved => 'Цель достигнута — готово к покупке!';

  @override
  String get wishlist_buyNow => 'Купить сейчас';

  @override
  String get wishlist_purchaseTitle => 'Купить товар из вишлиста';

  @override
  String get wishlist_purchasePrompt =>
      'Хотите записать расход и списать сумму со счета?';

  @override
  String get wishlist_recordAndDeduct => 'Записать и списать';

  @override
  String get wishlist_markPurchasedOnly => 'Только отметить как купленное';

  @override
  String wishlist_itemPurchased(String name) {
    return '«$name» отмечено как купленное!';
  }

  @override
  String savings_linkedWishlist(String item) {
    return 'Связано с вишлистом: $item';
  }

  @override
  String get lended_theyOweMe => 'Они мне должны';

  @override
  String get lended_iOweThem => 'Я им должен';

  @override
  String get lended_net => 'Чистая';

  @override
  String get lended_noOneYet => 'Еще никто';

  @override
  String get lended_noOneYetSub =>
      'Нажмите +, чтобы добавить человека, которому вы даете кредит или берете у него';

  @override
  String get lended_owesYou => 'Должен тебе';

  @override
  String get lended_youOwe => 'Вы обязаны';

  @override
  String get lended_settledUp => 'Урегулировано';

  @override
  String get lended_noActiveRecords => 'Нет активных записей';

  @override
  String lended_activeRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активных записей',
      one: '1 активная запись',
    );
    return '$_temp0';
  }

  @override
  String get lended_editPerson => 'Редактировать человека';

  @override
  String get lended_addPerson => 'Добавить человека';

  @override
  String get lended_name => 'Имя';

  @override
  String get lended_notesOptional => 'Примечания (необязательно)';

  @override
  String get lended_saveChanges => 'Сохранить изменения';

  @override
  String get assets_totalAssets => 'Итого активы';

  @override
  String get assets_items => 'Предметы';

  @override
  String get assets_noAssetsYet => 'Активов пока нет';

  @override
  String get assets_noAssetsYetSub =>
      'Нажмите +, чтобы добавить продукт или актив.';

  @override
  String get assets_editAsset => 'Редактировать актив';

  @override
  String get assets_addAsset => 'Добавить актив';

  @override
  String get assets_productAssetName => 'Название продукта/актива';

  @override
  String get assets_value => 'Значение';

  @override
  String get assets_notesOptional => 'Примечания (необязательно)';

  @override
  String get assets_saveChanges => 'Сохранить изменения';

  @override
  String get currency_converter_loadingRates => 'Загрузка курсов валют…';

  @override
  String get currency_converter_ratesUnavailable =>
      'Курсы валют недоступны. Подключитесь к Интернету и синхронизируйте.';

  @override
  String get currency_converter_rateAgeJustNow => 'Только что';

  @override
  String currency_converter_rateAgeMins(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String currency_converter_rateAgeHours(int hours) {
    return '$hours ч назад';
  }

  @override
  String currency_converter_rateAgeDays(int days) {
    return '$daysд назад';
  }

  @override
  String currency_converter_commonConversions(String fromCurrency) {
    return 'Распространенные конверсии из $fromCurrency';
  }

  @override
  String transfer_fromAcc(String currency) {
    return 'Откуда ($currency)';
  }

  @override
  String transfer_toAcc(String currency) {
    return 'Куда ($currency)';
  }

  @override
  String get transfer_exchangeRatesNotLoaded =>
      'Курсы валют не загружены — сумма будет переведена как есть';

  @override
  String get transfer_noteOptional => 'Примечание (необязательно)';

  @override
  String get export_from => 'Из';

  @override
  String get export_to => 'К';

  @override
  String export_txCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операций за период',
      one: '1 операция за период',
    );
    return '$_temp0';
  }

  @override
  String export_saved(String path) {
    return 'Сохранено: $path';
  }

  @override
  String get export_exporting => 'Экспорт...';

  @override
  String get export_exportAsExcel => 'Экспортировать в Excel';

  @override
  String shared_widgets_deleteConfirm(String name) {
    return 'Удалить \\\"$name\\\"? Это невозможно отменить.';
  }

  @override
  String get shared_widgets_searchByCode => 'Поиск по коду или названию...';

  @override
  String get accounts_accounts => 'Счета';

  @override
  String get accounts_totalBalance => 'Общий баланс';

  @override
  String get accounts_excluded => 'Исключено';

  @override
  String get accounts_goldPriceNotYetLoade =>
      'Цена на золото еще не загружена. Подождите и попробуйте снова.';

  @override
  String get accounts_accountType => 'Тип счета';

  @override
  String get accounts_currency => 'Валюта';

  @override
  String get accounts_goldPurityKarat => 'Проба золота (Карат)';

  @override
  String get accounts_weight => 'Вес';

  @override
  String get accounts_excludeFromTotalBala => 'Исключить из общего баланса';

  @override
  String get accounts_color => 'Цвет';

  @override
  String get accounts_liveGoldValue => 'Текущая стоимость золота';

  @override
  String get accounts_enterWeightAboveToSe =>
      'Введите вес выше, чтобы увидеть стоимость';

  @override
  String get add_transaction_expense => 'Расход';

  @override
  String get add_transaction_income => 'Доход';

  @override
  String get add_transaction_account => 'Счет';

  @override
  String get add_transaction_category => 'Категория';

  @override
  String get assets_assets => 'Активы';

  @override
  String get backup_restoreBackup => 'Восстановить резервную копию?';

  @override
  String get backup_cancel => 'Отмена';

  @override
  String get backup_replaceData => 'Заменить данные';

  @override
  String get backup_backupRestore => 'Резервное копирование и восстановление';

  @override
  String get backup_everythingAlways => 'Всё, всегда';

  @override
  String get backup_createBackup => 'Создать резервную копию';

  @override
  String get backup_saveAsJson => 'Сохранить как ZIP-архив';

  @override
  String get backup_exportsAllAppDataToA =>
      'Экспортирует все данные приложения в переносимый файл';

  @override
  String get backup_restoreBackup_ => 'Восстановить резервную копию';

  @override
  String get backup_loadFromJson => 'Восстановить из резервной копии';

  @override
  String get backup_picksABackupFileAndR =>
      'Выбирает файл резервной копии и восстанавливает его';

  @override
  String get backup_thisOverwritesAllCur =>
      'Это перезапишет ВСЕ текущие данные.';

  @override
  String get budget_budgets => 'Бюджеты';

  @override
  String get budget_empty => '·';

  @override
  String get budget_overBudget => 'Превышен бюджет';

  @override
  String get budget_thisCategoryAlreadyH =>
      'В этой категории уже есть бюджет. Нажмите для редактирования.';

  @override
  String get budget_period => 'Период';

  @override
  String get budget_monthly => 'Ежемесячно';

  @override
  String get budget_weekly => 'Еженедельно';

  @override
  String get budget_category => 'Категория';

  @override
  String get categories_categories => 'Категории';

  @override
  String get categories_expense => 'Расход';

  @override
  String get categories_income => 'Доход';

  @override
  String get categories_color => 'Цвет';

  @override
  String get categories_icon => 'Иконка';

  @override
  String get categories_autoBasedOnName => 'Авто (на основе названия)';

  @override
  String get categories_expenseCategories => 'Категории расходов';

  @override
  String get categories_incomeCategories => 'Категории доходов';

  @override
  String get currency_converter_currencyConverter => 'Конвертер валют';

  @override
  String get currency_converter_amount => 'Сумма';

  @override
  String get currency_converter_convertedTo => 'Конвертировано в';

  @override
  String get export_exportTransactions => 'Экспорт транзакций';

  @override
  String get export_dateRange => 'Диапазон дат';

  @override
  String get export_formatExcelXlsx => 'Формат: Excel (.xlsx)';

  @override
  String get export_exportAsPdf => 'Экспорт в отчет PDF';

  @override
  String get export_formatPdf => 'Формат: Финансовый отчет PDF (.pdf)';

  @override
  String get export_pdfGenerating => 'Создание PDF...';

  @override
  String get export_pdfTitle => 'Финансовый отчет';

  @override
  String get export_pdfSummary => 'Общая сводка';

  @override
  String get export_pdfInflow => 'Всего доходов';

  @override
  String get export_pdfOutflow => 'Всего расходов';

  @override
  String get export_pdfNet => 'Чистые сбережения';

  @override
  String get export_pdfSavingsRate => 'Норма сбережений';

  @override
  String get export_pdfCategoryBreakdown => 'Распределение по категориям';

  @override
  String get export_pdfTransactions => 'Детализированные операции';

  @override
  String get export_pdfNetWorthBreakdown => 'Активы и обязательства';

  @override
  String get export_pdfShare => 'Поделиться отчетом';

  @override
  String get export_pdfPrint => 'Печать / Предпросмотр';

  @override
  String get export_pdfGeneratedBy =>
      'Создано в Expensy • Конфиденциально и офлайн';

  @override
  String get home_totalBalance => 'Общий баланс';

  @override
  String get home_accounts => 'Счета';

  @override
  String get home_recentTransactions => 'Последние транзакции';

  @override
  String get home_noTransactionsYet => 'Транзакций пока нет';

  @override
  String get home_add => 'Добавить';

  @override
  String get home_goodMorning => 'Доброе утро';

  @override
  String get home_goodAfternoon => 'Добрый день';

  @override
  String get home_goodEvening => 'Добрый вечер';

  @override
  String get home_converterAction => 'Конвертер';

  @override
  String get home_calendarAction => 'Календарь';

  @override
  String get home_forecastAction => 'Прогноз';

  @override
  String get home_manage => 'Управление';

  @override
  String get home_seeAll => 'Все';

  @override
  String get home_addAccount => 'Добавить счет';

  @override
  String get home_cards => 'Карты';

  @override
  String get home_addCard => 'Добавить карту';

  @override
  String get home_monthlyOverview => 'Ежемесячный обзор';

  @override
  String get home_savingsRate => 'Норма сбережений';

  @override
  String get insights_insights => 'Аналитика';

  @override
  String get lended_person_deletePerson => 'Удалить человека';

  @override
  String get lended_person_saveChanges => 'Сохранить изменения';

  @override
  String get lended_person_settled => 'УРЕГУЛИРОВАНО';

  @override
  String get lended_person_settle => 'Урегулировать';

  @override
  String get lended_person_setADueDateFirstToEn =>
      'Сначала установите дату погашения для включения напоминаний.';

  @override
  String get lended_person_iLent => 'Я одолжил';

  @override
  String get lended_person_iBorrowed => 'Я занял';

  @override
  String get lended_person_accountOptional => 'Счет (необязательно)';

  @override
  String get lended_person_dueDateReminder => 'Напоминание о сроке';

  @override
  String get lended_person_remindMeAt => 'Напомнить в';

  @override
  String get lended_person_active => 'Активен';

  @override
  String get lended_person_settled_ => 'Урегулировано';

  @override
  String get lended_lentMoney => 'Одолженные деньги';

  @override
  String get lended_overdue => 'ПРОСРОЧЕНО';

  @override
  String get lended_color => 'Цвет';

  @override
  String get more_more => 'Ещё';

  @override
  String get onboarding_back => 'Назад';

  @override
  String get onboarding_welcomeToExpensy => 'Добро пожаловать в Expensy!';

  @override
  String get onboarding_restoreABackup => 'Восстановить резервную копию';

  @override
  String get onboarding_loadAPreviouslySaved =>
      'Загрузить ранее сохранённый файл резервной копии Expensy';

  @override
  String get onboarding_or => 'или';

  @override
  String get onboarding_startFresh => 'Начать заново';

  @override
  String get onboarding_firstWhatShouldWeCal =>
      'Сначала скажите, как к вам обращаться?';

  @override
  String get onboarding_defaultCurrency => 'Валюта по умолчанию';

  @override
  String get onboarding_thisWillBeUsedAcross =>
      'Это будет использоваться во всем приложении.\nВы сможете изменить это позже в настройках.';

  @override
  String get onboarding_searchAllCurrencies => 'Поиск всех валют';

  @override
  String get onboarding_yourFirstAccount => 'Ваш первый счет';

  @override
  String get onboarding_setUpYourMainAccount =>
      'Настройте ваш основной счет для начала отслеживания.';

  @override
  String get onboarding_accountType => 'Тип счета';

  @override
  String get onboarding_currency => 'Валюта';

  @override
  String get onboarding_color => 'Цвет';

  @override
  String get recurring_recurring => 'Регулярно';

  @override
  String get recurring_income => 'ДОХОД';

  @override
  String get recurring_2D => '−2д';

  @override
  String get recurring_skipNextPayment => 'Пропустить следующий платеж?';

  @override
  String get recurring_cancel => 'Отмена';

  @override
  String get recurring_skip => 'Пропустить';

  @override
  String get recurring_noHistoryYet => 'Истории пока нет';

  @override
  String get recurring_expense => 'Расход';

  @override
  String get recurring_income_ => 'Доход';

  @override
  String get recurring_every => 'Каждые ';

  @override
  String get recurring_days => 'Дни';

  @override
  String get recurring_weeks => 'Недели';

  @override
  String get recurring_months => 'Месяцы';

  @override
  String get recurring_years => 'Годы';

  @override
  String get recurring_payments => 'Платежи';

  @override
  String get recurring_totalCost => 'Общая стоимость';

  @override
  String get recurring_account => 'Счет';

  @override
  String get recurring_category => 'Категория';

  @override
  String get recurring_paymentReminder => 'Напоминание о платеже';

  @override
  String get recurring_notificationWillFire =>
      'Уведомление сработает в следующую дату погашения в это время.';

  @override
  String get recurring_remind2DaysBefore => 'Напомнить за 2 дня';

  @override
  String get statistics_statistics => 'Статистика';

  @override
  String get statistics_expensesByCategory => 'Расходы по категориям';

  @override
  String get transactions_transactions => 'Транзакции';

  @override
  String get transactions_settled => 'Урегулировано';

  @override
  String get transfer_transfer => 'Перевод';

  @override
  String get transfer_from => 'ОТКУДА';

  @override
  String get transfer_to => 'КУДА';

  @override
  String get transfer_enterAnAmountToSeeTh =>
      'Введите сумму, чтобы увидеть конвертацию';

  @override
  String get wishlist_wishlist => 'Список желаний';

  @override
  String get wishlist_priority => 'Приоритет';

  @override
  String get shared_widgets_delete => 'Удалить?';

  @override
  String get shared_widgets_cancel => 'Отмена';

  @override
  String get shared_widgets_delete_ => 'Удалить';

  @override
  String get shared_widgets_none => 'Нет';

  @override
  String get shared_widgets_selectCurrency => 'Выбрать валюту';

  @override
  String get main_home => 'Главная';

  @override
  String get main_transactions => 'Транзакции';

  @override
  String get main_recurring => 'Повторяющийся';

  @override
  String get main_accounts => 'Счета';

  @override
  String get main_budgets => 'Бюджеты';

  @override
  String get main_more => 'Подробнее';

  @override
  String get onboarding_chooseLanguage => 'Выберите язык';

  @override
  String get error_required => 'Это поле обязательно для заполнения';

  @override
  String recurring_subscriptions(Object count) {
    return 'Подписки ($count)';
  }

  @override
  String recurring_installments(Object count) {
    return 'Рассрочка ($count)';
  }

  @override
  String get recurring_subscription => 'Подписка';

  @override
  String get recurring_installment => 'Рассрочка';

  @override
  String get recurring_installmentsRequireEndDate =>
      'Рассрочка должна иметь окончательную дату платежа.';

  @override
  String get backup_importFromOtherApps => 'Импорт из других приложений';

  @override
  String get backup_importDescription =>
      'Импортируйте данные из поддерживаемых приложений';

  @override
  String get backup_importFromGreenStash => 'Импорт из GreenStash (.json)';

  @override
  String get backup_automaticBackup => 'Автоматическое резервное копирование';

  @override
  String get backup_dailyAutoBackup =>
      'Ежедневное автоматическое резервное копирование';

  @override
  String get backup_changeFolder => 'Изменить папку';

  @override
  String get budget_budgetsAndGoals => 'Бюджеты и цели';

  @override
  String get onboarding_restoreGreenStash =>
      'Восстановление из GreenStash (.json)';

  @override
  String get savings_goalNotFound => 'Цель не найдена';

  @override
  String get savings_savedSoFar => 'Пока сохранено';

  @override
  String get savings_target => 'Цель';

  @override
  String savings_targetDate(String date) {
    return 'Целевая дата: $date';
  }

  @override
  String get savings_contribute => 'Внести свой вклад';

  @override
  String get savings_withdraw => 'Вывести';

  @override
  String get savings_noAccounts =>
      'Нет доступных аккаунтов. Пожалуйста, сначала добавьте учетную запись.';

  @override
  String get settings_budgetAlerts => 'Оповещения о бюджете';

  @override
  String get settings_budgetAlertsSub =>
      'Уведомлять о достижении бюджета или цели';

  @override
  String get settings_dailyReminder => 'Ежедневное напоминание';

  @override
  String get settings_dailyReminderSub =>
      'Напоминайте о ежедневной регистрации транзакций';

  @override
  String get settings_reminderTime => 'Время напоминания';

  @override
  String get settings_hapticFeedback => 'Тактильная обратная связь';

  @override
  String get settings_hapticFeedbackSub => 'Вибрация при взаимодействии';

  @override
  String get savings_saveGoal => 'Сохранить цель';

  @override
  String get more_loans => 'Займы и кредиты';

  @override
  String more_loansSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активных кредитов',
      few: '$count активных кредита',
      one: '1 активный кредит',
    );
    return '$_temp0';
  }

  @override
  String get loans_title => 'Займы и кредиты';

  @override
  String get loans_addLoan => 'Добавить кредит';

  @override
  String get loans_editLoan => 'Редактировать кредит';

  @override
  String get loans_loanName => 'Название кредита';

  @override
  String get loans_amount => 'Сумма';

  @override
  String get loans_startDate => 'Дата начала';

  @override
  String get loans_endDate => 'Дата окончания';

  @override
  String get loans_interestRateOptional => 'Процентная ставка (опционально)';

  @override
  String get loans_account => 'Связанный счет';

  @override
  String get loans_monthlyPayment => 'Ежемесячный платеж';

  @override
  String get loans_totalPayable => 'Всего к выплате';

  @override
  String get loans_remaining => 'Осталось';

  @override
  String get loans_paid => 'Выплачено';

  @override
  String get loans_logPayment => 'Внести платеж';

  @override
  String get loans_paymentReminder => 'Напоминание о платеже';

  @override
  String get loans_reminderDay => 'День напоминания';

  @override
  String get loans_notes => 'Заметки';

  @override
  String get loans_saveLoan => 'Сохранить кредит';

  @override
  String get loans_deleteLoan => 'Удалить кредит';

  @override
  String get loans_settled => 'Погашено';

  @override
  String loans_durationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяцев',
      few: '$count месяца',
      one: '1 месяц',
    );
    return '$_temp0';
  }

  @override
  String get loans_paymentHistory => 'История платежей';

  @override
  String get loans_noPayments => 'Платежей пока нет';

  @override
  String get loans_outstandingDebt => 'Остаток долга';

  @override
  String get loans_monthlyObligation => 'Ежемесячный платеж';

  @override
  String get backup_loans => 'Кредиты';

  @override
  String get backup_loanPayments => 'Платежи по кредитам';

  @override
  String get more_yearlyAnalysis => 'Годовой анализ';

  @override
  String get more_yearlyAnalysisSub => 'Прогноз денежного потока по месяцах';

  @override
  String get yearly_title => 'Годовой анализ';

  @override
  String get yearly_recurringExp => 'Регулярные расходы';

  @override
  String get yearly_recurringInc => 'Регулярные доходы';

  @override
  String get yearly_loans => 'Платежи по кредитам';

  @override
  String get yearly_borrowed => 'Срок возврата долгов';

  @override
  String get yearly_lentDue => 'Ожидаемый возврат долгов';

  @override
  String get yearly_inflow => 'Доходы';

  @override
  String get yearly_outflow => 'Расходы';

  @override
  String get yearly_netFlow => 'Чистый поток';

  @override
  String get yearly_totalInflow => 'Всего доходов';

  @override
  String get yearly_totalOutflow => 'Всего расходов';

  @override
  String get yearly_netCashFlow => 'Чистый денежный поток';

  @override
  String get yearly_noData => 'Нет запланированных операций';

  @override
  String get yearly_noDataSub =>
      'Добавьте регулярные платежи или кредиты для просмотра прогноза';

  @override
  String get budget_addBudget => 'Добавить бюджет';

  @override
  String get budget_addGoal => 'Добавить финансовую цель';

  @override
  String get add_transaction_possibleDuplicate => 'Возможный дубликат';

  @override
  String get add_transaction_goBack => 'Назад';

  @override
  String get add_transaction_saveAnyway => 'Все равно сохранить';

  @override
  String get loans_confirmDeleteLoan =>
      'Вы уверены, что хотите удалить этот кредит и все платежи по нему?';

  @override
  String get loans_confirmDeletePayment =>
      'Вы уверены, что хотите удалить эту запись о платеже?';

  @override
  String get split_transactions_title => 'Разделить категории';

  @override
  String get split_transactions_addSplit => 'Добавить часть';

  @override
  String get split_transactions_removeSplit => 'Удалить часть';

  @override
  String get split_transactions_allocated => 'Распределено';

  @override
  String get split_transactions_remaining => 'Остаток';

  @override
  String get split_transactions_fillRemaining => 'Заполнить остаток';

  @override
  String get split_transactions_breakdown => 'Детали разделения';

  @override
  String get split_transactions_mismatchError =>
      'Сумма частей должна быть равна общей сумме.';

  @override
  String get netWorth_title => 'Чистый капитал';

  @override
  String get netWorth_subtitle =>
      'Отслеживайте активы, обязательства и капитал со временем';

  @override
  String get netWorth_current => 'Текущий чистый капитал';

  @override
  String get netWorth_trend => 'Динамика чистого капитала';

  @override
  String get netWorth_totalAssets => 'Всего активов';

  @override
  String get netWorth_totalLiabilities => 'Всего обязательств';

  @override
  String get netWorth_liquidCash => 'Наличные и банковские счета';

  @override
  String get netWorth_goldValuation => 'Физическое золото';

  @override
  String get netWorth_fixedAssets => 'Имущество и инвестиции';

  @override
  String get netWorth_moneyLent => 'Одолженные деньги (Дебиторка)';

  @override
  String get netWorth_creditDebt => 'Кредитные карты и овердрафт';

  @override
  String get netWorth_loanDebt => 'Кредиты к выплате';

  @override
  String get netWorth_moneyBorrowed => 'Взятые в долг деньги (Кредиторка)';

  @override
  String get netWorth_assetBreakdown => 'Структура активов';

  @override
  String get netWorth_liabilityBreakdown => 'Структура обязательств';

  @override
  String get netWorth_noHistory =>
      'История капитала будет накапливаться автоматически по мере сохранения ежедневных снимков.';

  @override
  String get netWorth_debtRatio => 'Коэффициент долга';

  @override
  String get netWorth_history => 'История снимков';

  @override
  String get creditCard_utilization => 'Использование кредита';

  @override
  String get creditCard_availableCredit => 'Доступно';

  @override
  String get creditCard_limit => 'Лимит';

  @override
  String get creditCard_statementBalance => 'Сумма к оплате по выписке';

  @override
  String get creditCard_unbilledBalance => 'Не выставлено';

  @override
  String get creditCard_payBill => 'Оплатить долг по карте';

  @override
  String get creditCard_allCaughtUp =>
      'Все оплачено! Задолженность отсутствует';

  @override
  String get creditCard_payBillTitle => 'Оплата задолженности по карте';

  @override
  String get creditCard_payFromAccount => 'Счет списания';

  @override
  String get creditCard_paymentAmount => 'Сумма платежа';

  @override
  String get creditCard_fullStatement => 'Сумма по выписке';

  @override
  String get creditCard_fullBalance => 'Общий долг';

  @override
  String get creditCard_minPayment => 'Минимальный платеж';

  @override
  String get creditCard_customAmount => 'Другая сумма';

  @override
  String creditCard_paymentSuccess(String amount, String cardName) {
    return 'Оплачено $amount по карте $cardName';
  }

  @override
  String get creditCard_insufficientFunds =>
      'Сумма превышает доступный остаток';

  @override
  String get creditCard_invalidAmount => 'Пожалуйста, введите корректную сумму';

  @override
  String get onboarding_skipForNow => 'Пропустить сейчас';

  @override
  String get accounts_cardHolderOptional =>
      'Имя держателя карты (необязательно)';

  @override
  String get accounts_last4Digits => 'Последние 4 цифры';

  @override
  String get accounts_expiryDate => 'Срок действия (ММ/ГГ)';

  @override
  String get accounts_creditLimitOptional => 'Кредитный лимит (необязательно)';

  @override
  String get accounts_minPaymentOptional =>
      'Минимальный платеж (необязательно)';

  @override
  String get accounts_statementDayOptional => 'День выписки (необязательно)';

  @override
  String get accounts_statementDayExample => 'напр. 20';

  @override
  String get accounts_dueDayOptional => 'День платежа (необязательно)';

  @override
  String get accounts_dueDayExample => 'напр. 10';

  @override
  String get accounts_linkedAccountOptional =>
      'Связанный банковский счет (необязательно)';

  @override
  String get accounts_cardHolderHeader => 'ДЕРЖАТЕЛЬ КАРТЫ';

  @override
  String get accounts_expHeader => 'ДЕЙСТВИТЕЛЬНА ДО';

  @override
  String get accounts_notifyOnDueDate =>
      'Вы получите напоминание в день платежа';

  @override
  String get accounts_notifyWhenDue => 'Получать напоминания о сроках оплаты';

  @override
  String get accounts_remind2DaysBeforeDesc =>
      'Получить предварительное напоминание за 2 дня до срока оплаты';

  @override
  String transactions_selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано: $count',
      one: 'Выбран 1',
    );
    return '$_temp0';
  }

  @override
  String get transactions_changeCategory => 'Изменить категорию';

  @override
  String get transactions_deleteSelected => 'Удалить выбранные';

  @override
  String get transactions_advancedFilters => 'Расширенные фильтры';

  @override
  String get transactions_clearAll => 'Сбросить все';

  @override
  String get transactions_amountRange => 'Диапазон суммы';

  @override
  String get transactions_minAmount => 'Мин. сумма';

  @override
  String get transactions_maxAmount => 'Макс. сумма';

  @override
  String get transactions_applyFilters => 'Применить фильтры';

  @override
  String get presets_presetName => 'Название шаблона (напр., Утренний кофе)';

  @override
  String get presets_defaultAmount => 'Сумма по умолчанию';

  @override
  String get savings_goalName => 'Название цели';

  @override
  String get savings_goalNameHint => 'напр., Новая машина, Отпуск';

  @override
  String get savings_targetAmount => 'Целевая сумма';

  @override
  String get savings_targetDateOptional => 'Целевая дата (необязательно)';

  @override
  String get savings_selectDate => 'Выбрать дату';

  @override
  String get savings_amountRequired => 'Необходимо указать сумму';

  @override
  String get savings_noteOptional => 'Заметка (необязательно)';

  @override
  String get loans_skipInstallment => 'Пропустить следующий платеж по кредиту?';

  @override
  String get recurring_confirmDelete =>
      'Вы уверены, что хотите удалить этот регулярный платеж?';

  @override
  String get export_formatExcelOption => 'Excel (.xlsx)';

  @override
  String get export_formatPdfOption => 'Отчет PDF';

  @override
  String get export_pdfNoTransactions =>
      'За указанный период операций не обнаружено.';

  @override
  String get savings_saved => 'Сэкономлено';

  @override
  String get export_pdfDate => 'Дата';

  @override
  String get export_pdfDescription => 'Описание';

  @override
  String get accounts_noCardsYet => 'Нет карт';

  @override
  String get accounts_tapToAddCard => 'Нажмите +, чтобы добавить первую карту';

  @override
  String get savings_noGoalsYet => 'Нет целей накопления';

  @override
  String get savings_tapToAddGoal => 'Нажмите +, чтобы установить новую цель';

  @override
  String get netWorth_recordSnapshot => 'Записать снимок';

  @override
  String get netWorth_snapshotRecorded => 'Снимок записан';

  @override
  String get savings_noContributionsYet => 'Взносов пока нет';

  @override
  String get creditCard_closesStatementBillingCycle =>
      'Закрывает текущий расчетный период выписки';

  @override
  String get creditCard_clearsTotalDebt =>
      'Полностью погашает общую задолженность по карте';

  @override
  String get creditCard_requiredMinPayment => 'Обязательный минимальный платеж';

  @override
  String get creditCard_specifyCustomAmount =>
      'Укажите произвольную сумму платежа';

  @override
  String common_itemDeleted(String name) {
    return '\"$name\" удалено';
  }

  @override
  String get common_accountDeleted => 'Счет удален';

  @override
  String get common_cardDeleted => 'Карта удалена';

  @override
  String get common_transactionDeleted => 'Транзакция удалена';

  @override
  String get common_recordDeleted => 'Запись удалена';

  @override
  String get loans_skippedInstallment => 'Взнос по кредиту пропущен';

  @override
  String loans_loggedPayment(String amount) {
    return 'Зафиксирован платеж на сумму $amount';
  }

  @override
  String get loans_notificationsPermissionRequired =>
      'Требуется разрешение на уведомления';

  @override
  String get creditCard_selectFundingAccount =>
      'Пожалуйста, выберите счет списания';

  @override
  String get presets_presetUpdated => 'Шаблон обновлен';

  @override
  String get presets_presetAdded => 'Шаблон добавлен';

  @override
  String get presets_presetDeleted => 'Шаблон удален';

  @override
  String transactions_deletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count элементов',
      many: 'Удалено $count элементов',
      few: 'Удалено $count элемента',
      one: 'Удален 1 элемент',
    );
    return '$_temp0';
  }

  @override
  String get split_atLeastTwoCategories =>
      'Для разделения требуется не менее 2 категорий.';

  @override
  String get split_categoryAndAmountRequired =>
      'Каждая позиция разделения должна иметь категорию и сумму > 0.';

  @override
  String get presets_addQuickPresets => 'Добавить быстрые шаблоны в 1 касание';

  @override
  String get presets_quickPresetsDesc =>
      'Записывайте частые траты (кофе, транспорт, обед) одним касанием';

  @override
  String presets_loggedPreset(String title, String amount) {
    return 'Записано: $title ($amount)';
  }

  @override
  String get presets_createPreset => 'Создать шаблон';

  @override
  String get presets_editQuickPreset => 'Редактировать быстрый шаблон';

  @override
  String get presets_newQuickPreset => 'Новый быстрый шаблон';

  @override
  String get savings_addContribution => 'Добавить взнос';

  @override
  String get savings_withdrawFromGoal => 'Вывести из цели';

  @override
  String get savings_contribution => 'Взнос';

  @override
  String get savings_withdrawal => 'Снятие';

  @override
  String get savings_unknownAccount => 'Неизвестный счет';

  @override
  String get savings_fromAccount => 'Со счета';

  @override
  String get savings_toAccount => 'На счет';

  @override
  String get presets_quickLog => 'Быстрая запись';

  @override
  String accounts_dueOnDay(int day) {
    return 'Срок: $day-го числа';
  }

  @override
  String get accounts_cannotDeleteAccount => 'Невозможно удалить счет';

  @override
  String get common_ok => 'ОК';

  @override
  String get certificates_title => 'Срочные вклады и сертификаты';

  @override
  String get certificates_addCertificate => 'Добавить сертификат';

  @override
  String get certificates_editCertificate => 'Редактировать сертификат';

  @override
  String get certificates_noCertificates => 'Сертификатов пока нет';

  @override
  String get certificates_active => 'Активен';

  @override
  String get certificates_matured => 'Завершен';

  @override
  String get certificates_amount => 'Сумма вклада';

  @override
  String get certificates_collectionType => 'Выплата процентов';

  @override
  String get certificates_collectedSoFar => 'Получено на данный момент';

  @override
  String get certificates_expectedTotal => 'Ожидаемый общий доход';

  @override
  String get certificates_startDate => 'Дата начала';

  @override
  String get certificates_endDate => 'Дата погашения';

  @override
  String get certificates_redeem => 'Погасить сертификат';

  @override
  String certificates_redeemConfirm(String name, String amount) {
    return 'Вы уверены, что хотите погасить \"$name\"? Сумма вклада $amount будет возвращена на банковский счет.';
  }

  @override
  String get certificates_redeemedSuccess =>
      'Сертификат успешно погашен, сумма возвращена на счет.';

  @override
  String get certificates_name => 'Название сертификата';

  @override
  String get certificates_interestRate => 'Годовая процентная ставка (%)';

  @override
  String get certificates_linkedBankAccount => 'Связанный банковский счет';

  @override
  String get certificates_periodicYield => 'Периодический процентный доход';

  @override
  String get certificates_paymentReminder => 'Напоминание о выплате процентов';

  @override
  String get certificates_reminderTime => 'Время напоминания';

  @override
  String get certificates_reminder2DaysBefore => 'Напоминание за 2 дня';

  @override
  String get certificates_deleteCertificate => 'Удалить сертификат';

  @override
  String get certificates_confirmDeleteCertificate =>
      'Вы уверены, что хотите удалить этот сертификат? Все связанные операции будут удалены, а средства возвращены на ваш счет.';

  @override
  String get certificates_deleted => 'Сертификат удален';

  @override
  String get onboarding_stayOnTopOfFinances => 'Контролируйте свои финансы';

  @override
  String get onboarding_stayOnTopOfFinancesDesc =>
      'Включите своевременные напоминания, чтобы не пропустить платежи, просроченные счета или лимиты бюджета.';

  @override
  String get onboarding_featureBillTitle =>
      'Напоминания о счетах и датах платежей';

  @override
  String get onboarding_featureBillDesc =>
      'Получайте оповещения перед датами выписок по кредитным картам и взносами по кредитам.';

  @override
  String get onboarding_featureBudgetTitle => 'Оповещения по бюджету';

  @override
  String get onboarding_featureBudgetDesc =>
      'Получайте предупреждения при достижении 80% или 100% лимита расходов по категории.';

  @override
  String get onboarding_featureRecurringTitle => 'Регулярные подписки';

  @override
  String get onboarding_featureRecurringDesc =>
      'Будьте в курсе до автоматического продления регулярных счетов и подписок.';

  @override
  String get onboarding_allowNotifications => 'Разрешить уведомления';

  @override
  String get onboarding_maybeLater => 'Возможно позже';

  @override
  String get categories_subcategories => 'Подкатегории';

  @override
  String get categories_addSubcategory => 'Добавить подкатегорию';

  @override
  String get categories_parentCategory => 'Родительская категория';

  @override
  String get categories_noneRoot => 'Нет (Основная категория)';

  @override
  String get categories_ignoredBadge => 'Игнорируется';

  @override
  String get categories_excludeFromTotals => 'Исключить из итогов';

  @override
  String get categories_excludeFromTotalsSub =>
      'Скрывать в бюджетах и итоговых расходах за день';

  @override
  String get statistics_byCategory => 'По категориям';

  @override
  String get statistics_bySubcategory => 'По подкатегориям';

  @override
  String get backup_importFromTrackWallet => 'Импорт из TrackWallet (.csv)';

  @override
  String backup_importedTransactions(int count) {
    return 'Успешно импортировано операций: $count!';
  }

  @override
  String get onboarding_restoreTrackWallet => 'Импорт из TrackWallet (.csv)';

  @override
  String get transfer_categoryLocked => 'Перевод (Категория по умолчанию)';

  @override
  String get loans_noLoans => 'Кредитов пока нет';

  @override
  String get loans_noLoansSub =>
      'Нажмите +, чтобы добавить ипотеку, кредит или рассрочку';

  @override
  String get certificates_noCertificatesSub =>
      'Нажмите +, чтобы добавить вклады и сертификаты';

  @override
  String get common_undo => 'Отменить';

  @override
  String get common_close => 'Закрыть';

  @override
  String get common_required => 'Обязательно';

  @override
  String get common_invalid => 'Неверно';

  @override
  String get common_none => 'Нет';

  @override
  String common_enabledAt(String time) {
    return 'Вкл ($time)';
  }

  @override
  String get common_disabled => 'Выкл';

  @override
  String get freq_daily => 'Ежедневно';

  @override
  String get freq_yearly => 'Ежегодно';

  @override
  String recurring_transfers(Object count) {
    return 'Переводы ($count)';
  }

  @override
  String get recurring_transfer => 'Перевод';

  @override
  String get recurring_transferCaps => 'ПЕРЕВОД';

  @override
  String get recurring_noRecurringTransfers => 'Нет регулярных переводов';

  @override
  String recurring_subtitleCount(int count) {
    return '$count подписок и регулярных платежей';
  }

  @override
  String recurring_perWeek(String amount) {
    return '$amount / нед.';
  }

  @override
  String get recurring_perMonth => '/ мес.';

  @override
  String get recurring_fromAccount => 'Со счёта';

  @override
  String get recurring_toAccount => 'На счёт';

  @override
  String recurring_targetAmount(String currency) {
    return 'Целевая сумма ($currency)';
  }

  @override
  String get recurring_autoPayAt => 'Автоплатёж в';

  @override
  String get recurring_autoPayOnDueDate => 'Автооплата в дату платежа';

  @override
  String get recurring_autoPayEnabledSub =>
      'Будет автоматически проведено в срок';

  @override
  String get recurring_autoPayDisabledSub =>
      'Автоматически проводить платёж при наступлении срока';

  @override
  String get recurring_autoPayTime => 'Время автооплаты';

  @override
  String get recurring_reminderEnabledSub =>
      'Вы получите уведомление в день платежа';

  @override
  String get recurring_reminderDisabledSub =>
      'Получать напоминание о сроке платежа';

  @override
  String get recurring_earlyReminderEnabledSub =>
      'Дополнительное напоминание за 2 дня в то же время';

  @override
  String get recurring_earlyReminderDisabledSub =>
      'Напоминать также за 2 дня до срока';

  @override
  String get recurring_addRecurringBtn => 'Добавить платёж';

  @override
  String get recurring_paymentDetails => 'Детали платежа';

  @override
  String get recurring_linkedAccount => 'Привязанный счёт';

  @override
  String get recurring_deletedAccount => 'Удалённый счёт';

  @override
  String get recurring_frequency => 'Периодичность';

  @override
  String get recurring_type => 'Тип';

  @override
  String get recurring_startDate => 'Дата начала';

  @override
  String get recurring_nextDueDate => 'Следующий платёж';

  @override
  String get recurring_autoPay => 'Автооплата';

  @override
  String get recurring_reminder => 'Напоминание';

  @override
  String get recurring_endDate => 'Дата окончания';

  @override
  String get recurring_totalValue => 'Общая сумма';

  @override
  String get recurring_notes => 'Заметки';

  @override
  String get recurring_upcomingPayments => 'Предстоящие платежи';

  @override
  String recurring_remainingCount(int count) {
    return 'Осталось: $count';
  }

  @override
  String get recurring_allInstallmentsCompleted => 'Все платежи завершены';

  @override
  String recurring_installmentOf(int num, int total) {
    return '№$num из $total';
  }

  @override
  String get recurring_paymentPaid => 'Платёж выполнен';

  @override
  String get recurring_paymentSkipped => 'Платёж пропущен';

  @override
  String get presets_transfer => 'Перевод';

  @override
  String get presets_selectDifferentAccounts =>
      'Выберите разные счета списания и зачисления.';

  @override
  String presets_targetAmountOptional(String currency) {
    return 'Сумма в $currency (Необязательно)';
  }

  @override
  String get transactions_transfers => 'Переводы';

  @override
  String transactions_selectedItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано элементов: $count',
      one: 'Выбран 1 элемент',
    );
    return '$_temp0';
  }

  @override
  String transactions_entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записей',
      one: '1 запись',
    );
    return '$_temp0';
  }

  @override
  String get transactions_clearSelection => 'Снять выделение';

  @override
  String get transactions_transferTitle => 'Операция перевода';

  @override
  String get transactions_transferBody =>
      'Эта операция является частью перевода между счетами и не редактируется по отдельности. Удалить весь перевод?';

  @override
  String get transactions_deleteTransfer => 'Удалить перевод';

  @override
  String get transactions_transferDeleted => 'Перевод удалён';

  @override
  String get transactions_certTitle => 'Операция по сертификату';

  @override
  String get transactions_certBody =>
      'Эта операция связана со вкладом / сертификатом. Управляйте ею в разделе «Сертификаты» для точности балансов.';

  @override
  String get transactions_viewCertificate => 'Открыть сертификат';

  @override
  String get transactions_openCertificates => 'Перейти к сертификатам';

  @override
  String get transactions_loanFallback => 'Кредит';

  @override
  String get transactions_loanPayment => 'Платёж по кредиту';

  @override
  String get transactions_goalContribution => 'Пополнение цели';

  @override
  String get transactions_goalWithdrawal => 'Снятие с цели';

  @override
  String get calendar_repayment => 'Возврат';

  @override
  String accounts_subtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count счетов',
      one: '1 счёт',
    );
    return '$_temp0';
  }

  @override
  String get accounts_tabAccounts => 'Счета';

  @override
  String get accounts_tabCards => 'Карты';

  @override
  String get accounts_addCardBtn => 'Добавить карту';

  @override
  String get accounts_addNewCardBtn => 'Добавить новую карту';

  @override
  String get accounts_editCard => 'Редактировать карту';

  @override
  String get accounts_cardNameHint => 'Название карты (напр. Visa Platinum)';

  @override
  String get accounts_debitCard => 'Дебетовая карта';

  @override
  String get accounts_prepaidCard => 'Предоплаченная карта';

  @override
  String get accounts_pinToWidget => 'Закрепить в виджете';

  @override
  String get accounts_unpinFromWidget => 'Открепить от виджета';

  @override
  String get accounts_maxPinnedWarning => 'Нельзя закрепить больше 3 счетов';

  @override
  String get accounts_selectLinkedBank =>
      'Выберите привязанный банковский счёт для этой карты.';

  @override
  String get accounts_debitSharesBalance =>
      'Дебетовые карты используют баланс привязанного счёта.';

  @override
  String get accounts_linkedBankRequired => 'Привязанный счёт (Обязательно)';

  @override
  String get accounts_amountCurrentlyOwed => 'Текущая задолженность';

  @override
  String get accounts_initialAmountOwed => 'Начальная задолженность';

  @override
  String get accounts_cardDebtHint =>
      'Введите текущий долг по карте (сохранится как задолженность)';

  @override
  String accounts_nextCycleCloses(int day) {
    return 'Следующая выписка закрывается около $day числа';
  }

  @override
  String accounts_spotPriceLabel(int karat) {
    return 'Спотовая цена ($karatк золото/г)';
  }

  @override
  String get accounts_weightTimesPurity => 'Вес × проба';

  @override
  String accounts_blockDeleteRecurring(int count) {
    return 'На счёте $count активных регулярных платежей. Сначала перенесите или удалите их.';
  }

  @override
  String accounts_blockDeleteLoans(int count) {
    return 'К счёту привязано $count активных кредитов. Сначала перенесите или удалите их.';
  }

  @override
  String accounts_blockDeleteCertificates(int count) {
    return 'К счёту привязано $count активных сертификатов. Сначала погасите или удалите их.';
  }

  @override
  String accounts_blockDeleteLended(int count) {
    return 'На счёте $count непогашенных долгов. Сначала закройте их.';
  }

  @override
  String accounts_blockDeleteSavings(int count) {
    return 'Счёт используется в $count взносах в цели. Сначала измените или удалите их.';
  }

  @override
  String accounts_blockDeletePresets(int count) {
    return 'Счёт используется в $count шаблонах операций. Сначала измените или удалите их.';
  }

  @override
  String accounts_blockDeleteCards(int count) {
    return 'К счёту привязано $count карт. Сначала отвяжите или удалите их.';
  }

  @override
  String get add_transaction_selectAccountOrCard => 'Выберите счёт или карту.';

  @override
  String get add_transaction_balanced => 'Сбалансировано';

  @override
  String add_transaction_similarExists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Уже существует $count похожих операций:',
      few: 'Уже существует $count похожие операции:',
      one: 'Похожая операция уже существует:',
    );
    return '$_temp0';
  }

  @override
  String budget_goalsCountSubtitle(int budgets, int goals) {
    return '$budgets бюджетов · $goals целей';
  }

  @override
  String get budget_savingsGoalsCaps => 'ЦЕЛИ НАКОПЛЕНИЙ';

  @override
  String budget_percentSaved(String percent) {
    return 'Накоплено $percent%';
  }

  @override
  String budget_ofTarget(String amount) {
    return 'из $amount';
  }

  @override
  String get budget_goalsTab => 'Цели';

  @override
  String get budget_completed => 'Выполнено';

  @override
  String get savings_newGoal => 'Новая цель накопления';

  @override
  String get savings_editGoal => 'Редактировать цель';

  @override
  String get certificates_activePrincipal => 'Активный капитал';

  @override
  String get certificates_activeCount => 'Активные';

  @override
  String certificates_linkedBank(String name) {
    return 'Привязан: $name';
  }

  @override
  String certificates_yieldSummary(String amount, String type) {
    return 'Доход: $amount ($type)';
  }

  @override
  String certificates_maturesOn(String date) {
    return 'Погашение: $date';
  }

  @override
  String get certificates_settledCaps => 'ПОГАШЕН';

  @override
  String get certificates_activeCaps => 'АКТИВЕН';

  @override
  String get certificates_annualRate => 'Годовая ставка';

  @override
  String get certificates_periodicYieldLabel => 'Периодический доход';

  @override
  String get certificates_maturedAndSettled => 'Погашен и закрыт';

  @override
  String get certificates_payoutOverride => 'Выплата (вручную)';

  @override
  String get certificates_dayRange => 'День (1–31)';

  @override
  String get certificates_noBankAccounts =>
      'Нет банковских счетов. Создайте счёт для получения выплат.';

  @override
  String get certificates_selectLinkedBank =>
      'Выберите привязанный банковский счёт.';

  @override
  String get creditCard_noFundingAccounts =>
      'Нет счетов для оплаты счёта по карте.';

  @override
  String get creditCard_processing => 'Обработка...';

  @override
  String creditCard_payAmountBtn(String amount) {
    return 'Оплатить $amount';
  }

  @override
  String get insights_loanPaymentsThisMonth =>
      'Выплаты по кредитам в этом месяце';

  @override
  String get insights_spendingForecast => 'Прогноз расходов';

  @override
  String get insights_forecastPrefix =>
      'При таком темпе к концу месяца расходы составят ';

  @override
  String insights_forecastSuffix(String month, int days) {
    return ' за $month — осталось $days дн.';
  }

  @override
  String get insights_forecastDisclaimer =>
      'Прогноз по текущим тратам без учёта будущих регулярных платежей.';

  @override
  String insights_forecastAccuracy(int days) {
    return 'На основе первых $days дн. — точность растёт в течение месяца.';
  }

  @override
  String insights_projAmount(String amount) {
    return 'Прогноз: $amount';
  }

  @override
  String insights_projOfBudget(String percent) {
    return ' ($percent% от бюджета)';
  }

  @override
  String get insights_outstanding => 'Остаток долга';

  @override
  String get insights_monthlyObligation => 'Ежемесячный платёж';

  @override
  String get loans_principal => 'Основной долг';

  @override
  String get loans_interestRate => 'Процентная ставка';

  @override
  String get loans_duration => 'Срок';

  @override
  String get loans_transferTo => 'Зачислить сумму кредита на';

  @override
  String get loans_payFrom => 'Списывать платежи с';

  @override
  String loans_dueDayTime(int day, String time) {
    return 'Платёж: $day числа в $time';
  }

  @override
  String more_activeCount(int count) {
    return '$count активных';
  }

  @override
  String more_toolsSubtitle(int count) {
    return '$count финансовых инструментов и настроек';
  }

  @override
  String get more_totalWealthCaps => 'ОБЩЕЕ СОСТОЯНИЕ';

  @override
  String get more_liveNetWorthSub => 'Совокупный чистый капитал по всем счетам';

  @override
  String more_assetsAmount(String amount) {
    return 'Активы: $amount';
  }

  @override
  String more_liabilitiesAmount(String amount) {
    return 'Обязательства: $amount';
  }

  @override
  String get netWorth_debtFree => 'Без долгов';

  @override
  String get netWorth_showLess => 'Свернуть';

  @override
  String netWorth_showAll(int count) {
    return 'Показать все ($count)';
  }

  @override
  String get netWorth_zeroLiabilities =>
      'Обязательств нет! Текущий долг равен 0,00.';

  @override
  String get netWorth_lentDebts => 'Долги и займы';

  @override
  String netWorth_snapBreakdown(String assets, String accounts) {
    return 'Активы: $assets · Счета: $accounts';
  }

  @override
  String get onboarding_nameRequired => 'Укажите имя';

  @override
  String get onboarding_popularCurrencies => 'Популярные валюты';

  @override
  String get onboarding_debitCardNextStep =>
      'Вы сможете добавить дебетовую карту к этому счёту на следующем шаге';

  @override
  String get onboarding_addDebitCardTitle => 'Добавить дебетовую карту';

  @override
  String get onboarding_addDebitCardDesc =>
      'Привяжите дебетовую карту к новому счёту для удобного учёта расходов.';

  @override
  String get onboarding_cardName => 'Название карты';

  @override
  String get onboarding_cardholderName => 'Владелец карты';

  @override
  String get onboarding_last4Digits => 'Последние 4 цифры';

  @override
  String get onboarding_cardColor => 'Цвет карты';

  @override
  String wrapped_zeroSpendOfDays(int total) {
    return 'из $total дн. без трат';
  }

  @override
  String get wrapped_savingsRateLabel => 'Норма сбережений';

  @override
  String get wrapped_topCategoryLabel => 'Топ-категория';

  @override
  String get wrapped_zeroSpendDaysLabel => 'Дни без трат';

  @override
  String get wrapped_footerTag => '★ Приватный и офлайн-контроль финансов ★';

  @override
  String get yearly_tapToExpand => 'Нажмите, чтобы раскрыть';

  @override
  String get yearly_noDataBadge => 'Нет данных';

  @override
  String get export_formatHeader => 'ФОРМАТ ЭКСПОРТА';

  @override
  String export_pdfPeriod(String range) {
    return 'Период: $range';
  }

  @override
  String export_pdfCurrency(String currency) {
    return 'Валюта: $currency';
  }

  @override
  String export_pdfGenerated(String date) {
    return 'Создано: $date';
  }

  @override
  String export_pdfPageOf(int page, int total) {
    return 'Стр. $page из $total';
  }

  @override
  String get export_pdfTotalAssets => 'Всего активов';

  @override
  String get export_pdfTotalLiabilities => 'Всего обязательств';

  @override
  String get export_pdfCurrentNetWorth => 'Текущий капитал';

  @override
  String get export_pdfCategory => 'Категория';

  @override
  String export_pdfAmountHeader(String currency) {
    return 'Сумма ($currency)';
  }

  @override
  String get export_pdfPercentOfExpenses => '% от общих трат';

  @override
  String get backup_encryptedTitle => 'Зашифрованная копия';

  @override
  String get backup_encryptedPrompt =>
      'Введите пароль, которым зашифрован этот файл:';

  @override
  String get backup_password => 'Пароль';

  @override
  String get backup_confirmPassword => 'Подтвердите пароль';

  @override
  String get backup_decryptContinue => 'Расшифровать и продолжить';

  @override
  String get backup_chooseRestoreMode => 'Выберите режим восстановления';

  @override
  String get backup_chooseRestoreModeDesc =>
      'Выберите полное восстановление или только отдельные разделы.';

  @override
  String get backup_selectiveRestore => 'Выборочное восстановление';

  @override
  String get backup_selectiveRestoreDesc =>
      'Восстановите выбранные данные без удаления остальной базы.';

  @override
  String get backup_fullRestore => 'Полное восстановление';

  @override
  String get backup_fullRestoreDesc =>
      'Полностью заменяет текущую базу данных и настройки из копии.';

  @override
  String get backup_selectiveBackup => 'Выборочная копия';

  @override
  String get backup_selectiveBackupBtn => 'Выборочная копия...';

  @override
  String get backup_selectiveBackupDesc =>
      'Выберите финансовые данные, которые нужно экспортировать в архив резервной копии.';

  @override
  String get backup_selectedRestoredSuccess =>
      'Выбранные данные успешно восстановлены!';

  @override
  String get backup_savingsGoals => 'Цели накоплений';

  @override
  String get backup_savingsContributions => 'Взносы в цели';

  @override
  String get backup_encryptionDisabled => 'Шифрование копий отключено';

  @override
  String get backup_encryptionEnabled => 'Шифрование копий включено';

  @override
  String backup_encryptionFailed(String error) {
    return 'Ошибка шифрования: $error';
  }

  @override
  String get backup_encryptAutoTitle => 'Шифровать автокопии';

  @override
  String get backup_encryptAutoDesc =>
      'Защита автокопий AES-GCM-256. При утере пароля восстановление невозможно.';

  @override
  String get backup_passwordEmpty => 'Пароль не может быть пустым';

  @override
  String get backup_passwordsMismatch => 'Пароли не совпадают';

  @override
  String get backup_setPassword => 'Задать пароль';

  @override
  String backup_autoCreated(String file) {
    return 'Автокопия создана: $file';
  }

  @override
  String backup_autoFailed(String error) {
    return 'Ошибка автокопии: $error';
  }

  @override
  String get backup_nightlySchedule =>
      'Каждую ночь около 2:00 в выбранную папку';

  @override
  String get backup_noFolderSelected => 'Папка не выбрана';

  @override
  String get backup_keepCopies => 'Хранить копий:';

  @override
  String get backup_encryptAes => 'Шифровать (AES-GCM)';

  @override
  String backup_failedError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String backup_lastSuccess(String date, String kb) {
    return 'Последний: $date ($kb КБ)';
  }

  @override
  String get backup_backingUp => 'Создание копии...';

  @override
  String get backup_backUpNow => 'Создать сейчас';

  @override
  String get backup_androidIdleNote =>
      'Запускается около 2:00. Android может отложить задачу в режиме сна.';

  @override
  String get backup_selectAll => 'Выбрать все';

  @override
  String get backup_deselectAll => 'Снять все';

  @override
  String get backup_selectiveSaved => 'Выборочная копия сохранена!';

  @override
  String backup_exportFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String backup_exportSelected(int count) {
    return 'Экспортировать ($count)';
  }

  @override
  String backup_restoreSelected(int count) {
    return 'Восстановить ($count)';
  }

  @override
  String get backup_selectiveRestoreNote =>
      'Будут восстановлены только выбранные разделы. Остальные данные не изменятся.';

  @override
  String backup_countInBackup(int count) {
    return '$count в копии';
  }

  @override
  String get backup_entityTxSplitsPresets => 'Операции, сплиты и шаблоны';

  @override
  String get backup_entityRecurringHistory => 'Регулярные платежи и история';

  @override
  String get backup_entityLoansPayments => 'Кредиты и платежи';

  @override
  String get backup_entityLentContacts => 'Долги и контакты';

  @override
  String get backup_entityAssetsValuables => 'Активы и имущество';

  @override
  String get backup_entityWishlistGoals => 'Список желаний и цели';

  @override
  String get common_perDay => '/ день';

  @override
  String common_daysShort(int count) {
    return '$count д';
  }

  @override
  String get common_splitCaps => 'РАЗД.';

  @override
  String budget_deletedCategory(String name) {
    return 'Удалено: $name';
  }

  @override
  String get loans_paymentDeleted => 'Платёж удалён';

  @override
  String certificates_collectionDayLabel(String frequency, int day) {
    return '$frequency (День $day)';
  }

  @override
  String add_transaction_duplicateItem(
      String amount, String date, String desc) {
    return '• $amount ($date)$desc';
  }

  @override
  String creditCard_billPaymentDesc(String name) {
    return 'Оплата кредитной карты — $name';
  }

  @override
  String get onboarding_defaultBankName => 'Основной банк';

  @override
  String get onboarding_defaultCardholder => 'УЧАСТНИК EXPENSY';

  @override
  String get onboarding_defaultUser => 'Пользователь';

  @override
  String get export_excelSheetName => 'Транзакции';

  @override
  String get export_headerDate => 'Дата';

  @override
  String get export_headerDescription => 'Описание';

  @override
  String get export_headerType => 'Тип';

  @override
  String get export_headerAmount => 'Сумма';

  @override
  String get export_headerCurrency => 'Валюта';

  @override
  String get export_headerAccount => 'Счёт';

  @override
  String get export_headerCategory => 'Категория';

  @override
  String get export_headerSubcategory => 'Подкатегория';

  @override
  String get export_headerNote => 'Заметка';

  @override
  String get cat_food_exp => 'Еда и кафе';

  @override
  String get cat_transport => 'Транспорт';

  @override
  String get cat_shopping => 'Покупки';

  @override
  String get cat_bills => 'Счета и ЖКХ';

  @override
  String get cat_health => 'Здоровье';

  @override
  String get cat_entertainment => 'Развлечения';

  @override
  String get cat_education => 'Образование';

  @override
  String get cat_personal => 'Уход за собой';

  @override
  String get cat_salary => 'Зарплата';

  @override
  String get cat_freelance => 'Фриланс';

  @override
  String get cat_investments => 'Инвестиции';

  @override
  String get cat_gifts => 'Подарки';

  @override
  String get cat_other_inc => 'Прочие доходы';

  @override
  String get cat_other_exp => 'Прочие расходы';

  @override
  String get cat_sys_transfer => 'Перевод';

  @override
  String get cat_sys_investment => 'Инвестиция';

  @override
  String get sub_groceries => 'Продукты';

  @override
  String get sub_restaurants => 'Рестораны';

  @override
  String get sub_delivery => 'Доставка';

  @override
  String get sub_coffee_tea => 'Кофе и чай';

  @override
  String get sub_fuel => 'Топливо';

  @override
  String get sub_public_transit => 'Общественный транспорт';

  @override
  String get sub_taxi_ride => 'Такси';

  @override
  String get sub_maintenance => 'Обслуживание';

  @override
  String get sub_parking_tolls => 'Парковка и сборы';

  @override
  String get sub_clothing => 'Одежда';

  @override
  String get sub_electronics => 'Электроника';

  @override
  String get sub_home_furniture => 'Дом и мебель';

  @override
  String get sub_gifts => 'Подарки';

  @override
  String get sub_electricity => 'Электричество';

  @override
  String get sub_internet => 'Интернет';

  @override
  String get sub_water => 'Вода';

  @override
  String get sub_phone => 'Телефон';

  @override
  String get sub_medicine => 'Лекарства';

  @override
  String get sub_doctor => 'Врач';

  @override
  String get sub_movies => 'Кино';

  @override
  String get sub_games => 'Игры';

  @override
  String get sub_subscriptions => 'Подписки';

  @override
  String get notif_overBudgetTitle => '🚨 Превышение бюджета';

  @override
  String notif_overBudgetBody(String category, String amount, String period) {
    return '$category — превышение лимита ($period) на $amount';
  }

  @override
  String get notif_goalReachedTitle => '🎉 Цель достигнута';

  @override
  String notif_goalReachedBody(String amount, String name) {
    return 'Вы достигли цели $amount для «$name»!';
  }

  @override
  String get notif_certPayoutDueTitle => '📈 Выплата по сертификату';

  @override
  String get notif_certPayoutUpcomingTitle =>
      '📈 Скорая выплата по сертификату';

  @override
  String notif_certPayoutBody(String name) {
    return 'Выплата процентов по «$name» сегодня.';
  }

  @override
  String notif_certPayoutSoonBody(String name) {
    return 'Выплата процентов по «$name» через 2 дня.';
  }

  @override
  String get notif_creditBillDueTodayTitle => '💳 Счёт к оплате сегодня';

  @override
  String get notif_creditBillDueSoonTitle => '💳 Скоро оплата счёта';

  @override
  String get notif_dailyReminderTitle => '📝 Ежедневное напоминание';

  @override
  String get notif_dailyReminderBody =>
      'Не забудьте записать сегодняшние расходы.';

  @override
  String notif_lendedDueTitle(String emoji, String name) {
    return '$emoji Срок: $name';
  }

  @override
  String get notif_loanPaymentDueTitle => '🏦 Платёж по кредиту';

  @override
  String notif_loanPaymentDueBody(String name) {
    return 'Платёж по кредиту «$name» сегодня.';
  }

  @override
  String get notif_autoBackupFailedTitle => 'Ошибка автокопирования';

  @override
  String notif_autoBackupFailedBody(String error) {
    return 'Expensy не удалось создать резервную копию: $error';
  }

  @override
  String notif_recurringTransferBody(String amount) {
    return 'Ожидается перевод $amount';
  }

  @override
  String notif_recurringIncomeBody(String amount) {
    return 'Ожидается доход $amount';
  }

  @override
  String notif_recurringExpenseBody(String amount) {
    return 'Ожидается платёж $amount';
  }

  @override
  String notif_creditBillDueTodayBody(String name) {
    return 'Счёт $name должен быть оплачен сегодня.';
  }

  @override
  String notif_creditBillDueSoonBody(String name) {
    return 'Счёт $name должен быть оплачен через 2 дня.';
  }

  @override
  String notif_lendedLentDueBody(String amount, String name) {
    return '$amount, которые вы одолжили $name, подлежат возврату сегодня';
  }

  @override
  String notif_lendedBorrowedDueBody(String amount, String name) {
    return '$amount, которые вы заняли у $name, подлежат возврату сегодня';
  }

  @override
  String notif_recurringTransferDueSoonBody(String amount) {
    return 'Перевод $amount через 2 дня';
  }

  @override
  String notif_recurringIncomeDueSoonBody(String amount) {
    return 'Поступление $amount ожидается через 2 дня';
  }

  @override
  String notif_recurringExpenseDueSoonBody(String amount) {
    return 'Платёж $amount через 2 дня';
  }

  @override
  String get currency_USD => 'Доллар США';

  @override
  String get currency_EUR => 'Евро';

  @override
  String get currency_GBP => 'Фунт стерлингов';

  @override
  String get currency_BRL => 'Бразильский реал';

  @override
  String get currency_PEN => 'Перуанский соль';

  @override
  String get currency_MXN => 'Мексиканское песо';

  @override
  String get currency_COP => 'Колумбийское песо';

  @override
  String get currency_CLP => 'Чилийское песо';

  @override
  String get currency_ARS => 'Аргентинское песо';

  @override
  String get currency_CAD => 'Канадский доллар';

  @override
  String get currency_AUD => 'Австралийский доллар';

  @override
  String get currency_EGP => 'Египетский фунт';

  @override
  String get currency_SAR => 'Саудовский риял';

  @override
  String get currency_AED => 'Дирхам ОАЭ';

  @override
  String get currency_KWD => 'Кувейтский динар';

  @override
  String get currency_QAR => 'Катарский риал';

  @override
  String get currency_BHD => 'Бахрейнский динар';

  @override
  String get currency_OMR => 'Оманский риал';

  @override
  String get currency_JOD => 'Иорданский динар';

  @override
  String get currency_MAD => 'Марокканский дирхам';

  @override
  String get currency_TND => 'Тунисский динар';

  @override
  String get currency_LYD => 'Ливийский динар';

  @override
  String get currency_DZD => 'Алжирский динар';

  @override
  String get currency_SDG => 'Суданский фунт';

  @override
  String get currency_NGN => 'Нигерийская найра';

  @override
  String get currency_GHS => 'Ганский седи';

  @override
  String get currency_KES => 'Кенийский шиллинг';

  @override
  String get currency_ZAR => 'Южноафриканский рэнд';

  @override
  String get currency_ETB => 'Эфиопский быр';

  @override
  String get currency_TZS => 'Танзанийский шиллинг';

  @override
  String get currency_UGX => 'Угандийский шиллинг';

  @override
  String get currency_RWF => 'Руандийский франк';

  @override
  String get currency_XOF => 'Западноафриканский франк КФА';

  @override
  String get currency_XAF => 'Центральноафриканский франк КФА';

  @override
  String get currency_MZN => 'Мозамбикский метикал';

  @override
  String get currency_ZMW => 'Замбийская квача';

  @override
  String get currency_JPY => 'Японская иена';

  @override
  String get currency_CNY => 'Китайский юань';

  @override
  String get currency_INR => 'Индийская рупия';

  @override
  String get currency_KRW => 'Южнокорейская вона';

  @override
  String get currency_IDR => 'Индонезийская рупия';

  @override
  String get currency_MYR => 'Малайзийский ринггит';

  @override
  String get currency_SGD => 'Сингапурский доллар';

  @override
  String get currency_THB => 'Тайский бат';

  @override
  String get currency_VND => 'Вьетнамский донг';

  @override
  String get currency_PHP => 'Филиппинское песо';

  @override
  String get currency_PKR => 'Пакистанская рупия';

  @override
  String get currency_BDT => 'Бангладешская така';

  @override
  String get currency_LKR => 'Шри-ланкийская рупия';

  @override
  String get currency_NPR => 'Непальская рупия';

  @override
  String get currency_MMK => 'Мьянманский кьят';

  @override
  String get currency_TWD => 'Тайваньский доллар';

  @override
  String get currency_HKD => 'Гонконгский доллар';

  @override
  String get currency_ILS => 'Израильский шекель';

  @override
  String get currency_TRY => 'Турецкая лира';

  @override
  String get currency_CHF => 'Швейцарский франк';

  @override
  String get currency_SEK => 'Шведская крона';

  @override
  String get currency_NOK => 'Норвежская крона';

  @override
  String get currency_DKK => 'Датская крона';

  @override
  String get currency_PLN => 'Польский злотый';

  @override
  String get currency_CZK => 'Чешская крона';

  @override
  String get currency_HUF => 'Венгерский форинт';

  @override
  String get currency_RON => 'Румынский лей';

  @override
  String get currency_BGN => 'Болгарский лев';

  @override
  String get currency_RUB => 'Российский рубль';

  @override
  String get currency_UAH => 'Украинская гривна';

  @override
  String get currency_GEL => 'Грузинский лари';

  @override
  String get currency_AFN => 'Афганский афгани';

  @override
  String get currency_ALL => 'Албанский лек';

  @override
  String get currency_AMD => 'Армянский драм';

  @override
  String get currency_AOA => 'Ангольская кванза';

  @override
  String get currency_AWG => 'Арубанский флорин';

  @override
  String get currency_AZN => 'Азербайджанский манат';

  @override
  String get currency_BAM => 'Конвертируемая марка Боснии и Герцеговины';

  @override
  String get currency_BBD => 'Барбадосский доллар';

  @override
  String get currency_BIF => 'Бурундийский франк';

  @override
  String get currency_BMD => 'Бермудский доллар';

  @override
  String get currency_BND => 'Брунейский доллар';

  @override
  String get currency_BOB => 'Боливийский боливиано';

  @override
  String get currency_BSD => 'Багамский доллар';

  @override
  String get currency_BTN => 'Бутанский нгултрум';

  @override
  String get currency_BWP => 'Ботсванская пула';

  @override
  String get currency_BYN => 'Белорусский рубль';

  @override
  String get currency_BZD => 'Белизский доллар';

  @override
  String get currency_CDF => 'Конголезский франк';

  @override
  String get currency_CRC => 'Коста-риканский колон';

  @override
  String get currency_CUP => 'Кубинское песо';

  @override
  String get currency_CVE => 'Эскудо Кабо-Верде';

  @override
  String get currency_DJF => 'Франк Джибути';

  @override
  String get currency_DOP => 'Доминиканское песо';

  @override
  String get currency_ERN => 'Эритрейская накфа';

  @override
  String get currency_FJD => 'Доллар Фиджи';

  @override
  String get currency_GIP => 'Гибралтарский фунт';

  @override
  String get currency_GMD => 'Гамбийский даласи';

  @override
  String get currency_GNF => 'Гвинейский франк';

  @override
  String get currency_GTQ => 'Гватемальский кетсаль';

  @override
  String get currency_GYD => 'Гайанский доллар';

  @override
  String get currency_HNL => 'Гондурасская лемпира';

  @override
  String get currency_HTG => 'Гаитянский гурд';

  @override
  String get currency_IQD => 'Иракский динар';

  @override
  String get currency_IRR => 'Иранский риал';

  @override
  String get currency_ISK => 'Исландская крона';

  @override
  String get currency_JMD => 'Ямайский доллар';

  @override
  String get currency_KGS => 'Киргизский сом';

  @override
  String get currency_KHR => 'Камбоджийский риель';

  @override
  String get currency_KMF => 'Коморский франк';

  @override
  String get currency_KYD => 'Доллар Каймановых островов';

  @override
  String get currency_KZT => 'Казахстанский тенге';

  @override
  String get currency_LAK => 'Лаосский кип';

  @override
  String get currency_LBP => 'Ливанский фунт';

  @override
  String get currency_LRD => 'Либерийский доллар';

  @override
  String get currency_LSL => 'Лоти Лесото';

  @override
  String get currency_MDL => 'Молдавский лей';

  @override
  String get currency_MGA => 'Малагасийский ариари';

  @override
  String get currency_MKD => 'Македонский денар';

  @override
  String get currency_MNT => 'Монгольский тугрик';

  @override
  String get currency_MOP => 'Патака Макао';

  @override
  String get currency_MRU => 'Мавританская угия';

  @override
  String get currency_MUR => 'Маврикийская рупия';

  @override
  String get currency_MVR => 'Мальдивская руфия';

  @override
  String get currency_MWK => 'Малавийская квача';

  @override
  String get currency_NAD => 'Намибийский доллар';

  @override
  String get currency_NIO => 'Никарагуанская кордоба';

  @override
  String get currency_NZD => 'Новозеландский доллар';

  @override
  String get currency_PAB => 'Панамское бальбоа';

  @override
  String get currency_PGK => 'Кина Папуа — Новой Гвинеи';

  @override
  String get currency_PYG => 'Парагвайский гуарани';

  @override
  String get currency_RSD => 'Сербский динар';

  @override
  String get currency_SBD => 'Доллар Соломоновых Островов';

  @override
  String get currency_SCR => 'Сейшельская рупия';

  @override
  String get currency_SHP => 'Фунт Святой Елены';

  @override
  String get currency_SLE => 'Леоне Сьерра-Леоне';

  @override
  String get currency_SOS => 'Сомалийский шиллинг';

  @override
  String get currency_SRD => 'Суринамский доллар';

  @override
  String get currency_SSP => 'Южносуданский фунт';

  @override
  String get currency_STN => 'Добра Сан-Томе и Принсипи';

  @override
  String get currency_SYP => 'Сирийский фунт';

  @override
  String get currency_SZL => 'Свазилендский лилангени';

  @override
  String get currency_TJS => 'Таджикский сомони';

  @override
  String get currency_TMT => 'Туркменский манат';

  @override
  String get currency_TOP => 'Тонганская паанга';

  @override
  String get currency_TTD => 'Доллар Тринидада и Тобаго';

  @override
  String get currency_UYU => 'Уругвайское песо';

  @override
  String get currency_UZS => 'Узбекский сум';

  @override
  String get currency_VES => 'Венесуэльский боливар';

  @override
  String get currency_VUV => 'Вату Вануату';

  @override
  String get currency_WST => 'Самоанская тала';

  @override
  String get currency_XCD => 'Восточно-карибский доллар';

  @override
  String get currency_XCG => 'Карибский гульден';

  @override
  String get currency_XPF => 'Франк КФП';

  @override
  String get currency_YER => 'Йеменский риал';

  @override
  String get currency_ZWG => 'Зимбабвийский золотой';

  @override
  String get seed_violet => 'Фиолетовый';

  @override
  String get seed_blue => 'Синий';

  @override
  String get seed_green => 'Зелёный';

  @override
  String get seed_rose => 'Пыльная роза';

  @override
  String get seed_amber => 'Янтарный';

  @override
  String get seed_teal => 'Бирюзово-синий';

  @override
  String get seed_orange => 'Оранжевый';

  @override
  String get seed_indigo => 'Индиго';

  @override
  String get seed_cyan => 'Голубой';

  @override
  String get seed_pink => 'Розовый';

  @override
  String get seed_lime => 'Лайм';

  @override
  String get seed_deep_purple => 'Тёмно-фиолетовый';

  @override
  String get seed_crimson => 'Малиновый';

  @override
  String get seed_midnight => 'Полночь';

  @override
  String get seed_forest => 'Лесной';

  @override
  String get seed_mint => 'Мятный';

  @override
  String get seed_olive => 'Оливковый';

  @override
  String get seed_sage => 'Шалфейный';

  @override
  String get seed_sky => 'Небесно-голубой';

  @override
  String get seed_navy => 'Тёмно-синий';

  @override
  String get seed_cobalt => 'Кобальтовый';

  @override
  String get seed_ocean => 'Океан';

  @override
  String get seed_coral => 'Коралловый';

  @override
  String get seed_gold => 'Золотой';

  @override
  String get seed_slate => 'Сланцевый';

  @override
  String get seed_magenta => 'Пурпурный';

  @override
  String get seed_turquoise => 'Бирюзовый';

  @override
  String get seed_brown => 'Коричневый';

  @override
  String get seed_lavender => 'Лавандовый';

  @override
  String get catIcon_bank => 'Банк';

  @override
  String get catIcon_cash => 'Наличные';

  @override
  String get catIcon_card => 'Карта';

  @override
  String get catIcon_savings => 'Сбережения';

  @override
  String get catIcon_investment => 'Инвестиции';

  @override
  String get catIcon_exchange => 'Обмен';

  @override
  String get catIcon_wallet => 'Кошелёк';

  @override
  String get catIcon_money => 'Деньги';

  @override
  String get catIcon_receipt => 'Чек';

  @override
  String get catIcon_bill => 'Счёт';

  @override
  String get catIcon_dollar => 'Доллар';

  @override
  String get catIcon_gift => 'Подарок';

  @override
  String get catIcon_food => 'Еда';

  @override
  String get catIcon_coffee => 'Кофе';

  @override
  String get catIcon_fastFood => 'Фастфуд';

  @override
  String get catIcon_grocery => 'Продукты';

  @override
  String get catIcon_home => 'Дом';

  @override
  String get catIcon_house => 'Жильё';

  @override
  String get catIcon_electricity => 'Электричество';

  @override
  String get catIcon_water => 'Вода';

  @override
  String get catIcon_internet => 'Интернет';

  @override
  String get catIcon_gas => 'Топливо';

  @override
  String get catIcon_car => 'Авто';

  @override
  String get catIcon_bus => 'Автобус';

  @override
  String get catIcon_flight => 'Перелёт';

  @override
  String get catIcon_taxi => 'Такси';

  @override
  String get catIcon_bike => 'Велосипед';

  @override
  String get catIcon_train => 'Поезд';

  @override
  String get catIcon_shopping => 'Покупки';

  @override
  String get catIcon_cart => 'Корзина';

  @override
  String get catIcon_clothes => 'Одежда';

  @override
  String get catIcon_electronics => 'Электроника';

  @override
  String get catIcon_health => 'Здоровье';

  @override
  String get catIcon_medical => 'Медицина';

  @override
  String get catIcon_hospital => 'Больница';

  @override
  String get catIcon_gym => 'Спортзал';

  @override
  String get catIcon_spa => 'Спа';

  @override
  String get catIcon_movie => 'Кино';

  @override
  String get catIcon_gaming => 'Игры';

  @override
  String get catIcon_music => 'Музыка';

  @override
  String get catIcon_book => 'Книга';

  @override
  String get catIcon_school => 'Учёба';

  @override
  String get catIcon_sports => 'Спорт';

  @override
  String get catIcon_travel => 'Путешествия';

  @override
  String get catIcon_work => 'Работа';

  @override
  String get catIcon_business => 'Бизнес';

  @override
  String get catIcon_laptop => 'Ноутбук';

  @override
  String get catIcon_people => 'Люди';

  @override
  String get catIcon_handshake => 'Сделка';

  @override
  String get catIcon_label => 'Ярлык';

  @override
  String get catIcon_star => 'Звезда';

  @override
  String get catIcon_trophy => 'Награда';

  @override
  String get catIcon_category => 'Категория';

  @override
  String get catIcon_pets => 'Питомцы';

  @override
  String get catIcon_child => 'Ребёнок';

  @override
  String get catIcon_phone => 'Телефон';

  @override
  String get catIcon_subscription => 'Подписка';

  @override
  String get catIcon_insurance => 'Страховка';

  @override
  String get catIcon_tax => 'Налоги';

  @override
  String get catIcon_rent => 'Аренда';

  @override
  String get catIcon_salary => 'Зарплата';

  @override
  String get catIcon_charity => 'Благотворительность';

  @override
  String get catIcon_laundry => 'Прачечная';

  @override
  String get catIcon_parking => 'Парковка';

  @override
  String get catIcon_ev => 'Электромобиль';

  @override
  String get catIcon_repairs => 'Ремонт';

  @override
  String get catIcon_salon => 'Салон';

  @override
  String get catIcon_bakery => 'Пекарня';

  @override
  String get catIcon_drinks => 'Напитки';

  @override
  String get catIcon_pharmacy => 'Аптека';

  @override
  String get catIcon_dentist => 'Стоматолог';

  @override
  String get catIcon_streaming => 'Стриминг';

  @override
  String get catIcon_camera => 'Камера';

  @override
  String get catIcon_cloud => 'Облако';

  @override
  String get catIcon_shipping => 'Доставка';

  @override
  String get catIcon_cleaning => 'Уборка';

  @override
  String get catIcon_garden => 'Сад';

  @override
  String get catIcon_furniture => 'Мебель';

  @override
  String get catIcon_hotel => 'Отель';

  @override
  String get catIcon_beach => 'Пляж';

  @override
  String get catIcon_security => 'Безопасность';

  @override
  String get catIcon_certificate => 'Сертификат';

  @override
  String get catIcon_hobby => 'Хобби';

  @override
  String get catIcon_news => 'Новости';

  @override
  String get catIcon_family => 'Семья';

  @override
  String get catIcon_emergency => 'Экстренные';

  @override
  String get catIcon_refund => 'Возврат';

  @override
  String get notifChannel_recurring_name => 'Напоминания о регулярных платежах';

  @override
  String get notifChannel_recurring_desc =>
      'Напоминания о счетах и регулярных расходах';

  @override
  String get notifChannel_lended_name => 'Напоминания о долгах';

  @override
  String get notifChannel_lended_desc =>
      'Напоминания о сроках возврата выданных и взятых долгов';

  @override
  String get notifChannel_budget_name => 'Уведомления о бюджетах и целях';

  @override
  String get notifChannel_budget_desc =>
      'Мгновенные оповещения о превышении бюджетов и достижении целей.';

  @override
  String get notifChannel_daily_name => 'Ежедневное напоминание';

  @override
  String get notifChannel_daily_desc =>
      'Вечернее напоминание записать расходы за день.';

  @override
  String get notifChannel_loans_name => 'Напоминания о платежах по кредитам';

  @override
  String get notifChannel_loans_desc =>
      'Напоминания о предстоящем платеже по кредиту';

  @override
  String get notifChannel_credit_name => 'Напоминания по кредитным картам';

  @override
  String get notifChannel_credit_desc =>
      'Напоминания об оплате счетов по кредитным картам';

  @override
  String get notifChannel_certificates_name => 'Напоминания по вкладам';

  @override
  String get notifChannel_certificates_desc =>
      'Напоминания о дате выплаты по сертификату или вкладу';

  @override
  String get notifChannel_invoices_name => 'Напоминания о гарантиях';

  @override
  String get notifChannel_invoices_desc =>
      'Напоминания до истечения срока гарантии на покупки';

  @override
  String get notifChannel_backup_name => 'Оповещения об автокопировании';

  @override
  String get notifChannel_backup_desc =>
      'Уведомления о статусе и ошибках автоматического резервного копирования';

  @override
  String notif_budgetWarningTitle(int percent) {
    return 'Внимание, бюджет: израсходовано $percent%';
  }

  @override
  String notif_budgetWarningBody(
      int percent, String period, String category, String remaining) {
    return 'Вы использовали $percent% бюджета «$category» ($period). Осталось: $remaining.';
  }

  @override
  String notif_warrantyExpiresTodayTitle(String title) {
    return 'Гарантия истекает сегодня: $title';
  }

  @override
  String notif_warrantyExpiresTodayVendorBody(String vendor) {
    return 'Срок гарантии от $vendor истекает сегодня.';
  }

  @override
  String get notif_warrantyExpiresTodayBody =>
      'Срок гарантии истекает сегодня.';

  @override
  String notif_warrantyExpiringSoonTitle(String title) {
    return 'Скоро истекает гарантия: $title';
  }

  @override
  String notif_warrantyExpiringSoonBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До конца гарантии осталось $count дней.',
      few: 'До конца гарантии осталось $count дня.',
      one: 'До конца гарантии остался 1 день.',
    );
    return '$_temp0';
  }

  @override
  String get common_clear => 'Очистить';

  @override
  String get common_delete => 'Удалить';

  @override
  String get common_share => 'Поделиться';

  @override
  String common_karatUnit(int karat) {
    return '${karat}k';
  }

  @override
  String common_gramUnit(String grams) {
    return '$grams г';
  }

  @override
  String common_goldSpec(int karat, String grams) {
    return '${karat}k · $grams г';
  }

  @override
  String get common_paused => 'На паузе';

  @override
  String get common_pausedCaps => 'НА ПАУЗЕ';

  @override
  String get common_completedCaps => 'ЗАВЕРШЕНО';

  @override
  String get common_pause => 'Пауза';

  @override
  String get common_resume => 'Возобновить';

  @override
  String get common_sort => 'Сортировка';

  @override
  String get keypad_showTooltip => 'Показать клавиатуру';

  @override
  String get keypad_hideTooltip => 'Скрыть клавиатуру';

  @override
  String get settings_securityAppLock => 'Безопасность и блокировка';

  @override
  String get settings_appLockTitle => 'Блокировка приложения (PIN / Биометрия)';

  @override
  String get settings_appLockProtectedSub => 'Защищено PIN-кодом';

  @override
  String get settings_appLockProtectedBiometricSub =>
      'Защищено PIN-кодом и биометрией';

  @override
  String get settings_appLockDisabledSub =>
      'Требовать аутентификацию при открытии Expensy';

  @override
  String get settings_pinSaveFailed =>
      'Не удалось сохранить PIN. Используйте 4–6 цифр.';

  @override
  String get settings_changePin => 'Изменить PIN';

  @override
  String get settings_pinUpdated => 'PIN-код обновлён.';

  @override
  String get settings_biometricUnlock => 'Вход по биометрии';

  @override
  String get settings_hideInRecentApps => 'Скрывать в недавних приложениях';

  @override
  String get settings_hideInRecentAppsSub =>
      'Скрывает предпросмотр экрана в списке приложений';

  @override
  String get settings_autoLockTimeout => 'Автоблокировка';

  @override
  String get settings_timeoutImmediately => 'Сразу';

  @override
  String get settings_timeout1Min => '1 мин';

  @override
  String get settings_timeout5Min => '5 мин';

  @override
  String get settings_timeout15Min => '15 мин';

  @override
  String get settings_compactLists => 'Компактные списки';

  @override
  String get settings_compactListsSub =>
      'Более плотные строки в Операциях и Регулярных';

  @override
  String get settings_smartCategorySuggestions => 'Умные подсказки категорий';

  @override
  String get settings_smartCategorySuggestionsSub =>
      'Подсказывает прошлую категорию при вводе описания';

  @override
  String get settings_displayFinancialCycle => 'Отображение и финансовый цикл';

  @override
  String get settings_monthlyCycleStartDay => 'День начала расчётного месяца';

  @override
  String settings_monthlyCycleStartDaySub(int day) {
    return 'Выровнять бюджеты по дню зарплаты (день $day)';
  }

  @override
  String settings_dayNumber(int day) {
    return 'День $day';
  }

  @override
  String get settings_numberFormatting => 'Формат чисел';

  @override
  String get settings_compactFormatExample => '1,3 тыс.';

  @override
  String get settings_defaultStartTab => 'Стартовая вкладка';

  @override
  String get settings_budgetAlertThreshold => 'Порог уведомления о бюджете';

  @override
  String get settings_rateSyncPolicy => 'Обновление курсов валют';

  @override
  String get settings_rateSyncAppOpen => 'При открытии';

  @override
  String get settings_rateSyncWifiOnly => 'Только по Wi-Fi';

  @override
  String get settings_rateSyncManual => 'Вручную';

  @override
  String get settings_reminderControls => 'Настройки напоминаний';

  @override
  String get settings_recurringBills => 'Регулярные счета';

  @override
  String get settings_creditCardDueDates => 'Даты оплаты кредитных карт';

  @override
  String get settings_loanInstallments => 'Платежи по кредитам';

  @override
  String get settings_certificatePayouts => 'Выплаты по сертификатам';

  @override
  String get settings_lentBorrowedDues => 'Сроки возврата долгов';

  @override
  String get settings_invoiceWarranties => 'Гарантии по чекам';

  @override
  String get settings_dangerZone => 'Опасная зона';

  @override
  String get settings_resetAllData => 'Сбросить все данные';

  @override
  String get settings_resetAllDataSub =>
      'Удаляет все записи и сканы чеков (сначала сохраняет локальную резервную копию)';

  @override
  String get settings_resetAllDataConfirmTitle => 'Сбросить все данные?';

  @override
  String get settings_resetAllDataConfirmBody =>
      'Все счета, операции, бюджеты, кредиты, сертификаты, долги, чеки и настройки будут удалены безвозвратно. Сначала будет создана локальная страховочная копия.';

  @override
  String get settings_resetEverything => 'Сбросить всё';

  @override
  String get settings_confirmFactoryReset => 'Подтвердите полный сброс';

  @override
  String get settings_confirmFactoryResetSub =>
      'Подтвердите личность, чтобы стереть все данные Expensy';

  @override
  String get settings_allDataReset => 'Все данные сброшены.';

  @override
  String get settings_enterPinToConfirm => 'Введите PIN';

  @override
  String get settings_enterPinHint => 'Подтвердите с помощью PIN-кода';

  @override
  String settings_pinCooldown(int seconds) {
    return 'Слишком много попыток. Подождите $seconds сек.';
  }

  @override
  String get settings_incorrectPin => 'Неверный PIN';

  @override
  String get settings_verify => 'Подтвердить';

  @override
  String get appLock_unlockTitle => 'Разблокировка Expensy';

  @override
  String get appLock_biometricSubtitle =>
      'Используйте биометрию для доступа к финансам';

  @override
  String get appLock_authContinue => 'Подтвердите личность, чтобы продолжить';

  @override
  String get appLock_usePin => 'Использовать PIN';

  @override
  String get auth_revealBalancesTitle => 'Показать балансы';

  @override
  String get auth_revealBalancesSub =>
      'Подтвердите личность, чтобы показать скрытые суммы';

  @override
  String get appLock_useBiometrics => 'Биометрия';

  @override
  String get appLock_lockedTitle => 'Expensy заблокирован';

  @override
  String appLock_tooManyAttempts(int seconds) {
    return 'Слишком много попыток. Повторите через $seconds сек.';
  }

  @override
  String appLock_incorrectPinAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Неверный PIN ($count неудачных попыток)',
      few: 'Неверный PIN ($count неудачные попытки)',
      one: 'Неверный PIN (1 неудачная попытка)',
    );
    return '$_temp0';
  }

  @override
  String get appLock_enterPinToContinue => 'Введите PIN-код для продолжения';

  @override
  String get appLock_submitPin => 'Ввести PIN';

  @override
  String get appLock_deleteLastDigit => 'Удалить последнюю цифру';

  @override
  String get appLock_setPinTitle => 'Установить PIN блокировки';

  @override
  String get appLock_newPinLabel => 'Новый PIN (4–6 цифр)';

  @override
  String get appLock_confirmPinLabel => 'Подтвердите PIN';

  @override
  String get appLock_pinLengthError => 'PIN должен содержать от 4 до 6 цифр';

  @override
  String get appLock_pinMismatchError => 'PIN-коды не совпадают';

  @override
  String get appLock_savePin => 'Сохранить PIN';

  @override
  String get invoices_title => 'Хранилище чеков';

  @override
  String get invoices_navLabel => 'Чеки и счета';

  @override
  String invoices_navSub(int count) {
    return 'Сохранено: $count';
  }

  @override
  String invoices_scanError(String error) {
    return 'Не удалось отсканировать чек: $error';
  }

  @override
  String get invoices_scannerUnavailable =>
      'Сканер камеры недоступен. Вы можете импортировать фото из галереи или PDF.';

  @override
  String get invoices_sortNewest => 'Сначала новые';

  @override
  String get invoices_sortWarrantyAsc => 'Гарантия истекает скорее';

  @override
  String get invoices_sortAmountDesc => 'Наибольшая сумма';

  @override
  String get invoices_sortBy => 'Сортировка чеков';

  @override
  String get invoices_searchTooltip => 'Поиск чеков';

  @override
  String get invoices_closeSearchTooltip => 'Закрыть поиск';

  @override
  String get invoices_sortTooltip => 'Сортировать чеки';

  @override
  String get invoices_searchHint =>
      'Поиск по названию, магазину, тегу или заметкам…';

  @override
  String get invoices_clearSearchTooltip => 'Очистить поиск';

  @override
  String get invoices_warranties => 'Гарантии';

  @override
  String get invoices_expiringSoon => 'Истекает ≤30 дн.';

  @override
  String get invoices_filterExpired => 'Истёкшие';

  @override
  String get invoices_emptyTitle => 'Чеки ещё не сохранены';

  @override
  String get invoices_noMatches => 'Подходящие чеки не найдены';

  @override
  String get invoices_emptySub =>
      'Нажмите +, чтобы отсканировать чек камерой или импортировать фото / PDF.';

  @override
  String get invoices_noMatchesSub =>
      'Попробуйте другое название, магазин или тег.';

  @override
  String get invoices_scanInvoice => 'Сканировать чек';

  @override
  String get invoices_fromGallery => 'Из галереи';

  @override
  String get invoices_importPdf => 'Импорт PDF';

  @override
  String invoices_warrantyDaysLeft(int days) {
    return 'Гарантия: осталось $days дн.';
  }

  @override
  String get invoices_warrantyExpired => 'Гарантия истекла';

  @override
  String get invoices_editInvoice => 'Редактировать чек';

  @override
  String get invoices_deleteInvoice => 'Удалить чек';

  @override
  String get invoices_deleteConfirm =>
      'Удалить этот чек и его сохранённый скан?';

  @override
  String get invoices_pdfDocument => 'PDF-документ счёта';

  @override
  String get invoices_pdfDocumentAttached => 'Прикреплён PDF-документ';

  @override
  String get invoices_pdfMissing => 'PDF-файл не найден на устройстве';

  @override
  String get invoices_pdfOpenFailed => 'Не удалось открыть PDF-чек.';

  @override
  String get invoices_openPrint => 'Открыть / Печать';

  @override
  String get invoices_pdfShareFailed => 'Не удалось поделиться PDF-чеком.';

  @override
  String get invoices_vendor => 'Магазин / Продавец';

  @override
  String get invoices_purchaseDate => 'Дата покупки';

  @override
  String invoices_purchaseDateValue(String date) {
    return 'Дата покупки: $date';
  }

  @override
  String get invoices_tag => 'Тег';

  @override
  String get invoices_warrantyStatus => 'Статус гарантии';

  @override
  String invoices_daysRemaining(int days) {
    return 'Осталось $days дн.';
  }

  @override
  String invoices_validUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String get invoices_titleRequiredError => 'Введите название для этого чека.';

  @override
  String get invoices_priceInvalidError =>
      'Введите корректную неотрицательную цену.';

  @override
  String invoices_saveFailed(String error) {
    return 'Не удалось сохранить чек: $error';
  }

  @override
  String get invoices_saveInvoice => 'Сохранить чек';

  @override
  String get invoices_ocrAutoFilled =>
      'Заполнено автоматически через офлайн OCR — проверьте перед сохранением.';

  @override
  String get invoices_itemTitleLabel => 'Товар / Название чека *';

  @override
  String get invoices_totalPriceLabel => 'Итоговая цена';

  @override
  String get invoices_warrantyHeader => 'ГАРАНТИЯ';

  @override
  String get invoices_warranty6Months => '6 месяцев';

  @override
  String get invoices_warranty1Year => '1 год';

  @override
  String get invoices_warranty2Years => '2 года';

  @override
  String get invoices_warranty3Years => '3 года';

  @override
  String get invoices_warrantyReminderTitle =>
      'Напоминание об окончании гарантии';

  @override
  String invoices_warrantyReminderSub(String date) {
    return 'До $date (оповещения за 7 дн. и в день окончания)';
  }

  @override
  String get invoices_categoryTagLabel => 'Тег категории (необязательно)';

  @override
  String get invoices_categoryTagHint => 'Электроника, Техника, Авто...';

  @override
  String get invoices_notesSerialLabel => 'Заметки / Серийный номер';

  @override
  String get invoices_removePage => 'Удалить страницу';

  @override
  String get backup_csvNeedsRows =>
      'CSV-файл должен содержать строку заголовков и строки с данными.';

  @override
  String backup_csvImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count операций из CSV.',
      few: 'Импортировано $count операции из CSV.',
      one: 'Импортирована 1 операция из CSV.',
    );
    return '$_temp0';
  }

  @override
  String backup_csvReadFailed(String error) {
    return 'Не удалось прочитать CSV: $error';
  }

  @override
  String get backup_csvTemplateSaved => 'Шаблон CSV сохранён.';

  @override
  String backup_csvTemplateFailed(String error) {
    return 'Не удалось сохранить шаблон: $error';
  }

  @override
  String get backup_lentRepayments => 'Погашения долгов';

  @override
  String get backup_invoicesVault => 'Хранилище чеков';

  @override
  String get backup_encryptEnc => 'Шифровать копию (.enc)';

  @override
  String get backup_importGenericCsv => 'Импорт обычного CSV';

  @override
  String get backup_csvTemplateHeader => 'Шаблон CSV';

  @override
  String get backup_csvTemplateDesc =>
      'Сохраните готовый к заполнению CSV с примерами строк для удобного импорта.';

  @override
  String get backup_downloadCsvTemplate => 'Скачать шаблон CSV';

  @override
  String get backup_saveCsvTemplateTitle => 'Сохранить шаблон CSV';

  @override
  String get backup_mapperSkip => '— Пропустить —';

  @override
  String backup_mapperColumn(int index) {
    return 'Столбец $index';
  }

  @override
  String get backup_mapperTab => 'TAB';

  @override
  String get backup_mapperTitle => 'Сопоставление столбцов CSV';

  @override
  String backup_mapperSubtitle(String fileName, int count, String delimiter) {
    return '$fileName · строк: $count (разделитель: \"$delimiter\")';
  }

  @override
  String get backup_mapperTypeLabel => 'Тип (Доход/Расход)';

  @override
  String get backup_mapperRequiredError =>
      'Сопоставьте столбцы «Дата» и «Сумма».';

  @override
  String backup_mapperImportFailed(String error) {
    return 'Ошибка импорта: $error';
  }

  @override
  String backup_mapperImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировать $count строк',
      few: 'Импортировать $count строки',
      one: 'Импортировать 1 строку',
    );
    return '$_temp0';
  }

  @override
  String get backup_zipEncodeFailed =>
      'Не удалось создать ZIP-архив резервной копии.';

  @override
  String get backup_zipMissingJson =>
      'Некорректный архив: backup.json не найден внутри ZIP.';

  @override
  String get backup_zipReadJsonFailed =>
      'Некорректный архив: не удалось прочитать backup.json.';

  @override
  String get backup_encFileTooShort => 'Файл повреждён или слишком мал.';

  @override
  String get backup_encInvalidFormat =>
      'Неверный или неизвестный формат резервной копии.';

  @override
  String get backup_encCorrupted => 'Зашифрованная резервная копия повреждена.';

  @override
  String get backup_encWrongPassword =>
      'Неверный пароль или повреждённый файл копии.';

  @override
  String backup_valNewerVersion(int version, int currentVersion) {
    return 'Версия резервной копии ($version) новее текущей версии приложения ($currentVersion).';
  }

  @override
  String backup_valOrphanPayments(int count) {
    return 'Найдено $count частичных погашений без родительской записи долга.';
  }

  @override
  String backup_valOrphanSplits(int count) {
    return 'Найдено $count частей операций без родительской операции.';
  }

  @override
  String backup_valOrphanHistory(int count) {
    return 'Найдено $count записей истории без родительского регулярного платежа.';
  }

  @override
  String backup_valMissingTxAccounts(int count) {
    return '$count операций ссылаются на счета, отсутствующие в этой копии.';
  }

  @override
  String backup_valMissingRecAccounts(int count) {
    return '$count регулярных правил ссылаются на счета, отсутствующие в этой копии.';
  }

  @override
  String backup_valMissingPresetAccounts(int count) {
    return '$count шаблонов ссылаются на счета, отсутствующие в этой копии.';
  }

  @override
  String backup_valOrphanSubcategories(int count) {
    return '$count подкатегорий ссылаются на отсутствующую родительскую категорию и будут подняты при восстановлении.';
  }

  @override
  String get export_asCsv => 'Экспорт в CSV';

  @override
  String get export_formatCsv => 'Значения, разделённые запятыми (.csv)';

  @override
  String get export_formatCsvOption => 'CSV';

  @override
  String get export_typeHeader => 'ТИП';

  @override
  String get export_noTransactionsInRange => 'За этот период операций нет';

  @override
  String get export_excelEncodeFailed => 'Ошибка кодирования Excel';

  @override
  String get recurring_sortDueAsc => 'Ближайший срок (сначала скорые)';

  @override
  String get recurring_sortDueDesc => 'Ближайший срок (сначала поздние)';

  @override
  String get recurring_sortAmountDesc => 'Сумма (по убыванию)';

  @override
  String get recurring_sortAmountAsc => 'Сумма (по возрастанию)';

  @override
  String get recurring_sortFrequency => 'Частота (ежедневно → ежегодно)';

  @override
  String get recurring_sortNameAsc => 'Название (А → Я)';

  @override
  String get recurring_sortTitle => 'Сортировка регулярных платежей';

  @override
  String get recurring_payCustomAmount => 'Оплатить другую сумму';

  @override
  String recurring_amountWithCurrency(String currency) {
    return 'Сумма ($currency)';
  }

  @override
  String get recurring_invalidPositiveAmount => 'Введите положительную сумму';

  @override
  String get recurring_payNow => 'Оплатить сейчас';

  @override
  String recurring_paidAmount(String amount) {
    return 'Оплачено: $amount';
  }

  @override
  String get recurring_accountRequired => 'Пожалуйста, выберите счёт.';

  @override
  String get recurring_frequencyMinError => 'Частота должна быть не меньше 1.';

  @override
  String get recurring_categoryRequired => 'Пожалуйста, выберите категорию.';

  @override
  String get recurring_skippedRestored => 'Пропущенный платёж восстановлен.';

  @override
  String get recurring_undoPaidTitle => 'Отменить оплаченный платёж?';

  @override
  String get recurring_undoPaidConfirm =>
      'Связанная транзакция (если есть) будет удалена, баланс счёта восстановлен, а следующая дата платежа перенесена назад.';

  @override
  String get recurring_paidRestored => 'Оплаченный платёж восстановлен.';

  @override
  String get installment_congratulations => 'Поздравляем! 🎉';

  @override
  String installment_completedMessage(String name) {
    return 'Вы завершили все платежи по рассрочке «$name».';
  }

  @override
  String get installment_totalPaidCaps => 'ВСЕГО ОПЛАЧЕНО';

  @override
  String get installment_paymentsCaps => 'ПЛАТЕЖИ';

  @override
  String get installment_completedFooter =>
      'Эта рассрочка удалена из списка активных регулярных платежей. Все прошлые операции сохранены в истории.';

  @override
  String get installment_awesome => 'Отлично!';

  @override
  String get transactions_sortTooltip => 'Сортировать операции';

  @override
  String get transactions_sortTitle => 'Сортировка операций';

  @override
  String get transactions_sortNewest => 'Сначала новые';

  @override
  String get transactions_sortOldest => 'Сначала старые';

  @override
  String get transactions_sortHighest => 'Наибольшая сумма';

  @override
  String get transactions_sortLowest => 'Наименьшая сумма';

  @override
  String get transactions_presetAllTime => 'Всё время';

  @override
  String get transactions_presetThisMonth => 'Этот месяц';

  @override
  String get transactions_presetLastMonth => 'Прошлый месяц';

  @override
  String get transactions_presetLast30 => 'Последние 30 дней';

  @override
  String get transactions_presetCustomRange => 'Свой период';

  @override
  String get transactions_certificateProtected =>
      'Операции по сертификатам защищены и не могут быть удалены здесь.';

  @override
  String transactions_deletedSkippedCerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count операций по сертификатам',
      few: 'Пропущено $count операции по сертификатам',
      one: 'Пропущена 1 операция по сертификату',
    );
    return '$_temp0';
  }

  @override
  String get add_transaction_duplicateAction => 'Дублировать (записать снова)';

  @override
  String get add_transaction_saveAsPreset => 'Сохранить как шаблон';

  @override
  String get add_transaction_makeRecurring => 'Сделать регулярной';

  @override
  String add_transaction_useSuggestedCategory(String category) {
    return 'Выбрать «$category»';
  }

  @override
  String get home_showBalancesTooltip => 'Показать балансы';

  @override
  String get home_hideBalancesTooltip => 'Скрыть балансы';

  @override
  String get more_backupNudgeNeverTitle => 'Создайте резервную копию';

  @override
  String get more_backupNudgeOldTitle => 'Резервной копии больше 30 дней';

  @override
  String get more_backupNudgeBody =>
      'Ваши данные хранятся только на этом устройстве. Сохраните локальную копию для безопасности.';

  @override
  String get more_dismiss => 'Закрыть';

  @override
  String get accounts_amountOwedToggle => 'Задолженность';

  @override
  String get accounts_overpaidToggle => 'Переплата (+)';

  @override
  String get accounts_creditOverpaymentBalance =>
      'Кредитовый остаток / переплата';

  @override
  String get accounts_creditOverpaymentHelper =>
      'Хранится как положительный кредитовый баланс на этой карте.';

  @override
  String get budget_refundGoalTitle => 'Вернуть накопленные средства?';

  @override
  String budget_refundGoalBody(String amount) {
    return 'На этой цели осталось $amount. Выберите счёт для возврата средств:';
  }

  @override
  String get budget_refundToAccount => 'Вернуть на счёт';

  @override
  String get budget_discardFunds => 'Списать средства';

  @override
  String get budget_refundAndDelete => 'Вернуть и удалить';

  @override
  String savings_exceedsBalance(String amount) {
    return 'Превышает накопленный баланс ($amount)';
  }

  @override
  String lended_paidAmountLabel(String amount) {
    return 'Выплачено: $amount';
  }

  @override
  String lended_leftAmountLabel(String amount) {
    return 'Осталось: $amount';
  }

  @override
  String lended_repaymentsHeader(int count) {
    return 'Погашения ($count)';
  }

  @override
  String get lended_deleteRepaymentTooltip => 'Удалить погашение';

  @override
  String get lended_deleteRepaymentConfirm =>
      'Удалить это частичное погашение?';

  @override
  String get lended_repaymentDeleted => 'Погашение удалено';

  @override
  String get lended_payPart => 'Оплатить часть';

  @override
  String get lended_settleConfirm =>
      'Отметить эту запись как полностью погашенную?';

  @override
  String get lended_deleteRecordConfirm => 'Удалить эту запись?';

  @override
  String lended_amountBelowPaid(String amount) {
    return 'Не может быть меньше уже выплаченного ($amount)';
  }

  @override
  String get lended_clearDueDateTooltip => 'Очистить дату возврата';

  @override
  String get lended_recordPartialPayment => 'Записать частичный платёж';

  @override
  String lended_remainingAmountLabel(String amount) {
    return 'Осталось: $amount';
  }

  @override
  String lended_paymentAmountLabel(String currency) {
    return 'Сумма платежа ($currency)';
  }

  @override
  String get lended_accountOptional => 'Счёт (необязательно)';

  @override
  String get lended_noAccountLinked => 'Счёт не привязан';

  @override
  String get lended_positiveAmountError => 'Введите положительную сумму';

  @override
  String lended_exceedsRemainingError(String amount) {
    return 'Не может превышать остаток $amount';
  }

  @override
  String lended_paymentRecorded(String amount) {
    return 'Записан платёж $amount';
  }

  @override
  String get lended_savePayment => 'Сохранить платёж';

  @override
  String get loans_skippedEntry => 'Пропущено';

  @override
  String loans_overpaymentWarning(String amount) {
    return 'Сумма превышает остаток долга ($amount).';
  }

  @override
  String certificates_percentPerAnnum(String rate) {
    return '$rate% годовых';
  }

  @override
  String certificates_earlyRedeemBanner(String date) {
    return 'Срок погашения сертификата — $date. Досрочное снятие может привести к штрафам банка или потере начисленных процентов.';
  }

  @override
  String certificates_earlyRedeemWarning(String date) {
    return 'Внимание: досрочное погашение до $date может повлечь штраф.';
  }

  @override
  String get wishlist_useLinkedGoalFunds =>
      'Использовать средства связанной цели';

  @override
  String wishlist_useLinkedGoalFundsSub(String amount, String goalName) {
    return 'Без двойного списания ($amount накоплено в «$goalName»)';
  }

  @override
  String wishlist_convertedPreview(String amount, String accountName) {
    return '≈ $amount со счёта «$accountName»';
  }

  @override
  String wishlist_rateUnavailable(String fromCurrency, String toCurrency) {
    return 'Курс недоступен для пары $fromCurrency → $toCurrency';
  }

  @override
  String get assets_deleteConfirm => 'Удалить этот актив?';

  @override
  String categories_usageSubcategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подкатегорий',
      few: '$count подкатегории',
      one: '1 подкатегория',
    );
    return '$_temp0';
  }

  @override
  String categories_usageBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бюджетов',
      few: '$count бюджета',
      one: '1 бюджет',
    );
    return '$_temp0';
  }

  @override
  String categories_usageRecurring(int count) {
    return 'регулярных: $count';
  }

  @override
  String categories_usagePresets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблонов',
      few: '$count шаблона',
      one: '1 шаблон',
    );
    return '$_temp0';
  }

  @override
  String categories_usageTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операций',
      few: '$count операции',
      one: '1 операция',
    );
    return '$_temp0';
  }

  @override
  String categories_usageSplits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count разделений',
      few: '$count разделения',
      one: '1 разделение',
    );
    return '$_temp0';
  }

  @override
  String get categories_deleteConfirm => 'Удалить эту категорию?';

  @override
  String categories_deleteUsedConfirm(String details) {
    return 'Используется в: $details. Бюджеты для этой категории будут удалены.';
  }

  @override
  String get categories_deleteSubConfirm => 'Удалить эту подкатегорию?';

  @override
  String categories_deleteSubUsedConfirm(String details) {
    return 'Используется в: $details. Бюджеты для этой подкатегории будут удалены.';
  }

  @override
  String get onboarding_accountNameRequired =>
      'Введите название счёта или нажмите «Пропустить».';

  @override
  String creditCard_crossCurrencyDeduction(String amount, String accountName) {
    return '≈ $amount будет списано со счёта «$accountName»';
  }

  @override
  String get netWorth_range7D => '7Д';

  @override
  String get netWorth_range30D => '30Д';

  @override
  String get netWorth_range90D => '90Д';

  @override
  String get netWorth_range1Y => '1Г';

  @override
  String get netWorth_rangeAll => 'ВСЕ';

  @override
  String get calendar_certMaturity => 'Погашение';

  @override
  String get calendar_certPayout => 'Выплата';

  @override
  String get calendar_creditCardsDue => 'Оплата кредитных карт';

  @override
  String get wrapped_saveReceiptDialogTitle => 'Сохранить чек Wrapped';

  @override
  String get wrapped_receiptSaved => 'Изображение чека сохранено.';

  @override
  String wrapped_receiptSaveFailed(String error) {
    return 'Не удалось сохранить чек: $error';
  }

  @override
  String get wrapped_saveReceiptPng => 'Сохранить чек PNG';

  @override
  String get currency_converter_logExpense => 'Записать расход';

  @override
  String get backup_createEncTitle => 'Зашифровать копию';

  @override
  String get backup_createEncDesc =>
      'Задайте пароль для защиты архива шифрованием AES-GCM-256. Если вы его забудете, восстановить копию будет невозможно.';

  @override
  String get backup_createEncAction => 'Зашифровать и сохранить';

  @override
  String get backup_wrongPasswordRetry => 'Неверный пароль. Попробуйте снова.';

  @override
  String get backup_mergeRestore => 'Восстановление со слиянием';

  @override
  String get backup_mergeRestoreDesc =>
      'Добавляет новые записи из копии, не изменяя существующие локальные данные и балансы.';

  @override
  String backup_mergeRestoredSummary(int inserted, int skipped) {
    return 'Слияние завершено: добавлено $inserted, пропущено существующих $skipped.';
  }

  @override
  String backup_missingPrereqWarning(String deps) {
    return 'Отсутствует в копии: $deps. Восстановление без этого может оставить несвязанные записи.';
  }

  @override
  String get backup_emptyBackupMessage =>
      'Эта резервная копия не содержит записей для восстановления.';

  @override
  String get backup_undoAvailableBanner =>
      'Предыдущие данные сохранены — можно отменить последнее восстановление.';

  @override
  String get backup_undoRestoreBtn => 'Отменить восстановление';

  @override
  String get backup_confirmDisableAutoTitle => 'Выключить автокопирование?';

  @override
  String get backup_confirmDisableAutoBody =>
      'Выбранная папка будет отвязана, а пароль шифрования удалён. При повторном включении их нужно настроить заново.';

  @override
  String get backup_confirmDisableEncTitle => 'Отключить шифрование автокопий?';

  @override
  String get backup_confirmDisableEncBody =>
      'Будущие автокопии будут сохраняться без шифрования, а сохранённый пароль будет удалён.';

  @override
  String get backup_disableAction => 'Отключить';

  @override
  String get backup_autoPending => 'Автокопирование ещё не выполнялось.';

  @override
  String backup_autoNextRun(String time) {
    return 'Следующий запуск: $time';
  }

  @override
  String backup_autoSkipped(String reason) {
    return 'Автокопия пропущена: $reason';
  }

  @override
  String backup_folderSelectFailed(String error) {
    return 'Не удалось выбрать папку: $error';
  }

  @override
  String get backup_csvDateFormat => 'Формат даты';

  @override
  String get backup_csvDateAuto => 'Авто';

  @override
  String get backup_csvDateDmy => 'ДД/ММ/ГГГГ';

  @override
  String get backup_csvDateMdy => 'ММ/ДД/ГГГГ';

  @override
  String get backup_csvDateYmd => 'ГГГГ-ММ-ДД';

  @override
  String get backup_csvFallbackAccount => 'Счёт по умолчанию';

  @override
  String get backup_csvDuplicateColError =>
      'Каждое обязательное поле должно быть сопоставлено с отдельной колонкой.';

  @override
  String backup_csvPreviewHeader(int valid, int skipped, int duplicates) {
    return 'Предпросмотр · $valid корр., $skipped пропущ., $duplicates дубл.';
  }

  @override
  String backup_csvImportSummary(int imported, int skipped, int duplicates) {
    return 'Импортировано строк: $imported (пропущено: $skipped, дубликатов: $duplicates).';
  }

  @override
  String backup_greenStashImportedSummary(int count, int contributions) {
    return 'Из GreenStash импортировано целей: $count, взносов: $contributions.';
  }

  @override
  String backup_trackWalletImportedSummary(
      int imported, int skipped, int duplicates) {
    return 'Из TrackWallet импортировано операций: $imported (пропущено: $skipped, дубликатов: $duplicates).';
  }

  @override
  String get backup_csvEncodingHint =>
      'Не удалось декодировать файл. Сохраните CSV в кодировке UTF-8 и повторите попытку.';

  @override
  String get backup_csvNoAccountError =>
      'Перед импортом CSV создайте обычный счёт (не золотой).';

  @override
  String get export_csvRoundTripNote =>
      'CSV удобен для таблиц и базового повторного импорта. Для полной копии без потерь используйте (.zip / .enc).';

  @override
  String get export_asCsvLabel => 'Экспорт в CSV (.csv)';
}
