import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../models/finance_context.dart';
import '../../models/transaction.dart';
import '../../state/app_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/context_selector.dart';

/// Tela 6 · Novo lançamento (e edição).
///
/// Lançamento em três toques (dor D2): tipo já vem como Despesa, o foco
/// abre no valor, basta tocar na categoria e salvar. A descrição é opcional.
/// O rateio entre dois contextos é feito no próprio registro (dor D4), com um
/// Slider ligado a um ValueNotifier.
class NovoLancamentoScreen extends StatefulWidget {
  const NovoLancamentoScreen({super.key, this.idEdicao});

  /// Se vier preenchido, a tela edita o lançamento com esse id.
  final String? idEdicao;

  @override
  State<NovoLancamentoScreen> createState() => _NovoLancamentoScreenState();
}

class _NovoLancamentoScreenState extends State<NovoLancamentoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valor = TextEditingController();
  final _descricao = TextEditingController();
  final _observacao = TextEditingController();

  /// Percentual que fica no contexto principal (o resto vai para o outro).
  final _percentual = ValueNotifier<double>(70);

  TransactionType _tipo = TransactionType.despesa;
  String? _categoria;
  bool _categoriaInvalida = false;
  DateTime _data = DateTime.now();
  FinanceContext? _contextoEdicao;
  bool _rateioAtivo = false;
  FinanceContext? _contextoRateio;
  String? _pagoPor;
  bool _iniciado = false;
  bool _salvando = false;

  bool get _editando => widget.idEdicao != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;

    final state = AppScope.read(context);
    _data = state.relogio();
    if (state.participantes.isNotEmpty) _pagoPor = state.participantes.first.id;

    final id = widget.idEdicao;
    final t = id == null ? null : state.transacaoPorId(id);
    if (t != null) {
      _valor.text = Fmt.valorEditavel(t.valor);
      _descricao.text = t.descricao;
      _observacao.text = t.observacao;
      _tipo = t.tipo;
      _categoria = t.categoria;
      _data = t.data;
      _contextoEdicao = t.contexto;
      _rateioAtivo = t.temRateio;
      _contextoRateio = t.contextoRateio;
      _percentual.value = t.temRateio ? t.percentualPrincipal.toDouble() : 70;
      _pagoPor = t.pagoPorId ?? _pagoPor;
    }
  }

  @override
  void dispose() {
    _valor.dispose();
    _descricao.dispose();
    _observacao.dispose();
    _percentual.dispose();
    super.dispose();
  }

  FinanceContext _contextoPrincipal(BuildContext context) =>
      _contextoEdicao ?? AppScope.of(context).contextoAtivo;

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Data do lançamento',
    );
    if (escolhida != null) {
      setState(() => _data = DateTime(escolhida.year, escolhida.month, escolhida.day, 12));
    }
  }

  Future<void> _salvar() async {
    final state = AppScope.read(context);
    final principal = _contextoEdicao ?? state.contextoAtivo;
    setState(() => _categoriaInvalida = _categoria == null);
    final formOk = _formKey.currentState!.validate();
    final valorDigitado = Fmt.lerValor(_valor.text);
    if (!formOk || _categoria == null || valorDigitado == null || valorDigitado <= 0) return;
    if (_rateioAtivo && (_contextoRateio == null || _contextoRateio == principal)) {
      mostrarAviso(context, 'Escolha com qual contexto dividir o valor.');
      return;
    }

    setState(() => _salvando = true);
    final usaFamilia = principal == FinanceContext.familia ||
        (_rateioAtivo && _contextoRateio == FinanceContext.familia);
    final descricao = _descricao.text.trim().isEmpty ? _categoria! : _descricao.text.trim();

    final transacao = FinanceTransaction(
      id: widget.idEdicao ?? state.novoId('t'),
      descricao: descricao,
      valor: valorDigitado,
      tipo: _tipo,
      categoria: _categoria!,
      data: _data,
      contexto: principal,
      contextoRateio: _rateioAtivo ? _contextoRateio : null,
      percentualPrincipal: _rateioAtivo ? _percentual.value.round() : 100,
      pagoPorId: usaFamilia ? _pagoPor : null,
      observacao: _observacao.text.trim(),
    );

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (_editando) {
      await state.atualizarTransacao(transacao);
    } else {
      await state.adicionarTransacao(transacao);
    }
    if (!mounted) return;

    navigator.pop(transacao.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(_editando
            ? 'Lançamento atualizado'
            : 'Lançamento salvo em ${principal.label}'),
        action: SnackBarAction(
          label: 'Comprovante',
          onPressed: () => navigator.pushNamed(Routes.comprovante, arguments: transacao.id),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final principal = _contextoPrincipal(context);
    final scheme = Theme.of(context).colorScheme;
    final categorias = kCategorias[_tipo]!;
    final outrosContextos = FinanceContext.values.where((c) => c != principal).toList();
    // Se o usuário trocou o contexto principal para o mesmo do rateio,
    // o rateio passa automaticamente para outro contexto válido.
    if (_contextoRateio == principal) {
      _contextoRateio = _rateioAtivo ? outrosContextos.first : null;
    }
    final usaFamilia = principal == FinanceContext.familia ||
        (_rateioAtivo && _contextoRateio == FinanceContext.familia);

    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar lançamento' : 'Novo lançamento')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ResponsiveCenter(
            maxWidth: 640,
            // SingleChildScrollView + Column (e não ListView): todos os
            // campos ficam sempre construídos, então o Form valida todos,
            // mesmo os que estão fora da tela.
            child: SingleChildScrollView(
              key: const Key('lista-formulario-lancamento'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Contexto — mesmo lugar das outras telas (topo).
                if (_editando)
                  SegmentedButton<FinanceContext>(
                    showSelectedIcon: false,
                    segments: [
                      for (final c in FinanceContext.values)
                        ButtonSegment(value: c, label: Text(c.label), icon: Icon(c.icon, size: 18)),
                    ],
                    selected: {principal},
                    onSelectionChanged: (s) => setState(() => _contextoEdicao = s.first),
                  )
                else
                  const ContextSelector(),
                const SizedBox(height: 8),
                Text(
                  'Será salvo em ${principal.label}.',
                  key: const Key('aviso-contexto'),
                  style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),

                // 2. Tipo.
                SegmentedButton<TransactionType>(
                  key: const Key('seletor-tipo'),
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.despesa,
                      label: Text('Despesa'),
                      icon: Icon(Icons.north_east, size: 18),
                    ),
                    ButtonSegment(
                      value: TransactionType.receita,
                      label: Text('Receita'),
                      icon: Icon(Icons.south_west, size: 18),
                    ),
                  ],
                  selected: {_tipo},
                  onSelectionChanged: (s) => setState(() {
                    _tipo = s.first;
                    if (!kCategorias[_tipo]!.contains(_categoria)) _categoria = null;
                  }),
                ),
                const SizedBox(height: 16),

                // 3. Valor.
                TextFormField(
                  key: const Key('campo-valor'),
                  controller: _valor,
                  autofocus: !_editando,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(labelText: 'Valor', prefixText: 'R\$ '),
                  validator: (v) {
                    final valor = Fmt.lerValor(v ?? '');
                    if (valor == null) return 'Informe o valor';
                    if (valor <= 0) return 'O valor precisa ser maior que zero';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // 4. Categoria.
                Text('Categoria', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in categorias)
                      ChoiceChip(
                        key: Key('categoria-$c'),
                        avatar: Icon(iconeDaCategoria(c), size: 18),
                        label: Text(c),
                        selected: _categoria == c,
                        onSelected: (_) => setState(() {
                          _categoria = c;
                          _categoriaInvalida = false;
                        }),
                      ),
                  ],
                ),
                if (_categoriaInvalida)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text('Escolha uma categoria',
                        style: TextStyle(color: scheme.error, fontSize: 12)),
                  ),
                const SizedBox(height: 16),

                // 5. Descrição e data.
                TextFormField(
                  key: const Key('campo-descricao'),
                  controller: _descricao,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Descrição (opcional)',
                    hintText: 'Ex.: Conta de luz',
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: const Text('Data'),
                  subtitle: Text(Fmt.data(_data)),
                  trailing: TextButton(onPressed: _escolherData, child: const Text('Alterar')),
                ),
                const Divider(),

                // 6. Rateio entre contextos (D4).
                SwitchListTile(
                  key: const Key('switch-rateio'),
                  contentPadding: EdgeInsets.zero,
                  value: _rateioAtivo,
                  title: const Text('Dividir com outro contexto'),
                  subtitle: const Text('Ex.: internet usada no trabalho e em casa'),
                  onChanged: (v) => setState(() {
                    _rateioAtivo = v;
                    if (v && _contextoRateio == null) _contextoRateio = outrosContextos.first;
                  }),
                ),
                if (_rateioAtivo) ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final c in outrosContextos)
                        ChoiceChip(
                          key: Key('rateio-${c.name}'),
                          avatar: Icon(c.icon, size: 18),
                          label: Text(c.label),
                          selected: _contextoRateio == c,
                          onSelected: (_) => setState(() => _contextoRateio = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<double>(
                    valueListenable: _percentual,
                    builder: (context, pct, _) => Slider(
                      key: const Key('slider-rateio'),
                      value: pct,
                      min: 5,
                      max: 95,
                      divisions: 18,
                      label: '${pct.round()}% ${principal.label}',
                      onChanged: (v) => _percentual.value = v,
                    ),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge([_percentual, _valor]),
                    builder: (context, _) {
                      final valor = Fmt.lerValor(_valor.text) ?? 0;
                      final pct = _percentual.value.round();
                      final outro = _contextoRateio ?? outrosContextos.first;
                      return _ResumoRateio(
                        principal: principal,
                        outro: outro,
                        percentual: pct,
                        valor: valor,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                ],

                // 7. Quem pagou (só quando envolve a Família, D5).
                if (usaFamilia && state.participantes.isNotEmpty) ...[
                  const Divider(),
                  DropdownButtonFormField<String>(
                    key: const Key('campo-pago-por'),
                    initialValue: state.participantePorId(_pagoPor) == null ? null : _pagoPor,
                    decoration: InputDecoration(
                      labelText: _tipo == TransactionType.despesa ? 'Quem pagou' : 'Quem recebeu',
                    ),
                    items: [
                      for (final p in state.participantes)
                        DropdownMenuItem(value: p.id, child: Text(p.nome)),
                    ],
                    onChanged: (v) => setState(() => _pagoPor = v),
                  ),
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _observacao,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Observação (opcional)'),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('botao-salvar-lancamento'),
                  onPressed: _salvando ? null : _salvar,
                  icon: const Icon(Icons.check),
                  label: Text(_editando ? 'Salvar alterações' : 'Salvar lançamento'),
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

class _ResumoRateio extends StatelessWidget {
  const _ResumoRateio({
    required this.principal,
    required this.outro,
    required this.percentual,
    required this.valor,
  });

  final FinanceContext principal;
  final FinanceContext outro;
  final int percentual;
  final double valor;

  @override
  Widget build(BuildContext context) {
    Widget linha(FinanceContext c, int pct) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.color.withAlpha(90)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${c.label} · $pct%',
                    style: TextStyle(color: c.color, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(Fmt.moeda(valor * pct / 100)),
              ],
            ),
          ),
        );

    return Row(
      key: const Key('resumo-rateio'),
      children: [
        linha(principal, percentual),
        const SizedBox(width: 8),
        linha(outro, 100 - percentual),
      ],
    );
  }
}
