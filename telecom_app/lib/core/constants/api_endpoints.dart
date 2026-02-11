class ApiEndpoints {
  const ApiEndpoints._();

  static const String baseUrl = 'https://telecomchat-api.workers.dev';
  static const String devBaseUrl = 'http://10.0.2.2:8787';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';

  // Users
  static const String me = '/users/me';
  static String user(String id) => '/users/$id';

  // Upload
  static const String presign = '/upload/presign';

  // Posts
  static const String posts = '/posts';
  static String post(String id) => '/posts/$id';
  static String postLike(String id) => '/posts/$id/like';
  static String postComments(String id) => '/posts/$id/comments';

  // Ranking
  static const String ranking = '/ranking';
  static const String rankingMe = '/ranking/me';

  // Chat
  static const String chatRooms = '/chat/rooms';
  static String chatMessages(String city) => '/chat/rooms/$city/messages';
  static const String chatAblyToken = '/chat/ably-token';

  // Help
  static const String help = '/help';
  static String helpDetail(String id) => '/help/$id';
  static String helpResponses(String id) => '/help/$id/responses';

  // Subscription
  static const String subscriptionVerify = '/subscription/verify';
  static const String subscriptionStatus = '/subscription/status';
}
