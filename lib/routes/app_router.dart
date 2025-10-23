import 'package:flutter/material.dart';
import 'package:scrinite/presentation/screens/auth/login_screen.dart';
import 'package:scrinite/presentation/screens/auth/register_screen.dart';
import 'package:scrinite/presentation/screens/home/home_screen.dart';
import 'package:scrinite/presentation/screens/workspace/workspace_detail_screen.dart';
import 'package:scrinite/presentation/screens/project/project_kanban_screen.dart';
import 'package:scrinite/presentation/screens/project/create_project_screen.dart';
import 'package:scrinite/presentation/screens/task/task_detail_screen.dart';
import 'package:scrinite/presentation/screens/notifications/notifications_screen.dart';
import 'package:scrinite/presentation/screens/profile/profile_screen.dart';
import 'package:scrinite/presentation/screens/profile/settings_screen.dart';
import 'package:scrinite/presentation/screens/create/create_work_screen.dart';
import 'package:scrinite/presentation/screens/create/create_member_screen.dart';
import 'package:scrinite/presentation/screens/create/create_task_screen.dart';
import 'package:scrinite/presentation/screens/create/create_card_screen.dart';
import 'package:scrinite/presentation/screens/create/create_list_screen.dart';
import 'package:scrinite/presentation/screens/create/create_board_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/notifications':
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case '/messages':
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            key: const Key('messages_screen'),
            appBar: AppBar(title: const Text('Messages')),
            body: const Center(child: Text('Messages')),
          ),
        );
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/workspace-detail':
        final workspaceId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => WorkspaceDetailScreen(workspaceId: workspaceId),
        );
      case '/project-kanban':
        final projectId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ProjectKanbanScreen(projectId: projectId),
        );
      case '/create-project':
        final workspaceId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CreateProjectScreen(workspaceId: workspaceId),
        );
      case '/task-detail':
        final taskId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => TaskDetailScreen(taskId: taskId),
        );
      case '/create-work':
        return MaterialPageRoute(
          builder: (_) => const CreateWorkScreen(),
        );
      case '/create-member':
        return MaterialPageRoute(
          builder: (_) => const CreateMemberScreen(),
        );
      case '/create-task':
        return MaterialPageRoute(
          builder: (_) => const CreateTaskScreen(),
        );
      case '/create-card':
        return MaterialPageRoute(
          builder: (_) => const CreateCardScreen(),
        );
      case '/create-list':
        return MaterialPageRoute(
          builder: (_) => const CreateListScreen(),
        );
      case '/create-board':
        return MaterialPageRoute(
          builder: (_) => const CreateBoardScreen(),
        );
      case '/espace':
        return MaterialPageRoute(
            builder: (_) =>
                const HomeScreen()); // ou WorkspaceScreen si présent
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route non trouvée'))),
        );
    }
  }
}
