import 'package:flutter/material.dart';
import 'package:flutter_application_1/Artists/artist_menu.dart';
import 'package:flutter_application_1/Artists/manage_profile.dart';
import 'package:flutter_application_1/Artists/contact_us.dart';
import 'package:flutter_application_1/Artists/artist_button_style.dart';
import 'package:flutter_application_1/models/color_scheme.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:flutter_application_1/pages/Main_menu.dart';

class ArtistPage extends StatefulWidget {
  const ArtistPage({super.key, this.adminEntry = false});

  final bool adminEntry;

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  late Future<AuthRole?> _roleFuture;
  String? _accessError;
  bool _signOutRequested = false;

  @override
  void initState() {
    super.initState();
    final user = AuthScope.of(context).currentUser;
    _roleFuture = user == null
        ? Future<AuthRole?>.value(null)
        : AuthScope.of(context).resolveRole(user);
  }

  void _signOutUnauthorizedUser() {
    // allows admin users to access the artist page, but signs out any other unauthorized users
    if (_signOutRequested) return;
    _signOutRequested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await AuthScope.of(context).logOut();
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } catch (error) {
        if (mounted) {
          setState(() => _accessError = authErrorMessage(error));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthRole?>(
      future: _roleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to verify your account access.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      final user = AuthScope.of(context).currentUser;
                      setState(() {
                        _roleFuture = user == null
                            ? Future<AuthRole?>.value(null)
                            : AuthScope.of(context).resolveRole(user);
                      });
                    },
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }

        final role = snapshot.data;
        if (role == AuthRole.admin && !widget.adminEntry) {
          return const MainMenu();
        }
        if (role != AuthRole.artist &&
            !(widget.adminEntry && role == AuthRole.admin)) {
          _signOutUnauthorizedUser();
          return Scaffold(
            body: Center(
              child: Text(
                _accessError ??
                    'This account is not approved to access the artist area.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return PopScope<void>(
          // prevents the user from navigating back to the main menu using the back button
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) returnToMainMenu(context);
          },
          child: Scaffold(
            appBar: AppBar(
              actions: [
                IconButton(
                  icon: const Icon(Icons.menu),
                  tooltip: 'Menu',
                  onPressed: () => showArtistMenu(context),
                ),
              ],
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  Image.asset(
                    'assets/ArtWalkLogo-Dark.png',
                    width: 400,
                    height: 400,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome to the Artist Page! Here you can manage your profile, check in to your booth, and communicate any issues or questions you have!',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: artistButtonStyle(context, Scheme.primary),
                    onPressed: () {
                      // Navigate to the profile management page
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfileManagementPage(),
                        ),
                      );
                    },
                    child: Row(
                      spacing: 10,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.manage_accounts),
                        Text(
                          'Manage Profile',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: artistButtonStyle(context, Scheme.secondary),
                    onPressed: () {
                      // Navigate to the event page
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ContactPage(),
                        ),
                      );
                    },
                    child: Row(
                      spacing: 10,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.contact_support),
                        Text(
                          'Contact Us',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
