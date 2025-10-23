import 'package:flutter/material.dart';

class MemberProvider with ChangeNotifier {
  final List<String> _members = [];
  List<String> get members => List.unmodifiable(_members);

  Future<void> createMember(String name) async {
    _members.add(name);
    notifyListeners();
  }
}
