const profileImageMaximumBytes = 2 * 1024 * 1024;

class ProfileImageTooLargeException implements Exception {
  const ProfileImageTooLargeException();
}
