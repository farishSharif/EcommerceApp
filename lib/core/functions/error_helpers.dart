/// Maps common exceptions to user-friendly error messages.
String getUserFriendlyError(dynamic error) {
  final message = error.toString().toLowerCase();

  if (message.contains('socketexception') ||
      message.contains('connection refused') ||
      message.contains('network')) {
    return 'No internet connection. Please check your network and try again.';
  }

  if (message.contains('timeout')) {
    return 'Request timed out. Please try again.';
  }

  if (message.contains('401') || message.contains('unauthorized')) {
    return 'Session expired. Please log in again.';
  }

  if (message.contains('403') || message.contains('forbidden')) {
    return 'You do not have permission to perform this action.';
  }

  if (message.contains('404') || message.contains('not found')) {
    return 'The requested item was not found.';
  }

  if (message.contains('409') || message.contains('conflict') ||
      message.contains('duplicate')) {
    return 'This item already exists.';
  }

  if (message.contains('500') || message.contains('internal server')) {
    return 'Server error. Please try again later.';
  }

  if (message.contains('invalid login') ||
      message.contains('invalid password') ||
      message.contains('email not confirmed')) {
    return 'Invalid email or password. Please try again.';
  }

  if (message.contains('user already registered')) {
    return 'An account with this email already exists.';
  }

  if (message.contains('password')) {
    return 'Password must be at least 6 characters.';
  }

  // Fallback
  return 'Something went wrong. Please try again.';
}
