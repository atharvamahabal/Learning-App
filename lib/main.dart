import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learning App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SignInPage(),
    );
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _initialized = false;
  static const String _clientId =
      '1082989712826-h95d2l9rf4qtrbs4ma3ge5s263a7po38.apps.googleusercontent.com';

  GoogleSignInAccount? _user;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeGoogle();
  }

  Future<void> _initializeGoogle() async {
    try {
      await _googleSignIn.initialize(
        clientId: _clientId,
        serverClientId: _clientId,
      );
      setState(() => _initialized = true);
      await _attemptSilentAuth();
    } catch (e) {
      setState(() {
        _initialized = false;
        _error = 'Initialization failed';
      });
    }
  }

  Future<void> _attemptSilentAuth() async {
    try {
      final result = _googleSignIn.attemptLightweightAuthentication();
      GoogleSignInAccount? account;
      if (result is Future<GoogleSignInAccount?>) {
        account = await result;
      } else {
        account = result as GoogleSignInAccount?;
      }
      setState(() => _user = account);
    } catch (_) {}
  }

  Future<void> _handleSignIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (!_initialized) {
        await _initializeGoogle();
      }
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      setState(() => _user = account);
    } catch (e) {
      setState(() => _error = 'Sign-in failed');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _handleSignOut() async {
    await _googleSignIn.signOut();
    setState(() => _user = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Google OAuth')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_user == null) ...[
                const Icon(Icons.lock_open, size: 72, color: Colors.deepPurple),
                const SizedBox(height: 16),
                const Text('Sign in with your Google account'),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _loading ? null : _handleSignIn,
                  icon: const Icon(Icons.account_circle),
                  label: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign in with Google'),
                ),
              ] else ...[
                CircleAvatar(
                  radius: 36,
                  backgroundImage: _user!.photoUrl != null
                      ? NetworkImage(_user!.photoUrl!)
                      : null,
                  child: _user!.photoUrl == null
                      ? const Icon(Icons.account_circle, size: 48)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(_user!.displayName ?? _user!.email),
                const SizedBox(height: 4),
                Text(
                  _user!.email,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                FilledButton.tonal(
                  onPressed: _handleSignOut,
                  child: const Text('Sign out'),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
