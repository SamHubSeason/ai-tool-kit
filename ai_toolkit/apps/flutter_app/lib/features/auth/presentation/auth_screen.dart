"""Auth screen placeholder."""
import 'package:flutter/material.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Authenticatie'),
      ),
      body: const Center(
        child: Text('Auth screen - placeholder voor toekomstige Supabase integratie'),
      ),
    );
  }
}

