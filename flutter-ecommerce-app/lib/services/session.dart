class UserSession {
  static String? token;
  static String? firstName;
  static String? lastName;

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static void clear() {
    token = null;
    firstName = null;
    lastName = null;
  }
}
