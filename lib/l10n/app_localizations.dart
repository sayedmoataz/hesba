import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hesba'**
  String get appTitle;

  /// An amount of money with the currency label. amount is already formatted.
  ///
  /// In en, this message translates to:
  /// **'{amount} EGP'**
  String amountWithCurrency(String amount);

  /// Suffix shown in amount input fields.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencyLabel;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong reading your data.'**
  String get loadError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get saveError;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get invalidAmount;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your cycle'**
  String get setupTitle;

  /// No description provided for @newCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new cycle'**
  String get newCycleTitle;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Cycle start date'**
  String get startDate;

  /// No description provided for @startDateOverlap.
  ///
  /// In en, this message translates to:
  /// **'The new cycle can\'t start before {date}'**
  String startDateOverlap(String date);

  /// Label of the opening balance field. date is the cycle start date.
  ///
  /// In en, this message translates to:
  /// **'Money you had on {date}'**
  String balanceOn(String date);

  /// No description provided for @balanceHelper.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank and wallets together'**
  String get balanceHelper;

  /// No description provided for @balanceHintRollover.
  ///
  /// In en, this message translates to:
  /// **'Before the salary you should have had {amount}. Add the salary to it.'**
  String balanceHintRollover(String amount);

  /// No description provided for @nextSalaryDate.
  ///
  /// In en, this message translates to:
  /// **'Next salary date'**
  String get nextSalaryDate;

  /// No description provided for @salaryDateMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick the day your next salary arrives'**
  String get salaryDateMissing;

  /// No description provided for @salaryDateNotInFuture.
  ///
  /// In en, this message translates to:
  /// **'The salary date must be after today'**
  String get salaryDateNotInFuture;

  /// No description provided for @emergencyBuffer.
  ///
  /// In en, this message translates to:
  /// **'Emergency buffer (optional)'**
  String get emergencyBuffer;

  /// No description provided for @emergencyBufferHelper.
  ///
  /// In en, this message translates to:
  /// **'Money you never want to touch'**
  String get emergencyBufferHelper;

  /// No description provided for @bufferSuggestedHelper.
  ///
  /// In en, this message translates to:
  /// **'Suggested: last buffer plus what was left'**
  String get bufferSuggestedHelper;

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills to pay before salary'**
  String get billsTitle;

  /// No description provided for @billsHelper.
  ///
  /// In en, this message translates to:
  /// **'Reserved from the first day until you mark them paid.'**
  String get billsHelper;

  /// No description provided for @billInvalid.
  ///
  /// In en, this message translates to:
  /// **'Every bill needs a name and an amount above zero'**
  String get billInvalid;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add a bill'**
  String get addBill;

  /// No description provided for @billLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get billLabel;

  /// No description provided for @carriedOver.
  ///
  /// In en, this message translates to:
  /// **'From last cycle'**
  String get carriedOver;

  /// No description provided for @startCycle.
  ///
  /// In en, this message translates to:
  /// **'Start cycle'**
  String get startCycle;

  /// No description provided for @cycleEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your salary day came'**
  String get cycleEndedTitle;

  /// No description provided for @leftFromLastCycle.
  ///
  /// In en, this message translates to:
  /// **'Left from the last cycle: {amount}'**
  String leftFromLastCycle(String amount);

  /// No description provided for @usedBufferLastCycle.
  ///
  /// In en, this message translates to:
  /// **'Last cycle used {amount} of the emergency buffer'**
  String usedBufferLastCycle(String amount);

  /// No description provided for @salaryNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Salary not received yet'**
  String get salaryNotReceived;

  /// No description provided for @salaryNotReceivedHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick the new salary date. The current cycle goes on until then.'**
  String get salaryNotReceivedHelp;

  /// No description provided for @addMissedExpense.
  ///
  /// In en, this message translates to:
  /// **'Add a missed expense'**
  String get addMissedExpense;

  /// No description provided for @canSpendToday.
  ///
  /// In en, this message translates to:
  /// **'You can spend today'**
  String get canSpendToday;

  /// No description provided for @dailyLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get dailyLabel;

  /// No description provided for @potLabel.
  ///
  /// In en, this message translates to:
  /// **'Savings pot'**
  String get potLabel;

  /// No description provided for @daysLeftLabel.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get daysLeftLabel;

  /// No description provided for @spentToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today'**
  String get spentToday;

  /// No description provided for @nothingLoggedToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today.'**
  String get nothingLoggedToday;

  /// No description provided for @overspentNote.
  ///
  /// In en, this message translates to:
  /// **'You went over today\'s amount. From tomorrow your daily will be {amount}.'**
  String overspentNote(String amount);

  /// No description provided for @overspentLastDay.
  ///
  /// In en, this message translates to:
  /// **'You went over today\'s amount.'**
  String get overspentLastDay;

  /// No description provided for @bufferWarning.
  ///
  /// In en, this message translates to:
  /// **'You\'re spending your emergency buffer.'**
  String get bufferWarning;

  /// No description provided for @addExpenseButton.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get addExpenseButton;

  /// No description provided for @cycleMenu.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get cycleMenu;

  /// No description provided for @changeSalaryDate.
  ///
  /// In en, this message translates to:
  /// **'Change salary date'**
  String get changeSalaryDate;

  /// No description provided for @fixCycleSetup.
  ///
  /// In en, this message translates to:
  /// **'Fix balance or buffer'**
  String get fixCycleSetup;

  /// No description provided for @fixCycleSetupHelp.
  ///
  /// In en, this message translates to:
  /// **'Only to fix a typo: the whole cycle is recalculated from the first day.'**
  String get fixCycleSetupHelp;

  /// No description provided for @logExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Log an expense'**
  String get logExpenseTitle;

  /// No description provided for @editExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpenseTitle;

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseDate;

  /// No description provided for @expenseAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 45 or 12.50'**
  String get expenseAmountError;

  /// No description provided for @expenseDateError.
  ///
  /// In en, this message translates to:
  /// **'Pick a day in this cycle, not in the future'**
  String get expenseDateError;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get bills;

  /// No description provided for @noUnpaidBills.
  ///
  /// In en, this message translates to:
  /// **'No unpaid bills.'**
  String get noUnpaidBills;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @payBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay {title}'**
  String payBillTitle(String title);

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid amount'**
  String get paidAmount;

  /// No description provided for @reservedHint.
  ///
  /// In en, this message translates to:
  /// **'Reserved: {amount}. Any difference goes into or out of the pot.'**
  String reservedHint(String amount);

  /// No description provided for @addBillHelp.
  ///
  /// In en, this message translates to:
  /// **'Its amount is reserved out of your pot today.'**
  String get addBillHelp;

  /// No description provided for @removeBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}?'**
  String removeBillTitle(String title);

  /// No description provided for @removeBillHelp.
  ///
  /// In en, this message translates to:
  /// **'Its reserved money goes back into your pot today.'**
  String get removeBillHelp;

  /// No description provided for @extraIncome.
  ///
  /// In en, this message translates to:
  /// **'Extra income'**
  String get extraIncome;

  /// No description provided for @incomeAddToPot.
  ///
  /// In en, this message translates to:
  /// **'Add to pot'**
  String get incomeAddToPot;

  /// No description provided for @incomeSpread.
  ///
  /// In en, this message translates to:
  /// **'Spread over the days left'**
  String get incomeSpread;

  /// No description provided for @incomeSpreadHelp.
  ///
  /// In en, this message translates to:
  /// **'Today counts as one of the days.'**
  String get incomeSpreadHelp;

  /// No description provided for @correctBalance.
  ///
  /// In en, this message translates to:
  /// **'Correct balance'**
  String get correctBalance;

  /// No description provided for @expectedBalance.
  ///
  /// In en, this message translates to:
  /// **'Hesba expects you have {amount}.'**
  String expectedBalance(String amount);

  /// No description provided for @moneyYouHaveNow.
  ///
  /// In en, this message translates to:
  /// **'Money you have now'**
  String get moneyYouHaveNow;

  /// No description provided for @correctionHelp.
  ///
  /// In en, this message translates to:
  /// **'The difference goes into or out of the pot.'**
  String get correctionHelp;

  /// No description provided for @correctionQuestion.
  ///
  /// In en, this message translates to:
  /// **'This day has a balance correction. When did this happen?'**
  String get correctionQuestion;

  /// No description provided for @beforeCorrection.
  ///
  /// In en, this message translates to:
  /// **'Before the correction at {time}'**
  String beforeCorrection(String time);

  /// No description provided for @afterCorrection.
  ///
  /// In en, this message translates to:
  /// **'After the correction at {time}'**
  String afterCorrection(String time);

  /// No description provided for @betweenCorrections.
  ///
  /// In en, this message translates to:
  /// **'Between the corrections at {from} and {to}'**
  String betweenCorrections(String from, String to);

  /// No description provided for @pickCorrectionSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get pickCorrectionSlot;

  /// No description provided for @billDateError.
  ///
  /// In en, this message translates to:
  /// **'A bill can\'t be paid before it was added'**
  String get billDateError;

  /// No description provided for @amountAboveZero.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero'**
  String get amountAboveZero;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this cycle yet.'**
  String get noActivityYet;

  /// No description provided for @activityPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {title}'**
  String activityPaid(String title);

  /// No description provided for @activityIncomePot.
  ///
  /// In en, this message translates to:
  /// **'Extra income, to the pot'**
  String get activityIncomePot;

  /// No description provided for @activityIncomeSpread.
  ///
  /// In en, this message translates to:
  /// **'Extra income, spread over the days'**
  String get activityIncomeSpread;

  /// No description provided for @activityCorrection.
  ///
  /// In en, this message translates to:
  /// **'Balance corrected to {amount}'**
  String activityCorrection(String amount);

  /// No description provided for @activityBillAdded.
  ///
  /// In en, this message translates to:
  /// **'Added bill {title}'**
  String activityBillAdded(String title);

  /// No description provided for @activityBillRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed bill {title}'**
  String activityBillRemoved(String title);

  /// No description provided for @activitySalaryDate.
  ///
  /// In en, this message translates to:
  /// **'Salary date moved to {date}'**
  String activitySalaryDate(String date);

  /// No description provided for @recurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurring;

  /// No description provided for @manageRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring commitments'**
  String get manageRecurring;

  /// No description provided for @recurringEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Add installments, bills, subscriptions and gam3eyas; every new cycle gets their due dates.'**
  String get recurringEmpty;

  /// No description provided for @addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add recurring'**
  String get addRecurring;

  /// No description provided for @editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editRecurring(String name);

  /// No description provided for @typeInstallment.
  ///
  /// In en, this message translates to:
  /// **'Installment'**
  String get typeInstallment;

  /// No description provided for @typeBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get typeBill;

  /// No description provided for @typeSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get typeSubscription;

  /// No description provided for @typeGam3eya.
  ///
  /// In en, this message translates to:
  /// **'Gam3eya'**
  String get typeGam3eya;

  /// No description provided for @recurringName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get recurringName;

  /// No description provided for @monthlyAmount.
  ///
  /// In en, this message translates to:
  /// **'Monthly amount'**
  String get monthlyAmount;

  /// No description provided for @billEstimateHelper.
  ///
  /// In en, this message translates to:
  /// **'An estimate; you can change it when you pay.'**
  String get billEstimateHelper;

  /// No description provided for @nextPaymentDate.
  ///
  /// In en, this message translates to:
  /// **'Next payment date'**
  String get nextPaymentDate;

  /// No description provided for @dueDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Due day of the month'**
  String get dueDayLabel;

  /// No description provided for @dueDayHelper.
  ///
  /// In en, this message translates to:
  /// **'1 to 31. Shorter months use their last day.'**
  String get dueDayHelper;

  /// No description provided for @monthsCount.
  ///
  /// In en, this message translates to:
  /// **'Number of payments'**
  String get monthsCount;

  /// No description provided for @alreadyPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Already paid before'**
  String get alreadyPaidLabel;

  /// No description provided for @payoutMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Payout month'**
  String get payoutMonthLabel;

  /// No description provided for @payoutAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Payout amount'**
  String get payoutAmountLabel;

  /// No description provided for @payoutAlreadyReceived.
  ///
  /// In en, this message translates to:
  /// **'I already received the payout'**
  String get payoutAlreadyReceived;

  /// No description provided for @templateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the fields: a name, an amount above zero, and counts that fit.'**
  String get templateInvalid;

  /// No description provided for @recurringEditHelp.
  ///
  /// In en, this message translates to:
  /// **'Changes apply from the next cycle.'**
  String get recurringEditHelp;

  /// No description provided for @endRecurring.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endRecurring;

  /// No description provided for @endRecurringTitle.
  ///
  /// In en, this message translates to:
  /// **'End {name}?'**
  String endRecurringTitle(String name);

  /// No description provided for @endRecurringHelp.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be added to new cycles. Anything already in this cycle stays.'**
  String get endRecurringHelp;

  /// No description provided for @recurringEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get recurringEnded;

  /// No description provided for @recurringDone.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get recurringDone;

  /// No description provided for @paidOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} of {total}'**
  String paidOfTotal(String paid, String total);

  /// No description provided for @dueOnDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of each month'**
  String dueOnDay(String day);

  /// No description provided for @sequenceOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String sequenceOf(String n, String total);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @payoutOn.
  ///
  /// In en, this message translates to:
  /// **'Payout {date}'**
  String payoutOn(String date);

  /// No description provided for @payoutDone.
  ///
  /// In en, this message translates to:
  /// **'Payout received'**
  String get payoutDone;

  /// No description provided for @expectedMoney.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expectedMoney;

  /// No description provided for @expectedHelp.
  ///
  /// In en, this message translates to:
  /// **'Not counted until you receive it.'**
  String get expectedHelp;

  /// No description provided for @payoutName.
  ///
  /// In en, this message translates to:
  /// **'{name} payout'**
  String payoutName(String name);

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @incomeToBuffer.
  ///
  /// In en, this message translates to:
  /// **'To buffer'**
  String get incomeToBuffer;

  /// No description provided for @incomeToBufferHelp.
  ///
  /// In en, this message translates to:
  /// **'Kept in the emergency buffer. Daily doesn\'t change.'**
  String get incomeToBufferHelp;

  /// No description provided for @fromRecurring.
  ///
  /// In en, this message translates to:
  /// **'From recurring'**
  String get fromRecurring;

  /// No description provided for @importJson.
  ///
  /// In en, this message translates to:
  /// **'Import from JSON'**
  String get importJson;

  /// No description provided for @importPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the JSON here'**
  String get importPasteHint;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @importBadFile.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a valid import file.'**
  String get importBadFile;

  /// No description provided for @importNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this file to import.'**
  String get importNothing;

  /// No description provided for @importSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary on day {day}, about {amount}'**
  String importSalary(String day, String amount);

  /// No description provided for @importOverdueChecked.
  ///
  /// In en, this message translates to:
  /// **'Overdue: goes into this cycle as unpaid, due today'**
  String get importOverdueChecked;

  /// No description provided for @importOverdueUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Overdue: this month counts as already handled'**
  String get importOverdueUnchecked;

  /// No description provided for @importAlready.
  ///
  /// In en, this message translates to:
  /// **'Already imported'**
  String get importAlready;

  /// No description provided for @importInvalid.
  ///
  /// In en, this message translates to:
  /// **'Can\'t import: check its id, name, amount, type, date and payments.'**
  String get importInvalid;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importConfirm;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {count}.'**
  String importDone(String count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed. It needs a running cycle.'**
  String get importFailed;

  /// No description provided for @paymentsCount.
  ///
  /// In en, this message translates to:
  /// **'{n} payments'**
  String paymentsCount(String n);

  /// No description provided for @openEnded.
  ///
  /// In en, this message translates to:
  /// **'Open-ended'**
  String get openEnded;

  /// No description provided for @cards.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get cards;

  /// No description provided for @addCard.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get addCard;

  /// No description provided for @editCard.
  ///
  /// In en, this message translates to:
  /// **'Edit card'**
  String get editCard;

  /// No description provided for @cardName.
  ///
  /// In en, this message translates to:
  /// **'Card name'**
  String get cardName;

  /// No description provided for @statementDay.
  ///
  /// In en, this message translates to:
  /// **'Statement day'**
  String get statementDay;

  /// No description provided for @cardDueDay.
  ///
  /// In en, this message translates to:
  /// **'Payment due day'**
  String get cardDueDay;

  /// No description provided for @cardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cards yet. The card limit is never part of your money, so Hesba doesn\'t ask for it.'**
  String get cardsEmpty;

  /// No description provided for @cardInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the name and the days (1 to 31).'**
  String get cardInvalid;

  /// No description provided for @cardOwed.
  ///
  /// In en, this message translates to:
  /// **'Due {amount}'**
  String cardOwed(String amount);

  /// No description provided for @cardOwedNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get cardOwedNothing;

  /// No description provided for @payByDate.
  ///
  /// In en, this message translates to:
  /// **'Pay by {date}'**
  String payByDate(String date);

  /// No description provided for @cardDays.
  ///
  /// In en, this message translates to:
  /// **'Statement day {statement}, due day {due}'**
  String cardDays(String statement, String due);

  /// No description provided for @payCard.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payCard;

  /// No description provided for @payCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay {name}'**
  String payCardTitle(String name);

  /// No description provided for @cardPayHint.
  ///
  /// In en, this message translates to:
  /// **'Owed: {amount}. Paying the card isn\'t an expense.'**
  String cardPayHint(String amount);

  /// No description provided for @cardOverpay.
  ///
  /// In en, this message translates to:
  /// **'That\'s more than the card is owed.'**
  String get cardOverpay;

  /// No description provided for @paidWith.
  ///
  /// In en, this message translates to:
  /// **'Paid with'**
  String get paidWith;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @installmentPurchase.
  ///
  /// In en, this message translates to:
  /// **'Installment purchase'**
  String get installmentPurchase;

  /// No description provided for @installmentPurchaseHelp.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t count against today. Each month moves to the card\'s due on its statement day.'**
  String get installmentPurchaseHelp;

  /// No description provided for @whatYouBought.
  ///
  /// In en, this message translates to:
  /// **'What you bought'**
  String get whatYouBought;

  /// No description provided for @cardDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'Card debt'**
  String get cardDebtTitle;

  /// No description provided for @cardDebtHelp.
  ///
  /// In en, this message translates to:
  /// **'What each card is owed now. Reserved until you pay it.'**
  String get cardDebtHelp;

  /// No description provided for @onCard.
  ///
  /// In en, this message translates to:
  /// **'On {name}'**
  String onCard(String name);

  /// No description provided for @activityCardPurchase.
  ///
  /// In en, this message translates to:
  /// **'Card purchase ({card}) {note}'**
  String activityCardPurchase(String card, String note);

  /// No description provided for @activityCardPayment.
  ///
  /// In en, this message translates to:
  /// **'Paid card {card}'**
  String activityCardPayment(String card);

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Copy all your data as text and keep it somewhere safe, like a note or a message to yourself. Paste it back here to restore it.'**
  String get backupHint;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Copy backup'**
  String get backupExport;

  /// No description provided for @backupCopied.
  ///
  /// In en, this message translates to:
  /// **'Backup copied. Paste it somewhere safe.'**
  String get backupCopied;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from clipboard'**
  String get backupRestore;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Everything in the app now will be replaced by the backup. This can\'t be undone.'**
  String get backupRestoreBody;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @backupEmptyClipboard.
  ///
  /// In en, this message translates to:
  /// **'The clipboard is empty. Copy your backup text first.'**
  String get backupEmptyClipboard;

  /// No description provided for @backupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'That text isn\'t a Hesba backup.'**
  String get backupNotBackup;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version of Hesba. Update the app first.'**
  String get backupNewer;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged or from an older version, so nothing was changed.'**
  String get backupInvalid;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the backup. Try again.'**
  String get backupFailed;

  /// No description provided for @affordTitle.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it?'**
  String get affordTitle;

  /// No description provided for @affordNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Only needed if you add it'**
  String get affordNameHelper;

  /// No description provided for @affordNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a name to add it'**
  String get affordNameMissing;

  /// No description provided for @firstPaymentDate.
  ///
  /// In en, this message translates to:
  /// **'First payment date'**
  String get firstPaymentDate;

  /// No description provided for @affordCardFirstDue.
  ///
  /// In en, this message translates to:
  /// **'On the card\'s next statement'**
  String get affordCardFirstDue;

  /// No description provided for @expectedSalary.
  ///
  /// In en, this message translates to:
  /// **'Expected salary'**
  String get expectedSalary;

  /// No description provided for @expectedSalaryHelper.
  ///
  /// In en, this message translates to:
  /// **'Each future cycle starts with this only'**
  String get expectedSalaryHelper;

  /// No description provided for @minimumDaily.
  ///
  /// In en, this message translates to:
  /// **'Minimum comfortable per day'**
  String get minimumDaily;

  /// No description provided for @affordNeedsCycle.
  ///
  /// In en, this message translates to:
  /// **'Set up the current cycle first.'**
  String get affordNeedsCycle;

  /// No description provided for @affordFillIn.
  ///
  /// In en, this message translates to:
  /// **'Enter the monthly amount, number of months and expected salary to see the effect.'**
  String get affordFillIn;

  /// No description provided for @affordOk.
  ///
  /// In en, this message translates to:
  /// **'You can afford it: every cycle stays at or above your minimum.'**
  String get affordOk;

  /// No description provided for @affordBelowMinimum.
  ///
  /// In en, this message translates to:
  /// **'Tight: some cycles drop below your minimum.'**
  String get affordBelowMinimum;

  /// No description provided for @affordNegative.
  ///
  /// In en, this message translates to:
  /// **'Not affordable: some cycles go negative.'**
  String get affordNegative;

  /// No description provided for @affordThisCycle.
  ///
  /// In en, this message translates to:
  /// **'This cycle, until {date}'**
  String affordThisCycle(String date);

  /// No description provided for @affordCycleRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String affordCycleRange(String start, String end);

  /// No description provided for @affordDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String affordDays(String count);

  /// No description provided for @affordLeftNow.
  ///
  /// In en, this message translates to:
  /// **'Left to spend now'**
  String get affordLeftNow;

  /// No description provided for @affordPlanned.
  ///
  /// In en, this message translates to:
  /// **'Bills and installments'**
  String get affordPlanned;

  /// No description provided for @affordPayouts.
  ///
  /// In en, this message translates to:
  /// **'Expected payouts'**
  String get affordPayouts;

  /// No description provided for @affordNewPayments.
  ///
  /// In en, this message translates to:
  /// **'This installment'**
  String get affordNewPayments;

  /// No description provided for @affordDailyBefore.
  ///
  /// In en, this message translates to:
  /// **'Per day now'**
  String get affordDailyBefore;

  /// No description provided for @affordDailyAfter.
  ///
  /// In en, this message translates to:
  /// **'Per day with it'**
  String get affordDailyAfter;

  /// No description provided for @affordWithoutPayouts.
  ///
  /// In en, this message translates to:
  /// **'With it, without payouts'**
  String get affordWithoutPayouts;

  /// No description provided for @affordAddIt.
  ///
  /// In en, this message translates to:
  /// **'Add it'**
  String get affordAddIt;

  /// No description provided for @affordAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added to recurring'**
  String affordAdded(String name);

  /// No description provided for @affordAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add it. Check the amounts and try again.'**
  String get affordAddFailed;

  /// No description provided for @menuAfford.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it?'**
  String get menuAfford;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get addNote;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @quickAddSaved.
  ///
  /// In en, this message translates to:
  /// **'Logged {amount}. Can spend today: {canSpend}'**
  String quickAddSaved(String amount, String canSpend);

  /// No description provided for @quickAddShortcut.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get quickAddShortcut;

  /// No description provided for @previewLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Left for today after this'**
  String get previewLeftToday;

  /// No description provided for @previewOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over today\'s amount by'**
  String get previewOverBy;

  /// No description provided for @previewPotAfter.
  ///
  /// In en, this message translates to:
  /// **'Pot after today'**
  String get previewPotAfter;

  /// No description provided for @previewDailyFromTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Daily from tomorrow'**
  String get previewDailyFromTomorrow;

  /// No description provided for @previewUsesBuffer.
  ///
  /// In en, this message translates to:
  /// **'This eats into your emergency buffer.'**
  String get previewUsesBuffer;

  /// No description provided for @whatIfTitle.
  ///
  /// In en, this message translates to:
  /// **'What if I spend…'**
  String get whatIfTitle;

  /// No description provided for @whatIfHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you tap Log it.'**
  String get whatIfHint;

  /// No description provided for @whatIfLogIt.
  ///
  /// In en, this message translates to:
  /// **'Log it'**
  String get whatIfLogIt;

  /// No description provided for @menuWhatIf.
  ///
  /// In en, this message translates to:
  /// **'What if I spend…'**
  String get menuWhatIf;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminder;

  /// No description provided for @reminderHelp.
  ///
  /// In en, this message translates to:
  /// **'Only on days you logged nothing.'**
  String get reminderHelp;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for Hesba. Allow them in the phone\'s settings, then try again.'**
  String get reminderDenied;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t logged anything today. Tap to add an expense.'**
  String get reminderBody;

  /// No description provided for @widgetSetUp.
  ///
  /// In en, this message translates to:
  /// **'Tap to set up your cycle'**
  String get widgetSetUp;

  /// No description provided for @widgetSalaryDay.
  ///
  /// In en, this message translates to:
  /// **'Salary day: tap to start the new cycle'**
  String get widgetSalaryDay;

  /// No description provided for @widgetUsingBuffer.
  ///
  /// In en, this message translates to:
  /// **'Using the emergency buffer'**
  String get widgetUsingBuffer;

  /// No description provided for @widgetDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String widgetDaysLeft(String count);

  /// No description provided for @obligationTotals.
  ///
  /// In en, this message translates to:
  /// **'Total {total} · Paid {paid} · Left {remaining}'**
  String obligationTotals(String total, String paid, String remaining);

  /// No description provided for @obligationPaidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Paid so far {paid}'**
  String obligationPaidSoFar(String paid);

  /// No description provided for @obligationNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {date} · {amount}'**
  String obligationNext(String date, String amount);

  /// No description provided for @paidBeforeHesba.
  ///
  /// In en, this message translates to:
  /// **'{count} paid before Hesba · {amount}'**
  String paidBeforeHesba(String count, String amount);

  /// No description provided for @scheduleDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scheduleDate;

  /// No description provided for @scheduleStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get scheduleStatus;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get statusDue;

  /// No description provided for @statusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get statusMissed;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get statusExpected;

  /// No description provided for @payoutRow.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get payoutRow;

  /// No description provided for @paidOutsideTag.
  ///
  /// In en, this message translates to:
  /// **'Paid outside this balance'**
  String get paidOutsideTag;

  /// No description provided for @onCardTag.
  ///
  /// In en, this message translates to:
  /// **'On card'**
  String get onCardTag;

  /// No description provided for @rowChange.
  ///
  /// In en, this message translates to:
  /// **'Change amount or date'**
  String get rowChange;

  /// No description provided for @rowPayFromBalance.
  ///
  /// In en, this message translates to:
  /// **'Pay from my current money'**
  String get rowPayFromBalance;

  /// No description provided for @rowPayFromBalanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Taken from your balance today, like Pay.'**
  String get rowPayFromBalanceHelp;

  /// No description provided for @rowPaidOutside.
  ///
  /// In en, this message translates to:
  /// **'Paid outside this balance'**
  String get rowPaidOutside;

  /// No description provided for @rowPaidOutsideTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid outside this balance?'**
  String get rowPaidOutsideTitle;

  /// No description provided for @rowPaidOutsideBody.
  ///
  /// In en, this message translates to:
  /// **'This won\'t reduce your cash. The {amount} set aside for it goes back to what you can spend, and it won\'t be reserved again.'**
  String rowPaidOutsideBody(String amount);

  /// No description provided for @rowPaidOutsideConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get rowPaidOutsideConfirm;

  /// No description provided for @rowEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Change payment'**
  String get rowEditTitle;

  /// No description provided for @rowDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get rowDateLabel;

  /// No description provided for @rowActionsLocked.
  ///
  /// In en, this message translates to:
  /// **'Start the new cycle first.'**
  String get rowActionsLocked;

  /// No description provided for @linkPayout.
  ///
  /// In en, this message translates to:
  /// **'Link imported payout'**
  String get linkPayout;

  /// No description provided for @linkPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Which imported payout is this gam3eya\'s?'**
  String get linkPayoutTitle;

  /// No description provided for @linkPayoutNone.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get linkPayoutNone;

  /// No description provided for @linkPayoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'No imported payouts to link.'**
  String get linkPayoutEmpty;

  /// No description provided for @editTemplateNamed.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editTemplateNamed(String name);

  /// No description provided for @activityPaidOutside.
  ///
  /// In en, this message translates to:
  /// **'Paid {title} outside this balance'**
  String activityPaidOutside(String title);

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @categoryCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get categoryCoffee;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Work transport'**
  String get categoryTransport;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get categoryHome;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @categoriesAndReminders.
  ///
  /// In en, this message translates to:
  /// **'Categories and reminders'**
  String get categoriesAndReminders;

  /// No description provided for @categoriesHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick one when you log an expense. Its usual amount is filled in for you.'**
  String get categoriesHelp;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get noCategories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of up to 40 letters.'**
  String get categoryNameError;

  /// No description provided for @usualAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Usual amount (optional)'**
  String get usualAmountLabel;

  /// No description provided for @noUsualAmount.
  ///
  /// In en, this message translates to:
  /// **'No usual amount'**
  String get noUsualAmount;

  /// No description provided for @usualAmount.
  ///
  /// In en, this message translates to:
  /// **'Usually {amount}'**
  String usualAmount(String amount);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteCategoryTitle(String name);

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be offered any more and its reminders are deleted. Past expenses keep their label.'**
  String get deleteCategoryBody;

  /// No description provided for @categoryReminders.
  ///
  /// In en, this message translates to:
  /// **'Category reminders'**
  String get categoryReminders;

  /// No description provided for @categoryRemindersHelp.
  ///
  /// In en, this message translates to:
  /// **'Reminds you to log a category at a set time, unless you already logged it that day.'**
  String get categoryRemindersHelp;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @reminderCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get reminderCategory;

  /// No description provided for @reminderCategoryError.
  ///
  /// In en, this message translates to:
  /// **'Pick a category.'**
  String get reminderCategoryError;

  /// No description provided for @reminderDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get reminderDays;

  /// No description provided for @reminderDaysError.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day.'**
  String get reminderDaysError;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @categoryReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you log {name} today?'**
  String categoryReminderTitle(String name);

  /// No description provided for @categoryReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to add it now.'**
  String get categoryReminderBody;

  /// No description provided for @errorPayoutReceived.
  ///
  /// In en, this message translates to:
  /// **'This payout was already received.'**
  String get errorPayoutReceived;

  /// No description provided for @errorNoCycle.
  ///
  /// In en, this message translates to:
  /// **'There\'s no running cycle.'**
  String get errorNoCycle;

  /// No description provided for @errorClosedCycle.
  ///
  /// In en, this message translates to:
  /// **'That cycle is closed and can\'t be changed.'**
  String get errorClosedCycle;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t there any more. Go back and try again.'**
  String get errorNotFound;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get errorSaveFailed;

  /// No description provided for @backupSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save to file'**
  String get backupSaveFile;

  /// No description provided for @backupOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get backupOpenFile;

  /// No description provided for @backupCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get backupCopy;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @backupFileHint.
  ///
  /// In en, this message translates to:
  /// **'Save all your data to a file, like in Downloads or Drive, and open it here to restore it. You can also copy it as text.'**
  String get backupFileHint;

  /// No description provided for @backupReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file.'**
  String get backupReadFailed;

  /// No description provided for @backupRestoreBodyDated.
  ///
  /// In en, this message translates to:
  /// **'This backup is from {date}. Restoring it replaces all the data in the app now. This can\'t be undone.'**
  String backupRestoreBodyDated(String date);

  /// No description provided for @backupRestoreBodyUndated.
  ///
  /// In en, this message translates to:
  /// **'Restoring this backup replaces all the data in the app now. This can\'t be undone.'**
  String get backupRestoreBodyUndated;

  /// No description provided for @rowUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo this payment'**
  String get rowUndo;

  /// No description provided for @rowUndoPayout.
  ///
  /// In en, this message translates to:
  /// **'Undo received'**
  String get rowUndoPayout;

  /// No description provided for @rowUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this payment?'**
  String get rowUndoTitle;

  /// No description provided for @rowUndoBody.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount} goes back to unpaid. Any money it moved comes back exactly as it was.'**
  String rowUndoBody(String name, String amount);

  /// No description provided for @rowUndoPayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo this payout?'**
  String get rowUndoPayoutTitle;

  /// No description provided for @rowUndoPayoutBody.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount} goes back to expected, and the money it added is taken out again.'**
  String rowUndoPayoutBody(String name, String amount);

  /// No description provided for @rowUndoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get rowUndoConfirm;

  /// No description provided for @rowUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get rowUndone;

  /// No description provided for @undoClosedCycle.
  ///
  /// In en, this message translates to:
  /// **'This was recorded in a cycle that\'s closed now, so it can\'t be undone.'**
  String get undoClosedCycle;

  /// No description provided for @categoryGroup.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount} ({count})'**
  String categoryGroup(String name, String amount, String count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
