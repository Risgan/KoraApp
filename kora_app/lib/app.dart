import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/kora_theme.dart';
import 'presentation/providers/kora_provider.dart';
import 'presentation/screens/splash_screen.dart';

class KoraApp extends StatefulWidget {
  const KoraApp({super.key});

  @override
  State<KoraApp> createState() => _KoraAppState();
}

class _KoraAppState extends State<KoraApp> {
  SplashBootstrapResult? _bootstrap;

  @override
  Widget build(BuildContext context) {
    final bootstrap = _bootstrap;
    if (bootstrap == null) {
      return MaterialApp(
        title: 'Kora',
        debugShowCheckedModeBanner: false,
        theme: KoraTheme.light,
        darkTheme: KoraTheme.dark,
        themeMode: ThemeMode.system,
        locale: const Locale('es', 'CO'),
        supportedLocales: const [
          Locale('es', 'CO'),
          Locale('es'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: SplashScreen(
          onReady: (result) {
            setState(() => _bootstrap = result);
          },
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => KoraProvider(
        repository: bootstrap.repository,
        preferences: bootstrap.preferences,
      ),
      child: Consumer<KoraProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Kora',
            debugShowCheckedModeBanner: false,
            theme: KoraTheme.light,
            darkTheme: KoraTheme.dark,
            themeMode: provider.themeMode,
            locale: const Locale('es', 'CO'),
            supportedLocales: const [
              Locale('es', 'CO'),
              Locale('es'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const KoraRootGate(),
          );
        },
      ),
    );
  }
}
