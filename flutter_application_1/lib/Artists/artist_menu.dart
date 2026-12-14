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
            _artistMenuButton(
              context,
              'Back to Menu',
              Scheme.secondary,
              Icons.arrow_back,
              () {
                Navigator.pop(dialogContext);
                returnToMainMenu(context);
              },
            ),
            _artistMenuButton(
              context,
              'Sign Out',
              Scheme.primary,
              Icons.logout,
              () => _signOut(context, dialogContext),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Widget _artistHomeButton(BuildContext context, BuildContext dialogContext) {
  return _artistMenuButton(
    context,
    'Artist Home',
    Scheme.primary,
    Icons.home,
    () async {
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
  return _artistMenuButton(context, label, colorScheme, icon, () {
    Navigator.pop(dialogContext);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  });
}

Widget _artistMenuButton(
  BuildContext context,
  String label,
  Scheme colorScheme,
  IconData icon,
  VoidCallback onPressed,
) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: ElevatedButton(
      style: artistButtonStyle(context, colorScheme),
      onPressed: onPressed,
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

void returnToMainMenu(BuildContext context) {
  Navigator.of(context).popUntil((route) => route.isFirst);
}

Future<void> _signOut(BuildContext context, BuildContext dialogContext) async {
  Navigator.pop(dialogContext);
  try {
    await AuthScope.of(context).logOut();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    }
  }
}
