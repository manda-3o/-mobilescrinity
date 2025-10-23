import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _pseudo;
  File? _avatarFile;
  late final TextEditingController _pseudoController;

  @override
  void initState() {
    super.initState();
    _pseudoController = TextEditingController(text: _pseudo ?? '');
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final picker = ImagePicker();
      final XFile? file =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (file == null) return;
      setState(() => _avatarFile = File(file.path));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avatar mis à jour (mock)')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'ouvrir la galerie : $e')));
    }
  }

  void _saveProfile() {
    setState(() => _pseudo = _pseudoController.text.trim());
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profil modifié (mock)')));
  }

  void _switchUser() {
    // mock switch user: navigate to login
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      key: const Key('profile_screen'),
      appBar: AppBar(
        leading: IconButton(
          key: const Key('profile_back_button'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Retour',
        ),
        title: const Text('Profil'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              key: const Key('profile_avatar'),
              onTap: _pickAvatar,
              child: CircleAvatar(
                radius: 48,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.08),
                backgroundImage: _avatarFile != null
                    ? FileImage(_avatarFile!) as ImageProvider
                    : const AssetImage('assets/avatar_placeholder.png'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('profile_pseudo'),
              controller: _pseudoController,
              decoration: const InputDecoration(
                labelText: 'Pseudo',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('profile_save'),
                    onPressed: _saveProfile,
                    child: const Text('Modifier le profil'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  key: const Key('profile_switch_user'),
                  onPressed: _switchUser,
                  child: const Text('Changer d’utilisateur'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ListTile(
              key: const Key('settings_tile'),
              leading: const Icon(Icons.settings),
              title: const Text('Paramètres'),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
            const Divider(),
            ListTile(
              key: const Key('profile_gallery_access'),
              leading: const Icon(Icons.photo_library),
              title: const Text('Accéder à la galerie'),
              onTap: _pickAvatar,
            ),
            const SizedBox(height: 16),
            ListTile(
              key: const Key('profile_account_management'),
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Gérer le compte'),
              subtitle: const Text('Email, mot de passe, avatar, préférences'),
              onTap: () => Navigator.pushNamed(context, '/account'),
            ),
            const SizedBox(height: 12),
            ListTile(
              key: const Key('profile_activity_history'),
              leading: const Icon(Icons.history),
              title: const Text('Historique d’activités'),
              onTap: () => Navigator.pushNamed(context, '/activity'),
            ),
          ],
        ),
      ),
    );
  }
}
