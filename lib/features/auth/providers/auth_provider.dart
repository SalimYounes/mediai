import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

class AuthState {
  final bool isLoggedIn;
  final String firstName;
  final String email;
  final bool onboardingDone;
  
  const AuthState({
    this.isLoggedIn = false,
    this.firstName = '',
    this.email = '',
    this.onboardingDone = false,
  });
  
  AuthState copyWith({
    bool? isLoggedIn,
    String? firstName,
    String? email,
    bool? onboardingDone,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      firstName: firstName ?? this.firstName,
      email: email ?? this.email,
      onboardingDone: onboardingDone ?? this.onboardingDone,
    );
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = AuthState(
      onboardingDone: p.getBool('onboarding_done') ?? false,
      firstName: p.getString('auth_first') ?? '',
    );
  }

  Future<void> updateFirstName(String name) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('auth_first', name);
    state = state.copyWith(firstName: name);
  }

  Future<void> completeOnboarding() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('onboarding_done', true);
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> loginWipe() async {
    // Aggressive initialization clearing
    final p = await SharedPreferences.getInstance();
    final onboard = p.getBool('onboarding_done');
    await p.clear();
    if (onboard != null) {
      await p.setBool('onboarding_done', onboard);
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    final p = await SharedPreferences.getInstance();
    final onboard = p.getBool('onboarding_done');
    await p.clear(); // Wipe everything except onboarding
    if (onboard != null) {
      await p.setBool('onboarding_done', onboard);
    }
    state = state.copyWith(isLoggedIn: false, firstName: '');
  }
}
