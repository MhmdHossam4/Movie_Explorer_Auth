import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/account.dart';
import '../providers/auth_provider.dart';
import '../router/app_routes.dart';
import '../utils/validators.dart';

// Shown when nobody is logged in. The saved accounts appear at the top,
// so he can tap one and only type the password.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _useAccount(Account account) {
    _emailController.text = account.email;
    setState(() => _error = null);
  }

  Future<void> _login() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    final bool ok = await ref.read(authProvider.notifier).signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = ok ? null : 'الإيميل أو كلمة السر غلط';
    });
    // When the login works the router guard opens the home screen by itself.
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Account> accounts = ref.watch(
      authProvider.select((AuthState state) => state.accounts),
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 20),
                Center(
                  child: Image.asset('assets/images/logo.png', width: 88, height: 88),
                ),
                const SizedBox(height: 16),
                Text(
                  'Movie Explorer',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'سجل دخول عشان تكمل من مكانك',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                if (accounts.isNotEmpty) ...<Widget>[
                  Text('الحسابات المحفوظة', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final Account account in accounts)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              theme.colorScheme.primary.withValues(alpha: 0.2),
                          child: Text(
                            account.name.isEmpty
                                ? '?'
                                : account.name.substring(0, 1),
                          ),
                        ),
                        title: Text(account.name),
                        subtitle: Text(account.email),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => _useAccount(account),
                      ),
                    ),
                  Text(
                    'دوس على حسابك، الإيميل هيتكتب لوحده وانت تكتب كلمة السر.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                ],
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    hintText: 'name@example.com',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: InputDecoration(
                    labelText: 'كلمة السر',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _hidePassword ? 'إظهار كلمة السر' : 'إخفاء كلمة السر',
                      icon: Icon(
                        _hidePassword ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => _hidePassword = !_hidePassword);
                      },
                    ),
                  ),
                  validator: Validators.password,
                  onFieldSubmitted: (String value) => _login(),
                ),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('دخول'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go(AppRoutes.signup),
                  child: const Text('معندكش حساب؟ اعمل حساب جديد'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
