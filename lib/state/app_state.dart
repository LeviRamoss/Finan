import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/app_storage.dart';
import '../data/seed_data.dart';
import '../models/finance_context.dart';
import '../models/goal.dart';
import '../models/participant.dart';
import '../models/transaction.dart';
import '../models/user_account.dart';

/// Estado global do aplicativo.
///
/// Fica ACIMA do Navigator (ver `main.dart`), por isso o contexto ativo
/// sobrevive à troca de telas: o usuário escolhe uma vez e o contexto
/// acompanha todas as telas (decisão de interface da dor D1 no Bloco 2).
class AppState extends ChangeNotifier {
  AppState({required this.storage, DateTime Function()? relogio})
      : relogio = relogio ?? DateTime.now;

  final AppStorage storage;

  /// Fonte de "agora". Os testes passam uma data fixa.
  final DateTime Function() relogio;

  static const _kOnboarding = 'onboarding_visto';
  static const _kUsuario = 'usuario';
  static const _kLogado = 'logado';
  static const _kContexto = 'contexto_ativo';
  static const _kTransacoes = 'transacoes';
  static const _kMetas = 'metas';
  static const _kParticipantes = 'participantes';

  bool carregado = false;
  bool onboardingVisto = false;
  bool logado = false;
  UserAccount? usuario;
  FinanceContext _contextoAtivo = FinanceContext.pessoal;

  final List<FinanceTransaction> _transacoes = [];
  final List<Goal> _metas = [];
  final List<Participant> _participantes = [];

  int _seq = 0;

  FinanceContext get contextoAtivo => _contextoAtivo;
  List<FinanceTransaction> get transacoes => List.unmodifiable(_transacoes);
  List<Goal> get metas => List.unmodifiable(_metas);
  List<Participant> get participantes => List.unmodifiable(_participantes);

  /// Lançamentos do contexto ativo, do mais recente para o mais antigo.
  List<FinanceTransaction> get transacoesDoContexto {
    final lista = _transacoes.where((t) => t.pertenceA(_contextoAtivo)).toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  List<Goal> get metasDoContexto =>
      _metas.where((m) => m.contexto == _contextoAtivo).toList();

  FinanceTransaction? transacaoPorId(String id) {
    for (final t in _transacoes) {
      if (t.id == id) return t;
    }
    return null;
  }

  Participant? participantePorId(String? id) {
    if (id == null) return null;
    for (final p in _participantes) {
      if (p.id == id) return p;
    }
    return null;
  }

  String novoId(String prefixo) =>
      '$prefixo-${relogio().microsecondsSinceEpoch}-${_seq++}';

  // ---------------------------------------------------------------------------
  // Carregar e salvar
  // ---------------------------------------------------------------------------

  Future<void> carregar() async {
    onboardingVisto = (await storage.read(_kOnboarding)) == 'true';
    logado = (await storage.read(_kLogado)) == 'true';
    _contextoAtivo = FinanceContext.fromName(await storage.read(_kContexto));

    final u = await storage.read(_kUsuario);
    usuario = u == null
        ? null
        : UserAccount.fromJson(jsonDecode(u) as Map<String, dynamic>);
    if (usuario == null) logado = false;

    _transacoes
      ..clear()
      ..addAll(await _lerLista(_kTransacoes, FinanceTransaction.fromJson));
    _metas
      ..clear()
      ..addAll(await _lerLista(_kMetas, Goal.fromJson));
    _participantes
      ..clear()
      ..addAll(await _lerLista(_kParticipantes, Participant.fromJson));

    carregado = true;
    notifyListeners();
  }

  Future<List<T>> _lerLista<T>(
    String chave,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final bruto = await storage.read(chave);
    if (bruto == null || bruto.isEmpty) return [];
    try {
      final lista = jsonDecode(bruto) as List<dynamic>;
      return lista.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      // Dado corrompido não pode travar o app: começa vazio.
      return [];
    }
  }

  Future<void> _salvarDados() async {
    await storage.write(
        _kTransacoes, jsonEncode(_transacoes.map((t) => t.toJson()).toList()));
    await storage.write(_kMetas, jsonEncode(_metas.map((m) => m.toJson()).toList()));
    await storage.write(_kParticipantes,
        jsonEncode(_participantes.map((p) => p.toJson()).toList()));
  }

  // ---------------------------------------------------------------------------
  // Onboarding e autenticação
  // ---------------------------------------------------------------------------

  Future<void> concluirOnboarding() async {
    onboardingVisto = true;
    await storage.write(_kOnboarding, 'true');
    notifyListeners();
  }

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
    bool comDadosDeExemplo = true,
  }) async {
    usuario = UserAccount(
      nome: nome.trim(),
      email: email.trim().toLowerCase(),
      senhaHash: UserAccount.hashSenha(senha),
    );
    logado = true;
    _contextoAtivo = FinanceContext.pessoal;
    await storage.write(_kUsuario, jsonEncode(usuario!.toJson()));
    await storage.write(_kLogado, 'true');
    await storage.write(_kContexto, _contextoAtivo.name);

    if (comDadosDeExemplo) {
      await carregarDadosDeExemplo(notificar: false);
    } else {
      _transacoes.clear();
      _metas.clear();
      _participantes
        ..clear()
        ..add(Participant(id: SeedData.idUsuario, nome: usuario!.primeiroNome, renda: 0));
      await _salvarDados();
    }
    notifyListeners();
  }

  /// Retorna true se e-mail e senha conferem com a conta salva no aparelho.
  Future<bool> entrar(String email, String senha) async {
    final u = usuario;
    if (u == null) return false;
    final ok = u.email == email.trim().toLowerCase() &&
        u.senhaHash == UserAccount.hashSenha(senha);
    if (ok) {
      logado = true;
      await storage.write(_kLogado, 'true');
      notifyListeners();
    }
    return ok;
  }

  Future<void> sair() async {
    logado = false;
    await storage.write(_kLogado, 'false');
    notifyListeners();
  }

  Future<void> atualizarPerfil({required String nome, required String email}) async {
    final u = usuario;
    if (u == null) return;
    usuario = u.copyWith(nome: nome.trim(), email: email.trim().toLowerCase());
    await storage.write(_kUsuario, jsonEncode(usuario!.toJson()));
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Contexto ativo
  // ---------------------------------------------------------------------------

  Future<void> trocarContexto(FinanceContext ctx) async {
    if (ctx == _contextoAtivo) return;
    _contextoAtivo = ctx;
    notifyListeners();
    await storage.write(_kContexto, ctx.name);
  }

  // ---------------------------------------------------------------------------
  // Lançamentos
  // ---------------------------------------------------------------------------

  Future<void> adicionarTransacao(FinanceTransaction t) async {
    _transacoes.add(t);
    notifyListeners();
    await _salvarDados();
  }

  Future<void> atualizarTransacao(FinanceTransaction t) async {
    final i = _transacoes.indexWhere((e) => e.id == t.id);
    if (i < 0) return;
    _transacoes[i] = t;
    notifyListeners();
    await _salvarDados();
  }

  /// Remove e devolve o item removido (para o botão "Desfazer").
  Future<FinanceTransaction?> removerTransacao(String id) async {
    final i = _transacoes.indexWhere((e) => e.id == id);
    if (i < 0) return null;
    final removida = _transacoes.removeAt(i);
    notifyListeners();
    await _salvarDados();
    return removida;
  }

  // ---------------------------------------------------------------------------
  // Metas
  // ---------------------------------------------------------------------------

  Future<void> adicionarMeta(Goal meta) async {
    _metas.add(meta);
    notifyListeners();
    await _salvarDados();
  }

  Future<void> contribuirMeta(String id, double valor) async {
    final i = _metas.indexWhere((m) => m.id == id);
    if (i < 0 || valor <= 0) return;
    _metas[i] = _metas[i].copyWith(valorAtual: _metas[i].valorAtual + valor);
    notifyListeners();
    await _salvarDados();
  }

  Future<void> removerMeta(String id) async {
    _metas.removeWhere((m) => m.id == id);
    notifyListeners();
    await _salvarDados();
  }

  // ---------------------------------------------------------------------------
  // Participantes da Família
  // ---------------------------------------------------------------------------

  Future<void> salvarParticipante(Participant p) async {
    final i = _participantes.indexWhere((e) => e.id == p.id);
    if (i < 0) {
      _participantes.add(p);
    } else {
      _participantes[i] = p;
    }
    notifyListeners();
    await _salvarDados();
  }

  Future<void> removerParticipante(String id) async {
    _participantes.removeWhere((p) => p.id == id);
    notifyListeners();
    await _salvarDados();
  }

  // ---------------------------------------------------------------------------
  // Dados de exemplo (para a demonstração) e limpeza
  // ---------------------------------------------------------------------------

  Future<void> carregarDadosDeExemplo({bool notificar = true}) async {
    final seed = SeedData.gerar(
      nomeUsuario: usuario?.primeiroNome ?? 'Você',
      agora: relogio(),
    );
    _transacoes
      ..clear()
      ..addAll(seed.transacoes);
    _metas
      ..clear()
      ..addAll(seed.metas);
    _participantes
      ..clear()
      ..addAll(seed.participantes);
    await _salvarDados();
    if (notificar) notifyListeners();
  }

  /// Apaga lançamentos e metas (mostra os estados vazios).
  Future<void> apagarDados() async {
    _transacoes.clear();
    _metas.clear();
    notifyListeners();
    await _salvarDados();
  }
}
