class AuthErrorHandler {
  static String getMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return "Please enter a valid email address.";

      case 'user-disabled':
        return "This account has been disabled.";

      case 'user-not-found':
        return "No account found with this email. Please sign up first.";

      case 'wrong-password':
        return "Incorrect password. Please try again.";

    // 🔥 IMPORTANT NEW FIREBASE ERROR
      case 'invalid-credential':
        return "Incorrect email or password. Please try again.";

      case 'email-already-in-use':
        return "This email is already registered. Try logging in instead.";

      case 'weak-password':
        return "Password is too weak. Use at least 6 characters.";

      case 'operation-not-allowed':
        return "This operation is not allowed.";

      case 'network-request-failed':
        return "No internet connection. Please check your network.";

      case 'too-many-requests':
        return "Too many attempts. Please wait and try again later.";

      default:
        return "Authentication failed. Please try again.";
    }
  }
}