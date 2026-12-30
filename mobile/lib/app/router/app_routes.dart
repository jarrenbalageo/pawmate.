abstract final class AppRoutes {
  static const welcome = '/welcome';
  static const register = '$welcome/register';
  static const login = '$welcome/login';
  static const forgotPassword = '$login/forgot-password';
  static const verifyEmail = '$welcome/verify-email';
  static String policy(String id) => '$welcome/policies/$id';

  static const discover = '/discover';
  static const matches = '/matches';
  static const messages = '/messages';
  static const myPets = '/my-pets';
  static const profile = '/profile';
}
