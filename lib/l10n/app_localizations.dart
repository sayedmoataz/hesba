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

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your cycle'**
  String get setupTitle;

  /// No description provided for @editCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit cycle'**
  String get editCycleTitle;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get currentBalance;

  /// No description provided for @currentBalanceHelper.
  ///
  /// In en, this message translates to:
  /// **'All the money you have right now'**
  String get currentBalanceHelper;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get invalidAmount;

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

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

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

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills to pay before salary'**
  String get billsTitle;

  /// No description provided for @billsHelper.
  ///
  /// In en, this message translates to:
  /// **'Rent, installments, subscriptions... Paid ones are not deducted.'**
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

  /// No description provided for @saveCycle.
  ///
  /// In en, this message translates to:
  /// **'Save cycle'**
  String get saveCycle;

  /// No description provided for @billLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get billLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @alreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'Already paid'**
  String get alreadyPaid;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @editCycleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit cycle'**
  String get editCycleTooltip;

  /// No description provided for @expensesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not read your expenses.'**
  String get expensesLoadError;

  /// No description provided for @addExpenseButton.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get addExpenseButton;

  /// No description provided for @cycleEndedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Salary day. Set up your new cycle.'**
  String get cycleEndedHeadline;

  /// No description provided for @nothingLeftHeadline.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to spend'**
  String get nothingLeftHeadline;

  /// No description provided for @overBy.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String overBy(String amount);

  /// No description provided for @leftToSpendToday.
  ///
  /// In en, this message translates to:
  /// **'Left to spend today'**
  String get leftToSpendToday;

  /// days picks the plural form; daysText is the same number formatted for display.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Daily allowance {amount} · 1 day until salary} other{Daily allowance {amount} · {daysText} days until salary}}'**
  String dailyAllowanceInfo(int days, String daysText, String amount);

  /// No description provided for @coveredBySavingsNote.
  ///
  /// In en, this message translates to:
  /// **'The extra comes out of your savings pot.'**
  String get coveredBySavingsNote;

  /// No description provided for @uncoveredSpreadNote.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{amount} is more than your savings. It will come out of the next day.} other{{amount} is more than your savings. It will come out of the next {daysText} days.}}'**
  String uncoveredSpreadNote(int days, String daysText, String amount);

  /// No description provided for @uncoveredNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} is more than your savings.'**
  String uncoveredNote(String amount);

  /// No description provided for @savingsPot.
  ///
  /// In en, this message translates to:
  /// **'Savings pot'**
  String get savingsPot;

  /// No description provided for @savingsPotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unspent allowance from earlier days'**
  String get savingsPotSubtitle;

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

  /// No description provided for @cycleDetails.
  ///
  /// In en, this message translates to:
  /// **'Cycle details'**
  String get cycleDetails;

  /// No description provided for @detailsBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get detailsBalance;

  /// No description provided for @detailsUnpaidBills.
  ///
  /// In en, this message translates to:
  /// **'Unpaid bills'**
  String get detailsUnpaidBills;

  /// No description provided for @detailsEmergencyBuffer.
  ///
  /// In en, this message translates to:
  /// **'Emergency buffer'**
  String get detailsEmergencyBuffer;

  /// No description provided for @detailsFreeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Free to spend this cycle'**
  String get detailsFreeToSpend;

  /// No description provided for @logExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Log an expense'**
  String get logExpenseTitle;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @expenseAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 45 or 12.50'**
  String get expenseAmountError;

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
