import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/firebase_options.dart';
import 'package:nmc_panel/routes/app_router.dart';
import 'package:nmc_panel/util/theme/panel_theme.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // clean URLs, needed for /set-password?oobCode=...
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final auth = AuthController();
  await auth.init(); // resolves a restored session before the first frame

  runApp(
    ChangeNotifierProvider.value(
      value: auth,
      child: PanelApp(auth: auth),
    ),
  );
}

class PanelApp extends StatefulWidget {
  const PanelApp({super.key, required this.auth});

  final AuthController auth;

  @override
  State<PanelApp> createState() => _PanelAppState();
}

class _PanelAppState extends State<PanelApp> {
  late final GoRouter _router = buildRouter(widget.auth);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NMC Staff Portal',
      debugShowCheckedModeBanner: false,
      theme: TPanelTheme.light,
      routerConfig: _router,
    );
  }
}