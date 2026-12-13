// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حسبة';

  @override
  String amountWithCurrency(String amount) {
    return '$amount ج.م';
  }

  @override
  String get currencyLabel => 'ج.م';

  @override
  String get loadError => 'حصلت مشكلة في قراءة بياناتك.';

  @override
  String get tryAgain => 'حاول تاني';

  @override
  String get saveError => 'ما عرفناش نحفظ. حاول تاني.';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get remove => 'شيل';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get invalidAmount => 'اكتب مبلغ صحيح';

  @override
  String get notSet => 'لسه ما اتحددش';

  @override
  String get setupTitle => 'جهّز دورة المرتب';

  @override
  String get newCycleTitle => 'ابدأ دورة جديدة';

  @override
  String get startDate => 'بداية الدورة';

  @override
  String startDateOverlap(String date) {
    return 'الدورة الجديدة ما ينفعش تبدأ قبل $date';
  }

  @override
  String balanceOn(String date) {
    return 'الفلوس اللي كانت معاك يوم $date';
  }

  @override
  String get balanceHelper => 'الكاش والبنك والمحافظ مع بعض';

  @override
  String balanceHintRollover(String amount) {
    return 'المفروض كان معاك $amount قبل المرتب. زوّد عليهم المرتب.';
  }

  @override
  String get nextSalaryDate => 'ميعاد المرتب الجاي';

  @override
  String get salaryDateMissing => 'اختار اليوم اللي هينزل فيه المرتب الجاي';

  @override
  String get salaryDateNotInFuture => 'ميعاد المرتب لازم يكون بعد النهارده';

  @override
  String get emergencyBuffer => 'مبلغ للطوارئ (اختياري)';

  @override
  String get emergencyBufferHelper => 'فلوس مش عايز تلمسها خالص';

  @override
  String get bufferSuggestedHelper => 'مقترح: مبلغ الطوارئ اللي فات + اللي فضل';

  @override
  String get billsTitle => 'التزامات لازم تتدفع قبل المرتب';

  @override
  String get billsHelper => 'بتتحجز من أول يوم لحد ما تعلّم إنها اتدفعت.';

  @override
  String get billInvalid => 'كل التزام محتاج اسم ومبلغ أكبر من صفر';

  @override
  String get addBill => 'إضافة التزام';

  @override
  String get billLabel => 'الالتزام';

  @override
  String get carriedOver => 'من الدورة اللي فاتت';

  @override
  String get startCycle => 'ابدأ الدورة';

  @override
  String get cycleEndedTitle => 'جه يوم المرتب';

  @override
  String leftFromLastCycle(String amount) {
    return 'فضل من الدورة اللي فاتت: $amount';
  }

  @override
  String usedBufferLastCycle(String amount) {
    return 'الدورة اللي فاتت سحبت $amount من مبلغ الطوارئ';
  }

  @override
  String get salaryNotReceived => 'المرتب لسه ما نزلش';

  @override
  String get salaryNotReceivedHelp =>
      'اختار الميعاد الجديد للمرتب. الدورة الحالية هتكمّل لحد ساعتها.';

  @override
  String get addMissedExpense => 'سجّل مصروف نسيته';

  @override
  String get canSpendToday => 'تقدر تصرف النهارده';

  @override
  String get dailyLabel => 'اليومي';

  @override
  String get potLabel => 'الحصالة';

  @override
  String get daysLeftLabel => 'الأيام الباقية';

  @override
  String get spentToday => 'صرفت النهارده';

  @override
  String get nothingLoggedToday => 'مفيش مصاريف متسجلة النهارده.';

  @override
  String overspentNote(String amount) {
    return 'صرفت أكتر من المتاح النهارده. من بكرة مصروفك اليومي هيبقى $amount.';
  }

  @override
  String get overspentLastDay => 'صرفت أكتر من المتاح النهارده.';

  @override
  String get bufferWarning => 'إنت بتصرف من مبلغ الطوارئ.';

  @override
  String get addExpenseButton => 'مصروف';

  @override
  String get cycleMenu => 'الدورة';

  @override
  String get changeSalaryDate => 'غيّر ميعاد المرتب';

  @override
  String get fixCycleSetup => 'صحّح الرصيد أو مبلغ الطوارئ';

  @override
  String get fixCycleSetupHelp =>
      'للتصحيح بس لو كتبت غلط: الدورة كلها هتتحسب من أول يوم.';

  @override
  String get logExpenseTitle => 'سجّل مصروف';

  @override
  String get editExpenseTitle => 'تعديل المصروف';

  @override
  String get expenseDate => 'التاريخ';

  @override
  String get expenseAmountError => 'اكتب مبلغ زي ٤٥ أو ١٢٫٥٠';

  @override
  String get expenseDateError => 'اختار يوم في الدورة دي ومش في المستقبل';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get settings => 'الإعدادات';

  @override
  String get appearance => 'المظهر';

  @override
  String get themeSystem => 'زي الجهاز';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get today => 'النهارده';

  @override
  String get bills => 'الالتزامات';

  @override
  String get noUnpaidBills => 'مفيش التزامات مستنية الدفع.';

  @override
  String get pay => 'ادفع';

  @override
  String payBillTitle(String title) {
    return 'ادفع $title';
  }

  @override
  String get paidAmount => 'المبلغ اللي اتدفع';

  @override
  String reservedHint(String amount) {
    return 'المحجوز: $amount. أي فرق هيروح للحصالة أو يتسحب منها.';
  }

  @override
  String get addBillHelp => 'المبلغ هيتحجز من الحصالة النهارده.';

  @override
  String removeBillTitle(String title) {
    return 'تشيل $title؟';
  }

  @override
  String get removeBillHelp => 'الفلوس المحجوزة هترجع للحصالة النهارده.';

  @override
  String get extraIncome => 'دخل إضافي';

  @override
  String get incomeAddToPot => 'حطه في الحصالة';

  @override
  String get incomeSpread => 'وزّعه على الأيام الباقية';

  @override
  String get incomeSpreadHelp => 'النهارده محسوب من الأيام.';

  @override
  String get correctBalance => 'صحّح الرصيد';

  @override
  String expectedBalance(String amount) {
    return 'حسب الحسبة المفروض معاك $amount.';
  }

  @override
  String get moneyYouHaveNow => 'الفلوس اللي معاك دلوقتي';

  @override
  String get correctionHelp => 'الفرق هيروح للحصالة أو يتسحب منها.';

  @override
  String get correctionQuestion => 'اليوم ده فيه تصحيح للرصيد. ده حصل امتى؟';

  @override
  String beforeCorrection(String time) {
    return 'قبل التصحيح اللي الساعة $time';
  }

  @override
  String afterCorrection(String time) {
    return 'بعد التصحيح اللي الساعة $time';
  }

  @override
  String betweenCorrections(String from, String to) {
    return 'بين تصحيح الساعة $from وتصحيح الساعة $to';
  }

  @override
  String get pickCorrectionSlot => 'اختار واحدة';

  @override
  String get billDateError => 'ما ينفعش تدفع الالتزام قبل ما تضيفه';

  @override
  String get amountAboveZero => 'اكتب مبلغ أكبر من صفر';

  @override
  String get activity => 'الحركات';

  @override
  String get noActivityYet => 'مفيش حاجة في الدورة دي لسه.';

  @override
  String activityPaid(String title) {
    return 'دفعت $title';
  }

  @override
  String get activityIncomePot => 'دخل إضافي، للحصالة';

  @override
  String get activityIncomeSpread => 'دخل إضافي، متوزع على الأيام';

  @override
  String activityCorrection(String amount) {
    return 'الرصيد اتصحح لـ $amount';
  }

  @override
  String activityBillAdded(String title) {
    return 'ضفت التزام $title';
  }

  @override
  String activityBillRemoved(String title) {
    return 'شلت التزام $title';
  }

  @override
  String activitySalaryDate(String date) {
    return 'ميعاد المرتب اتغير لـ $date';
  }

  @override
  String get recurring => 'المتكررة';

  @override
  String get manageRecurring => 'الالتزامات المتكررة';

  @override
  String get recurringEmpty =>
      'مفيش حاجة لسه. ضيف الأقساط والفواتير والاشتراكات والجمعيات، وكل دورة جديدة هتاخد مواعيدها.';

  @override
  String get addRecurring => 'ضيف التزام متكرر';

  @override
  String editRecurring(String name) {
    return 'تعديل $name';
  }

  @override
  String get typeInstallment => 'قسط';

  @override
  String get typeBill => 'فاتورة';

  @override
  String get typeSubscription => 'اشتراك';

  @override
  String get typeGam3eya => 'جمعية';

  @override
  String get recurringName => 'الاسم';

  @override
  String get monthlyAmount => 'المبلغ الشهري';

  @override
  String get billEstimateHelper => 'مبلغ تقريبي، تقدر تغيّره وانت بتدفع.';

  @override
  String get nextPaymentDate => 'ميعاد الدفعة الجاية';

  @override
  String get dueDayLabel => 'يوم الاستحقاق في الشهر';

  @override
  String get dueDayHelper => 'من ١ لـ ٣١. الشهور الأقصر بتاخد آخر يوم فيها.';

  @override
  String get monthsCount => 'عدد الدفعات';

  @override
  String get alreadyPaidLabel => 'اتدفع منهم قبل كده';

  @override
  String get payoutMonthLabel => 'شهر القبض';

  @override
  String get payoutAmountLabel => 'مبلغ القبض';

  @override
  String get payoutAlreadyReceived => 'قبضت الجمعية خلاص';

  @override
  String get templateInvalid =>
      'راجع البيانات: اسم، مبلغ أكبر من صفر، وأعداد مظبوطة.';

  @override
  String get recurringEditHelp => 'التعديل هيسري من الدورة الجاية.';

  @override
  String get endRecurring => 'إنهاء';

  @override
  String endRecurringTitle(String name) {
    return 'تنهي $name؟';
  }

  @override
  String get endRecurringHelp =>
      'مش هيتضاف للدورات الجاية. اللي موجود في الدورة دي هيفضل.';

  @override
  String get recurringEnded => 'منتهي';

  @override
  String get recurringDone => 'اتدفع كله';

  @override
  String paidOfTotal(String paid, String total) {
    return 'اتدفع $paid من $total';
  }

  @override
  String dueOnDay(String day) {
    return 'يوم $day كل شهر';
  }

  @override
  String sequenceOf(String n, String total) {
    return '$n من $total';
  }

  @override
  String dueOn(String date) {
    return 'مستحق $date';
  }

  @override
  String payoutOn(String date) {
    return 'القبض $date';
  }

  @override
  String get payoutDone => 'الجمعية اتقبضت';

  @override
  String get expectedMoney => 'فلوس جاية';

  @override
  String get expectedHelp => 'مش محسوبة غير لما تقبضها.';

  @override
  String payoutName(String name) {
    return 'قبض $name';
  }

  @override
  String get received => 'قبضت';

  @override
  String get incomeToBuffer => 'للطوارئ';

  @override
  String get incomeToBufferHelp =>
      'هتتحط في مبلغ الطوارئ. المصروف اليومي مش هيتغير.';

  @override
  String get fromRecurring => 'من المتكررة';

  @override
  String get importJson => 'استيراد من JSON';

  @override
  String get importPasteHint => 'الصق الـ JSON هنا';

  @override
  String get paste => 'لصق';

  @override
  String get preview => 'معاينة';

  @override
  String get importBadFile => 'ده مش ملف استيراد صالح.';

  @override
  String get importNothing => 'مفيش حاجة في الملف ده تتستورد.';

  @override
  String importSalary(String day, String amount) {
    return 'المرتب يوم $day، حوالي $amount';
  }

  @override
  String get importOverdueChecked =>
      'متأخر: هيتضاف للدورة دي كغير مدفوع، مستحق النهارده';

  @override
  String get importOverdueUnchecked => 'متأخر: الشهر ده هيتحسب إنه اتعمل خلاص';

  @override
  String get importAlready => 'اتستورد قبل كده';

  @override
  String get importInvalid =>
      'مينفعش يتستورد: راجع الـ id والاسم والمبلغ والنوع والتاريخ وعدد الدفعات.';

  @override
  String get importConfirm => 'استورد';

  @override
  String importDone(String count) {
    return 'اتستورد $count.';
  }

  @override
  String get importFailed => 'الاستيراد فشل. لازم يكون فيه دورة شغالة.';

  @override
  String paymentsCount(String n) {
    return '$n دفعات';
  }

  @override
  String get openEnded => 'مفتوح';

  @override
  String get cards => 'كروت الائتمان';

  @override
  String get addCard => 'ضيف كارت';

  @override
  String get editCard => 'تعديل الكارت';

  @override
  String get cardName => 'اسم الكارت';

  @override
  String get statementDay => 'يوم كشف الحساب';

  @override
  String get cardDueDay => 'يوم السداد';

  @override
  String get cardsEmpty =>
      'مفيش كروت لسه. حد الكارت عمره ما بيتحسب من فلوسك، فحسبة مش بتسأل عليه.';

  @override
  String get cardInvalid => 'راجع الاسم والأيام (من ١ لـ ٣١).';

  @override
  String cardOwed(String amount) {
    return 'عليه $amount';
  }

  @override
  String get cardOwedNothing => 'مفيش حاجة عليه';

  @override
  String payByDate(String date) {
    return 'السداد قبل $date';
  }

  @override
  String cardDays(String statement, String due) {
    return 'كشف الحساب يوم $statement، السداد يوم $due';
  }

  @override
  String get payCard => 'ادفع';

  @override
  String payCardTitle(String name) {
    return 'ادفع لـ $name';
  }

  @override
  String cardPayHint(String amount) {
    return 'عليه: $amount. الدفع للكارت مش مصروف.';
  }

  @override
  String get cardOverpay => 'ده أكتر من اللي على الكارت.';

  @override
  String get paidWith => 'اتدفع بـ';

  @override
  String get cash => 'كاش';

  @override
  String get installmentPurchase => 'شراء بالتقسيط';

  @override
  String get installmentPurchaseHelp =>
      'مش هيتحسب على النهارده. كل شهر هيتنقل لمديونية الكارت يوم كشف الحساب.';

  @override
  String get whatYouBought => 'اشتريت إيه';

  @override
  String get cardDebtTitle => 'مديونية الكروت';

  @override
  String get cardDebtHelp => 'اللي على كل كارت دلوقتي. هيتحجز لحد ما تدفعه.';

  @override
  String onCard(String name) {
    return 'على $name';
  }

  @override
  String activityCardPurchase(String card, String note) {
    return 'شراء بالكارت ($card) $note';
  }

  @override
  String activityCardPayment(String card) {
    return 'دفعت للكارت $card';
  }

  @override
  String get backup => 'نسخة احتياطية';

  @override
  String get backupHint =>
      'انسخ كل بياناتك كنص واحفظه في مكان آمن، زي نوت أو رسالة لنفسك. والصقه هنا تاني عشان ترجّعه.';

  @override
  String get backupExport => 'انسخ النسخة الاحتياطية';

  @override
  String get backupCopied => 'اتنسخت. الصقها في مكان آمن.';

  @override
  String get backupRestore => 'رجّع من الحافظة';

  @override
  String get backupRestoreTitle => 'تستبدل كل البيانات؟';

  @override
  String get backupRestoreBody =>
      'كل اللي في التطبيق دلوقتي هيتبدل بالنسخة الاحتياطية. مينفعش ترجع في الخطوة دي.';

  @override
  String get backupRestoreConfirm => 'استبدل';

  @override
  String get backupRestored => 'النسخة الاحتياطية رجعت.';

  @override
  String get backupEmptyClipboard =>
      'الحافظة فاضية. انسخ نص النسخة الاحتياطية الأول.';

  @override
  String get backupNotBackup => 'النص ده مش نسخة احتياطية من حسبة.';

  @override
  String get backupNewer =>
      'النسخة دي من إصدار أحدث من حسبة. حدّث التطبيق الأول.';

  @override
  String get backupInvalid =>
      'النسخة دي بايظة أو من إصدار أقدم، فمفيش حاجة اتغيرت.';

  @override
  String get backupFailed => 'معرفناش نعمل النسخة. جرب تاني.';

  @override
  String get affordTitle => 'أقدر عليه؟';

  @override
  String get affordNameHelper => 'محتاجه بس لو هتضيفه';

  @override
  String get affordNameMissing => 'اكتب اسم عشان تضيفه';

  @override
  String get firstPaymentDate => 'تاريخ أول قسط';

  @override
  String get affordCardFirstDue => 'في كشف الكارت الجاي';

  @override
  String get expectedSalary => 'المرتب المتوقع';

  @override
  String get expectedSalaryHelper => 'كل دورة جاية بتبدأ بيه بس';

  @override
  String get minimumDaily => 'أقل مبلغ مريح في اليوم';

  @override
  String get affordNeedsCycle => 'اعمل الدورة الحالية الأول.';

  @override
  String get affordFillIn =>
      'اكتب القسط الشهري وعدد الشهور والمرتب المتوقع عشان تشوف التأثير.';

  @override
  String get affordOk => 'تقدر عليه: كل الدورات فوق الحد الأدنى بتاعك.';

  @override
  String get affordBelowMinimum => 'ضيقة: فيه دورات هتنزل تحت الحد الأدنى.';

  @override
  String get affordNegative => 'مش هتقدر: فيه دورات هتبقى بالسالب.';

  @override
  String affordThisCycle(String date) {
    return 'الدورة دي، لحد $date';
  }

  @override
  String affordCycleRange(String start, String end) {
    return 'من $start لـ $end';
  }

  @override
  String affordDays(String count) {
    return '$count يوم';
  }

  @override
  String get affordLeftNow => 'الفاضل تصرفه دلوقتي';

  @override
  String get affordPlanned => 'فواتير وأقساط';

  @override
  String get affordPayouts => 'قبض متوقع';

  @override
  String get affordNewPayments => 'القسط ده';

  @override
  String get affordDailyBefore => 'في اليوم دلوقتي';

  @override
  String get affordDailyAfter => 'في اليوم بيه';

  @override
  String get affordWithoutPayouts => 'بيه، من غير القبض';

  @override
  String get affordAddIt => 'ضيفه';

  @override
  String affordAdded(String name) {
    return '$name اتضاف للمتكرر';
  }

  @override
  String get affordAddFailed => 'معرفناش نضيفه. راجع المبالغ وجرب تاني.';

  @override
  String get menuAfford => 'أقدر عليه؟';

  @override
  String get addNote => 'ملاحظة';

  @override
  String get undo => 'تراجع';

  @override
  String quickAddSaved(String amount, String canSpend) {
    return 'اتسجل $amount. تقدر تصرف النهارده: $canSpend';
  }

  @override
  String get quickAddShortcut => 'سجّل مصروف';

  @override
  String get previewLeftToday => 'الفاضل للنهارده بعدها';

  @override
  String get previewOverBy => 'زيادة عن مبلغ النهارده بـ';

  @override
  String get previewPotAfter => 'الحصالة بعد النهارده';

  @override
  String get previewDailyFromTomorrow => 'اليومي من بكرة';

  @override
  String get previewUsesBuffer => 'كده هتاكل من فلوس الطوارئ.';

  @override
  String get whatIfTitle => 'لو صرفت…';

  @override
  String get whatIfHint => 'مفيش حاجة بتتسجل غير لما تدوس سجّلها.';

  @override
  String get whatIfLogIt => 'سجّلها';

  @override
  String get menuWhatIf => 'لو صرفت…';

  @override
  String get reminder => 'تذكير يومي';

  @override
  String get reminderHelp => 'بس في الأيام اللي مسجلتش فيها حاجة.';

  @override
  String get reminderTime => 'معاد التذكير';

  @override
  String get reminderDenied =>
      'الإشعارات مقفولة لحسبة. افتحها من إعدادات الموبايل وجرب تاني.';

  @override
  String get reminderTitle => 'مسجلتش حاجة النهارده';

  @override
  String get reminderBody => 'مسجلتش أي مصروف النهارده. دوس عشان تضيف واحد.';

  @override
  String get widgetSetUp => 'دوس عشان تعمل الدورة';

  @override
  String get widgetSalaryDay => 'يوم المرتب: دوس عشان تبدأ الدورة الجديدة';

  @override
  String get widgetUsingBuffer => 'بتصرف من فلوس الطوارئ';

  @override
  String widgetDaysLeft(String count) {
    return 'فاضل $count يوم';
  }

  @override
  String obligationTotals(String total, String paid, String remaining) {
    return 'الإجمالي $total · اتدفع $paid · باقي $remaining';
  }

  @override
  String obligationPaidSoFar(String paid) {
    return 'اتدفع لحد دلوقتي $paid';
  }

  @override
  String obligationNext(String date, String amount) {
    return 'الجاي: $date · $amount';
  }

  @override
  String paidBeforeHesba(String count, String amount) {
    return '$count اتدفعوا قبل حسبة · $amount';
  }

  @override
  String get scheduleDate => 'التاريخ';

  @override
  String get scheduleStatus => 'الحالة';

  @override
  String get statusPaid => 'اتدفع';

  @override
  String get statusDue => 'مستحق';

  @override
  String get statusMissed => 'فات ميعاده';

  @override
  String get statusUpcoming => 'جاي';

  @override
  String get statusExpected => 'مستني';

  @override
  String get payoutRow => 'القبض';

  @override
  String get paidOutsideTag => 'اتدفع من برّه الرصيد ده';

  @override
  String get onCardTag => 'على الكارت';

  @override
  String get rowChange => 'غيّر المبلغ أو الميعاد';

  @override
  String get rowPayFromBalance => 'ادفع من فلوسي الحالية';

  @override
  String get rowPayFromBalanceHelp => 'هيتخصم من رصيدك النهارده، زي ادفع.';

  @override
  String get rowPaidOutside => 'اتدفع من برّه الرصيد ده';

  @override
  String get rowPaidOutsideTitle => 'اتدفع من برّه الرصيد ده؟';

  @override
  String rowPaidOutsideBody(String amount) {
    return 'ده مش هينقّص فلوسك. الـ$amount اللي كانت متشالة له هترجع للي تقدر تصرفه، ومش هتتشال تاني.';
  }

  @override
  String get rowPaidOutsideConfirm => 'علّمه إنه اتدفع';

  @override
  String get rowEditTitle => 'تعديل الدفعة';

  @override
  String get rowDateLabel => 'ميعاد الدفع';

  @override
  String get rowActionsLocked => 'ابدأ الدورة الجديدة الأول.';

  @override
  String get linkPayout => 'اربط قبض متستورد';

  @override
  String get linkPayoutTitle => 'أنهي قبض متستورد بتاع الجمعية دي؟';

  @override
  String get linkPayoutNone => 'مش مربوط';

  @override
  String get linkPayoutEmpty => 'مفيش قبض متستورد تربطه.';

  @override
  String editTemplateNamed(String name) {
    return 'تعديل $name';
  }

  @override
  String activityPaidOutside(String title) {
    return '$title اتدفع من برّه الرصيد';
  }

  @override
  String get edit => 'تعديل';

  @override
  String get categoryCoffee => 'قهوة';

  @override
  String get categoryTransport => 'مواصلات الشغل';

  @override
  String get categoryFood => 'أكل';

  @override
  String get categoryHome => 'البيت';

  @override
  String get categories => 'الفئات';

  @override
  String get categoriesAndReminders => 'الفئات والتذكيرات';

  @override
  String get categoriesHelp =>
      'اختار فئة وانت بتسجل مصروف، والمبلغ المعتاد بيتكتب لوحده.';

  @override
  String get noCategories => 'مفيش فئات لسه.';

  @override
  String get addCategory => 'إضافة فئة';

  @override
  String get editCategory => 'تعديل الفئة';

  @override
  String get categoryNameLabel => 'الاسم';

  @override
  String get categoryNameError => 'اكتب اسم لحد ٤٠ حرف.';

  @override
  String get usualAmountLabel => 'المبلغ المعتاد (اختياري)';

  @override
  String get noUsualAmount => 'مفيش مبلغ معتاد';

  @override
  String usualAmount(String amount) {
    return 'عادةً $amount';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'تمسح $name؟';
  }

  @override
  String get deleteCategoryBody =>
      'مش هتظهر تاني وتذكيراتها هتتمسح. المصاريف القديمة هتفضل باسمها.';

  @override
  String get categoryReminders => 'تذكيرات الفئات';

  @override
  String get categoryRemindersHelp =>
      'بيفكرك تسجل فئة في وقت معين، إلا لو سجلتها في اليوم ده.';

  @override
  String get addReminder => 'إضافة تذكير';

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get reminderCategory => 'الفئة';

  @override
  String get reminderCategoryError => 'اختار فئة.';

  @override
  String get reminderDays => 'الأيام';

  @override
  String get reminderDaysError => 'اختار يوم واحد على الأقل.';

  @override
  String get everyDay => 'كل يوم';

  @override
  String categoryReminderTitle(String name) {
    return 'سجلت $name النهارده؟';
  }

  @override
  String get categoryReminderBody => 'دوس عشان تسجله دلوقتي.';

  @override
  String get errorPayoutReceived => 'القبض ده اتسجل قبل كده.';

  @override
  String get errorNoCycle => 'مفيش دورة شغالة.';

  @override
  String get errorClosedCycle => 'الدورة دي خلصت ومينفعش تتعدل.';

  @override
  String get errorNotFound => 'مبقاش موجود. ارجع وجرب تاني.';

  @override
  String get errorSaveFailed => 'معرفناش نحفظ. جرب تاني.';

  @override
  String get backupSaveFile => 'حفظ في ملف';

  @override
  String get backupOpenFile => 'استرجاع من ملف';

  @override
  String get backupCopy => 'نسخ للحافظة';

  @override
  String get backupSaved => 'النسخة الاحتياطية اتحفظت.';

  @override
  String get backupFileHint =>
      'احفظ كل بياناتك في ملف، زي التنزيلات أو درايف، وافتحه هنا عشان ترجعها. وممكن كمان تنسخها كنص.';

  @override
  String get backupReadFailed => 'معرفناش نقرا الملف ده.';

  @override
  String backupRestoreBodyDated(String date) {
    return 'النسخة دي من $date. استرجاعها هيمسح كل البيانات اللي في التطبيق دلوقتي ويحط مكانها. مينفعش ترجع في ده.';
  }

  @override
  String get backupRestoreBodyUndated =>
      'استرجاع النسخة دي هيمسح كل البيانات اللي في التطبيق دلوقتي ويحط مكانها. مينفعش ترجع في ده.';

  @override
  String get rowUndo => 'تراجع عن الدفع';

  @override
  String get rowUndoPayout => 'تراجع عن الاستلام';

  @override
  String get rowUndoTitle => 'تتراجع عن الدفع ده؟';

  @override
  String rowUndoBody(String name, String amount) {
    return '$name بـ $amount هيرجع مش مدفوع، وأي فلوس اتحركت بسببه هترجع زي ما كانت بالظبط.';
  }

  @override
  String get rowUndoPayoutTitle => 'تتراجع عن استلام القبض ده؟';

  @override
  String rowUndoPayoutBody(String name, String amount) {
    return 'قبض $name بـ $amount هيرجع مستني، والفلوس اللي اتضافت بيه هتتشال تاني.';
  }

  @override
  String get rowUndoConfirm => 'تراجع';

  @override
  String get rowUndone => 'اتلغى';

  @override
  String get undoClosedCycle =>
      'ده اتسجل في دورة اتقفلت خلاص، فمينفعش تتراجع عنه.';

  @override
  String categoryGroup(String name, String amount, String count) {
    return '$name، $amount ($count)';
  }
}
