import 'package:flutter/material.dart';

class Helpers {
  static void showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static void navigateTo(
    BuildContext context,
    String routeName, {
    dynamic arguments,
  }) {
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }
}
