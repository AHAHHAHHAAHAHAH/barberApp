import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController(); // Solo per la registrazione
  bool _isLogin = true; // Toggle tra Login e Registrazione
  bool _isLoading = false;

  void _submit() async {
    setState(() => _isLoading = true);
    final auth = ref.read(authNotifierProvider.notifier);
    
    try {
      if (_isLogin) {
        await auth.login(_emailController.text.trim(), _passwordController.text.trim());
      } else {
        await auth.register(_emailController.text.trim(), _passwordController.text.trim(), _nameController.text.trim());
      }
      // Se va a buon fine, il GoRouter intercetta il cambio di stato e ci sposta in automatico!
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Errore: ${e.toString()}')),);
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isLogin ? 'Bentornato' : 'Crea Account',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (!_isLogin) ...[
                TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nome Completo')),
                const SizedBox(height: 16),
              ],
              TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 16),
              TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading ? const CircularProgressIndicator() : Text(_isLogin ? 'Accedi' : 'Registrati'),
              ),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(_isLogin ? 'Non hai un account? Registrati' : 'Hai già un account? Accedi'),
              )
            ],
          ),
        ),
      ),
    );
  }
}