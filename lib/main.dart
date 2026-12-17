import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/env.dart';
import 'core/theme/app_colors.dart';
import 'data/auth_repository.dart';
import 'data/plant_repository.dart';
import 'data/settings_storage.dart';
import 'data/storage_repository.dart';
import 'data/user_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/home/home_screen.dart';
import 'features/plants/plant_form_screen.dart';
import 'features/plants/plants_screen.dart';
import 'features/profile/profile_screen.dart';
import 'firebase_options.dart';
import 'state/auth_provider.dart';
import 'state/plants_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SentryFlutter.init((options) {
    options.dsn = sentryDsn;
    options.tracesSampleRate = 1.0;
    options.environment = Env.name;
    options.debug = Env.enableLogging;
  });

  if (Env.enableLogging) debugPrint('Duneward started: env=${Env.name}');

  final user = await authRepository.authStateChanges.first;
  final settings = SettingsStorage(await SharedPreferences.getInstance());
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  final storage = SupabaseStorageRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository, FirestoreUserRepository(), storage),
        ),
        Provider.value(value: settings),
        ChangeNotifierProxyProvider<AuthProvider, PlantsProvider>(
          create: (_) => PlantsProvider(FirestorePlantsRepository(), storage),
          update: (_, auth, plants) => plants!..setUser(auth.user?.uid),
        ),
      ],
      child: DunewardApp(
        initialRoute: user != null ? HomeScreen.routeName : LoginScreen.routeName,
      ),
    ),
  );
}

class DunewardApp extends StatelessWidget {
  const DunewardApp({super.key, this.initialRoute = LoginScreen.routeName});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Env.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: AppColors.pageBg),
      builder: (context, child) => Env.isDev
          ? Banner(
              message: 'DEV',
              location: BannerLocation.topEnd,
              textDirection: TextDirection.ltr,
              layoutDirection: TextDirection.ltr,
              child: child!,
            )
          : child!,
      initialRoute: initialRoute,
      navigatorObservers: [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)],
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        PlantsScreen.routeName: (_) => const PlantsScreen(),
        PlantFormScreen.routeName: (_) => const PlantFormScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
      },
    );
  }
}
