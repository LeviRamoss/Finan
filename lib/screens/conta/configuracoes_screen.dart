import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../models/finance_context.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../auth/auth_layout.dart';

/// Tela 5 · Configurações da conta.
///
/// Perfil, participantes da Família, dados de exemplo (para a demonstração),
/// limpeza de dados (para mostrar os estados vazios), rever introdução e sair.
class ConfiguracoesScreen extends StatelessWidget {
  const ConfiguracoesScreen({super.key});

  Future<bool> _confirmar(BuildContext context, String titulo, String texto, String acao) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(acao)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _editarPerfil(BuildContext context) async {
    final state = AppScope.read(context);
    final u = state.usuario;
    if (u == null) return;
    final resultado = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _PerfilDialog(nome: u.nome, email: u.email),
    );
    if (resultado == null) return;
    await state.atualizarPerfil(nome: resultado.$1, email: resultado.$2);
    if (context.mounted) mostrarAviso(context, 'Perfil atualizado');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final u = state.usuario;
    final scheme = Theme.of(context).colorScheme;

    return ResponsiveCenter(
      maxWidth: 720,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: scheme.primary,
                  child: Text(
                    (u?.nome.isNotEmpty ?? false) ? u!.nome[0].toUpperCase() : '?',
                    style: TextStyle(color: scheme.onPrimary, fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u?.nome ?? '-',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text(u?.email ?? '', style: TextStyle(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('editar-perfil'),
                  tooltip: 'Editar perfil',
                  onPressed: () => _editarPerfil(context),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
          ),
          const SectionHeader(titulo: 'Contextos'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final c in FinanceContext.values)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: c.color,
                      child: Icon(c.icon, color: Colors.white, size: 20),
                    ),
                    title: Text(c.label),
                    subtitle: Text(
                      '${state.transacoes.where((t) => t.pertenceA(c)).length} lançamento(s) · '
                      '${state.metas.where((m) => m.contexto == c).length} meta(s)',
                    ),
                    trailing: state.contextoAtivo == c
                        ? const Chip(label: Text('Ativo'), visualDensity: VisualDensity.compact)
                        : TextButton(
                            onPressed: () => state.trocarContexto(c),
                            child: const Text('Ativar'),
                          ),
                  ),
              ],
            ),
          ),
          const SectionHeader(titulo: 'Família'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              key: const Key('config-participantes'),
              leading: const Icon(Icons.group_outlined),
              title: const Text('Participantes e renda'),
              subtitle: Text('${state.participantes.length} pessoa(s) dividindo o orçamento'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                state.trocarContexto(FinanceContext.familia);
                Navigator.of(context).pushNamed(Routes.divisao);
              },
            ),
          ),
          const SectionHeader(titulo: 'Dados'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  key: const Key('config-exemplo'),
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Carregar dados de exemplo'),
                  subtitle: const Text('Substitui os dados atuais por seis meses de exemplo'),
                  onTap: () async {
                    final ok = await _confirmar(context, 'Carregar dados de exemplo?',
                        'Os lançamentos e metas atuais serão substituídos.', 'Carregar');
                    if (!ok) return;
                    await state.carregarDadosDeExemplo();
                    if (context.mounted) mostrarAviso(context, 'Dados de exemplo carregados');
                  },
                ),
                ListTile(
                  key: const Key('config-apagar'),
                  leading: Icon(Icons.delete_sweep_outlined, color: scheme.error),
                  title: Text('Apagar lançamentos e metas', style: TextStyle(color: scheme.error)),
                  subtitle: const Text('Não dá para desfazer'),
                  onTap: () async {
                    final ok = await _confirmar(context, 'Apagar tudo?',
                        'Todos os lançamentos e metas dos três contextos serão apagados.', 'Apagar');
                    if (!ok) return;
                    await state.apagarDados();
                    if (context.mounted) mostrarAviso(context, 'Dados apagados');
                  },
                ),
              ],
            ),
          ),
          const SectionHeader(titulo: 'Aplicativo'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.slideshow_outlined),
                  title: const Text('Rever introdução'),
                  onTap: () => Navigator.of(context).pushNamed(Routes.onboarding),
                ),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Sobre'),
                  subtitle: Text('Contexto Finanças 1.0.0 · Projeto de UX Design e '
                      'Prototipação de Interfaces'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            key: const Key('botao-sair'),
            onPressed: () async {
              final ok = await _confirmar(context, 'Sair da conta?',
                  'Seus dados continuam salvos neste aparelho.', 'Sair');
              if (ok) await state.sair();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}

class _PerfilDialog extends StatefulWidget {
  const _PerfilDialog({required this.nome, required this.email});

  final String nome;
  final String email;

  @override
  State<_PerfilDialog> createState() => _PerfilDialogState();
}

class _PerfilDialogState extends State<_PerfilDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.nome);
  late final _email = TextEditingController(text: widget.email);

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar perfil'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'E-mail'),
              validator: validarEmail,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, (_nome.text, _email.text));
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
