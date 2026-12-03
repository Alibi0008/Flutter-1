import 'package:flutter/material.dart';

import 'validators.dart';

class WarmupFormScreen extends StatefulWidget {
  const WarmupFormScreen({super.key});

  @override
  State<WarmupFormScreen> createState() => _WarmupFormScreenState();
}

class _WarmupFormScreenState extends State<WarmupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Submitted ${_email.text.trim()}')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Warm-up 3: Form')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: validateEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            validator: validatePassword,
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _submit, child: const Text('Submit')),
        ],
      ),
    ),
  );
}
