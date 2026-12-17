import 'package:material_ui/material_ui.dart';

import 'core/localization/app_language.dart';
import 'core/theme/app_theme.dart';
import 'domain/models/patient_account.dart';
import 'presentation/screens/auth_screen.dart';
import 'presentation/screens/home_shell_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'services/storage/local_account_store.dart';

class PhysioAssistantApp extends StatefulWidget {
  const PhysioAssistantApp({
    super.key,
    this.store,
  });

  final LocalAccountStore? store;

  @override
  State<PhysioAssistantApp> createState() => _PhysioAssistantAppState();
}

class _PhysioAssistantAppState extends State<PhysioAssistantApp> {
  late final LocalAccountStore _store;
  PatientAccount? _account;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? LocalAccountStore();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _store.initialize();
    if (!mounted) return;
    setState(() {
      _account = _store.currentAccount;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeLanguage = _account?.preferredLanguage ?? AppLanguage.english;
    final isUrdu = activeLanguage == AppLanguage.urdu;

    Widget home;
    if (_loading) {
      home = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (_account == null) {
      home = AuthScreen(
        store: _store,
        onAuthenticated: (acc) => setState(() => _account = acc),
      );
    } else if (!_account!.isProfileComplete) {
      home = OnboardingScreen(
        store: _store,
        account: _account!,
        onProfileCreated: (acc) => setState(() => _account = acc),
      );
    } else {
      home = HomeShellScreen(
        store: _store,
        account: _account!,
        onAccountUpdated: (acc) => setState(() => _account = acc),
        onLoggedOut: () => setState(() => _account = null),
      );
    }

    return MaterialApp(
      title: 'AI Physiotherapy Assistant',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightFor(activeLanguage),
      builder: (context, child) => Directionality(
        textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    );
  }
}
