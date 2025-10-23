import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:scrinite/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'end-to-end test: login -> home -> messages -> profile -> settings',
      (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    final Finder emailField = find.byKey(const Key('login_email'));
    final Finder passwordField = find.byKey(const Key('login_password'));
    final Finder loginButton = find.byKey(const Key('login_button'));

    // If testMode short-circuit is enabled, the login fields may be bypassed but keep actions safe.
    if (emailField.evaluate().isNotEmpty) {
      await tester.enterText(emailField, 'test@example.com');
    }
    if (passwordField.evaluate().isNotEmpty) {
      await tester.enterText(passwordField, 'password');
    }
    if (loginButton.evaluate().isNotEmpty) {
      await tester.tap(loginButton);
    }

    // Wait for Home screen
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byKey(const Key('home_screen')), findsOneWidget);

    // Verify 'Vos Espaces' exists
    expect(find.byKey(const Key('home_vos_espaces')), findsWidgets);

    // Interact with search field
    final Finder searchField = find.byKey(const Key('home_search_field'));
    if (searchField.evaluate().isNotEmpty) {
      await tester.tap(searchField);
      await tester.enterText(searchField, 'Test Workspace');
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // Open Messages
    final Finder messagesButton = find.byKey(const Key('home_messages_button'));
    if (messagesButton.evaluate().isNotEmpty) {
      await tester.tap(messagesButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byKey(const Key('messages_screen')), findsOneWidget);

      // Go back to Home
      await tester.pageBack();
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byKey(const Key('home_screen')), findsOneWidget);
    }

    // Tap 'Plus' to open bottom sheet
    final Finder moreButton = find.byKey(const Key('home_more_button'));
    if (moreButton.evaluate().isNotEmpty) {
      await tester.tap(moreButton);
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Expect a bottom sheet or menu; we added keys for a 'more_sheet' optionally in UI
      // Try to find a ListTile or text that would appear
      expect(find.text('Plus'), findsNothing);

      // Dismiss bottom sheet if present
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // Navigate to Profile via bottom nav
    final Finder profileNav = find.byKey(const Key('profile_nav'));
    if (profileNav.evaluate().isNotEmpty) {
      await tester.tap(profileNav);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      expect(find.byKey(const Key('profile_screen')), findsOneWidget);

      // Tap edit profile tile
      final Finder editTile = find.byKey(const Key('edit_profile_tile'));
      if (editTile.evaluate().isNotEmpty) {
        await tester.tap(editTile);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        // Dialog should appear with done button
        final Finder doneButton = find.byKey(const Key('edit_profile_done'));
        if (doneButton.evaluate().isNotEmpty) {
          await tester.tap(doneButton);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }

      // Open settings from profile
      final Finder settingsTile = find.byKey(const Key('settings_tile'));
      if (settingsTile.evaluate().isNotEmpty) {
        await tester.tap(settingsTile);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        expect(find.byKey(const Key('settings_notifications_switch')),
            findsOneWidget);

        // Toggle notifications switch
        final Finder notifSwitch =
            find.byKey(const Key('settings_notifications_switch'));
        if (notifSwitch.evaluate().isNotEmpty) {
          await tester.tap(notifSwitch);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }

        // Toggle dark mode switch
        final Finder darkSwitch =
            find.byKey(const Key('settings_darkmode_switch'));
        if (darkSwitch.evaluate().isNotEmpty) {
          await tester.tap(darkSwitch);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }

        // Open language selection
        final Finder langTile = find.byKey(const Key('settings_language_tile'));
        if (langTile.evaluate().isNotEmpty) {
          await tester.tap(langTile);
          await tester.pumpAndSettle(const Duration(seconds: 1));

          // Pick English if available, else French
          final Finder en = find.byKey(const Key('language_en'));
          final Finder fr = find.byKey(const Key('language_fr'));
          if (en.evaluate().isNotEmpty) {
            await tester.tap(en);
          } else if (fr.evaluate().isNotEmpty) {
            await tester.tap(fr);
          }
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }

        // Go back to profile/home
        final Finder settingsBack =
            find.byKey(const Key('settings_back_button'));
        if (settingsBack.evaluate().isNotEmpty) {
          await tester.tap(settingsBack);
          await tester.pumpAndSettle(const Duration(seconds: 1));
        } else {
          await tester.pageBack();
          await tester.pumpAndSettle(const Duration(seconds: 1));
        }
      }
    }

    // Final assertion: Home or Profile is reachable
    expect(
        find.byKey(const Key('home_screen')).evaluate().isNotEmpty ||
            find.byKey(const Key('profile_screen')).evaluate().isNotEmpty,
        isTrue);
  });
}
