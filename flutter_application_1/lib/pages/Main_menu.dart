import 'package:flutter/material.dart';
import 'package:flutter_application_1/Widgets/button_setup.dart';
import 'package:flutter_application_1/models/color_scheme.dart';
import 'package:flutter_application_1/pages/about_page.dart';
import 'package:flutter_application_1/pages/event_page.dart';
import 'package:flutter_application_1/pages/map_page.dart';
import 'package:flutter_application_1/auth_gate.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:flutter_application_1/pages/stamp_page.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter_application_1/Artists/artist_home.dart';

class MainMenu extends StatefulWidget {
  //sets up the main menu page!
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  bool _OpenMap = false;
  final Map<String, Future<AuthRole?>> _roleChecks = {};

  Future<void> _openMapAsGuest() async {
    if (_OpenMap) return;
    setState(() => _OpenMap = true);
    try {
      await AuthScope.of(context).signInAsGuest();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const MapSetup()),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
    } finally {
      if (mounted) setState(() => _OpenMap = false);
    }
  }

  Future<void> _openLogin() async {
    final user = AuthScope.of(context).currentUser;
    if (user != null) {
      await AuthScope.of(context).logOut();
    }
    if (!mounted) return;
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AuthGate()));
  }

  Widget _accountAction(Color primary, Color iconColor) {  // added an account action button to the app bar that shows login or artist portal based on user role
    final auth = AuthScope.of(context);
    return StreamBuilder<User?>(
      stream: auth.authState,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;
        if (user == null || user.isAnonymous) {
          return _accountButton(
            label: 'Login',
            key: const Key('Login Page'),
            primary: primary,
            iconColor: iconColor,
            onPressed: _openLogin,
          );
        }

        final roleCheck = _roleChecks.putIfAbsent(
          user.uid,
          () => auth.resolveRole(user),
        );
        return FutureBuilder<AuthRole?>(
          future: roleCheck,
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            if (roleSnapshot.hasError) {
              return IconButton(
                tooltip: 'Retry account check',
                onPressed: () => setState(() => _roleChecks.remove(user.uid)),
                icon: const Icon(Icons.refresh),
              );
            }

            final role = roleSnapshot.data;
            if (role != null) {
              return _accountButton(
                label: role == AuthRole.admin
                    ? 'Artist Portal'
                    : 'Artist Login',
                key: Key(
                  role == AuthRole.admin ? 'Artist Portal' : 'Artist Login',
                ),
                primary: primary,
                iconColor: iconColor,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ArtistPage(adminEntry: role == AuthRole.admin),
                    ),
                  );
                },
              );
            }
            return _accountButton(
              label: 'Login',
              key: const Key('Login Page'),
              primary: primary,
              iconColor: iconColor,
              onPressed: _openLogin,
            );
          },
        );
      },
    );
  }

  Widget _accountButton({
    required String label,
    required Key key,
    required Color primary,
    required Color iconColor,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      key: key,
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        iconColor: iconColor,
      ),
      onPressed: onPressed,
      child: Row(
        spacing: 10,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.account_circle),
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //builds the main menu widget
    Brightness mode = MediaQuery.platformBrightnessOf(context);
    Color primary;
    Color secondary;
    Color tertiary;
    Color iconColor;
    if (mode == Brightness.light) {
      primary = Theme.of(context).colorScheme.primary;
      secondary = Theme.of(context).colorScheme.secondary;
      tertiary = Theme.of(context).colorScheme.tertiary;
      iconColor = Colors.black;
    } else {
      primary = Theme.of(context).colorScheme.onPrimary;
      secondary = Theme.of(context).colorScheme.onSecondary;
      tertiary = Theme.of(context).colorScheme.onTertiary;
      iconColor = Colors.white;
    }
    return Scaffold(
      appBar: AppBar(
        actions: [_accountAction(primary, iconColor)],
        title: Text(
          'Main Menu!',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/ArtWalkLogo-Dark.png', width: 400, height: 400),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ElevatedButton(
                key: const Key('Map'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  iconColor: iconColor,
                ),
                onPressed: _OpenMap ? null : _openMapAsGuest,
                child: _OpenMap
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Row(
                        spacing: 10,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.map_outlined),
                          Text(
                            'Map',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
              ),
            ),
            NavStart().buildNavButton(context, 'Event List!', EventPage(), Icons.abc, colorScheme: Scheme.secondary,),
            NavStart().buildNavButton(context,'About Page!',AboutPage(),Icons.abc, colorScheme: Scheme.tertiary, ),
            NavStart().buildNavButton(context,'Stamps!',StampPage(),Icons.abc,colorScheme: Scheme.secondary,),
          ],
        ),
      ),
    );
  }
}
