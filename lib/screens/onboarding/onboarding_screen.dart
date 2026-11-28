import 'package:flutter/material.dart';

import '../../models/finance_context.dart';
import '../../state/app_scope.dart';

/// Tela 1 · Onboarding.
///
/// Apresenta a ideia central em três passos curtos: os três contextos, o
/// seletor que acompanha todas as telas e o rateio. Pode ser pulado.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Pagina {
  const _Pagina({required this.titulo, required this.texto, required this.visual});
  final String titulo;
  final String texto;
  final Widget visual;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _pagina = 0;

  static final _paginas = [
    const _Pagina(
      titulo: 'Três contextos, um só app',
      texto: 'Pessoal, Empresa e Família ficam separados. '
          'O dinheiro de um nunca se mistura com o do outro.',
      visual: _TresContextos(),
    ),
    const _Pagina(
      titulo: 'Escolha o contexto uma vez',
      texto: 'O seletor fica sempre no topo e a cor do app muda junto. '
          'Você sempre sabe onde está lançando.',
      visual: _SeletorIlustrado(),
    ),
    const _Pagina(
      titulo: 'Gasto dividido? Divida no lançamento',
      texto: 'A internet que serve ao trabalho e à casa pode ir 70% para a '
          'Empresa e 30% para o Pessoal, sem retrabalho no fim do mês.',
      visual: _RateioIlustrado(),
    ),
  ];

  bool get _ultima => _pagina == _paginas.length - 1;

  Future<void> _concluir() async {
    final navigator = Navigator.of(context);
    await AppScope.read(context).concluirOnboarding();
    // Se veio das Configurações ("Rever introdução"), volta para lá.
    if (navigator.canPop()) navigator.pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    key: const Key('botao-pular'),
                    onPressed: _concluir,
                    child: const Text('Pular'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _paginas.length,
                    onPageChanged: (i) => setState(() => _pagina = i),
                    itemBuilder: (context, i) {
                      final p = _paginas[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(fit: BoxFit.scaleDown, child: p.visual),
                            const SizedBox(height: 40),
                            Text(
                              p.titulo,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              p.texto,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _paginas.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _pagina ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _pagina ? scheme.primary : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('botao-onboarding'),
                      onPressed: _ultima
                          ? _concluir
                          : () => _controller.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              ),
                      child: Text(_ultima ? 'Começar' : 'Próximo'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TresContextos extends StatelessWidget {
  const _TresContextos();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final c in FinanceContext.values)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: c.color.withAlpha(35),
                  child: Icon(c.icon, size: 34, color: c.color),
                ),
                const SizedBox(height: 8),
                Text(c.label, style: TextStyle(color: c.color, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    );
  }
}

class _SeletorIlustrado extends StatelessWidget {
  const _SeletorIlustrado();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in FinanceContext.values)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: c == FinanceContext.empresa ? c.color.withAlpha(40) : null,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  Icon(c.icon, size: 18, color: c.color),
                  const SizedBox(width: 6),
                  Text(c.label, style: TextStyle(color: c.color, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RateioIlustrado extends StatelessWidget {
  const _RateioIlustrado();

  @override
  Widget build(BuildContext context) {
    final empresa = FinanceContext.empresa.color;
    final pessoal = FinanceContext.pessoal.color;
    return SizedBox(
      width: 280,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                Expanded(flex: 7, child: Container(height: 28, color: empresa)),
                Expanded(flex: 3, child: Container(height: 28, color: pessoal)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('Empresa 70%', style: TextStyle(color: empresa, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('Pessoal 30%', style: TextStyle(color: pessoal, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
