import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:nmc_panel/features/authentication/controllers/auth_controller.dart';
import 'package:nmc_panel/data/repositories/booking_repository.dart';
import 'package:nmc_panel/data/repositories/lookup_repository.dart';
import 'package:nmc_panel/data/repositories/slot_repository.dart';
import 'package:nmc_panel/firebase_options.dart';
import 'package:nmc_panel/routes/app_router.dart';
import 'package:nmc_panel/util/theme/theme.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final auth = AuthController();
  await auth.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: auth),
        Provider<LookupRepository>(create: (_) => LookupRepository()),
        Provider<BookingRepository>(create: (_) => BookingRepository()),
        Provider<SlotRepository>(create: (_) => SlotRepository()),
      ],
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
      theme: TAppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}