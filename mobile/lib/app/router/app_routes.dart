abstract final class AppRoutes {
  static const gate = '/';
  static const welcome = '/welcome';
  static const register = '$welcome/register';
  static const login = '$welcome/login';
  static const forgotPassword = '$login/forgot-password';
  static const resetPassword = '$forgotPassword/reset';
  static const policies = '/policies';
  static String policy(String id) => '$policies/$id';

  static const verifyEmail = '/verify-email';
  static const consent = '/consent';
  static const accountReady = '/account-ready';

  static const discover = '/discover';
  static const matches = '/matches';
  static const messages = '/messages';
  static const myPets = '/my-pets';
  static const profile = '/profile';
}
