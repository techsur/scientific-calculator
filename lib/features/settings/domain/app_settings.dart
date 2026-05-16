enum AppThemePreference { system, dark, light }

enum KeyTitleStyle { algebraic, boxed }

enum CalculatorInputMethod { classic, expression, rpn }

enum CalculatorDataRange { real, complex }

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.dark,
    this.keyTitleStyle = KeyTitleStyle.algebraic,
    this.keyTitleStyleChosen = false,
    this.inputMethod = CalculatorInputMethod.classic,
    this.dataRange = CalculatorDataRange.real,
    this.decimalPrecision = 12,
    this.scientificNotation = false,
    this.hapticFeedback = true,
    this.saveHistory = true,
    this.thousandsSeparators = true,
  });

  final AppThemePreference themePreference;
  final KeyTitleStyle keyTitleStyle;
  final bool keyTitleStyleChosen;
  final CalculatorInputMethod inputMethod;
  final CalculatorDataRange dataRange;
  final int decimalPrecision;
  final bool scientificNotation;
  final bool hapticFeedback;
  final bool saveHistory;
  final bool thousandsSeparators;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    KeyTitleStyle? keyTitleStyle,
    bool? keyTitleStyleChosen,
    CalculatorInputMethod? inputMethod,
    CalculatorDataRange? dataRange,
    int? decimalPrecision,
    bool? scientificNotation,
    bool? hapticFeedback,
    bool? saveHistory,
    bool? thousandsSeparators,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      keyTitleStyle: keyTitleStyle ?? this.keyTitleStyle,
      keyTitleStyleChosen: keyTitleStyleChosen ?? this.keyTitleStyleChosen,
      inputMethod: inputMethod ?? this.inputMethod,
      dataRange: dataRange ?? this.dataRange,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      scientificNotation: scientificNotation ?? this.scientificNotation,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      saveHistory: saveHistory ?? this.saveHistory,
      thousandsSeparators: thousandsSeparators ?? this.thousandsSeparators,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'themePreference': themePreference.name,
      'keyTitleStyle': keyTitleStyle.name,
      'keyTitleStyleChosen': keyTitleStyleChosen,
      'inputMethod': inputMethod.name,
      'dataRange': dataRange.name,
      'decimalPrecision': decimalPrecision,
      'scientificNotation': scientificNotation,
      'hapticFeedback': hapticFeedback,
      'saveHistory': saveHistory,
      'thousandsSeparators': thousandsSeparators,
    };
  }

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) {
    return AppSettings(
      themePreference: AppThemePreference.values.byName(
        map['themePreference'] as String? ?? AppThemePreference.dark.name,
      ),
      keyTitleStyle: KeyTitleStyle.values.byName(
        map['keyTitleStyle'] as String? ?? KeyTitleStyle.algebraic.name,
      ),
      keyTitleStyleChosen: map['keyTitleStyleChosen'] as bool? ?? false,
      inputMethod: CalculatorInputMethod.values.byName(
        map['inputMethod'] as String? ?? CalculatorInputMethod.classic.name,
      ),
      dataRange: CalculatorDataRange.values.byName(
        map['dataRange'] as String? ?? CalculatorDataRange.real.name,
      ),
      decimalPrecision: map['decimalPrecision'] as int? ?? 12,
      scientificNotation: map['scientificNotation'] as bool? ?? false,
      hapticFeedback: map['hapticFeedback'] as bool? ?? true,
      saveHistory: map['saveHistory'] as bool? ?? true,
      thousandsSeparators: map['thousandsSeparators'] as bool? ?? true,
    );
  }
}
