import '../../../../core/l10n/l10n.dart';
import '../../domain/budget_repository.dart';

/// What to tell the user when a change wasn't saved.
String storageErrorText(AppLocalizations l10n, BudgetStorageError? error) =>
    switch (error) {
      BudgetStorageError.payoutReceived => l10n.errorPayoutReceived,
      BudgetStorageError.noActiveCycle => l10n.errorNoCycle,
      BudgetStorageError.readOnlyCycle => l10n.errorClosedCycle,
      BudgetStorageError.notFound => l10n.errorNotFound,
      BudgetStorageError.overpaysCard => l10n.cardOverpay,
      _ => l10n.errorSaveFailed,
    };
