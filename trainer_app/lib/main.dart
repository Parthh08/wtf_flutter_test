import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared/shared.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Hive.initFlutter();
  await Hive.openBox('cache');
  runApp(
    const ProviderScope(
      child: MaterialApp(debugShowCheckedModeBanner: false, home: TrainerApp()),
    ),
  );
}

class TrainerApp extends ConsumerStatefulWidget {
  const TrainerApp({Key? key}) : super(key: key);

  @override
  ConsumerState<TrainerApp> createState() => _TrainerAppState();
}

class _TrainerAppState extends ConsumerState<TrainerApp> {
  @override
  void initState() {
    super.initState();
    ref.read(webSocketServiceProvider).connect();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return DevPanel(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Trainer App',
        theme: ThemeData(
          primaryColor: const Color(0xFFE50914),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE50914)),
          useMaterial3: true,
        ),
        routerConfig: router,
      ),
    );
  }
}
