

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const bg = Color(0xFF090711);
const panel = Color(0xFF191622);
const purple = Color(0xFF8B5CF6);

Future<void> main() async {
  
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const NexoApp());
}

class NexoApp extends StatefulWidget {
  const NexoApp({super.key});

  @override
  State<NexoApp> createState() => _NexoAppState();
}

class _NexoAppState extends State<NexoApp> {
  bool _loading = true;
  Object? _firebaseError;

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      _firebaseError = e;
    }

    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NEXO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090711),
        primaryColor: const Color(0xFF8B5CF6),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6),
          surface: Color(0xFF191622),
        ),
      ),
      home: _loading
          ? const Scaffold(
              backgroundColor: Color(0xFF090711),
              body: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF8B5CF6),
                ),
              ),
            )
          : _firebaseError != null
              ? FirebaseErrorScreen(error: _firebaseError.toString())
              : const AuthGate(),
    );
  }
}
class FirebaseErrorScreen extends StatelessWidget {
  final String error;

  const FirebaseErrorScreen({super.key, required this.error});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, color: purple, size: 65),
              const SizedBox(height: 20),
              const Text(
                'تعذر الاتصال بـ Firebase',
                style: TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 15),
              SelectableText(error, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: purple),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) return const WelcomeScreen();

        return HomeScreen(
          userName: user.displayName ??
              user.email?.split('@').first ??
              'NEXO User',
        );
      },
    );
  }
}


class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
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

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                  child: const Text('تسجيل الدخول'),
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purple,
                    side: const BorderSide(color: purple),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text('إنشاء حساب جديد'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    name.dispose();
    username.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Widget field(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool hidden = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: hidden,
      keyboardType: label == 'البريد الإلكتروني'
          ? TextInputType.emailAddress
          : TextInputType.text,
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

  Future<void> createAccount() async {
    if (name.text.trim().isEmpty ||
        username.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء جميع الحقول')),
      );
      return;
    }

    if (password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );

      final user = credential.user!;

      await user.updateDisplayName(name.text.trim());

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'uid': user.uid,
          'name': name.text.trim(),
          'username': username.text.trim(),
          'email': email.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } on FirebaseException {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'تم إنشاء الحساب، لكن تعذر حفظ الملف الشخصي. سنراجع إعدادات قاعدة البيانات.',
              ),
            ),
          );
        }
      }

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(userName: name.text.trim()),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      String message = 'حدث خطأ، حاول مرة أخرى';

      if (e.code == 'email-already-in-use') {
        message = 'هذا البريد الإلكتروني مسجل مسبقاً';
      } else if (e.code == 'invalid-email') {
        message = 'البريد الإلكتروني غير صحيح';
      } else if (e.code == 'weak-password') {
        message = 'كلمة المرور ضعيفة';
      } else if (e.code == 'operation-not-allowed') {
        message = 'تسجيل البريد الإلكتروني غير مفعّل في Firebase';
      } else if (e.code == 'network-request-failed') {
        message = 'تحقق من اتصال الإنترنت';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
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
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            field('الاسم الكامل', Icons.person, name),
            const SizedBox(height: 18),
            field('اسم المستخدم', Icons.alternate_email, username),
            const SizedBox(height: 18),
            field('البريد الإلكتروني', Icons.email, email),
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
                onPressed: loading ? null : createAccount,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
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

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsPage(),
      const FriendsPage(),
      const ContactsPage(),
      ProfilePage(userName: widget.userName, onLogout: logout),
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
                    builder: (_) => ConversationPage(name: chat['name']!),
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
  final VoidCallback onLogout;

  const ProfilePage({
    super.key,
    required this.userName,
    required this.onLogout,
  });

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
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
            style: ElevatedButton.styleFrom(backgroundColor: purple),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String? text;
  final File? image;

  ChatMessage({this.text, this.image});
}

class ConversationPage extends StatefulWidget {
  final String name;

  const ConversationPage({super.key, required this.name});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final controller = TextEditingController();
  final picker = ImagePicker();
  final List<ChatMessage> messages = [];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null || !mounted) return;

      setState(() {
        messages.add(ChatMessage(image: File(pickedFile.path)));
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر اختيار الصورة')),
      );
    }
  }

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(ChatMessage(text: text));
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        title: Text(widget.name),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call, color: purple),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.videocam, color: purple),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];

                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(10),
                    constraints: const BoxConstraints(maxWidth: 260),
                    decoration: BoxDecoration(
                      color: purple,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: message.image != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              message.image!,
                              width: 220,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text(
                            message.text ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                IconButton(
                  onPressed: pickImage,
                  icon: const Icon(Icons.image, color: purple),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك...',
                      filled: true,
                        fillColor: panel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: purple,
                  child: IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
