import 'package:material_ui/material_ui.dart';

/// Light and dark themes built from the same green seed.
abstract final class AppTheme {
  static const seed = Color(0xFF2E7D5B);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      extensions: [
        brightness == Brightness.light
            ? const StatusColors(warning: Color(0xFFB35A00))
            : const StatusColors(warning: Color(0xFFFFB870)),
      ],
    );
  }
}

/// Colors the Material scheme has no slot for.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({required this.warning});

  /// "Careful" state, e.g. today is covered by the savings pot.
  final Color warning;

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>() ??
      const StatusColors(warning: Color(0xFFB35A00));

  @override
  StatusColors copyWith({Color? warning}) =>
      StatusColors(warning: warning ?? this.warning);

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(warning: Color.lerp(warning, other.warning, t)!);
  }
}
