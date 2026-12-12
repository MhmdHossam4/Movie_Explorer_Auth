import 'package:flutter/material.dart';

// Shown when lib/core/api_config.dart still has no TMDB key.
class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Image.asset('assets/images/logo.png', width: 96, height: 96),
              ),
              const SizedBox(height: 20),
              Text('خطوة واحدة قبل التشغيل', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                'التطبيق محتاج مفتاح TMDB عشان يجيب الأفلام والمسلسلات.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              const _Step(
                number: '١',
                text: 'افتح themoviedb.org واعمل حساب مجاني.',
              ),
              const _Step(
                number: '٢',
                text: 'من Settings ثم API خد الـ API Key (v3 auth).',
              ),
              const _Step(
                number: '٣',
                text: 'افتح ملف lib/core/api_config.dart وحط المفتاح في tmdbApiKey.',
              ),
              const _Step(
                number: '٤',
                text: 'اعمل hot restart للتطبيق.',
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.info_outline, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'متحطش المفتاح في مستودع GitHub لو المستودع عام.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 14,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.2),
            child: Text(number, style: theme.textTheme.labelLarge),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
