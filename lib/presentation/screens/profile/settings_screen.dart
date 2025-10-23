import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrinite/core/config/ui_constants.dart';
import 'package:scrinite/presentation/providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  String language = 'Français';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        leading: IconButton(
          key: const Key('settings_back_button'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(UIConstants.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: const Key('settings_notifications_switch'),
              title: const Text('Notifications'),
              value: notifications,
              onChanged: (v) => setState(() => notifications = v),
            ),
            // Use ThemeProvider to reflect persisted dark mode.
            SwitchListTile(
              key: const Key('settings_darkmode_switch'),
              title: const Text('Mode sombre'),
              value: context.watch<ThemeProvider>().isDark,
              onChanged: (_) => context.read<ThemeProvider>().toggle(),
            ),
            ListTile(
              key: const Key('settings_language_tile'),
              leading: const Icon(Icons.language),
              title: const Text('Langue'),
              subtitle: Text(language),
              onTap: () async {
                final choice = await showDialog<String>(
                  context: context,
                  builder: (_) => SimpleDialog(
                    title: const Text('Choisir la langue'),
                    children: [
                      SimpleDialogOption(
                        key: const Key('language_fr'),
                        onPressed: () => Navigator.pop(context, 'Français'),
                        child: const Text('Français'),
                      ),
                      SimpleDialogOption(
                        key: const Key('language_en'),
                        onPressed: () => Navigator.pop(context, 'English'),
                        child: const Text('English'),
                      ),
                    ],
                  ),
                );
                if (choice != null) setState(() => language = choice);
              },
            ),
          ],
        ),
      ),
    );
  }
}
