import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:overmaps/core/services/error_service.dart';
import 'package:overmaps/core/services/preferences_service.dart';
import 'package:overmaps/core/theme/app_theme.dart';
import 'package:overmaps/core/theme/theme_service.dart';
import 'package:overmaps/core/utils/snack_bar.dart';
import 'package:overmaps/features/map_overlay/models/stacked_maps_model.dart';
import 'package:overmaps/features/map_overlay/screens/home_screen.dart';
import 'package:overmaps/firebase_options.dart';
import 'package:overmaps/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError catch (e) {
    debugPrint('Firebase not configured for this platform: $e');
  }

  final bool supportsCrashlytics = !kIsWeb &&
      Firebase.apps.isNotEmpty &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (supportsCrashlytics) {
    FlutterError.onError = (errorDetails) {
      if (ErrorService.isNetworkError(errorDetails.exception)) {
        ErrorService.log(
          errorDetails.exception,
          stackTrace: errorDetails.stack,
        );
        return;
      }
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      if (ErrorService.isNetworkError(error)) {
        ErrorService.log(error, stackTrace: stack);
        return true;
      }
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode);
  }

  await PreferencesService().init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeService _themeService = ThemeService();

  @override
  void initState() {
    super.initState();
    _themeService.init();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeService>.value(value: _themeService),
        ChangeNotifierProvider(create: (_) => StackedMapsModel()..init()),
      ],
      child: Consumer<ThemeService>(
        builder: (context, themeService, _) {
          final darkTheme = AppTheme.buildDarkTheme(themeService);
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: scaffoldMessengerKey,
            themeMode: ThemeMode.dark,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('es'),
              Locale('en'),
              Locale('ca'),
            ],
            theme: darkTheme,
            darkTheme: darkTheme,
            title: 'Overmaps',
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
