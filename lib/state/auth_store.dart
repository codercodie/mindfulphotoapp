import 'package:flutter_riverpod/flutter_riverpod.dart';

final authStoreProvider = NotifierProvider<AuthStore, AuthState>(AuthStore.new);

class AuthUser {
  final String id;
  final String email;
  final String username;
  final String displayName;

  const AuthUser({
    required this.id,
    required this.email,
    required this.username,
    required this.displayName,
  });
}

class AuthState {
  final AuthUser? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    required this.user,
    required this.isLoading,
    required this.errorMessage,
  });

  const AuthState.signedOut()
    : user = null,
      isLoading = false,
      errorMessage = null;

  bool get isSignedIn => user != null;

  AuthState copyWith({
    AuthUser? user,
    bool? isLoading,
    String? errorMessage,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AuthStore extends Notifier<AuthState> {
  @override
  AuthState build() {
    return const AuthState.signedOut();
  }

  Future<void> login({required String email, required String password}) async {
    final cleanedEmail = email.trim().toLowerCase();

    if (cleanedEmail.isEmpty || password.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Enter your email and password.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    await Future<void>.delayed(const Duration(milliseconds: 450));

    state = AuthState(
      user: AuthUser(
        // Keep the local demo user id stable for now so friends, posts,
        // profile data, and test data continue to work together.
        id: 'user_001',
        email: cleanedEmail,
        username: _usernameFromEmail(cleanedEmail),
        displayName: _displayNameFromEmail(cleanedEmail),
      ),
      isLoading: false,
      errorMessage: null,
    );
  }

  Future<void> createAccount({
    required String email,
    required String password,
    required String username,
    required String displayName,
  }) async {
    final cleanedEmail = email.trim().toLowerCase();
    final cleanedUsername = _normaliseUsername(username);
    final cleanedDisplayName = displayName.trim();

    if (cleanedEmail.isEmpty ||
        password.isEmpty ||
        cleanedUsername.isEmpty ||
        cleanedDisplayName.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Fill in all fields to create your account.',
      );
      return;
    }

    if (password.length < 8) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Use at least 8 characters for your password.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    await Future<void>.delayed(const Duration(milliseconds: 550));

    state = AuthState(
      user: AuthUser(
        // Local prototype id. When Cognito/API is connected later, this can
        // become the Cognito user sub or the backend profile id.
        id: 'user_001',
        email: cleanedEmail,
        username: cleanedUsername,
        displayName: cleanedDisplayName,
      ),
      isLoading: false,
      errorMessage: null,
    );
  }

  void logout() {
    state = const AuthState.signedOut();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  String _usernameFromEmail(String email) {
    final prefix = email.split('@').first;
    return _normaliseUsername(prefix.isEmpty ? 'mymo_user' : prefix);
  }

  String _displayNameFromEmail(String email) {
    final username = _usernameFromEmail(email);

    if (username.isEmpty) {
      return 'Mymo user';
    }

    return username[0].toUpperCase() + username.substring(1);
  }

  String _normaliseUsername(String value) {
    final cleaned = value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

    return cleaned;
  }
}
