import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_loja__flutter/core/providers/store_auth_provider.dart';
import 'package:ecommerce_loja__flutter/core/services/store_auth_service.dart';
import 'package:ecommerce_loja__flutter/features/auth/screens/store_register_screen.dart';

class StoreLoginScreen extends StatefulWidget {
  const StoreLoginScreen({super.key});

  @override
  State<StoreLoginScreen> createState() => _StoreLoginScreenState();
}

class _StoreLoginScreenState extends State<StoreLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final StoreAuthService _authService = StoreAuthService();

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await _authService.login(
        _emailController.text,
        _passwordController.text,
      );

      if (mounted) {
        Provider.of<StoreAuthProvider>(context, listen: false).login(response);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Bem-vindo de volta!'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Erro: ${e.toString().replaceAll("Exception: ", "")}'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrar na Loja')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.storefront, size: 80, color: Colors.indigo),
              const SizedBox(height: 24),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                    labelText: 'E-mail', border: OutlineInputBorder()),
                validator: (v) => v!.contains('@') ? null : 'E-mail inválido',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                    labelText: 'Senha', border: OutlineInputBorder()),
                obscureText: true,
                validator: (v) => v!.length < 3 ? 'Senha muito curta' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('ENTRAR'),
                ),
              ),
              TextButton(
                onPressed: () {
                  // Navegar para o Registo
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const StoreRegisterScreen()),
                  );
                },
                child: const Text('Não tem conta? Crie uma agora'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
