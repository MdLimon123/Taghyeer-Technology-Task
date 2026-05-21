class AppConstants {
  static const String appName = 'SpendArc';
  static const String transactionsBox = 'transactions';
  static const String writeQueueBox = 'write_queue';
  static const double monthlyBudget = 50000.0;

  static const List<String> categories = [
    'Food', 'Transport', 'Shopping', 'Entertainment',
    'Bills', 'Health', 'Education', 'Other',
  ];

  static const Map<String, String> categoryEmojis = {
    'Food': '🍔', 'Transport': '🚗', 'Shopping': '🛍️',
    'Entertainment': '🎮', 'Bills': '📄', 'Health': '🏥',
    'Education': '📚', 'Other': '📌',
  };
}
