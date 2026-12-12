import 'cycle.dart';

abstract interface class CycleRepository {
  /// The current cycle, or null on first launch.
  Future<Cycle?> getActiveCycle();

  /// Emits the current cycle now and after every change.
  Stream<Cycle?> watchActiveCycle();

  /// Inserts a new cycle (id == null) or updates the existing one, replacing
  /// its commitments. Returns the stored cycle with ids filled in.
  Future<Cycle> saveCycle(Cycle cycle);
}
