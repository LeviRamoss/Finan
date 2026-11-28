import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../models/finance_context.dart';
import '../../models/goal.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/goal_card.dart';

/// Tela 9 · Metas orçamentárias do contexto ativo (dor D6).
///
/// Toda meta tem prazo, responsável e mostra a próxima parcela mensal
/// necessária para ser cumprida no prazo.
class MetasScreen extends StatelessWidget {
  const MetasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ctx = state.contextoAtivo;
    final metas = state.metasDoContexto;
    final agora = state.relogio();

    final guardado = metas.fold<double>(0, (s, m) => s + m.valorAtual);
    final alvo = metas.fold<double>(0, (s, m) => s + m.valorAlvo);
    final parcelaTotal = metas.fold<double>(0, (s, m) => s + m.proximaParcela(agora));

    return ResponsiveCenter(
      maxWidth: 900,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (metas.isNotEmpty) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Metas de ${ctx.label}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: alvo == 0 ? 0 : (guardado / alvo).clamp(0, 1).toDouble(),
                      minHeight: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${Fmt.moeda(guardado)} guardados de ${Fmt.moeda(alvo)}'),
                  const SizedBox(height: 4),
                  Text(
                    'Para cumprir todas no prazo: ${Fmt.moeda(parcelaTotal)} por mês',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (ctx == FinanceContext.familia) ...[
            AppCard(
              key: const Key('atalho-divisao'),
              onTap: () => Navigator.of(context).pushNamed(Routes.divisao),
              child: const Row(
                children: [
                  Icon(Icons.balance_outlined),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Divisão conjunta: quanto cada um paga, proporcional à renda'),
                  ),
                  Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text('${metas.length} meta(s)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              FilledButton.tonalIcon(
                key: const Key('botao-nova-meta'),
                onPressed: () => _abrirNovaMeta(context),
                icon: const Icon(Icons.add),
                label: const Text('Nova meta'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (metas.isEmpty)
            EmptyState(
              key: const Key('metas-vazio'),
              icone: Icons.flag_outlined,
              titulo: 'Nenhuma meta em ${ctx.label}',
              mensagem: 'Metas com prazo e responsável deixam claro quem faz o quê '
                  'e quanto falta guardar por mês.',
              acaoTexto: 'Criar meta',
              onAcao: () => _abrirNovaMeta(context),
            )
          else
            LayoutBuilder(
              builder: (context, c) {
                final colunas = c.maxWidth >= 700 ? 2 : 1;
                final largura = (c.maxWidth - (colunas - 1) * 12) / colunas;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final m in metas)
                      SizedBox(
                        width: largura,
                        child: GoalCard(
                          meta: m,
                          agora: agora,
                          onTap: () => _abrirAcoesDaMeta(context, m),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _abrirNovaMeta(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _NovaMetaSheet(),
    );
  }

  Future<void> _abrirAcoesDaMeta(BuildContext context, Goal meta) async {
    final state = AppScope.read(context);
    final resultado = await showModalBottomSheet<(String, double?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AcoesMetaSheet(meta: meta),
    );
    if (resultado == null || !context.mounted) return;
    final (acao, valor) = resultado;

    if (acao == 'aportar') {
      if (valor == null || valor <= 0) {
        mostrarAviso(context, 'Informe um valor maior que zero.');
        return;
      }
      await state.contribuirMeta(meta.id, valor);
      if (context.mounted) {
        mostrarAviso(context, '${Fmt.moeda(valor)} adicionados a "${meta.titulo}"');
      }
    } else if (acao == 'excluir') {
      await state.removerMeta(meta.id);
      if (context.mounted) mostrarAviso(context, 'Meta excluída');
    }
  }
}

/// Folha com as ações de uma meta: guardar dinheiro ou excluir.
/// Devolve (ação, valor) para quem abriu.
class _AcoesMetaSheet extends StatefulWidget {
  const _AcoesMetaSheet({required this.meta});

  final Goal meta;

  @override
  State<_AcoesMetaSheet> createState() => _AcoesMetaSheetState();
}

class _AcoesMetaSheetState extends State<_AcoesMetaSheet> {
  final _valor = TextEditingController();

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meta = widget.meta;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(meta.titulo, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Faltam ${Fmt.moeda(meta.faltante)}'),
          const SizedBox(height: 16),
          TextField(
            key: const Key('campo-aporte'),
            controller: _valor,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: const InputDecoration(
              labelText: 'Valor a guardar agora',
              prefixText: 'R\$ ',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('botao-aportar'),
            onPressed: () => Navigator.pop(context, ('aportar', Fmt.lerValor(_valor.text))),
            child: const Text('Adicionar à meta'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => Navigator.pop(context, ('excluir', null)),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Excluir meta'),
          ),
        ],
      ),
    );
  }
}

/// Formulário de nova meta em uma folha inferior.
class _NovaMetaSheet extends StatefulWidget {
  const _NovaMetaSheet();

  @override
  State<_NovaMetaSheet> createState() => _NovaMetaSheetState();
}

class _NovaMetaSheetState extends State<_NovaMetaSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _alvo = TextEditingController();
  final _atual = TextEditingController(text: '0');
  late DateTime _prazo;
  String? _responsavel;
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final state = AppScope.read(context);
    final agora = state.relogio();
    _prazo = DateTime(agora.year, agora.month + 6, agora.day);
    _responsavel = state.participantes.isNotEmpty
        ? state.participantes.first.nome
        : state.usuario?.primeiroNome;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _alvo.dispose();
    _atual.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final state = AppScope.read(context);
    final meta = Goal(
      id: state.novoId('m'),
      contexto: state.contextoAtivo,
      titulo: _titulo.text.trim(),
      valorAlvo: Fmt.lerValor(_alvo.text)!,
      valorAtual: Fmt.lerValor(_atual.text) ?? 0,
      prazo: _prazo,
      responsavel: (_responsavel ?? '').isEmpty ? 'Eu' : _responsavel!,
    );
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await state.adicionarMeta(meta);
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text('Meta "${meta.titulo}" criada')));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final nomes = <String>{
      for (final p in state.participantes) p.nome,
      if (state.usuario != null) state.usuario!.primeiroNome,
    }.toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nova meta em ${state.contextoAtivo.label}',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('campo-titulo-meta'),
                controller: _titulo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nome da meta', hintText: 'Ex.: Reserva de emergência'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Dê um nome à meta' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('campo-alvo-meta'),
                      controller: _alvo,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      decoration: const InputDecoration(labelText: 'Valor da meta', prefixText: 'R\$ '),
                      validator: (v) {
                        final valor = Fmt.lerValor(v ?? '');
                        if (valor == null || valor <= 0) return 'Informe um valor';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _atual,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      decoration: const InputDecoration(labelText: 'Já guardado', prefixText: 'R\$ '),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: nomes.contains(_responsavel) ? _responsavel : null,
                decoration: const InputDecoration(labelText: 'Responsável'),
                items: [for (final n in nomes) DropdownMenuItem(value: n, child: Text(n))],
                onChanged: (v) => setState(() => _responsavel = v),
              ),
              const SizedBox(height: 4),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: const Text('Prazo'),
                subtitle: Text(Fmt.data(_prazo)),
                trailing: TextButton(
                  onPressed: () async {
                    final agora = state.relogio();
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _prazo,
                      firstDate: agora,
                      lastDate: DateTime(agora.year + 20),
                    );
                    if (d != null) setState(() => _prazo = d);
                  },
                  child: const Text('Alterar'),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('botao-salvar-meta'),
                onPressed: _salvar,
                child: const Text('Criar meta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
