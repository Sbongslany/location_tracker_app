
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/locations/presentation/bloc/location_bloc.dart';
import 'features/locations/presentation/pages/location_page.dart';
import 'features/splash_page.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const LocationPage(),
        ),
      ],
      redirect: (context, state) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.tokenKey);
        final bool isAuthenticated = token != null && token.isNotEmpty; // Check for non-empty token

        final String location = state.uri.toString();
        final bool isGoingToLogin = location == '/login';
        final bool isGoingToRegister = location == '/register';
        final bool isGoingToSplash = location == '/splash';

        // If on splash screen, let the SplashPage handle navigation after its animation
        if (isGoingToSplash) {
          return null; // Don't redirect from GoRouter here
        }

        // If not authenticated and trying to access protected routes, redirect to login
        if (!isAuthenticated && !(isGoingToLogin || isGoingToRegister)) {
          return '/login';
        }

        // If authenticated and trying to access login/register, redirect to home
        if (isAuthenticated && (isGoingToLogin || isGoingToRegister)) {
          return '/home';
        }

        // Otherwise, no redirect needed
        return null;
      },

      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Page not found: ${state.uri}')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => GetIt.instance<AuthBloc>(),
        ),
        BlocProvider<LocationBloc>(
          create: (context) => GetIt.instance<LocationBloc>(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: _router,
        theme: ThemeData(
          // Use Material 3 features
          useMaterial3: true,

          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
            primary: AppColors.primary,
            onPrimary: AppColors.white,
            primaryContainer: AppColors.secondary,
            onPrimaryContainer: AppColors.white,
            secondary: AppColors.accent,
            onSecondary: AppColors.textPrimary,
            tertiary: AppColors.secondary,
            onTertiary: AppColors.white,
            error: AppColors.error,
            onError: AppColors.white,
            background: AppColors.background,
            onBackground: AppColors.textPrimary,
            surface: AppColors.white,
            onSurface: AppColors.textPrimary,
            surfaceVariant: AppColors.background,
            onSurfaceVariant: AppColors.textSecondary,
            outline: AppColors.textSecondary.withOpacity(0.5),
            shadow: Colors.black.withOpacity(0.2),
          ),

          // AppBar Theme
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            elevation: 4,
            titleTextStyle: TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            iconTheme: IconThemeData(color: AppColors.white),
          ),

          // Button Themes (Filled, Outlined, Text)
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              textStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              elevation: 2,
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary, width: 2),
              textStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          // Input Decoration Theme (for text fields)
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.3), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.7)),
            labelStyle: TextStyle(color: AppColors.textPrimary),
            errorStyle: TextStyle(color: AppColors.error, fontSize: 12),
          ),

          // Text Themes
          textTheme: TextTheme(
            displayLarge: TextStyle(fontSize: 57, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            displayMedium: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            displaySmall: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
            bodyLarge: TextStyle(fontSize: 16, color: AppColors.textPrimary),
            bodyMedium: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            bodySmall: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
            labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
          ),

        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}