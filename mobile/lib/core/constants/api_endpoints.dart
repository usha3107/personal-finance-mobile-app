class ApiEndpoints {
  ApiEndpoints._();

  // Base URL - use 10.0.2.2 for Android emulator to reach host localhost
  static const String baseUrl = 'http://localhost:3000/api/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String pushToken = '/auth/push-token';

  // Accounts
  static const String accounts = '/accounts';
  static String account(String id) => '/accounts/$id';
  static String balanceHistory(String id) => '/accounts/$id/balance-history';

  // Categories
  static const String categories = '/categories';
  static String category(String id) => '/categories/$id';

  // Transactions
  static const String transactions = '/transactions';
  static String transaction(String id) => '/transactions/$id';
  static const String monthlySummary = '/transactions/summary/monthly';
  static const String categoryBreakdown = '/transactions/summary/category-breakdown';

  // Budgets
  static const String budgets = '/budgets';
  static String budget(String id) => '/budgets/$id';

  // Goals
  static const String goals = '/goals';
  static String goal(String id) => '/goals/$id';
  static String contribute(String id) => '/goals/$id/contribute';
}
