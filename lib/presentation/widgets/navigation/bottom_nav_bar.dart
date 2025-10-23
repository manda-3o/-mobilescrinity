import 'package:flutter/material.dart';
import 'package:scrinite/presentation/widgets/common/accessible_icon_button.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            AccessibleIconButton(
              keyWidget: const Key('bottom_nav_home'),
              semanticLabel: 'Accueil',
              icon: const Icon(Icons.home),
              onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
            ),
            AccessibleIconButton(
              keyWidget: const Key('bottom_nav_workspaces'),
              semanticLabel: 'Espaces',
              icon: const Icon(Icons.workspaces),
              onPressed: () => Navigator.pushNamed(context, '/workspace-list'),
            ),
            AccessibleIconButton(
              keyWidget: const Key('profile_nav'),
              semanticLabel: 'Profil',
              icon: const Icon(Icons.person),
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/profile'),
            ),
          ],
        ),
      ),
    );
  }
}
