import 'package:flutter/material.dart';
import 'screens/splash/splash_screen.dart';
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'services/background_location_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeProvider.init();
  BackgroundLocationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeProvider.themeMode,
      builder: (context, mode, _) {
        return ValueListenableBuilder<Color>(
          valueListenable: ThemeProvider.accentColor,
          builder: (context, accent, __) {
            return ValueListenableBuilder<double>(
              valueListenable: ThemeProvider.fontScale,
              builder: (context, scale, ___) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: 'Sultan Electronics POS',
                  theme: AppTheme.lightTheme(accent),
                  darkTheme: AppTheme.darkTheme(accent),
                  themeMode: mode,
                  builder: (context, child) {
                    final mq = MediaQuery.of(context);
                    return MediaQuery(
                      data: mq.copyWith(
                        textScaler: TextScaler.linear(scale),
                      ),
                      child: child!,
                    );
                  },
                  home: const SplashScreen(),
                );
              },
            );
          },
        );
      },
    );
  }
}