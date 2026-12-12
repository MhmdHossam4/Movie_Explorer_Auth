import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/account.dart';
import '../services/auth_service.dart';
import 'app_providers.dart';

// What the app knows about accounts: the saved list and who is logged in.
class AuthState {
  const AuthState({required this.accounts, required this.currentEmail});

  final List<Account> accounts;
  final String? currentEmail;

  bool get isLoggedIn => currentEmail != null;

  Account? get currentAccount {
    for (final Account account in accounts) {
      if (account.email == currentEmail) return account;
    }
    return null;
  }
}

final NotifierProvider<AuthNotifier, AuthState> authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

// Creates the accounts, logs in, logs out. The screens call these methods.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final AuthService service = ref.watch(authServiceProvider);
    return AuthState(
      accounts: service.loadAccounts(),
      currentEmail: service.currentEmail(),
    );
  }

  // Returns an Arabic message when it fails, or null when the account is created.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final AuthService service = ref.read(authServiceProvider);
    final String cleanEmail = email.trim().toLowerCase();

    if (state.accounts.any((Account saved) => saved.email == cleanEmail)) {
      return 'الإيميل ده متسجل قبل كده، اعمل تسجيل دخول بيه';
    }

    final String salt = service.createSalt();
    final Account account = Account(
      name: name.trim(),
      email: cleanEmail,
      salt: salt,
      passwordHash: service.hashPassword(password, salt),
    );

    final List<Account> accounts = <Account>[...state.accounts, account];
    await service.saveAccounts(accounts);
    await service.saveSession(account.email);

    state = AuthState(accounts: accounts, currentEmail: account.email);
    return null;
  }

  // true = the email exists and the password is right.
  Future<bool> signIn({required String email, required String password}) async {
    final AuthService service = ref.read(authServiceProvider);
    final String cleanEmail = email.trim().toLowerCase();

    Account? found;
    for (final Account saved in state.accounts) {
      if (saved.email == cleanEmail) found = saved;
    }

    if (found == null || !service.checkPassword(found, password)) {
      return false;
    }

    await service.saveSession(found.email);
    state = AuthState(accounts: state.accounts, currentEmail: found.email);
    return true;
  }

  // We only forget the session. The account and its data stay on the device.
  Future<void> signOut() async {
    await ref.read(authServiceProvider).saveSession(null);
    state = AuthState(accounts: state.accounts, currentEmail: null);
  }
}
