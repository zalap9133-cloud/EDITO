import 'package:flutter/material.dart';

void main() => runApp(const EditoApp());

const ink = Color(0xFF111111);
const paper = Color(0xFFF7F7F7);
const muted = Color(0xFF777777);

class EditoApp extends StatefulWidget {
  const EditoApp({super.key});
  @override
  State<EditoApp> createState() => _EditoAppState();
}

class _EditoAppState extends State<EditoApp> {
  String language = 'English';
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'EDITO',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: ink, brightness: Brightness.light),
      appBarTheme: const AppBarTheme(backgroundColor: paper, foregroundColor: ink, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    ),
    home: AuthScreen(
      language: language,
      onLanguage: (v) => setState(() => language = v),
    ),
  );
}

String tr(String lang, String en, String hi, String gu) =>
    lang == 'Hindi' ? hi : lang == 'Gujarati' ? gu : en;

class AuthScreen extends StatefulWidget {
  final String language;
  final ValueChanged<String> onLanguage;
  const AuthScreen({super.key, required this.language, required this.onLanguage});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool signup = true, obscure = true;
  String role = 'Client';
  final name = TextEditingController(), email = TextEditingController(), phone = TextEditingController(), password = TextEditingController();
  final keyForm = GlobalKey<FormState>();

  @override
  void dispose() { name.dispose(); email.dispose(); phone.dispose(); password.dispose(); super.dispose(); }

  void continueDemo() {
    if (!(keyForm.currentState?.validate() ?? false)) return;
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => DashboardScreen(role: role, language: widget.language),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.language;
    return Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Form(
        key: keyForm, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(alignment: Alignment.centerRight, child: DropdownButton<String>(
            value: lang,
            items: const [
              DropdownMenuItem(value: 'English', child: Text('English')),
              DropdownMenuItem(value: 'Hindi', child: Text('हिन्दी')),
              DropdownMenuItem(value: 'Gujarati', child: Text('ગુજરાતી')),
            ],
            onChanged: (v) { if (v != null) widget.onLanguage(v); },
          )),
          const SizedBox(height: 18),
          Container(width: 68, height: 68, alignment: Alignment.center,
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(20)),
            child: const Text('E', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900))),
          const SizedBox(height: 18),
          const Text('EDITO', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 4)),
          Text(tr(lang, 'Where editors meet clients.', 'जहाँ एडिटर और क्लाइंट मिलते हैं।', 'જ્યાં એડિટર અને ક્લાયન્ટ મળે છે.'), style: const TextStyle(color: muted)),
          const SizedBox(height: 28),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(tr(lang, 'Sign up', 'साइन अप', 'સાઇન અપ'))),
              ButtonSegment(value: false, label: Text(tr(lang, 'Log in', 'लॉग इन', 'લૉગ ઇન'))),
            ],
            selected: {signup}, onSelectionChanged: (v) => setState(() => signup = v.first),
          ),
          const SizedBox(height: 24),
          Text(signup ? tr(lang, 'Create your account', 'अपना अकाउंट बनाएं', 'તમારું એકાઉન્ટ બનાવો') : tr(lang, 'Welcome back', 'वापस स्वागत है', 'ફરી સ્વાગત છે'),
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          if (signup) ...[
            _label('Full name'),
            TextFormField(controller: name, decoration: const InputDecoration(hintText: 'Your name', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => signup && (v == null || v.trim().isEmpty) ? 'Enter your name' : null),
            const SizedBox(height: 14),
            _label('Join as'),
            Row(children: [
              Expanded(child: _roleChoice('Editor', Icons.movie_creation_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _roleChoice('Client', Icons.work_outline)),
            ]),
            const SizedBox(height: 14),
          ],
          _label('Email address'),
          TextFormField(controller: email, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'you@example.com', prefixIcon: Icon(Icons.mail_outline)),
            validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()) ? 'Enter a valid email' : null),
          const SizedBox(height: 14),
          if (signup) ...[
            _label('Mobile number'),
            TextFormField(controller: phone, keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '+91 00000 00000', prefixIcon: Icon(Icons.phone_outlined)),
              validator: (v) => signup && (v == null || v.replaceAll(RegExp(r'\D'), '').length < 10) ? 'Enter a valid mobile number' : null),
            const SizedBox(height: 14),
          ],
          _label('Password'),
          TextFormField(controller: password, obscureText: obscure,
            decoration: InputDecoration(hintText: 'At least 8 characters', prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => obscure = !obscure))),
            validator: (v) => v == null || v.length < 8 ? 'Use at least 8 characters' : null),
          const SizedBox(height: 22),
          SizedBox(height: 52, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: continueDemo,
            child: Text(signup ? 'Create account' : 'Log in', style: const TextStyle(fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 14),
          const Text('Demo prototype: authentication and OTP are not connected yet.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11)),
        ]),
      )),
    ))));
  }

  Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 7), child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)));
  Widget _roleChoice(String value, IconData icon) {
    final selected = role == value;
    return InkWell(onTap: () => setState(() => role = value), borderRadius: BorderRadius.circular(14),
      child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
        color: selected ? ink : Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: selected ? ink : const Color(0xFFE5E5E5))),
        child: Column(children: [
          Icon(icon, color: selected ? Colors.white : ink),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: selected ? Colors.white : ink)),
        ])));
  }
}

class DashboardScreen extends StatefulWidget {
  final String role, language;
  const DashboardScreen({super.key, required this.role, required this.language});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final isEditor = widget.role == 'Editor';
    final pages = [
      HomeTab(isEditor: isEditor),
      const ProjectsTab(),
      const MessagesTab(),
      const AccountTab(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('EDITO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3)),
        actions: [IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiScreen())), icon: const Icon(Icons.auto_awesome))],
      ),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index, onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.work_outline), label: 'Projects'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final bool isEditor;
  const HomeTab({super.key, required this.isEditor});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('WELCOME TO EDITO', style: TextStyle(color: Colors.white70, letterSpacing: 2, fontSize: 11)),
        const SizedBox(height: 8),
        Text(isEditor ? 'Find your next client.' : 'Find your perfect editor.', style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Create. Connect. Collaborate.', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        FilledButton.tonal(onPressed: () {}, child: Text(isEditor ? 'Explore projects' : 'Explore editors')),
      ]),
    ),
    const SizedBox(height: 22),
    const Text('Quick actions', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.55,
      children: [
        _actionCard(Icons.search, isEditor ? 'Find projects' : 'Find editors', 'Explore opportunities'),
        _actionCard(Icons.add_box_outlined, isEditor ? 'My portfolio' : 'Post a project', 'Showcase your work'),
        _actionCard(Icons.chat_outlined, 'Messages', 'Talk securely'),
        _actionCard(Icons.auto_awesome, 'EDITO AI', 'Get smart suggestions'),
      ]),
    const SizedBox(height: 22),
    const Text('Featured editors', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    const ProfileTile(name: 'Creative Cut Studio', skill: 'Reels · Wedding · Cinematic', price: 'From ₹499'),
    const ProfileTile(name: 'Motion Frame Editor', skill: 'Color grading · Social media', price: 'From ₹799'),
  ]);
  static Widget _actionCard(IconData icon, String title, String sub) => Container(
    padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon), const SizedBox(height: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      Text(sub, style: const TextStyle(color: muted, fontSize: 11)),
    ]));
}

class ProfileTile extends StatelessWidget {
  final String name, skill, price;
  const ProfileTile({super.key, required this.name, required this.skill, required this.price});
  @override
  Widget build(BuildContext context) => Card(elevation: 0, color: Colors.white, child: ListTile(
    leading: const CircleAvatar(backgroundColor: ink, child: Icon(Icons.person, color: Colors.white)),
    title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(skill),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ContactPreview(name: name, skill: skill, price: price))),
  ));
}

class ContactPreview extends StatelessWidget {
  final String name, skill, price;
  const ContactPreview({super.key, required this.name, required this.skill, required this.price});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Editor profile')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const CircleAvatar(radius: 38, backgroundColor: ink, child: Icon(Icons.person, color: Colors.white, size: 38)),
      const SizedBox(height: 14),
      Text(name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      Text(skill, style: const TextStyle(color: muted)),
      const SizedBox(height: 8), Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      const Text('Contact details are available to active Premium members.', style: TextStyle(color: muted)),
      const SizedBox(height: 12),
      const ListTile(leading: Icon(Icons.phone), title: Text('Phone number'), subtitle: Text('••••••••••'), trailing: Icon(Icons.lock)),
      const ListTile(leading: Icon(Icons.alternate_email), title: Text('Instagram'), subtitle: Text('Hidden'), trailing: Icon(Icons.lock)),
      const SizedBox(height: 12),
      const Text('Demo only: real contact data must be protected by backend subscription checks.', style: TextStyle(fontSize: 11, color: muted)),
      FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlansScreen())), child: const Text('View subscription plans')),
    ]));
}

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('EDITO Premium')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Unlock every connection.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      _plan('Monthly', '₹199', 'per month'),
      _plan('Yearly', '₹2,199', 'per year · save vs monthly'),
      const SizedBox(height: 12),
      const Text('Each new account gets one free deal. Further deals require an active subscription. No ₹1 trial charge.', style: TextStyle(color: muted)),
      const SizedBox(height: 12),
      const Text('Payments are not connected in this prototype.', style: TextStyle(fontSize: 11, color: muted)),
    ]));
  Widget _plan(String title, String price, String period) => Card(color: Colors.white, elevation: 0, child: ListTile(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(period), trailing: Text(price, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))));
}

class ProjectsTab extends StatelessWidget {
  const ProjectsTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Projects', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const ProfileTile(name: 'Wedding Highlight Reel', skill: 'Need cinematic 60-second edit', price: 'Budget ₹2,000'),
    const ProfileTile(name: 'Car Delivery Video', skill: 'Reel edit with color grading', price: 'Budget ₹1,500'),
    const ProfileTile(name: 'Instagram Product Reel', skill: 'Fast-paced social media edit', price: 'Budget ₹800'),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Post a project (demo)')),
  ]);
}

class MessagesTab extends StatelessWidget {
  const MessagesTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Messages', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text('Client / Editor chat'), subtitle: Text('Your conversations will appear here')),
    const Text('Real-time chat and file sharing need backend integration.', style: TextStyle(color: muted, fontSize: 12)),
  ]);
}

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const CircleAvatar(radius: 38, backgroundColor: ink, child: Icon(Icons.person, color: Colors.white, size: 38)),
    const SizedBox(height: 12),
    const Text('Your EDITO account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const Text('Profile setup will be available after backend connection.', style: TextStyle(color: muted)),
    const SizedBox(height: 20),
    const ListTile(leading: Icon(Icons.workspace_premium), title: Text('Subscription'), subtitle: Text('Free first deal · ₹199/month · ₹2,199/year')),
    const ListTile(leading: Icon(Icons.support_agent), title: Text('Customer Care'), subtitle: Text('AI support + human support')),
    const ListTile(leading: Icon(Icons.security), title: Text('Privacy & Security')),
  ]);
}

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});
  @override
  State<AiScreen> createState() => _AiScreenState();
}
class _AiScreenState extends State<AiScreen> {
  final controller = TextEditingController();
  final messages = <String>['Hi! I am EDITO AI. I can help with editor matching, project ideas and account support.'];
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('EDITO AI ✨')),
    body: Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.all(16), children: messages.map((m) => Align(
        alignment: m.startsWith('You:') ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(color: m.startsWith('You:') ? ink : Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Text(m, style: TextStyle(color: m.startsWith('You:') ? Colors.white : ink)),
        ))).toList())),
      SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Ask EDITO AI...'))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: () {
          if (controller.text.trim().isEmpty) return;
          setState(() { messages.add('You: ${controller.text.trim()}'); messages.add('Demo reply: AI service will be connected in the backend stage.'); controller.clear(); });
        }, icon: const Icon(Icons.send)),
      ]))),
    ]));
}
