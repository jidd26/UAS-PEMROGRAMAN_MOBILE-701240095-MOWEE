import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'providers/bahan_provider.dart';
import 'providers/menu_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, BahanProvider>(
          create: (_) => BahanProvider(),
          
          update: (_, auth, prev) =>
              (prev ?? BahanProvider())..bind(auth.user?.uid),
        ),
                ChangeNotifierProxyProvider<AuthProvider, MenuProvider>(
          create: (_) => MenuProvider(),
          update: (_, auth, prev) =>
              (prev ?? MenuProvider())..bind(auth.user?.uid),
        ),
      ],
      child: const MoweeApp(),
    ),
  );
}

class MoweeApp extends StatelessWidget {
  const MoweeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mowee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SplashScreen(),
    );
  }
}