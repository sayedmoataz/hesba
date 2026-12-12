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
}
