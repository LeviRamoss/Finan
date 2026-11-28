import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../state/app_scope.dart';
import 'auth_layout.dart';

/// Tela 3 · Cadastro.
///
/// Cria a conta local. A opção "Começar com dados de exemplo" vem marcada
/// para a demonstração; desmarcada, o app abre vazio e mostra os estados
/// vazios de cada tela.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();
  bool _dadosDeExemplo = true;
  bool _ocultarSenha = true;
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final navigator = Navigator.of(context);
    await AppScope.read(context).cadastrar(
      nome: _nome.text,
      email: _email.text,
      senha: _senha.text,
      comDadosDeExemplo: _dadosDeExemplo,
    );
    // Volta para a raiz; o RootGate já mostra o app.
    navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final jaTemConta = state.usuario != null;

    return AuthLayout(
      titulo: 'Criar conta',
      subtitulo: 'Leva menos de um minuto. Seus dados ficam guardados neste aparelho.',
      mostrarVoltar: Navigator.of(context).canPop(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('cadastro-nome'),
              controller: _nome,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) {
                final nome = (v ?? '').trim();
                if (nome.isEmpty) return 'Informe seu nome';
                if (nome.length < 2) return 'Nome muito curto';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('cadastro-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.mail_outline)),
              validator: validarEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('cadastro-senha'),
              controller: _senha,
              obscureText: _ocultarSenha,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Senha',
                helperText: 'Mínimo de 6 caracteres',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _ocultarSenha ? 'Mostrar senha' : 'Ocultar senha',
                  icon: Icon(_ocultarSenha ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _ocultarSenha = !_ocultarSenha),
                ),
              ),
              validator: (v) =>
                  (v == null || v.length < 6) ? 'A senha precisa ter ao menos 6 caracteres' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('cadastro-confirmacao'),
              controller: _confirmacao,
              obscureText: _ocultarSenha,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Confirmar senha',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              validator: (v) => v != _senha.text ? 'As senhas não conferem' : null,
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('cadastro-exemplo'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _dadosDeExemplo,
              onChanged: (v) => setState(() => _dadosDeExemplo = v ?? false),
              title: const Text('Começar com dados de exemplo'),
              subtitle: const Text('Útil para conhecer o app. Dá para apagar depois.'),
            ),
            if (jaTemConta)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Atenção: já existe uma conta neste aparelho. Criar outra substitui a anterior.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('botao-cadastrar'),
              onPressed: _salvando ? null : _cadastrar,
              child: const Text('Criar conta'),
            ),
            if (jaTemConta && !Navigator.of(context).canPop()) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pushNamed(Routes.login),
                child: const Text('Já tenho conta'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
