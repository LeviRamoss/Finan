# Contexto Finanças

Aplicativo Flutter de **gestão financeira multicontextual** (Pessoal, Empresa e Família), desenvolvido para a disciplina de UX Design e Prototipação de Interfaces (Prof. Wallas Froes), Tema 1.

A ideia central vem do Bloco 2: a separação entre os contextos já existe na cabeça do usuário, mas falta na interface. O app trata o **contexto ativo como estado global**, o seletor fica sempre no mesmo lugar e a cor do app muda conforme o contexto.

---

## 1. Pré-requisitos

| Ferramenta | Versão usada | Como conferir |
|---|---|---|
| Flutter SDK | 3.35 ou superior (canal stable; testado no 3.50.1) | `flutter --version` |
| Dart | vem com o Flutter (3.9+) | `dart --version` |
| Git | qualquer versão recente | `git --version` |
| Navegador Chrome **ou** emulador Android **ou** celular com depuração USB | — | `flutter devices` |

Se for a primeira vez com Flutter, rode `flutter doctor` e resolva o que aparecer em vermelho antes de continuar.

## 2. Passo a passo para rodar do zero

```bash
# 1. Clonar o repositório
git clone <URL-DO-REPOSITORIO> contexto_financas
cd contexto_financas

# 2. Gerar as pastas de plataforma (android, ios, web, windows...)
#    O comando só cria os arquivos que faltam; não sobrescreve lib/ nem test/.
flutter create . --project-name contexto_financas --org br.edu.uxdesign

# 3. Baixar as dependências
flutter pub get

# 4. Conferir se o código está sem erros
flutter analyze

# 5. Rodar os testes automatizados
flutter test

# 6. Executar o app (escolha um)
flutter run -d chrome        # navegador
flutter run -d windows       # desktop Windows
flutter run                  # emulador/celular conectado
```

> Se o repositório já tiver as pastas `android/`, `web/` etc. versionadas, o passo 2 pode ser pulado.

### Sem Flutter instalado: testes e app no GitHub

O arquivo `.github/workflows/flutter.yml` faz o GitHub rodar a análise, os testes e publicar a versão web a cada push na branch `main`.

1. Crie um repositório no GitHub e envie todos os arquivos (inclusive a pasta `.github`).
2. Em **Settings → Pages → Build and deployment → Source**, escolha **GitHub Actions**.
3. Na aba **Actions**, acompanhe o fluxo "Testes e publicação". O job "Análise e testes" mostra o resultado de cada teste; o job "Publicar no GitHub Pages" mostra o link do app (`https://<usuario>.github.io/<repositorio>/`).

### Primeiro uso

1. Passe pela introdução (ou toque em **Pular**).
2. Na tela de cadastro, preencha nome, e-mail e senha (mínimo 6 caracteres).
3. Deixe marcada a opção **Começar com dados de exemplo** para abrir o app com seis meses de dados prontos para a demonstração.

Para ver os **estados vazios**, vá em **Conta → Apagar lançamentos e metas**. Para voltar aos dados da demo, **Conta → Carregar dados de exemplo**.

## 3. Estrutura do projeto

```
lib/
├── main.dart                 # ponto de entrada: cria o estado e roda o app
├── app.dart                  # MaterialApp, tema derivado do contexto e RootGate
├── core/
│   ├── app_theme.dart        # ThemeData gerado a partir da cor do contexto
│   ├── formatters.dart       # moeda (R$) e datas em português
│   └── routes.dart           # rotas nomeadas
├── models/                   # FinanceContext, FinanceTransaction, Goal, Participant, UserAccount
├── services/
│   ├── finance_calculator.dart  # regras de negócio puras (saldo, fluxo, divisão, metas)
│   └── csv_exporter.dart        # exportação CSV
├── data/
│   ├── app_storage.dart      # persistência (shared_preferences / memória nos testes)
│   └── seed_data.dart        # dados de exemplo da demonstração
├── state/
│   ├── app_state.dart        # ChangeNotifier com o contexto ativo e os dados
│   └── app_scope.dart        # InheritedNotifier que distribui o estado
├── widgets/                  # seletor de contexto, cards, gráficos (CustomPainter)...
└── screens/                  # as 13 telas, por subgrupo
test/
├── unit/                     # testes das regras de negócio e do estado
└── widget/                   # testes de interface (fluxos, validação, responsividade)
```

## 4. Telas por subgrupo

| # | Tela | Arquivo | Subgrupo |
|---|---|---|---|
| 1 | Onboarding | `screens/onboarding/onboarding_screen.dart` | Core & Onboarding |
| 2 | Login | `screens/auth/login_screen.dart` | Core & Onboarding |
| 3 | Cadastro | `screens/auth/cadastro_screen.dart` | Core & Onboarding |
| 4 | Painel do contexto | `screens/home/painel_screen.dart` | Core & Onboarding |
| 5 | Configurações da conta | `screens/conta/configuracoes_screen.dart` | Core & Onboarding |
| 6 | Novo lançamento / edição | `screens/lancamentos/novo_lancamento_screen.dart` | Transacional |
| 7 | Lista de lançamentos | `screens/lancamentos/lancamentos_screen.dart` | Transacional |
| 8 | Detalhe do lançamento | `screens/lancamentos/detalhe_lancamento_screen.dart` | Transacional |
| 9 | Metas orçamentárias | `screens/metas/metas_screen.dart` | Transacional |
| 10 | Divisão conjunta | `screens/metas/divisao_screen.dart` | Transacional |
| 11 | Relatórios / fluxo de caixa | `screens/relatorios/relatorios_screen.dart` | Relatórios & Handoff |
| 12 | Histórico mensal | `screens/relatorios/historico_screen.dart` | Relatórios & Handoff |
| 13 | Comprovante e exportação | `screens/relatorios/comprovante_screen.dart` | Relatórios & Handoff |

## 5. Dependências

Só pacotes oficiais do Flutter:

- `flutter_localizations` (SDK): calendário e textos do Material em português.
- `shared_preferences`: persistência local simples (chave-valor).
- `flutter_test` e `flutter_lints` (desenvolvimento).

Gerenciamento de estado, gráficos e exportação foram feitos com recursos nativos do Flutter (`ChangeNotifier`, `InheritedNotifier`, `CustomPainter`, `Clipboard`).

## 6. Problemas comuns

| Sintoma | Solução |
|---|---|
| `Target of URI doesn't exist: package:shared_preferences...` | Rode `flutter pub get`. |
| `No supported devices connected` | Rode `flutter devices`; para web use `flutter run -d chrome`. |
| Erro de versão do SDK no `pub get` | Atualize o Flutter: `flutter upgrade` (precisa ser 3.35+). |
| Quer começar do zero | No app: **Conta → Apagar**. No navegador: limpe os dados do site. No Android: limpe os dados do app. |

## 7. Limitações conhecidas (versão de protótipo)

- Não há servidor: conta e dados ficam só no aparelho; uma conta por aparelho.
- A exportação copia o CSV/comprovante para a área de transferência (não gera arquivo).
- Os três contextos são fixos (uma das dúvidas abertas da Matriz CSD do Bloco 2).
