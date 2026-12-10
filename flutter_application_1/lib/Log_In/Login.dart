import 'package:flutter/material.dart';

import 'package:flutter_application_1/Authentication/auth_form.dart';
import 'package:flutter_application_1/Authentication/auth_scope.dart';
import 'package:flutter_application_1/Authentication/validators.dart';

class Login extends StatelessWidget {
  //This Has been reused from my previous project (Hang out) which I have modified.
  const Login({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Login',
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column( // Column to hold the login form and any messages
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null) ...[
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 16),
              ],
              AuthForm(
                submitLabel: 'Log In',
                emailFieldLabel: 'Email',
                usernameValidator: Validators.loginEmail,
                passwordValidator: Validators.loginPassword,
                onSubmit: (email, password) =>
                    AuthScope.of(context).logIn(email, password),
                footer: TextButton(
                  style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.bodySmall,
                  ),
                  onPressed: () {
                    Navigator.of(context).push( // Navigate to the signup page
                      MaterialPageRoute<void>(
                        builder: (_) => const Signup(),
                      ),
                    );
                  },
                  child: const Text('Create an account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Signup extends StatelessWidget {
  const Signup({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sign Up',
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: AuthForm(
            submitLabel: 'Sign Up',
            emailFieldLabel: 'Email',
            usernameValidator: Validators.signupEmail,
            passwordValidator: Validators.signupPassword,
            onSubmit: (email, password) async {
              await AuthScope.of(context).signUp(email, password);
              if (!context.mounted) return;
              await AuthScope.of(context).logOut(); //altered this a little bit to make sure the user is logged out after signing up so they can log in with their new credentials
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account created. Please log in to continue.'),
                ),
              );
            },
            footer: TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.bodySmall,
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to login'),
            ),
          ),
        ),
      ),
    );
  }
}
