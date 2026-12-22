import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/preferences/profile_preferences.dart';
import '../../data/repositories/firestore_kora_repository.dart';
import '../../data/repositories/kora_repository.dart';
import '../../data/repositories/local_demo_kora_repository.dart';
import '../providers/kora_provider.dart';
import '../widgets/kora_logo.dart';
import 'main_shell_screen.dart';
import 'onboarding_screen.dart';
import 'profile_selector_screen.dart';

class SplashBootstrapResult {
  const SplashBootstrapResult({
    required this.repository,
    required this.preferences,
  });

  final KoraRepository repository;
  final ProfilePreferences preferences;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onReady,
  });

  final ValueChanged<SplashBootstrapResult> onReady;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  String _statusText = 'Cargando preferencias...';
  double _progress = 0.2;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnim = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut),
    );
    _animCtrl.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final stopwatch = Stopwatch()..start();

    await initializeDateFormatting('es_CO');
    final prefs = await SharedPreferences.getInstance();
    final profilePrefs = ProfilePreferences(prefs);

    if (mounted) {
      setState(() {
        _statusText = 'Conectando hogar...';
        _progress = 0.55;
      });
    }

    bool firebaseReady = false;
    try {
      await Firebase.initializeApp();
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      fs.FirebaseFirestore.instance.settings = const fs.Settings(
        persistenceEnabled: true,
        cacheSizeBytes: fs.Settings.CACHE_SIZE_UNLIMITED,
      );
      firebaseReady = true;
    } catch (_) {
      firebaseReady = false;
    }

    if (mounted) {
      setState(() {
        _statusText = 'Preparando tu presupuesto...';
        _progress = 0.85;
      });
    }

    KoraRepository repository;
    if (firebaseReady) {
      try {
        final cloudRepo = FirestoreKoraRepository(fs.FirebaseFirestore.instance);
        await cloudRepo.ensureInitialized();
        repository = cloudRepo;
      } catch (e) {
        debugPrint(
          'Kora: Firestore no disponible ($e). Usando respaldo local temporal.',
        );
        repository = await LocalDemoKoraRepository.create(prefs);
        await repository.ensureInitialized();
      }
    } else {
      repository = await LocalDemoKoraRepository.create(prefs);
      await repository.ensureInitialized();
    }

    // Tiempo mínimo suave (~1.2s) para que la animación del splash no parpadee
    const minDurationMs = 1200;
    final elapsed = stopwatch.elapsedMilliseconds;
    if (elapsed < minDurationMs) {
      await Future.delayed(Duration(milliseconds: minDurationMs - elapsed));
    }

    if (mounted) {
      setState(() => _progress = 1.0);
      await Future.delayed(const Duration(milliseconds: 120));
    }

    if (mounted) {
      widget.onReady(
        SplashBootstrapResult(
          repository: repository,
          preferences: profilePrefs,
        ),
      );
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KoraLogo(size: 100),
                    const SizedBox(height: 22),
                    Text(
                      'Kora',
                      style: tt.displayMedium?.copyWith(
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tu presupuesto del hogar',
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 44),
                    SizedBox(
                      width: 210,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _progress),
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          builder: (_, value, __) => LinearProgressIndicator(
                            value: value,
                            minHeight: 5,
                            color: cs.secondary,
                            backgroundColor: cs.surfaceContainerHighest,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        _statusText,
                        key: ValueKey(_statusText),
                        style: tt.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Enrutador reactivo post-Splash:
/// 1. OnboardingScreen si `!hasSeenOnboarding`
/// 2. ProfileSelectorScreen si `activeMember == null`
/// 3. MainShellScreen si ya tiene perfil guardado
class KoraRootGate extends StatelessWidget {
  const KoraRootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KoraProvider>();

    Widget screen;
    if (!provider.hasSeenOnboarding) {
      screen = const OnboardingScreen(key: ValueKey('onboarding'));
    } else if (provider.activeMember == null) {
      screen = const ProfileSelectorScreen(key: ValueKey('profile_selector'));
    } else {
      screen = const MainShellScreen(key: ValueKey('main_shell'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: screen,
    );
  }
}
