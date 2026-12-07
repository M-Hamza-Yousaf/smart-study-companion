
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
const SignupScreen({super.key});

@override
State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
final _formKey = GlobalKey<FormState>();

final _nameController = TextEditingController();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();

final AuthService _authService = AuthService();

bool _loading = false;
bool _obscurePassword = true;

Future<void> _signup() async {
if (!_formKey.currentState!.validate()) return;

setState(() => _loading = true);

try {
await _authService.signUp(
name: _nameController.text,
email: _emailController.text,
password: _passwordController.text,
);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Account created successfully!'),
),
);

// AuthWrapper will show HomeScreen after signup.
Navigator.of(context).popUntil((route) => route.isFirst);

} on FirebaseAuthException catch (e) {
if (!mounted) return;

String message = e.message ?? 'Signup failed';

if (e.code == 'email-already-in-use') {
message = 'This email is already registered.';
} else if (e.code == 'weak-password') {
message = 'Please choose a stronger password.';
} else if (e.code == 'invalid-email') {
message = 'Please enter a valid email.';
}

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text(message)),
);

} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e')),
);

} finally {
if (mounted) {
setState(() => _loading = false);
}
}
}

@override
void dispose() {
_nameController.dispose();
_emailController.dispose();
_passwordController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
body: Stack(
fit: StackFit.expand,
children: [
// Background Image
Image.network(
'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=1200',
fit: BoxFit.cover,
errorBuilder: (context, error, stackTrace) {
return Container(
color: const Color(0xFF182B49),
);
},
),

// Dark Overlay
Container(
color: Colors.black.withOpacity(0.65),
),

// Signup Form
SafeArea(
child: Center(
child: SingleChildScrollView(
padding: const EdgeInsets.all(22),
child: Form(
key: _formKey,
child: Column(
children: [
const Icon(
Icons.school_rounded,
size: 70,
color: Colors.white,
),

const SizedBox(height: 12),

const Text(
'Create Account',
style: TextStyle(
fontSize: 30,
fontWeight: FontWeight.bold,
color: Colors.white,
),
),

const SizedBox(height: 8),

const Text(
'Join Smart Study Companion',
style: TextStyle(
color: Colors.white70,
fontSize: 16,
),
),

const SizedBox(height: 30),

// Form Card
Container(
padding: const EdgeInsets.all(22),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.94),
borderRadius: BorderRadius.circular(22),
),
child: Column(
children: [
TextFormField(
controller: _nameController,
decoration: const InputDecoration(
labelText: 'Full Name',
prefixIcon: Icon(Icons.person),
border: OutlineInputBorder(),
),
validator: (value) {
if (value == null ||
value.trim().isEmpty) {
return 'Enter your name';
}
return null;
},
),

const SizedBox(height: 18),

TextFormField(
controller: _emailController,
keyboardType: TextInputType.emailAddress,
decoration: const InputDecoration(
labelText: 'Email',
prefixIcon: Icon(Icons.email),
border: OutlineInputBorder(),
),
validator: (value) {
if (value == null ||
!RegExp(
r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
).hasMatch(value.trim())) {
return 'Enter a valid email';
}
return null;
},
),

const SizedBox(height: 18),

TextFormField(
controller: _passwordController,
obscureText: _obscurePassword,
decoration: InputDecoration(
labelText: 'Password',
prefixIcon: const Icon(Icons.lock),
suffixIcon: IconButton(
icon: Icon(
_obscurePassword
? Icons.visibility
    : Icons.visibility_off,
),
onPressed: () {
setState(() {
_obscurePassword =
!_obscurePassword;
});
},
),
border: const OutlineInputBorder(),
),
validator: (value) {
if (value == null ||
value.length < 6) {
return 'Password must be at least 6 characters';
}
return null;
},
),

const SizedBox(height: 25),

SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor:
const Color(0xFF6750A4),
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius:
BorderRadius.circular(12),
),
),
onPressed:
_loading ? null : _signup,
child: _loading
? const CircularProgressIndicator(
color: Colors.white,
)
    : const Text(
'Create Account',
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
),
),
),
),
],
),
),

const SizedBox(height: 18),

TextButton(
onPressed: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (_) => const LoginScreen(),
),
);
},
child: const Text(
'Already have an account? Login',
style: TextStyle(
color: Colors.white,
fontSize: 15,
),
),
),
],
),
),
),
),
),
],
),
);
}
}
