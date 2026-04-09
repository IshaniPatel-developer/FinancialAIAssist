class AppConstants {
  AppConstants._();

  static const String appName = 'FinAssist';
  static const String appTagline = 'Your Smart Money Manager';

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 600);

  // Expense categories
  static const List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Health',
    'Utilities',
    'Other',
  ];

  // Budget thresholds (warn at 80%)
  static const double budgetWarnThreshold = 0.8;
}
