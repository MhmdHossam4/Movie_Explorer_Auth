import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/onboarding_provider.dart';

// Welcome screen. Finishing it opens the home screen through the router guard.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              const Spacer(),
              Image.asset('assets/images/logo.png', width: 140, height: 140),
              const SizedBox(height: 24),
              Text('Movie Explorer', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(
                'شوف الأفلام والمسلسلات الأكثر شهرة، ابحث عن أي حاجة، '
                'واحفظ اللي يعجبك في المفضلة.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              const _FeatureRow(
                icon: Icons.local_fire_department_outlined,
                text: 'الأكثر شهرة، أفلام ومسلسلات',
              ),
              const _FeatureRow(
                icon: Icons.search,
                text: 'بحث في كل مكتبة TMDB',
              ),
              const _FeatureRow(
                icon: Icons.favorite_border,
                text: 'مفضلة محفوظة على جهازك',
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      ref.read(onboardingDoneProvider.notifier).complete(),
                  child: const Text('يلا نبدأ'),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: <Widget>[
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
