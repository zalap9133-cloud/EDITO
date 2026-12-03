
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://bxrxctyfbkkyzuaxngak.supabase.co';
const supabasePublishableKey =
    'sb_publishable_QiVCKvKV2mdj3PuYLZO0PQ_HfhhAVXJ';

const ink = Color(0xFF111111);
const paper = Color(0xFFF7F7F7);
const muted = Color(0xFF777777);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabasePublishableKey,
  );

  runApp(const EditoApp());
}

class EditoApp extends StatelessWidget {
  const EditoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EDITO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: ink),
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          foregroundColor: ink,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AuthScreen(),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool signup = true;
  bool obscure = true;
  bool loading = false;
  String role = 'client';

  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> continueAuth() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    setState(() => loading = true);

    try {
      final supabase = Supabase.instance.client;

      if (signup) {
        final result = await supabase.auth.signUp(
          email: email.text.trim(),
          password: password.text,
          data: {
            'role': role,
            'display_name': name.text.trim(),
            'phone': phone.text.trim(),
          },
        );

        if (!mounted) return;

        if (result.session == null) {
          setState(() {
            signup = false;
            loading = false;
          });

          message(
            'Account created! Verify your email, then log in.',
          );
          return;
        }

        await openDashboard(role);
      } else {
        final result = await supabase.auth.signInWithPassword(
          email: email.text.trim(),
          password: password.text,
        );

        final user = result.user;
        if (user == null) {
          throw Exception('Login failed.');
        }

        final profile = await supabase
            .from('profiles')
            .select('role')
            .eq('id', user.id)
            .maybeSingle();

        final savedRole = profile?['role'] as String? ??
            user.userMetadata?['role'] as String? ??
            'client';

        await openDashboard(savedRole);
      }
    } on AuthException catch (e) {
      if (mounted) message(e.message);
    } catch (e) {
      if (mounted) message('Error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> openDashboard(String selectedRole) async {
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(role: selectedRole),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 35),
                    Container(
                      width: 68,
                      height: 68,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'E',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'EDITO',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    const Text(
                      'Where editors meet clients.',
                      style: TextStyle(color: muted),
                    ),
                    const SizedBox(height: 28),

                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('Sign up'),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('Log in'),
                        ),
                      ],
                      selected: {signup},
                      onSelectionChanged: (v) {
                        setState(() => signup = v.first);
                      },
                    ),

                    const SizedBox(height: 24),
                    Text(
                      signup ? 'Create your account' : 'Welcome back',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (signup) ...[
                      const Text('Full name'),
                      const SizedBox(height: 7),
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(
                          hintText: 'Your name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) =>
                            signup && (v == null || v.trim().isEmpty)
                                ? 'Enter your name'
                                : null,
                      ),
                      const SizedBox(height: 14),

                      const Text('Join as'),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Expanded(
                            child: roleButton('editor', 'Editor'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: roleButton('client', 'Client'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],

                    const Text('Email address'),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      validator: (v) =>
                          v == null ||
                                  !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch(v.trim())
                              ? 'Enter a valid email'
                              : null,
                    ),

                    if (signup) ...[
                      const SizedBox(height: 14),
                      const Text('Mobile number'),
                      const SizedBox(height: 7),
                      TextFormField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: '+91 00000 00000',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) =>
                            signup &&
                                    (v == null ||
                                        v.replaceAll(
                                                  RegExp(r'\D'),
                                                  '',
                                                ).length <
                                            10)
                                ? 'Enter a valid mobile number'
                                : null,
                      ),
                    ],

                    const SizedBox(height: 14),
                    const Text('Password'),
                    const SizedBox(height: 7),
                    TextFormField(
                      controller: password,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        hintText: 'At least 8 characters',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() => obscure = !obscure);
                          },
                        ),
                      ),
                      validator: (v) =>
                          v == null || v.length < 8
                              ? 'Use at least 8 characters'
                              : null,
                    ),

                    const SizedBox(height: 22),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: ink,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: loading ? null : continueAuth,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                signup ? 'Create account' : 'Log in',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Signup requires email verification.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget roleButton(String value, String label) {
    final selected = role == value;

    return InkWell(
      onTap: () => setState(() => role = value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? ink : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? ink : const Color(0xFFE5E5E5),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : ink,
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  final String role;

  const DashboardScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isEditor = role == 'editor';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'EDITO',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const AuthScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WELCOME TO EDITO',
                  style: TextStyle(
                    color: Colors.white70,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isEditor
                      ? 'Find your next client.'
                      : 'Find your perfect editor.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create. Connect. Collaborate.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Quick actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          actionTile(
            Icons.search,
            isEditor ? 'Find projects' : 'Find editors',
          ),
          actionTile(
            Icons.work_outline,
            isEditor ? 'My portfolio' : 'Post a project',
          ),
          actionTile(Icons.chat_outlined, 'Messages'),
          actionTile(Icons.workspace_premium, 'EDITO Premium'),
          const SizedBox(height: 25),
          const Text(
            'Your account is connected to Supabase.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 8),
          Text(
            'Account type: ${isEditor ? 'Editor' : 'Client'}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget actionTile(IconData icon, String title) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: ink),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
