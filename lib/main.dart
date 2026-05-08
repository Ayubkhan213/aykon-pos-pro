import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/app_export.dart';
import 'core/navigation/app_router.dart';
import 'core/di/app_providers.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'core/common/widgets/app_loading_screen.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/business_profile/presentation/bloc/business_profile_bloc.dart';
import 'features/business_profile/presentation/bloc/business_profile_event.dart';
import 'features/business_profile/presentation/bloc/business_profile_state.dart';
import 'features/business_profile/presentation/pages/business_profile_page.dart';
import 'features/pos/presentation/pages/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init(); // From service_locator.dart
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: MaterialApp(
        title: 'POS Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        initialRoute: AppRoutes.initial,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is Authenticated) {
          context.read<BusinessProfileBloc>().add(LoadBusinessProfile(authState.user.id));
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          // Only show root loader for core auth checks
          if (authState is AuthInitial || authState is AuthLoading) {
            return const AppLoadingScreen();
          }

          if (authState is Authenticated) {
            return BlocBuilder<BusinessProfileBloc, BusinessProfileState>(
              builder: (context, businessState) {
                // If business profile is loading for the first time
                if (businessState is BusinessProfileInitial || businessState is BusinessProfileLoading) {
                  return const AppLoadingScreen();
                }

                if (businessState is BusinessProfileLoaded) {
                  if (businessState.profile != null) {
                    return MainScreen(user: authState.user);
                  }
                  return BusinessProfilePage(user: authState.user);
                }
                
                return BusinessProfilePage(user: authState.user);
              },
            );
          }

          return const LoginPage();
        },
      ),
    );
  }
}
