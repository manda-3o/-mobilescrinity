import 'package:flutter/material.dart';
import 'package:scrinite/core/config/theme_config.dart';
import 'package:scrinite/routes/app_router.dart';
import 'package:provider/provider.dart';
import 'package:scrinite/presentation/providers/auth_provider.dart';
import 'package:scrinite/data/repositories/auth_repository.dart';
import 'package:scrinite/data/datasources/remote/auth_remote_datasource.dart';
import 'package:scrinite/core/network/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:scrinite/domain/usecases/auth/login_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_google_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_facebook_usecase.dart';
import 'package:scrinite/domain/usecases/auth/login_with_github_usecase.dart';
import 'package:scrinite/presentation/providers/workspace_provider.dart';
import 'package:scrinite/data/datasources/remote/workspace_remote_datasource.dart';
import 'package:scrinite/data/repositories/workspace_repository.dart';
import 'package:scrinite/domain/usecases/workspace/get_workspaces_usecase.dart';
import 'package:scrinite/data/datasources/remote/notification_remote_datasource.dart';
import 'package:scrinite/data/repositories/notification_repository.dart';
import 'package:scrinite/domain/usecases/notification/get_notifications_usecase.dart';
import 'package:scrinite/presentation/providers/notification_provider.dart';
import 'package:scrinite/presentation/providers/theme_provider.dart';
import 'package:scrinite/presentation/providers/member_provider.dart';
import 'package:scrinite/presentation/providers/task_provider.dart';
import 'package:scrinite/domain/usecases/task/get_tasks_usecase.dart';

// Add a global navigator key so non-widget code (AuthProvider) can navigate in testMode.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (context) => DioClient(Dio())),
        Provider(
          create: (context) => AuthRemoteDataSource(context.read<DioClient>()),
        ),
        // Workspace providers so Home can access WorkspaceProvider
        Provider(
          create: (context) =>
              WorkspaceRemoteDataSource(context.read<DioClient>()),
        ),
        Provider(
          create: (context) =>
              WorkspaceRepository(context.read<WorkspaceRemoteDataSource>()),
        ),
        Provider(
          create: (context) =>
              GetWorkspacesUseCase(context.read<WorkspaceRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              WorkspaceProvider(context.read<GetWorkspacesUseCase>()),
        ),
        // Notification providers (remote, repo, usecase, provider)
        Provider(
          create: (context) =>
              NotificationRemoteDataSource(context.read<DioClient>()),
        ),
        Provider(
          create: (context) => NotificationRepository(
              context.read<NotificationRemoteDataSource>()),
        ),
        Provider(
          create: (context) =>
              GetNotificationsUseCase(context.read<NotificationRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              NotificationProvider(context.read<GetNotificationsUseCase>()),
        ),
        Provider(
          create: (context) =>
              AuthRepository(context.read<AuthRemoteDataSource>()),
        ),
        Provider(
          create: (context) => LoginUseCase(context.read<AuthRepository>()),
        ),
        Provider(
          create: (context) =>
              LoginWithGoogleUseCase(context.read<AuthRepository>()),
        ),
        Provider(
          create: (context) =>
              LoginWithFacebookUseCase(context.read<AuthRepository>()),
        ),
        Provider(
          create: (context) =>
              LoginWithGitHubUseCase(context.read<AuthRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(
            loginUseCase: context.read<LoginUseCase>(),
            loginWithGoogleUseCase: context.read<LoginWithGoogleUseCase>(),
            loginWithFacebookUseCase: context.read<LoginWithFacebookUseCase>(),
            loginWithGitHubUseCase: context.read<LoginWithGitHubUseCase>(),
            navigatorKey: appNavigatorKey,
            testMode: const bool.fromEnvironment('INTEGRATION_TEST',
                defaultValue: false),
          ),
        ),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        // Mock ephemeral providers for create flows
        ChangeNotifierProvider(create: (context) => MemberProvider()),
        ChangeNotifierProvider(
          create: (context) => TaskProvider(context.read<GetTasksUseCase>()),
        ),
      ],
      child: Builder(builder: (context) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        return MaterialApp(
          title: 'Scrinité',
          theme: themeProvider.isDark
              ? ThemeConfig.darkTheme
              : ThemeConfig.lightTheme,
          onGenerateRoute: AppRouter.generateRoute,
          initialRoute: '/login',
          navigatorKey: appNavigatorKey, // wire the navigator key
        );
      }),
    );
  }
}
