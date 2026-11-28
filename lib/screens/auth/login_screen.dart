import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../state/app_scope.dart';
import 'auth_layout.dart';

/// Tela 2 · Login.
///
/// Autenticação local (o tema não exige backend): confere e-mail e o hash
/// da senha salvos no aparelho. Erros aparecem junto do campo, com
/// mensagem clara.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _ocultarSenha = true;
  bool _entrando = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() => _erro = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _entrando = true);
    final ok = await AppScope.read(context).entrar(_email.text, _senha.text);
    if (!mounted) return;
    setState(() {
      _entrando = false;
      if (!ok) _erro = 'E-mail ou senha incorretos.';
    });
    // Com sucesso, o RootGate troca sozinho para o app.
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AppScope.of(context).usuario;
    return AuthLayout(
      titulo: usuario == null ? 'Entrar' : 'Bem-vindo de volta, ${usuario.primeiroNome}',
      subtitulo: 'Seu dinheiro pessoal, da empresa e da família, cada um no seu lugar.',
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('login-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                validator: validarEmail,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('login-senha'),
                controller: _senha,
                obscureText: _ocultarSenha,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _entrar(),
                decoration: InputDecoration(
                  labelText: 'Senha',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _ocultarSenha ? 'Mostrar senha' : 'Ocultar senha',
                    icon: Icon(_ocultarSenha ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _ocultarSenha = !_ocultarSenha),
                  ),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Informe a senha' : null,
              ),
              if (_erro != null) ...[
                const SizedBox(height: 12),
                Text(
                  _erro!,
                  key: const Key('login-erro'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('botao-entrar'),
                onPressed: _entrando ? null : _entrar,
                child: _entrando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Entrar'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Nesta versão a conta fica só no aparelho. '
                        'Crie uma nova conta para redefinir.'),
                  ),
                ),
                child: const Text('Esqueci minha senha'),
              ),
              const Divider(height: 32),
              OutlinedButton(
                key: const Key('ir-cadastro'),
                onPressed: () => Navigator.of(context).pushNamed(Routes.cadastro),
                child: const Text('Criar uma conta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
