import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/finance_context.dart';
import '../../models/participant.dart';
import '../../services/finance_calculator.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/context_selector.dart';

/// Tela 10 · Divisão conjunta da Família (dor D5).
///
/// As despesas do mês são divididas na proporção da renda de cada
/// participante. A tela mostra quanto cada um deveria pagar, quanto pagou e
/// quem precisa acertar com quem.
class DivisaoScreen extends StatefulWidget {
  const DivisaoScreen({super.key});

  @override
  State<DivisaoScreen> createState() => _DivisaoScreenState();
}

class _DivisaoScreenState extends State<DivisaoScreen> {
  DateTime? _mes;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final agora = state.relogio();
    final mes = _mes ?? DateTime(agora.year, agora.month);
    final podeAvancar = mes.isBefore(DateTime(agora.year, agora.month));
    final participantes = state.participantes;
    final despesas = FinanceCalculator.saidasDoMes(state.transacoes, FinanceContext.familia, mes);
    final divisao = FinanceCalculator.divisaoProporcional(state.transacoes, participantes, mes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Divisão conjunta'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: ContextBadge(ctx: FinanceContext.familia),
          ),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Mês anterior',
                  onPressed: () => setState(() => _mes = DateTime(mes.year, mes.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    Fmt.mesAno(mes),
                    key: const Key('mes-divisao'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Próximo mês',
                  onPressed: podeAvancar
                      ? () => setState(() => _mes = DateTime(mes.year, mes.month + 1))
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Despesas da casa no mês'),
                  const SizedBox(height: 4),
                  Text(Fmt.moeda(despesas),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    'Regra: cada pessoa paga na proporção da própria renda. '
                    'Quem ganha mais contribui com mais.',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SectionHeader(titulo: 'Como fica a divisão'),
            if (participantes.isEmpty)
              EmptyState(
                icone: Icons.group_add_outlined,
                titulo: 'Nenhum participante',
                mensagem: 'Adicione as pessoas que dividem o orçamento da casa.',
                acaoTexto: 'Adicionar participante',
                onAcao: () => _editarParticipante(context, null),
              )
            else if (despesas == 0)
              const EmptyState(
                icone: Icons.event_available_outlined,
                titulo: 'Sem despesas neste mês',
                mensagem: 'Quando houver despesas da Família, a divisão aparece aqui.',
              )
            else
              for (final s in divisao) ...[
                _CartaoParticipante(status: s),
                const SizedBox(height: 8),
              ],
            SectionHeader(
              titulo: 'Participantes e renda',
              acao: 'Adicionar',
              onAcao: () => _editarParticipante(context, null),
            ),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final p in participantes)
                    ListTile(
                      key: Key('participante-${p.id}'),
                      leading: CircleAvatar(child: Text(p.nome.isEmpty ? '?' : p.nome[0])),
                      title: Text(p.nome),
                      subtitle: Text('Renda mensal: ${Fmt.moeda(p.renda)}'),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editarParticipante(context, p),
                    ),
                  if (participantes.isEmpty)
                    const ListTile(title: Text('Ninguém cadastrado ainda.')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarParticipante(BuildContext context, Participant? p) async {
    final state = AppScope.read(context);
    final resultado = await showDialog<Participant?>(
      context: context,
      builder: (_) => _ParticipanteDialog(participante: p, novoId: state.novoId('p')),
    );
    if (resultado == null) return;
    if (resultado.nome.isEmpty) {
      await state.removerParticipante(resultado.id);
    } else {
      await state.salvarParticipante(resultado);
    }
  }
}

class _CartaoParticipante extends StatelessWidget {
  const _CartaoParticipante({required this.status});

  final ShareStatus status;

  @override
  Widget build(BuildContext context) {
    final s = status;
    final acerto = s.saldoAcerto;
    final emDia = acerto.abs() < 0.01;
    final String mensagem;
    final Color cor;
    if (emDia) {
      mensagem = 'Em dia';
      cor = AppTheme.receitaCor;
    } else if (acerto > 0) {
      mensagem = 'Pagou a mais: tem ${Fmt.moeda(acerto)} a receber';
      cor = AppTheme.receitaCor;
    } else {
      mensagem = 'Falta acertar ${Fmt.moeda(-acerto)}';
      cor = AppTheme.despesaCor;
    }

    return AppCard(
      key: Key('divisao-${s.participante.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                child: Text(s.participante.nome.isEmpty ? '?' : s.participante.nome[0]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(s.participante.nome,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              Text('${Fmt.percentual(s.proporcao)} da renda',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: s.progresso, minHeight: 10),
          ),
          const SizedBox(height: 8),
          Text('Pagou ${Fmt.moeda(s.pago)} de ${Fmt.moeda(s.devido)} que cabem a ele(a)'),
          const SizedBox(height: 4),
          Text(mensagem, style: TextStyle(color: cor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Diálogo para criar ou editar um participante. Devolver nome vazio
/// significa "remover".
class _ParticipanteDialog extends StatefulWidget {
  const _ParticipanteDialog({required this.participante, required this.novoId});

  final Participant? participante;
  final String novoId;

  @override
  State<_ParticipanteDialog> createState() => _ParticipanteDialogState();
}

class _ParticipanteDialogState extends State<_ParticipanteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _renda;

  @override
  void initState() {
    super.initState();
    _nome = TextEditingController(text: widget.participante?.nome ?? '');
    _renda = TextEditingController(
      text: widget.participante == null ? '' : Fmt.valorEditavel(widget.participante!.renda),
    );
  }

  @override
  void dispose() {
    _nome.dispose();
    _renda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.participante != null;
    return AlertDialog(
      title: Text(editando ? 'Editar participante' : 'Novo participante'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('campo-nome-participante'),
              controller: _nome,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('campo-renda-participante'),
              controller: _renda,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: const InputDecoration(labelText: 'Renda mensal', prefixText: 'R\$ '),
              validator: (v) {
                final valor = Fmt.lerValor(v ?? '');
                if (valor == null || valor < 0) return 'Informe a renda (pode ser 0)';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        if (editando)
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              Participant(id: widget.participante!.id, nome: '', renda: 0),
            ),
            child: const Text('Remover'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              Participant(
                id: widget.participante?.id ?? widget.novoId,
                nome: _nome.text.trim(),
                renda: Fmt.lerValor(_renda.text)!,
              ),
            );
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
