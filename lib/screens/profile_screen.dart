import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/account.dart';
import '../models/media_item.dart';
import '../models/profile.dart';
import '../providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/profile_provider.dart';
import '../utils/validators.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _ageController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final Profile profile = ref.read(profileProvider);
    final Account? account = ref.read(authProvider).currentAccount;

    // First time for this account: start with the name and email it signed up with.
    _nameController = TextEditingController(
      text: profile.name.isEmpty ? (account?.name ?? '') : profile.name,
    );
    _emailController = TextEditingController(
      text: profile.email.isEmpty ? (account?.email ?? '') : profile.email,
    );
    _ageController = TextEditingController(
      text: profile.age == 0 ? '' : '${profile.age}',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _saving = true);

    final Profile profile = Profile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      age: int.parse(_ageController.text.trim()),
    );
    await ref.read(profileProvider.notifier).save(profile);

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ بياناتك على الجهاز')),
    );
  }

  Future<void> _logout() async {
    // We only end the session. The account and its data stay on the device.
    await ref.read(authProvider.notifier).signOut();
    // The router guard takes us to the login screen.
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<MediaItem> favorites = ref.watch(favoritesProvider);
    final Account? account = ref.watch(
      authProvider.select((AuthState state) => state.currentAccount),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                  child: Text(
                    account == null || account.name.isEmpty
                        ? '?'
                        : account.name.substring(0, 1),
                  ),
                ),
                title: Text(account?.name ?? 'مفيش حساب'),
                subtitle: Text(account?.email ?? ''),
                trailing: IconButton(
                  tooltip: 'تسجيل الخروج',
                  icon: const Icon(Icons.logout),
                  onPressed: _logout,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('بياناتك', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'البيانات دي بتتحفظ على جهازك وتفضل موجودة بعد ما تقفل التطبيق.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      hintText: 'اكتب اسمك',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 14),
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
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: const InputDecoration(
                      labelText: 'السن',
                      hintText: 'مثال: 21',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                    validator: Validators.age,
                    onFieldSubmitted: (String value) => _save(),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('حفظ'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.favorite),
                title: const Text('عدد المفضلة'),
                trailing: Text('${favorites.length}'),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
            const SizedBox(height: 8),
            Text(
              'تسجيل الخروج بيقفل الجلسة بس، حسابك ومفضلتك بيفضلوا على الجهاز.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
