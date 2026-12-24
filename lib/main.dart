import 'package:flutter/material.dart';

void main() {
  runApp(const NexoApp());
}

const bg = Color(0xFF090711);
const panel = Color(0xFF191622);
const purple = Color(0xFF8B5CF6);

class NexoApp extends StatelessWidget {
  const NexoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXO',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: purple,
          surface: panel,
        ),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, color: purple, size: 85),
            const SizedBox(height: 15),
            const Text(
              'NEXO',
              style: TextStyle(
                fontSize: 46,
                fontWeight: FontWeight.bold,
                letterSpacing: 7,
              ),
            ),
            const Text(
              'Connect Without Limits',
              style: TextStyle(color: purple, fontSize: 16),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                padding: const EdgeInsets.symmetric(
                  horizontal: 55,
                  vertical: 17,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterScreen(),
                  ),
                );
              },
              child: const Text('GET STARTED'),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    username.dispose();
    password.dispose();
    super.dispose();
  }

  Widget field(String label, IconData icon, TextEditingController c,
      {bool hidden = false}) {
    return TextField(
      controller: c,
      obscureText: hidden,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: purple),
        filled: true,
        fillColor: panel,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء حساب NEXO'),
        backgroundColor: bg,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.bolt, color: purple, size: 65),
            const SizedBox(height: 15),
            const Text(
              'انضم إلى NEXO',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            field('الاسم الكامل', Icons.person, name),
            const SizedBox(height: 18),
            field('اسم المستخدم', Icons.alternate_email, username),
            const SizedBox(height: 18),
            field('كلمة المرور', Icons.lock, password, hidden: true),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                ),
                onPressed: () {
                  if (name.text.trim().isEmpty ||
                      username.text.trim().isEmpty ||
                      password.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('يرجى ملء جميع الحقول'),
                      ),
                    );
                    return;
                  }

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomeScreen(
                        userName: name.text.trim(),
                      ),
                    ),
                  );
                },
                child: const Text(
                  'إنشاء حساب',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({super.key, required this.userName});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;

  final titles = [
    'المحادثات',
    'الأصدقاء',
    'جهات الاتصال',
    'حسابي',
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsPage(),
      const FriendsPage(),
      const ContactsPage(),
      ProfilePage(userName: widget.userName),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: Row(
          children: [
            const Icon(Icons.bolt, color: purple, size: 30),
            const SizedBox(width: 8),
            const Text(
              'NEXO',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.search, color: purple),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 5, 18, 15),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                titles[selected],
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(child: pages[selected]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: purple.withValues(alpha: 0.25),
        selectedIndex: selected,
        onDestinationSelected: (index) {
          setState(() => selected = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble, color: purple),
            label: 'المحادثات',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: purple),
            label: 'الأصدقاء',
          ),
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined),
            selectedIcon: Icon(Icons.contacts, color: purple),
            label: 'جهات الاتصال',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: purple),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  final List<Map<String, String>> chats = const [
    {'name': 'Ahmed', 'message': 'أهلاً بك في NEXO', 'time': '10:30'},
    {'name': 'Ali', 'message': 'شلونك؟', 'time': '09:15'},
    {'name': 'Mohammed', 'message': 'نلتقي قريباً', 'time': 'أمس'},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        for (final chat in chats)
          Card(
            color: panel,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: purple,
                child: Icon(Icons.person, color: Colors.white),
              ),
              title: Text(chat['name']!),
              subtitle: Text(chat['message']!),
              trailing: Text(
                chat['time']!,
                style: const TextStyle(color: purple),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConversationPage(
                      name: chat['name']!,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class FriendsPage extends StatelessWidget {
  const FriendsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people, color: purple, size: 65),
          SizedBox(height: 15),
          Text('الأصدقاء', style: TextStyle(fontSize: 23)),
          SizedBox(height: 8),
          Text(
            'ستظهر قائمة أصدقائك هنا',
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.contacts, color: purple, size: 65),
          SizedBox(height: 15),
          Text('جهات الاتصال', style: TextStyle(fontSize: 23)),
          SizedBox(height: 8),
          Text(
            'سنضيف جهات الاتصال لاحقاً',
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  final String userName;

  const ProfilePage({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 48,
            backgroundColor: purple,
            child: Icon(Icons.person, size: 55),
          ),
          const SizedBox(height: 18),
          Text(
            userName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'عضو في NEXO',
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class ConversationPage extends StatefulWidget {
  final String name;

  const ConversationPage({super.key, required this.name});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final controller = TextEditingController();
  final messages = <String>[];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: Text(widget.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: [
                for (final message in messages)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: purple,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(message),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالة...',
                      filled: true,
                      fillColor: panel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: purple),
                  onPressed: () {
                    if (controller.text.trim().isEmpty) return;
                    setState(() {
                      messages.add(controller.text.trim());
                      controller.clear();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
