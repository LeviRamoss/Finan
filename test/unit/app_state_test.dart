import 'package:contexto_financas/data/app_storage.dart';
import 'package:contexto_financas/models/finance_context.dart';
import 'package:contexto_financas/models/transaction.dart';
import 'package:contexto_financas/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final agora = DateTime(2026, 11, 15, 12);

  Future<AppState> novoEstado(MemoryStorage storage) async {
    final s = AppState(storage: storage, relogio: () => agora);
    await s.carregar();
    return s;
  }

  test('estado inicial: sem onboarding, sem usuário, contexto Pessoal', () async {
    final s = await novoEstado(MemoryStorage());
    expect(s.carregado, isTrue);
    expect(s.onboardingVisto, isFalse);
    expect(s.usuario, isNull);
    expect(s.logado, isFalse);
    expect(s.contextoAtivo, FinanceContext.pessoal);
  });

  test('cadastro com dados de exemplo cria lançamentos, metas e participantes', () async {
    final s = await novoEstado(MemoryStorage());
    await s.cadastrar(nome: 'Marina Souza', email: 'Marina@Email.com', senha: '123456');
    expect(s.logado, isTrue);
    expect(s.usuario!.email, 'marina@email.com');
    expect(s.transacoes, isNotEmpty);
    expect(s.metas, isNotEmpty);
    expect(s.participantes.length, 2);
    // Nenhum lançamento de exemplo pode estar no futuro.
    expect(s.transacoes.every((t) => !t.data.isAfter(agora)), isTrue);
  });

  test('no dia 1º do mês os dados de exemplo já têm movimento no mês atual', () async {
    final primeiroDia = DateTime(2026, 12, 1, 8);
    final s = AppState(storage: MemoryStorage(), relogio: () => primeiroDia);
    await s.carregar();
    await s.cadastrar(nome: 'Marina', email: 'm@m.com', senha: '123456');
    final doMes = s.transacoes.where(
        (t) => t.data.year == 2026 && t.data.month == 12);
    expect(doMes, isNotEmpty);
    expect(s.transacoes.every((t) => !t.data.isAfter(primeiroDia)), isTrue);
  });

  test('cadastro sem dados de exemplo começa vazio', () async {
    final s = await novoEstado(MemoryStorage());
    await s.cadastrar(nome: 'Rafael', email: 'r@r.com', senha: '123456', comDadosDeExemplo: false);
    expect(s.transacoes, isEmpty);
    expect(s.metas, isEmpty);
    expect(s.participantes.single.nome, 'Rafael');
  });

  test('login confere e-mail e senha (senha não é salva em texto puro)', () async {
    final storage = MemoryStorage();
    final s = await novoEstado(storage);
    await s.cadastrar(nome: 'Marina', email: 'm@m.com', senha: 'segredo1');
    await s.sair();
    expect(s.logado, isFalse);

    expect(await s.entrar('m@m.com', 'errada'), isFalse);
    expect(s.logado, isFalse);
    expect(await s.entrar(' M@M.com ', 'segredo1'), isTrue);
    expect(s.logado, isTrue);

    final salvo = await storage.read('usuario');
    expect(salvo, isNot(contains('segredo1')));
  });

  test('dados e contexto ativo persistem entre aberturas do app', () async {
    final storage = MemoryStorage();
    final s1 = await novoEstado(storage);
    await s1.concluirOnboarding();
    await s1.cadastrar(nome: 'Marina', email: 'm@m.com', senha: '123456', comDadosDeExemplo: false);
    await s1.trocarContexto(FinanceContext.empresa);
    await s1.adicionarTransacao(FinanceTransaction(
      id: 't1',
      descricao: 'Nota fiscal',
      valor: 800,
      tipo: TransactionType.receita,
      categoria: 'Serviços',
      data: agora,
      contexto: FinanceContext.empresa,
    ));

    // "Reabre" o app com o mesmo armazenamento.
    final s2 = await novoEstado(storage);
    expect(s2.onboardingVisto, isTrue);
    expect(s2.logado, isTrue);
    expect(s2.contextoAtivo, FinanceContext.empresa);
    expect(s2.transacoes.single.descricao, 'Nota fiscal');
  });

  test('o contexto ativo filtra lançamentos e metas', () async {
    final s = await novoEstado(MemoryStorage());
    await s.cadastrar(nome: 'Marina', email: 'm@m.com', senha: '123456');

    await s.trocarContexto(FinanceContext.familia);
    expect(s.transacoesDoContexto.every((t) => t.pertenceA(FinanceContext.familia)), isTrue);
    expect(s.metasDoContexto.every((m) => m.contexto == FinanceContext.familia), isTrue);
  });

  test('remover devolve o item para permitir desfazer', () async {
    final s = await novoEstado(MemoryStorage());
    await s.cadastrar(nome: 'Marina', email: 'm@m.com', senha: '123456');
    final total = s.transacoes.length;
    final alvo = s.transacoes.first;

    final removida = await s.removerTransacao(alvo.id);
    expect(s.transacoes.length, total - 1);
    await s.adicionarTransacao(removida!);
    expect(s.transacoes.length, total);
  });

  test('aporte em meta soma ao valor atual', () async {
    final s = await novoEstado(MemoryStorage());
    await s.cadastrar(nome: 'Marina', email: 'm@m.com', senha: '123456');
    final meta = s.metas.first;
    await s.contribuirMeta(meta.id, 200);
    expect(s.metas.first.valorAtual, meta.valorAtual + 200);
  });

  test('dado corrompido no armazenamento não trava o app', () async {
    final s = await novoEstado(MemoryStorage({'transacoes': '{isso não é json'}));
    expect(s.transacoes, isEmpty);
    expect(s.carregado, isTrue);
  });
}
