import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';
import 'package:flutter_application_1/Authentication/auth_service.dart';
import 'package:flutter_application_1/Artists/artist_home.dart';
import 'package:flutter_application_1/Log_In/Login.dart';
import 'package:flutter_application_1/pages/Main_menu.dart';

/// The map when a user is signed in, Login otherwise. It reacts when the state changes, so a
/// successful log in / sign up / sign out swaps the page without any manual
/// navigation, and a saved session survives app restarts.
class AuthGate extends StatefulWidget {  //This Has been reused from my previous project (Hang out) which I have modified. 
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // created once so rebuilds don't re-subscribe to Firebase.
  late final Stream<User?> _authState;
  final Map<String, Future<AuthRole?>> _roleChecks = {};
  final Set<String> _signingOutUsers = {};
  String? _accessDeniedMessage;

  @override
  void initState() {
    super.initState();
    _authState = AuthScope.of(context).authState;
  }

  Future<AuthRole?> _roleCheck(User user) { 
    return _roleChecks.putIfAbsent(
      user.uid,
      () => AuthScope.of(context).resolveRole(user),
    );
  }

  void _signOutUnauthorizedUser(User user) {   // added some extra logic to handle unauthorized users and sign them out with a message.
    if (!_signingOutUsers.add(user.uid)) return;
    _accessDeniedMessage =
        'This account is not approved to access the artist area.';
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted ||
          AuthScope.of(context).currentUser?.uid != user.uid) {
        return;
      }
      try {
        await AuthScope.of(context).requestArtistAccess(user);
        await AuthScope.of(context).logOut();
      } catch (error) {
        if (mounted) {
          setState(() {
            _accessDeniedMessage =
                'Could not complete sign out: ${authErrorMessage(error)}';
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authState,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Unable to check your sign-in status.')),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return Login(message: _accessDeniedMessage);
        }

        return FutureBuilder<AuthRole?>( // added a FutureBuilder to check the user's role and navigate to the appropriate page based on their role. If the user is not authorized, sign them out and show a message.
          key: ValueKey(user.uid),
          future: _roleCheck(user),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (roleSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Unable to verify your account access.'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () {
                          setState(() => _roleChecks.remove(user.uid));
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            switch (roleSnapshot.data) {   //add cases to handle different user roles and navigate to the appropriate page. If the user is not authorized, sign them out and show a message.
              case AuthRole.admin:
                return const MainMenu();
              case AuthRole.artist:
                return const ArtistPage();
              case null:
                _signOutUnauthorizedUser(user);
                return Login(message: _accessDeniedMessage);
            }
          },
        );
      },
    );
  }
}
