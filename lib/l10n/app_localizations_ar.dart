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
  String get setupTitle => 'جهّز دورة المرتب';

  @override
  String get editCycleTitle => 'تعديل الدورة';

  @override
  String get currentBalance => 'رصيدك الحالي';

  @override
  String get currentBalanceHelper => 'كل الفلوس اللي معاك دلوقتي';

  @override
  String get invalidAmount => 'اكتب مبلغ صحيح';

  @override
  String get nextSalaryDate => 'ميعاد المرتب الجاي';

  @override
  String get salaryDateMissing => 'اختار اليوم اللي هينزل فيه المرتب الجاي';

  @override
  String get salaryDateNotInFuture => 'ميعاد المرتب لازم يكون بعد النهارده';

  @override
  String get notSet => 'لسه ما اتحددش';

  @override
  String get emergencyBuffer => 'مبلغ للطوارئ (اختياري)';

  @override
  String get emergencyBufferHelper => 'فلوس مش عايز تلمسها خالص';

  @override
  String get billsTitle => 'التزامات لازم تتدفع قبل المرتب';

  @override
  String get billsHelper => 'إيجار، أقساط، اشتراكات... اللي اتدفع مش هيتخصم.';

  @override
  String get billInvalid => 'كل التزام محتاج اسم ومبلغ أكبر من صفر';

  @override
  String get addBill => 'إضافة التزام';

  @override
  String get saveCycle => 'حفظ الدورة';

  @override
  String get billLabel => 'الالتزام';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get alreadyPaid => 'اتدفع خلاص';

  @override
  String get remove => 'حذف';

  @override
  String get editCycleTooltip => 'تعديل الدورة';

  @override
  String get expensesLoadError => 'مش قادرين نقرا مصاريفك.';

  @override
  String get addExpenseButton => 'مصروف';

  @override
  String get cycleEndedHeadline => 'النهارده يوم المرتب. جهّز دورتك الجديدة.';

  @override
  String get nothingLeftHeadline => 'مفيش حاجة فاضلة للصرف';

  @override
  String overBy(String amount) {
    return 'زيادة $amount';
  }

  @override
  String get leftToSpendToday => 'المتاح للصرف النهارده';

  @override
  String dailyAllowanceInfo(int days, String daysText, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'المصروف اليومي $amount · $daysText يوم على المرتب',
      few: 'المصروف اليومي $amount · $daysText أيام على المرتب',
      two: 'المصروف اليومي $amount · يومين على المرتب',
      one: 'المصروف اليومي $amount · يوم واحد على المرتب',
    );
    return '$_temp0';
  }

  @override
  String get coveredBySavingsNote => 'الزيادة هتتسحب من حصالتك.';

  @override
  String uncoveredSpreadNote(int days, String daysText, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$amount أكتر من اللي في الحصالة. هيتخصم من الـ$daysText يوم الجايين.',
      few:
          '$amount أكتر من اللي في الحصالة. هيتخصم من الـ$daysText أيام الجاية.',
      two: '$amount أكتر من اللي في الحصالة. هيتخصم من اليومين الجايين.',
      one: '$amount أكتر من اللي في الحصالة. هيتخصم من بكرة.',
    );
    return '$_temp0';
  }

  @override
  String uncoveredNote(String amount) {
    return '$amount أكتر من اللي في الحصالة.';
  }

  @override
  String get savingsPot => 'الحصالة';

  @override
  String get savingsPotSubtitle => 'اللي ما اتصرفش من مصروف الأيام اللي فاتت';

  @override
  String get spentToday => 'صرفت النهارده';

  @override
  String get nothingLoggedToday => 'مفيش مصاريف متسجلة النهارده.';

  @override
  String get cycleDetails => 'تفاصيل الدورة';

  @override
  String get detailsBalance => 'الرصيد';

  @override
  String get detailsUnpaidBills => 'التزامات لسه ما اتدفعتش';

  @override
  String get detailsEmergencyBuffer => 'مبلغ الطوارئ';

  @override
  String get detailsFreeToSpend => 'المتاح للصرف في الدورة دي';

  @override
  String get logExpenseTitle => 'سجّل مصروف';

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get save => 'حفظ';

  @override
  String get expenseAmountError => 'اكتب مبلغ زي ٤٥ أو ١٢٫٥٠';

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
}
