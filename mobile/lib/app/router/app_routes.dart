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
  static const setupProfile = '/setup-profile';
  static const editProfile = '/edit-profile';
  static const settings = '/settings';
  static const blocked = '/blocked';

  static const discover = '/discover';
  static const matches = '/matches';
  static const messages = '/messages';
  static const myPets = '/my-pets';
  static const profile = '/profile';

  static const matchDetails = '/match';
  static String match(String id, {bool fromChat = false}) =>
      '$matchDetails/$id${fromChat ? '?from=chat' : ''}';

  static const chats = '/chat';
  static String chat(String matchId) => '$chats/$matchId';

  static const candidates = '/candidates';
  static String candidate(String id) => '$candidates/$id';

  static const pets = '/pets';
  static const newPet = '$pets/new';
  static String pet(String id) => '$pets/$id';
  static String record(String petId, String id) => '$pets/$petId/records/$id';
  static String editPet(String id, {String? step}) =>
      '$pets/$id/edit${step == null ? '' : '?step=$step'}';
}
