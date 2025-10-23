import 'package:flutter/material.dart';

class MemberItem extends StatelessWidget {
  final String name;
  final String email;
  final String role;

  const MemberItem({
    super.key,
    required this.name,
    required this.email,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        child: Icon(Icons.person),
      ),
      title: Text(name),
      subtitle: Text(email),
      trailing: Text(role),
    );
  }
}
