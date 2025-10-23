import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrinite/core/config/ui_constants.dart';
import 'package:scrinite/presentation/providers/notification_provider.dart';
import 'package:scrinite/presentation/widgets/navigation/bottom_nav_bar.dart';
import 'package:scrinite/presentation/widgets/home/workspace_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('home_screen'),
      appBar: AppBar(
        title: const Text('Scrinité'),
        actions: [
          Consumer<NotificationProvider>(builder: (context, np, _) {
            final unread = np.unreadCount;
            return Stack(
              children: [
                Semantics(
                  label: 'Notifications',
                  button: true,
                  child: SizedBox(
                    width: UIConstants.touchTargetSize,
                    height: UIConstants.touchTargetSize,
                    child: IconButton(
                      key: const Key('home_notifications_button'),
                      icon: const Icon(Icons.notifications),
                      onPressed: () =>
                          Navigator.pushNamed(context, '/notifications'),
                    ),
                  ),
                ),
                if (unread > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      key: const Key('notifications_badge'),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints:
                          const BoxConstraints(minWidth: 20, minHeight: 20),
                      child: Center(
                        child: Text(
                          unread > 9 ? '9+' : unread.toString(),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          IconButton(
            key: const Key('home_messages_button'),
            icon: const Icon(Icons.message),
            onPressed: () => Navigator.pushNamed(context, '/messages'),
          ),
          ElevatedButton(
            key: const Key('home_more_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1e3a8a), // Scrinity blue
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: () => _openPlusMenu(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.add, color: Colors.white),
                SizedBox(width: 6),
                Text('Plus', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search field for workspaces
            TextField(
              key: const Key('home_search_field'),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Vos Espaces',
              key: const Key('home_vos_espaces'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Builder(builder: (context) {
              // Debug print to surface in device logs when Home is built
              // ignore: avoid_print
              print('HomeScreen built');
              return const Expanded(child: WorkspaceList());
            }),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/create-workspace'),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openPlusMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text('Créer',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                const Divider(),
                ListTile(
                  key: const Key('plus_create_work'),
                  leading: const Icon(Icons.work),
                  title: const Text('Work'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/create-work');
                  },
                ),
                ListTile(
                  key: const Key('plus_add_member'),
                  leading: const Icon(Icons.person_add),
                  title: const Text('Add member'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/create-member');
                  },
                ),
                ListTile(
                  key: const Key('plus_create_task'),
                  leading: const Icon(Icons.check_box),
                  title: const Text('Task'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/create-task');
                  },
                ),
                ListTile(
                  key: const Key('plus_create_card'),
                  leading: const Icon(Icons.credit_card),
                  title: const Text('Card'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/create-card');
                  },
                ),
                ListTile(
                  key: const Key('plus_create_list'),
                  leading: const Icon(Icons.view_list),
                  title: const Text('List'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/create-list');
                  },
                ),
                ListTile(
                  key: const Key('plus_create_board'),
                  leading: const Icon(Icons.dashboard),
                  title: const Text('Board'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, '/create-board');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
