import 'package:flutter/material.dart';
import 'package:flutter_application_1/Artists/artist_home.dart';
import 'package:flutter_application_1/Artists/contact_us.dart';
import 'package:flutter_application_1/Artists/manage_profile.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';

void showArtistMenu(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        'Artist Menu',
        style: Theme.of(context).textTheme.headlineMedium,
        textAlign: TextAlign.center,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _artistHomeButton(context, dialogContext),
            _artistPageButton(
              context,
              dialogContext,
              'Manage Profile',
              const ProfileManagementPage(),
            ),
            _artistPageButton(
              context,
              dialogContext,
              'Contact Us',
              const ContactPage(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            returnToMainMenu(context);
          },
          child: const Text('Back to Menu'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Widget _artistHomeButton(
  BuildContext context,
  BuildContext dialogContext,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: FilledButton(
      onPressed: () async {
        Navigator.pop(dialogContext);
        try {
          final isAdmin = await AuthScope.of(context).isAdmin();
          if (!context.mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ArtistPage(adminEntry: isAdmin),
            ),
          );
        } catch (error) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(authErrorMessage(error))),
            );
          }
        }
      },
      child: const Text('Artist Home'),
    ),
  );
}

Widget _artistPageButton(
  BuildContext context,
  BuildContext dialogContext,
  String label,
  Widget page,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: FilledButton(
      onPressed: () {
        Navigator.pop(dialogContext);
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
      },
      child: Text(label),
    ),
  );
}

Future<void> returnToMainMenu(BuildContext context) async {
  final auth = AuthScope.of(context);
  try {
    if (!await auth.isAdmin()) await auth.logOut();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(error))),
      );
    }
  }
}
