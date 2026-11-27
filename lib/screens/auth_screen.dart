import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/brand_header.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = true;
  bool _loading = false;
  String _role = 'student';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_signUp) {
        await AuthService().signUp(name: _name.text, email: _email.text, password: _password.text, role: _role);
      } else {
        await AuthService().signIn(email: _email.text, password: _password.text);
      }
    } on Exception catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandHeader(),
                    const SizedBox(height: 34),
                    Text(_signUp ? 'Create your account' : 'Welcome back', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(_signUp ? 'Report campus issues in just a few taps.' : 'Log in to continue to CampusFix.', style: const TextStyle(color: Color(0xFF718096))),
                    const SizedBox(height: 26),
                    if (_signUp) ...[
                      TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full name', hintText: 'e.g. Maya Johnson'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter your name' : null),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', hintText: 'name@university.edu'), validator: (value) => value != null && value.contains('@') ? null : 'Enter a valid email'),
                    const SizedBox(height: 14),
                    TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password', hintText: 'At least 8 characters'), validator: (value) => (value?.length ?? 0) >= 8 ? null : 'Use at least 8 characters'),
                    if (_signUp) ...[
                      const SizedBox(height: 18),
                      const Text('I am a', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      SegmentedButton<String>(segments: const [ButtonSegment(value: 'student', label: Text('Student')), ButtonSegment(value: 'staff', label: Text('Staff'))], selected: {_role}, onSelectionChanged: (value) => setState(() => _role = value.first)),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_signUp ? 'Sign up' : 'Log in')),
                    TextButton(onPressed: () => setState(() => _signUp = !_signUp), child: Text(_signUp ? 'Have an account? Log in' : 'New to CampusFix? Create account')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}