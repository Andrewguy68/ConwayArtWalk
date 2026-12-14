import 'package:flutter/material.dart';
import 'package:flutter_application_1/Artists/artist_home.dart';
import 'package:flutter_application_1/Artists/contact_us.dart';
import 'package:flutter_application_1/Artists/manage_profile.dart';
import 'package:flutter_application_1/Artists/artist_button_style.dart';
import 'package:flutter_application_1/models/color_scheme.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:flutter_application_1/Admins/artist_requests_page.dart';

void showArtistMenu(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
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
              Scheme.secondary,
              Icons.manage_accounts,
            ),
            _artistPageButton(
              context,
              dialogContext,
              'Contact Us',
              const ContactPage(),
              Scheme.tertiary,
              Icons.contact_support,
            ),
            
            // admins only
            FutureBuilder<bool>(
              future: AuthScope.of(context).isAdmin(),
              builder: (context, snapshot) {
                if (snapshot.data != true) return const SizedBox.shrink();
                return _artistPageButton(
                  context,
                  dialogContext,
                  'Artist Requests',
                  const ArtistRequestsPage(),
                  Scheme.primary,
                  Icons.how_to_reg,
                );
              },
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

Widget _artistHomeButton(BuildContext context, BuildContext dialogContext) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: ElevatedButton(
      style: artistButtonStyle(context, Scheme.primary),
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
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
          }
        }
      },
      child: Row(
        spacing: 10,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.home),
          Text('Artist Home', style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    ),
  );
}

Widget _artistPageButton(
  BuildContext context,
  BuildContext dialogContext,
  String label,
  Widget page,
  Scheme colorScheme,
  IconData icon,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: ElevatedButton(
      style: artistButtonStyle(context, colorScheme),
      onPressed: () {
        Navigator.pop(dialogContext);
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
      },
      child: Row(
        spacing: 10,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    }
  }
}
