import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  await Hive.openBox('cache');
  runApp(
    const ProviderScope(
      child: MaterialApp(debugShowCheckedModeBanner: false, home: GuruApp()),
    ),
  );
}

class GuruApp extends ConsumerStatefulWidget {
  const GuruApp({Key? key}) : super(key: key);

  @override
  ConsumerState<GuruApp> createState() => _GuruAppState();
}

class _GuruAppState extends ConsumerState<GuruApp> {
  @override
  void initState() {
    super.initState();
    // Connect to WebSocket server on startup
    ref.read(webSocketServiceProvider).connect();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return DevPanel(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Guru App',
        theme: ThemeData(
          primaryColor: const Color(0xFF1769E0),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769E0)),
          useMaterial3: true,
        ),
        routerConfig: router,
      ),
    );
  }
}
