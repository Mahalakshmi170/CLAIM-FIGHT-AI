import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/shared/data/mock_repository.dart';
import 'l10n/app_localizations.dart';

class ClaimFightAiApp extends ConsumerWidget {
  const ClaimFightAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    if (!ref.watch(useMockRepositoriesProvider) &&
        ref.watch(isAuthenticatedProvider)) {
      ref.listen(accountPreferencesProvider, (_, next) {
        final preferences = next.asData?.value;
        if (preferences != null) {
          ref
              .read(localeProvider.notifier)
              .setLocale(Locale(preferences.language));
        }
      });
    }
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CLAIM FIGHT AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(locale: locale),
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ta')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
