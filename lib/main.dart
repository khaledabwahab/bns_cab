import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/app_providers.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: BNSCabApp()));
}

class BNSCabApp extends StatelessWidget {
  const BNSCabApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF006CFF),
    );
    return MaterialApp(
      title: 'BNS Cab',
      debugShowCheckedModeBanner: false,
      supportedLocales: const [Locale('en', ''), Locale('ar', '')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: const StadiumBorder(),
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ),
      home: Consumer(
        builder: (context, ref, _) {
          // Initialize FCM + local notifications and save token when auth state changes
          ref.listen(firebaseUserProvider, (prev, next) async {
            final token = await ref
                .read(notificationServiceProvider)
                .initAndGetToken();
            if (token != null) {
              await ref.read(authServiceProvider).saveFcmToken(token);
            }
          });
          final authState = ref.watch(firebaseUserProvider);
          return authState.when(
            data: (user) =>
                user == null ? const LoginScreen() : const HomeScreen(),
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
          );
        },
      ),
    );
  }
}
