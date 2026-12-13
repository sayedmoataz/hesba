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
  String get saveError => 'Couldn\'t save. Try again.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get amountLabel => 'Amount';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String get notSet => 'Not set';

  @override
  String get setupTitle => 'Set up your cycle';

  @override
  String get newCycleTitle => 'Start a new cycle';

  @override
  String get startDate => 'Cycle start date';

  @override
  String startDateOverlap(String date) {
    return 'The new cycle can\'t start before $date';
  }

  @override
  String balanceOn(String date) {
    return 'Money you had on $date';
  }

  @override
  String get balanceHelper => 'Cash, bank and wallets together';

  @override
  String balanceHintRollover(String amount) {
    return 'Before the salary you should have had $amount. Add the salary to it.';
  }

  @override
  String get nextSalaryDate => 'Next salary date';

  @override
  String get salaryDateMissing => 'Pick the day your next salary arrives';

  @override
  String get salaryDateNotInFuture => 'The salary date must be after today';

  @override
  String get emergencyBuffer => 'Emergency buffer (optional)';

  @override
  String get emergencyBufferHelper => 'Money you never want to touch';

  @override
  String get bufferSuggestedHelper =>
      'Suggested: last buffer plus what was left';

  @override
  String get billsTitle => 'Bills to pay before salary';

  @override
  String get billsHelper =>
      'Reserved from the first day until you mark them paid.';

  @override
  String get billInvalid => 'Every bill needs a name and an amount above zero';

  @override
  String get addBill => 'Add a bill';

  @override
  String get billLabel => 'Bill';

  @override
  String get carriedOver => 'From last cycle';

  @override
  String get startCycle => 'Start cycle';

  @override
  String get cycleEndedTitle => 'Your salary day came';

  @override
  String leftFromLastCycle(String amount) {
    return 'Left from the last cycle: $amount';
  }

  @override
  String usedBufferLastCycle(String amount) {
    return 'Last cycle used $amount of the emergency buffer';
  }

  @override
  String get salaryNotReceived => 'Salary not received yet';

  @override
  String get salaryNotReceivedHelp =>
      'Pick the new salary date. The current cycle goes on until then.';

  @override
  String get addMissedExpense => 'Add a missed expense';

  @override
  String get canSpendToday => 'You can spend today';

  @override
  String get dailyLabel => 'Daily';

  @override
  String get potLabel => 'Savings pot';

  @override
  String get daysLeftLabel => 'Days left';

  @override
  String get spentToday => 'Spent today';

  @override
  String get nothingLoggedToday => 'Nothing logged today.';

  @override
  String overspentNote(String amount) {
    return 'You went over today\'s amount. From tomorrow your daily will be $amount.';
  }

  @override
  String get overspentLastDay => 'You went over today\'s amount.';

  @override
  String get bufferWarning => 'You\'re spending your emergency buffer.';

  @override
  String get addExpenseButton => 'Expense';

  @override
  String get cycleMenu => 'Cycle';

  @override
  String get changeSalaryDate => 'Change salary date';

  @override
  String get fixCycleSetup => 'Fix balance or buffer';

  @override
  String get fixCycleSetupHelp =>
      'Only to fix a typo: the whole cycle is recalculated from the first day.';

  @override
  String get logExpenseTitle => 'Log an expense';

  @override
  String get editExpenseTitle => 'Edit expense';

  @override
  String get expenseDate => 'Date';

  @override
  String get expenseAmountError => 'Enter an amount like 45 or 12.50';

  @override
  String get expenseDateError => 'Pick a day in this cycle, not in the future';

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

  @override
  String get today => 'Today';

  @override
  String get bills => 'Bills';

  @override
  String get noUnpaidBills => 'No unpaid bills.';

  @override
  String get pay => 'Pay';

  @override
  String payBillTitle(String title) {
    return 'Pay $title';
  }

  @override
  String get paidAmount => 'Paid amount';

  @override
  String reservedHint(String amount) {
    return 'Reserved: $amount. Any difference goes into or out of the pot.';
  }

  @override
  String get addBillHelp => 'Its amount is reserved out of your pot today.';

  @override
  String removeBillTitle(String title) {
    return 'Remove $title?';
  }

  @override
  String get removeBillHelp =>
      'Its reserved money goes back into your pot today.';

  @override
  String get extraIncome => 'Extra income';

  @override
  String get incomeAddToPot => 'Add to pot';

  @override
  String get incomeSpread => 'Spread over the days left';

  @override
  String get incomeSpreadHelp => 'Today counts as one of the days.';

  @override
  String get correctBalance => 'Correct balance';

  @override
  String expectedBalance(String amount) {
    return 'Hesba expects you have $amount.';
  }

  @override
  String get moneyYouHaveNow => 'Money you have now';

  @override
  String get correctionHelp => 'The difference goes into or out of the pot.';

  @override
  String get correctionQuestion =>
      'This day has a balance correction. When did this happen?';

  @override
  String beforeCorrection(String time) {
    return 'Before the correction at $time';
  }

  @override
  String afterCorrection(String time) {
    return 'After the correction at $time';
  }

  @override
  String betweenCorrections(String from, String to) {
    return 'Between the corrections at $from and $to';
  }

  @override
  String get pickCorrectionSlot => 'Choose one';

  @override
  String get billDateError => 'A bill can\'t be paid before it was added';

  @override
  String get amountAboveZero => 'Enter an amount above zero';

  @override
  String get activity => 'Activity';

  @override
  String get noActivityYet => 'Nothing in this cycle yet.';

  @override
  String activityPaid(String title) {
    return 'Paid $title';
  }

  @override
  String get activityIncomePot => 'Extra income, to the pot';

  @override
  String get activityIncomeSpread => 'Extra income, spread over the days';

  @override
  String activityCorrection(String amount) {
    return 'Balance corrected to $amount';
  }

  @override
  String activityBillAdded(String title) {
    return 'Added bill $title';
  }

  @override
  String activityBillRemoved(String title) {
    return 'Removed bill $title';
  }

  @override
  String activitySalaryDate(String date) {
    return 'Salary date moved to $date';
  }

  @override
  String get recurring => 'Recurring';

  @override
  String get manageRecurring => 'Recurring commitments';

  @override
  String get recurringEmpty =>
      'Nothing yet. Add installments, bills, subscriptions and gam3eyas; every new cycle gets their due dates.';

  @override
  String get addRecurring => 'Add recurring';

  @override
  String editRecurring(String name) {
    return 'Edit $name';
  }

  @override
  String get typeInstallment => 'Installment';

  @override
  String get typeBill => 'Bill';

  @override
  String get typeSubscription => 'Subscription';

  @override
  String get typeGam3eya => 'Gam3eya';

  @override
  String get recurringName => 'Name';

  @override
  String get monthlyAmount => 'Monthly amount';

  @override
  String get billEstimateHelper =>
      'An estimate; you can change it when you pay.';

  @override
  String get nextPaymentDate => 'Next payment date';

  @override
  String get dueDayLabel => 'Due day of the month';

  @override
  String get dueDayHelper => '1 to 31. Shorter months use their last day.';

  @override
  String get monthsCount => 'Number of payments';

  @override
  String get alreadyPaidLabel => 'Already paid before';

  @override
  String get payoutMonthLabel => 'Payout month';

  @override
  String get payoutAmountLabel => 'Payout amount';

  @override
  String get payoutAlreadyReceived => 'I already received the payout';

  @override
  String get templateInvalid =>
      'Check the fields: a name, an amount above zero, and counts that fit.';

  @override
  String get recurringEditHelp => 'Changes apply from the next cycle.';

  @override
  String get endRecurring => 'End';

  @override
  String endRecurringTitle(String name) {
    return 'End $name?';
  }

  @override
  String get endRecurringHelp =>
      'It won\'t be added to new cycles. Anything already in this cycle stays.';

  @override
  String get recurringEnded => 'Ended';

  @override
  String get recurringDone => 'All paid';

  @override
  String paidOfTotal(String paid, String total) {
    return 'Paid $paid of $total';
  }

  @override
  String dueOnDay(String day) {
    return 'Day $day of each month';
  }

  @override
  String sequenceOf(String n, String total) {
    return '$n of $total';
  }

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String payoutOn(String date) {
    return 'Payout $date';
  }

  @override
  String get payoutDone => 'Payout received';

  @override
  String get expectedMoney => 'Expected';

  @override
  String get expectedHelp => 'Not counted until you receive it.';

  @override
  String payoutName(String name) {
    return '$name payout';
  }

  @override
  String get received => 'Received';

  @override
  String get incomeToBuffer => 'To buffer';

  @override
  String get incomeToBufferHelp =>
      'Kept in the emergency buffer. Daily doesn\'t change.';

  @override
  String get fromRecurring => 'From recurring';

  @override
  String get importJson => 'Import from JSON';

  @override
  String get importPasteHint => 'Paste the JSON here';

  @override
  String get paste => 'Paste';

  @override
  String get preview => 'Preview';

  @override
  String get importBadFile => 'This isn\'t a valid import file.';

  @override
  String get importNothing => 'Nothing in this file to import.';

  @override
  String importSalary(String day, String amount) {
    return 'Salary on day $day, about $amount';
  }

  @override
  String get importOverdueChecked =>
      'Overdue: goes into this cycle as unpaid, due today';

  @override
  String get importOverdueUnchecked =>
      'Overdue: this month counts as already handled';

  @override
  String get importAlready => 'Already imported';

  @override
  String get importInvalid =>
      'Can\'t import: check its id, name, amount, type, date and payments.';

  @override
  String get importConfirm => 'Import';

  @override
  String importDone(String count) {
    return 'Imported $count.';
  }

  @override
  String get importFailed => 'Import failed. It needs a running cycle.';

  @override
  String paymentsCount(String n) {
    return '$n payments';
  }

  @override
  String get openEnded => 'Open-ended';

  @override
  String get cards => 'Credit cards';

  @override
  String get addCard => 'Add card';

  @override
  String get editCard => 'Edit card';

  @override
  String get cardName => 'Card name';

  @override
  String get statementDay => 'Statement day';

  @override
  String get cardDueDay => 'Payment due day';

  @override
  String get cardsEmpty =>
      'No cards yet. The card limit is never part of your money, so Hesba doesn\'t ask for it.';

  @override
  String get cardInvalid => 'Check the name and the days (1 to 31).';

  @override
  String cardOwed(String amount) {
    return 'Due $amount';
  }

  @override
  String get cardOwedNothing => 'Nothing due';

  @override
  String payByDate(String date) {
    return 'Pay by $date';
  }

  @override
  String cardDays(String statement, String due) {
    return 'Statement day $statement, due day $due';
  }

  @override
  String get payCard => 'Pay';

  @override
  String payCardTitle(String name) {
    return 'Pay $name';
  }

  @override
  String cardPayHint(String amount) {
    return 'Owed: $amount. Paying the card isn\'t an expense.';
  }

  @override
  String get cardOverpay => 'That\'s more than the card is owed.';

  @override
  String get paidWith => 'Paid with';

  @override
  String get cash => 'Cash';

  @override
  String get installmentPurchase => 'Installment purchase';

  @override
  String get installmentPurchaseHelp =>
      'Doesn\'t count against today. Each month moves to the card\'s due on its statement day.';

  @override
  String get whatYouBought => 'What you bought';

  @override
  String get cardDebtTitle => 'Card debt';

  @override
  String get cardDebtHelp =>
      'What each card is owed now. Reserved until you pay it.';

  @override
  String onCard(String name) {
    return 'On $name';
  }

  @override
  String activityCardPurchase(String card, String note) {
    return 'Card purchase ($card) $note';
  }

  @override
  String activityCardPayment(String card) {
    return 'Paid card $card';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupHint =>
      'Copy all your data as text and keep it somewhere safe, like a note or a message to yourself. Paste it back here to restore it.';

  @override
  String get backupExport => 'Copy backup';

  @override
  String get backupCopied => 'Backup copied. Paste it somewhere safe.';

  @override
  String get backupRestore => 'Restore from clipboard';

  @override
  String get backupRestoreTitle => 'Replace all data?';

  @override
  String get backupRestoreBody =>
      'Everything in the app now will be replaced by the backup. This can\'t be undone.';

  @override
  String get backupRestoreConfirm => 'Replace';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupEmptyClipboard =>
      'The clipboard is empty. Copy your backup text first.';

  @override
  String get backupNotBackup => 'That text isn\'t a Hesba backup.';

  @override
  String get backupNewer =>
      'This backup is from a newer version of Hesba. Update the app first.';

  @override
  String get backupInvalid =>
      'This backup is damaged or from an older version, so nothing was changed.';

  @override
  String get backupFailed => 'Couldn\'t make the backup. Try again.';

  @override
  String get affordTitle => 'Can I afford it?';

  @override
  String get affordNameHelper => 'Only needed if you add it';

  @override
  String get affordNameMissing => 'Enter a name to add it';

  @override
  String get firstPaymentDate => 'First payment date';

  @override
  String get affordCardFirstDue => 'On the card\'s next statement';

  @override
  String get expectedSalary => 'Expected salary';

  @override
  String get expectedSalaryHelper => 'Each future cycle starts with this only';

  @override
  String get minimumDaily => 'Minimum comfortable per day';

  @override
  String get affordNeedsCycle => 'Set up the current cycle first.';

  @override
  String get affordFillIn =>
      'Enter the monthly amount, number of months and expected salary to see the effect.';

  @override
  String get affordOk =>
      'You can afford it: every cycle stays at or above your minimum.';

  @override
  String get affordBelowMinimum =>
      'Tight: some cycles drop below your minimum.';

  @override
  String get affordNegative => 'Not affordable: some cycles go negative.';

  @override
  String affordThisCycle(String date) {
    return 'This cycle, until $date';
  }

  @override
  String affordCycleRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String affordDays(String count) {
    return '$count days';
  }

  @override
  String get affordLeftNow => 'Left to spend now';

  @override
  String get affordPlanned => 'Bills and installments';

  @override
  String get affordPayouts => 'Expected payouts';

  @override
  String get affordNewPayments => 'This installment';

  @override
  String get affordDailyBefore => 'Per day now';

  @override
  String get affordDailyAfter => 'Per day with it';

  @override
  String get affordWithoutPayouts => 'With it, without payouts';

  @override
  String get affordAddIt => 'Add it';

  @override
  String affordAdded(String name) {
    return '$name added to recurring';
  }

  @override
  String get affordAddFailed =>
      'Couldn\'t add it. Check the amounts and try again.';

  @override
  String get menuAfford => 'Can I afford it?';

  @override
  String get addNote => 'Note';

  @override
  String get undo => 'Undo';

  @override
  String quickAddSaved(String amount, String canSpend) {
    return 'Logged $amount. Can spend today: $canSpend';
  }

  @override
  String get quickAddShortcut => 'Add expense';

  @override
  String get previewLeftToday => 'Left for today after this';

  @override
  String get previewOverBy => 'Over today\'s amount by';

  @override
  String get previewPotAfter => 'Pot after today';

  @override
  String get previewDailyFromTomorrow => 'Daily from tomorrow';

  @override
  String get previewUsesBuffer => 'This eats into your emergency buffer.';

  @override
  String get whatIfTitle => 'What if I spend…';

  @override
  String get whatIfHint => 'Nothing is saved until you tap Log it.';

  @override
  String get whatIfLogIt => 'Log it';

  @override
  String get menuWhatIf => 'What if I spend…';

  @override
  String get reminder => 'Daily reminder';

  @override
  String get reminderHelp => 'Only on days you logged nothing.';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderDenied =>
      'Notifications are blocked for Hesba. Allow them in the phone\'s settings, then try again.';

  @override
  String get reminderTitle => 'Nothing logged today';

  @override
  String get reminderBody =>
      'You haven\'t logged anything today. Tap to add an expense.';

  @override
  String get widgetSetUp => 'Tap to set up your cycle';

  @override
  String get widgetSalaryDay => 'Salary day: tap to start the new cycle';

  @override
  String get widgetUsingBuffer => 'Using the emergency buffer';

  @override
  String widgetDaysLeft(String count) {
    return '$count days left';
  }

  @override
  String obligationTotals(String total, String paid, String remaining) {
    return 'Total $total · Paid $paid · Left $remaining';
  }

  @override
  String obligationPaidSoFar(String paid) {
    return 'Paid so far $paid';
  }

  @override
  String obligationNext(String date, String amount) {
    return 'Next: $date · $amount';
  }

  @override
  String paidBeforeHesba(String count, String amount) {
    return '$count paid before Hesba · $amount';
  }

  @override
  String get scheduleDate => 'Date';

  @override
  String get scheduleStatus => 'Status';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusDue => 'Due';

  @override
  String get statusMissed => 'Missed';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusExpected => 'Expected';

  @override
  String get payoutRow => 'Payout';

  @override
  String get paidOutsideTag => 'Paid outside this balance';

  @override
  String get onCardTag => 'On card';

  @override
  String get rowChange => 'Change amount or date';

  @override
  String get rowPayFromBalance => 'Pay from my current money';

  @override
  String get rowPayFromBalanceHelp =>
      'Taken from your balance today, like Pay.';

  @override
  String get rowPaidOutside => 'Paid outside this balance';

  @override
  String get rowPaidOutsideTitle => 'Paid outside this balance?';

  @override
  String rowPaidOutsideBody(String amount) {
    return 'This won\'t reduce your cash. The $amount set aside for it goes back to what you can spend, and it won\'t be reserved again.';
  }

  @override
  String get rowPaidOutsideConfirm => 'Mark as paid';

  @override
  String get rowEditTitle => 'Change payment';

  @override
  String get rowDateLabel => 'Due date';

  @override
  String get rowActionsLocked => 'Start the new cycle first.';

  @override
  String get linkPayout => 'Link imported payout';

  @override
  String get linkPayoutTitle => 'Which imported payout is this gam3eya\'s?';

  @override
  String get linkPayoutNone => 'Not linked';

  @override
  String get linkPayoutEmpty => 'No imported payouts to link.';

  @override
  String editTemplateNamed(String name) {
    return 'Edit $name';
  }

  @override
  String activityPaidOutside(String title) {
    return 'Paid $title outside this balance';
  }

  @override
  String get edit => 'Edit';

  @override
  String get categoryCoffee => 'Coffee';

  @override
  String get categoryTransport => 'Work transport';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryHome => 'Home';

  @override
  String get categories => 'Categories';

  @override
  String get categoriesAndReminders => 'Categories and reminders';

  @override
  String get categoriesHelp =>
      'Pick one when you log an expense. Its usual amount is filled in for you.';

  @override
  String get noCategories => 'No categories yet.';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get categoryNameLabel => 'Name';

  @override
  String get categoryNameError => 'Enter a name of up to 40 letters.';

  @override
  String get usualAmountLabel => 'Usual amount (optional)';

  @override
  String get noUsualAmount => 'No usual amount';

  @override
  String usualAmount(String amount) {
    return 'Usually $amount';
  }

  @override
  String deleteCategoryTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteCategoryBody =>
      'It won\'t be offered any more and its reminders are deleted. Past expenses keep their label.';

  @override
  String get categoryReminders => 'Category reminders';

  @override
  String get categoryRemindersHelp =>
      'Reminds you to log a category at a set time, unless you already logged it that day.';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get reminderCategory => 'Category';

  @override
  String get reminderCategoryError => 'Pick a category.';

  @override
  String get reminderDays => 'Days';

  @override
  String get reminderDaysError => 'Pick at least one day.';

  @override
  String get everyDay => 'Every day';

  @override
  String categoryReminderTitle(String name) {
    return 'Did you log $name today?';
  }

  @override
  String get categoryReminderBody => 'Tap to add it now.';

  @override
  String get errorPayoutReceived => 'This payout was already received.';

  @override
  String get errorNoCycle => 'There\'s no running cycle.';

  @override
  String get errorClosedCycle => 'That cycle is closed and can\'t be changed.';

  @override
  String get errorNotFound =>
      'It isn\'t there any more. Go back and try again.';

  @override
  String get errorSaveFailed => 'Couldn\'t save. Try again.';

  @override
  String get backupSaveFile => 'Save to file';

  @override
  String get backupOpenFile => 'Restore from file';

  @override
  String get backupCopy => 'Copy to clipboard';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupFileHint =>
      'Save all your data to a file, like in Downloads or Drive, and open it here to restore it. You can also copy it as text.';

  @override
  String get backupReadFailed => 'Couldn\'t read that file.';

  @override
  String backupRestoreBodyDated(String date) {
    return 'This backup is from $date. Restoring it replaces all the data in the app now. This can\'t be undone.';
  }

  @override
  String get backupRestoreBodyUndated =>
      'Restoring this backup replaces all the data in the app now. This can\'t be undone.';

  @override
  String get rowUndo => 'Undo this payment';

  @override
  String get rowUndoPayout => 'Undo received';

  @override
  String get rowUndoTitle => 'Undo this payment?';

  @override
  String rowUndoBody(String name, String amount) {
    return '$name, $amount goes back to unpaid. Any money it moved comes back exactly as it was.';
  }

  @override
  String get rowUndoPayoutTitle => 'Undo this payout?';

  @override
  String rowUndoPayoutBody(String name, String amount) {
    return '$name, $amount goes back to expected, and the money it added is taken out again.';
  }

  @override
  String get rowUndoConfirm => 'Undo';

  @override
  String get rowUndone => 'Undone';

  @override
  String get undoClosedCycle =>
      'This was recorded in a cycle that\'s closed now, so it can\'t be undone.';

  @override
  String categoryGroup(String name, String amount, String count) {
    return '$name, $amount ($count)';
  }
}
