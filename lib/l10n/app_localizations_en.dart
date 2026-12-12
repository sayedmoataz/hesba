// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hesba';

  @override
  String amountWithCurrency(String amount) {
    return '$amount EGP';
  }

  @override
  String get currencyLabel => 'EGP';

  @override
  String get loadError => 'Something went wrong reading your data.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get setupTitle => 'Set up your cycle';

  @override
  String get editCycleTitle => 'Edit cycle';

  @override
  String get currentBalance => 'Current balance';

  @override
  String get currentBalanceHelper => 'All the money you have right now';

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String get nextSalaryDate => 'Next salary date';

  @override
  String get salaryDateMissing => 'Pick the day your next salary arrives';

  @override
  String get salaryDateNotInFuture => 'The salary date must be after today';

  @override
  String get notSet => 'Not set';

  @override
  String get emergencyBuffer => 'Emergency buffer (optional)';

  @override
  String get emergencyBufferHelper => 'Money you never want to touch';

  @override
  String get billsTitle => 'Bills to pay before salary';

  @override
  String get billsHelper =>
      'Rent, installments, subscriptions... Paid ones are not deducted.';

  @override
  String get billInvalid => 'Every bill needs a name and an amount above zero';

  @override
  String get addBill => 'Add a bill';

  @override
  String get saveCycle => 'Save cycle';

  @override
  String get billLabel => 'Bill';

  @override
  String get amountLabel => 'Amount';

  @override
  String get alreadyPaid => 'Already paid';

  @override
  String get remove => 'Remove';

  @override
  String get editCycleTooltip => 'Edit cycle';

  @override
  String get expensesLoadError => 'Could not read your expenses.';

  @override
  String get addExpenseButton => 'Expense';

  @override
  String get cycleEndedHeadline => 'Salary day. Set up your new cycle.';

  @override
  String get nothingLeftHeadline => 'Nothing left to spend';

  @override
  String overBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String get leftToSpendToday => 'Left to spend today';

  @override
  String dailyAllowanceInfo(int days, String daysText, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Daily allowance $amount · $daysText days until salary',
      one: 'Daily allowance $amount · 1 day until salary',
    );
    return '$_temp0';
  }

  @override
  String get coveredBySavingsNote => 'The extra comes out of your savings pot.';

  @override
  String uncoveredSpreadNote(int days, String daysText, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          '$amount is more than your savings. It will come out of the next $daysText days.',
      one:
          '$amount is more than your savings. It will come out of the next day.',
    );
    return '$_temp0';
  }

  @override
  String uncoveredNote(String amount) {
    return '$amount is more than your savings.';
  }

  @override
  String get savingsPot => 'Savings pot';

  @override
  String get savingsPotSubtitle => 'Unspent allowance from earlier days';

  @override
  String get spentToday => 'Spent today';

  @override
  String get nothingLoggedToday => 'Nothing logged today.';

  @override
  String get cycleDetails => 'Cycle details';

  @override
  String get detailsBalance => 'Balance';

  @override
  String get detailsUnpaidBills => 'Unpaid bills';

  @override
  String get detailsEmergencyBuffer => 'Emergency buffer';

  @override
  String get detailsFreeToSpend => 'Free to spend this cycle';

  @override
  String get logExpenseTitle => 'Log an expense';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get save => 'Save';

  @override
  String get expenseAmountError => 'Enter an amount like 45 or 12.50';

  @override
  String get language => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';
}
