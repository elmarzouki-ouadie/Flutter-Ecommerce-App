import 'package:flutter/material.dart';
import '../widgets/auth_text_field.dart';
import '../services/session.dart';
import 'product_list_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    // ⏳ Petit délai UX (facultatif)
    await Future.delayed(const Duration(milliseconds: 400));

    // 🗂️ Renseigner la session pour que ProfileScreen affiche les infos
    // ProfileScreen lit:
    //  - UserSession.firstName => Nom
    //  - UserSession.lastName  => Email
    //
    // Si aucun nom n’est encore stocké (ex: login direct), on déduit un nom lisible
    // à partir de l’email (avant le '@'), sinon on conserve le nom existant.
    final email = _emailCtrl.text.trim();
    String inferredName =
        UserSession.firstName ??
        (email.contains('@')
            ? email.split('@').first.replaceAll('.', ' ')
            : 'Utilisateur');

    UserSession.firstName = inferredName;
    UserSession.lastName = email;

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Connexion réussie ✅')));

    // 🚀 Aller à la page d’accueil (produits) et vider la pile
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ProductListScreen()),
      (route) => false,
    );

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                shrinkWrap: true,
                children: [
                  const SizedBox(height: 12),
                  AuthTextField(
                    controller: _emailCtrl,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  AuthTextField(
                    controller: _passCtrl,
                    label: 'Password',
                    obscure: true,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Log in'),
                    ),
                  ),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignupScreen(),
                              ),
                            );
                          },
                    child: const Text("Create an account"),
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
