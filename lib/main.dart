
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'financial_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

String getDevicePlatform() {
  if (kIsWeb) return 'Web';
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'Android';
    case TargetPlatform.windows:
      return 'Windows';
    case TargetPlatform.iOS:
      return 'iOS';
    case TargetPlatform.macOS:
      return 'macOS';
    case TargetPlatform.linux:
      return 'Linux';
    default:
      return 'Other';
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inmate Financial System',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: false),
      home: const LoginPage(),
    );
  }
}

// ==========================================
// 1. SECURE OFFICER LOGIN PAGE
// ==========================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;
  bool isLoggingIn = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter officer email and password')),
      );
      return;
    }

    setState(() => isLoggingIn = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirebaseFirestore.instance.collection('login_logs').add({
        'username': email,
        'loginTime': FieldValue.serverTimestamp(),
        'device': getDevicePlatform(),
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Invalid officer credentials'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isLoggingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueGrey.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Card(
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.security, size: 75, color: Colors.blue),
                  const SizedBox(height: 15),
                  const Text(
                    'PRISONS SERVICE CANTEEN',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Officer Email',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(hidePassword ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => hidePassword = !hidePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoggingIn ? null : _handleLogin,
                      child: Text(isLoggingIn ? 'Verifying...' : 'Secure Login'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Contact your system administrator.')),
                    ),
                    child: const Text('Forgot Password?'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. DASHBOARD PAGE
// ==========================================
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inmate Financial Dashboard'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildCard(context, Icons.person_add, 'Inmate Registration', const PrisonerFormPage()),
            _buildCard(context, Icons.groups, 'Inmate Directory', const InmateDirectoryPage()),
            _buildCard(context, Icons.payment, 'New Transaction', const NewTransactionPage()),
            _buildCard(context, Icons.store, 'Commissary', const CommissaryPage()),
            _buildCard(context, Icons.history, 'Transaction History', const TransactionHistoryPage()),
            _buildCard(context, Icons.assessment, 'Reports', const ReportsPage()),
            _buildCard(context, Icons.account_balance_wallet, 'Inmate Balance', const PrisonerBalancePage()),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, IconData icon, String title, Widget page) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.blue),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. INMATE REGISTRATION FORM
// ==========================================
class PrisonerFormPage extends StatefulWidget {
  const PrisonerFormPage({super.key});

  @override
  State<PrisonerFormPage> createState() => _PrisonerFormPageState();
}

class _PrisonerFormPageState extends State<PrisonerFormPage> {
  final idController = TextEditingController();
  final nameController = TextEditingController();
  final cellController = TextEditingController();
  final kinController = TextEditingController();
  final contactController = TextEditingController();
  String? selectedGender = 'Male';
  bool isLoading = false;

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    cellController.dispose();
    kinController.dispose();
    contactController.dispose();
    super.dispose();
  }

  Future<void> savePrisoner() async {
    final inmateId = idController.text.trim().toUpperCase();
    if (inmateId.isEmpty || nameController.text.trim().isEmpty || cellController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in Inmate ID, Name, and Cell Number')),
      );
      return;
    }
    setState(() => isLoading = true);
    try {
      final existing = await FirebaseFirestore.instance.collection('inmates').doc(inmateId).get();
      if (existing.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(

SnackBar(content: Text('Inmate ID "$inmateId" already exists!'), backgroundColor: Colors.orange),
);
}
return;
}
await FirebaseFirestore.instance.collection('inmates').doc(inmateId).set({
'inmateId': inmateId,
'fullName': nameController.text.trim(),
'gender': selectedGender,
'cellNumber': cellController.text.trim().toUpperCase(),
'nextOfKin': kinController.text.trim(),
'contactInfo': contactController.text.trim(),
'registeredAt': FieldValue.serverTimestamp(),
});
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inmate registered!')));
idController.clear();
nameController.clear();
cellController.clear();
kinController.clear();
contactController.clear();
setState(() => selectedGender = 'Male');
}
} catch (e) {
if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
} finally {
if (mounted) setState(() => isLoading = false);
}
}
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Inmate Registration'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
body: SingleChildScrollView(
padding: const EdgeInsets.all(16.0),
child: Column(
children: [
TextField(controller: idController, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Inmate ID (e.g., P001)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.badge))),
const SizedBox(height: 15),
TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
const SizedBox(height: 15),
DropdownButtonFormField(
value: selectedGender,
decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder(), prefixIcon: Icon(Icons.wc)),
items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
onChanged: (val) => setState(() => selectedGender = val),
),
const SizedBox(height: 15),
TextField(controller: cellController, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Cell Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.meeting_room))),
const SizedBox(height: 15),
TextField(controller: kinController, decoration: const InputDecoration(labelText: 'Next of Kin', border: OutlineInputBorder(), prefixIcon: Icon(Icons.family_restroom))),
const SizedBox(height: 15),
TextField(controller: contactController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Contact Information', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone))),
const SizedBox(height: 25),
SizedBox(
width: double.infinity,
height: 50,
child: isLoading
? const Center(child: CircularProgressIndicator())
: ElevatedButton.icon(onPressed: savePrisoner, icon: const Icon(Icons.cloud_upload), label: const Text('REGISTER INMATE'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white)),
),
],
),
),
);
}
}
// ==========================================
// 3B. REGISTERED INMATES DIRECTORY
// ==========================================
class InmateDirectoryPage extends StatefulWidget {
const InmateDirectoryPage({super.key});
@override
State createState() => _InmateDirectoryPageState();
}
class _InmateDirectoryPageState extends State {
String searchQuery = '';
@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Registered Inmates'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
body: Column(
children: [
Padding(
padding: const EdgeInsets.all(12.0),
child: TextField(
decoration: const InputDecoration(
labelText: 'Search by ID, Name, or Cell',
prefixIcon: Icon(Icons.search),
border: OutlineInputBorder(),
),
onChanged: (val) => setState(() => searchQuery = val.trim().toLowerCase()),
),
),
Expanded(
child: StreamBuilder(
stream: FirebaseFirestore.instance.collection('inmates').orderBy('inmateId').snapshots(),
builder: (context, snapshot) {
if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
final docs = snapshot.data!.docs.where((doc) {
final data = doc.data() as Map<String, dynamic>;
final id = (data['inmateId'] ?? '').toString().toLowerCase();
final name = (data['fullName'] ?? '').toString().toLowerCase();
final cell = (data['cellNumber'] ?? '').toString().toLowerCase();
return id.contains(searchQuery) || name.contains(searchQuery) || cell.contains(searchQuery);
}).toList();
if (docs.isEmpty) {
return const Center(child: Text('No matching inmates found.'));
}
return ListView.separated(
itemCount: docs.length,
separatorBuilder: (_, __) => const Divider(height: 1),
itemBuilder: (context, index) {
final data = docs[index].data() as Map<String, dynamic>;
return ListTile(
leading: CircleAvatar(
backgroundColor: Colors.blue.shade100,
child: Text(data['inmateId'] ?? '?', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
),
title: Text('${data['fullName']} (${data['inmateId']})', style: const TextStyle(fontWeight: FontWeight.bold)),
subtitle: Text('Cell: ${data['cellNumber']} • Next of Kin: ${data['nextOfKin'] ?? 'N/A'}'),
);
},
);
},
),
),
],
),
);
}
}
