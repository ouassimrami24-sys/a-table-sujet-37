import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
// Keep the Flutter Material imports used in the course examples.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'data/orders.dart';
import 'presentation/cart.dart';
import 'presentation/home.dart';

const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (projectId.isNotEmpty) {
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
          appId: String.fromEnvironment('FIREBASE_APP_ID'),
          messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
          projectId: projectId,
        ),
      );
    } catch (_) {
      runApp(const TableApp(failed: true));
      return;
    }
  }
  runApp(const TableApp());
}

class TableApp extends StatelessWidget {
  const TableApp({super.key, this.failed = false});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'À table',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(
            fontFamily: "Bree Serif",
            fontSize: 26,
            color: Color(0xff633e2b),
          ),
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontFamily: "Bree Serif"),
          titleLarge: TextStyle(fontFamily: "Bree Serif"),
          titleMedium: TextStyle(fontFamily: "Bree Serif"),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff714b32)),
        scaffoldBackgroundColor: Colors.transparent,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      builder: (context, child) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xfffaf2e6),
          image: DecorationImage(
            image: AssetImage('assets/moroccan-background.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            opacity: 0.16,
          ),
        ),
        child: child,
      ),
      home: failed
          ? const Scaffold(
              body: Center(child: Text('Vérifiez la configuration Firebase.')),
            )
          : projectId.isEmpty
          ? ChangeNotifierProvider(
              create: (_) => Cart(),
              child: Home(repository: DemoOrders()),
            )
          : const SessionGate(),
    );
  }
}

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  final _auth = FirebaseAuth.instance;
  late final _session = _auth.authStateChanges().asyncMap((user) async {
    if (user == null || user.isAnonymous) return user;
    if (await canAccessKitchen(user)) return user;
    throw StateError('Ce compte ne dispose pas d’un accès cuisine.');
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _session,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('À table')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    snapshot.error is StateError
                        ? 'Ce compte ne dispose pas d’un accès cuisine.'
                        : 'Vérification de l’accès cuisine impossible.',
                  ),
                  FilledButton(
                    onPressed: _auth.signOut,
                    child: const Text('Se reconnecter'),
                  ),
                ],
              ),
            ),
          );
        }
        final user = snapshot.data;
        if (user == null) return const SignInPage();
        return ChangeNotifierProvider(
          key: ValueKey(user.uid),
          create: (_) => Cart(),
          child: Home(
            repository: FirestoreOrders(user),
            kitchenOnly: !user.isAnonymous,
            signOut: _auth.signOut,
          ),
        );
      },
    );
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _signIn(bool kitchen) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      if (kitchen) {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await auth.signInAnonymously();
      }
    } on FirebaseAuthException {
      if (mounted) {
        setState(
          () =>
              _error = 'Connexion impossible. Vérifiez vos accès et le réseau.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('À table')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          FilledButton(
            onPressed: _busy ? null : () => _signIn(false),
            child: const Text('Commander à table'),
          ),
          const SizedBox(height: 32),
          Text('Accès cuisine', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Adresse e-mail'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : () => _signIn(true),
            child: const Text('Se connecter'),
          ),
          if (_error case final error?) Text(error),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
