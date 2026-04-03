# The Game Awards APP

Aplicativo Flutter interativo que permite aos usuários votarem em seus jogos e categorias favoritas do The Game Awards, com um painel administrativo completo para gerenciar jogos, categorias e gêneros. O sistema oferece suporte a autenticação de usuários, votação segura e um banco de dados local robusto.

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev/)
[![Material Design](https://img.shields.io/badge/Material_Design-757575?style=flat-square&logo=material-design&logoColor=white)](https://material.io/design)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)](https://www.sqlite.org/)
[![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)](https://www.android.com/)

## Funcionalidades

- 🗳️ **Sistema de Votação Interativo** — Usuários votam em jogos favoritos em múltiplas categorias
- 👨‍💼 **Painel Administrativo** — Gerenciamento completo de jogos, categorias e gêneros
- 🔐 **Autenticação de Usuários** — Sistema de login seguro com validação
- 📊 **Banco de Dados Local** — SQLite para armazenamento offline-first
- 🎨 **Interface Material Design** — UI intuitiva e responsiva
- 🌍 **Múltiplas Categorias** — Suporte a diversas categorias de premiação
- 📱 **Cross-platform** — Compatível com Android, iOS e Web

---

## Pré-requisitos

- **Flutter SDK** (versão que suporte Dart >= 3.9.2). Verifique com `flutter --version`.
- **Android SDK + JDK** (Java 11+). Em Linux, configure `ANDROID_SDK_ROOT`.
- Para **iOS** (apenas macOS): Xcode e CocoaPods.
- Dispositivo Android ou emulador/AVD, ou browser para Web.

Observação: o `pubspec.yaml` do projeto requer `environment: sdk: ^3.9.2`, então use um Flutter compatível.

---

## Estrutura do Projeto

```
TheGameAwards_APP/
├── lib/
│   ├── main.dart                          # Entrada da aplicação
│   ├── theme.dart                         # Configuração de tema
│   ├── models/                            # Modelos de dados
│   │   ├── category.dart
│   │   ├── game.dart
│   │   ├── genre.dart
│   │   ├── user.dart
│   │   └── vote.dart
│   ├── providers/                         # State management
│   │   └── auth_provider.dart
│   ├── services/                          # Serviços de negócio
│   │   ├── auth_service.dart
│   │   ├── category_service.dart
│   │   ├── database_service.dart
│   │   ├── game_service.dart
│   │   ├── genre_service.dart
│   │   ├── user_service.dart
│   │   ├── vote_service.dart
│   │   └── data_seeder.dart
│   └── screens/                           # Telas da aplicação
│       ├── admin/                         # Telas administrativas
│       │   ├── admin_dashboard_screen.dart
│       │   ├── categories/
│       │   └── games/
│       ├── auth/                          # Telas de autenticação
│       │   └── login_screen.dart
│       ├── user/                          # Telas de usuário
│       │   ├── categories_list_screen.dart
│       │   ├── category_detail_screen.dart
│       │   ├── games_list_screen.dart
│       │   └── user_dashboard_screen.dart
│       └── shared/                        # Telas compartilhadas
│           └── filter_screen.dart
├── assets/
│   └── images/
│       └── app_icon.png
├── pubspec.yaml                           # Dependências e configuração
└── README.md                              # Este arquivo
```

### Dependências principais

```yaml
# UI & Design
google_fonts: ^6.1.0 # Fontes customizadas
cupertino_icons: ^1.0.8 # Ícones iOS/Material

# Estado e Navegação
provider: ^6.0.0 # State management
go_router: ^17.0.0 # Navegação declarativa

# Banco de Dados
sqflite: ^2.4.1 # SQLite para mobile
sqflite_common_ffi: ^2.3.6 # Suporte desktop
sqflite_common_ffi_web: ^0.4.3+2 # Suporte Web

# Utilitários
path_provider: ^2.1.5 # Acesso ao sistema de arquivos
shared_preferences: ^2.5.3 # Preferências locais
intl: 0.20.2 # Internacionalização
```

---

## Primeira Inicialização (Passo a Passo)

### 1. Verifique a instalação do Flutter

```bash
flutter --version
flutter doctor
```

Se houver problemas, o comando `flutter doctor` indicará o que corrigir.

### 2. Aceite as licenças do Android (se necessário)

```bash
flutter doctor --android-licenses
```

### 3. Navegue até a pasta do projeto e baixe as dependências

```bash
cd /caminho/para/TheGameAwards_APP
flutter pub get
```

### 4. Se o projeto não tiver as pastas de plataforma (`android/`, `ios/`), gere-as

```bash
flutter create .
flutter pub get
```

### 5. (Opcional) Inicialize o banco de dados com dados de exemplo

O projeto inclui um `data_seeder.dart` que pode ser usado para popular o banco de dados com categorias, gêneros e jogos de exemplo.

### 6. Execute o app no dispositivo/emulador padrão

```bash
flutter run
```

**Dica**: Use `flutter run -v` para mais detalhes de execução, útil para debug.

---

## Build & Geração de Executáveis

### Android

#### Gerar APK de Release (otimizado)

```bash
flutter build apk --release
```

O arquivo gerado estará em:

```
build/app/outputs/flutter-apk/app-release.apk
```

#### Instalar em um dispositivo conectado

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

#### Gerar APK de Debug (mais rápido para testes)

```bash
flutter build apk --debug
```

#### Gerar App Bundle (para Google Play Store)

```bash
flutter build appbundle --release
```

O arquivo estará em:

```
build/app/outputs/bundle/release/app-release.aab
```

### iOS (macOS)

1. Após executar `flutter pub get`, instale as dependências CocoaPods:

```bash
cd ios
pod install
cd ..
```

2. Gere o build:

```bash
flutter build ios --release
```

3. (Opcional) Abra no Xcode para ajustar provisioning profiles:

```bash
open ios/Runner.xcworkspace
```

### Web

```bash
flutter build web --release
```

Os arquivos estáticos estarão em `build/web/`.

---

## Variáveis de Ambiente (Linux)

Se o Flutter não estiver no `PATH`, adicione ao `~/.bashrc` ou `~/.profile`:

```bash
export FLUTTER_HOME="$HOME/flutter"
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export PATH="$PATH:$FLUTTER_HOME/bin:$ANDROID_SDK_ROOT/platform-tools"
```

Recarregue o shell:

```bash
source ~/.bashrc
```

---

## Problemas Comuns e Soluções

| Problema                                  | Solução                                                                              |
| ----------------------------------------- | ------------------------------------------------------------------------------------ |
| Erros de dependência nativa               | `flutter clean` e depois `flutter pub get`                                           |
| CocoaPods com erro (iOS)                  | `cd ios && pod install --repo-update && cd ..`                                       |
| Emulador não aparece em `flutter devices` | Inicie o emulador via Android Studio ou `emulator -list-avds` e `emulator -avd nome` |
| Versão Dart/Flutter incompatível          | Confirme com `flutter --version` ou faça `flutter upgrade`                           |
| Porta ocupada em debug                    | Use `flutter run -d <device_id> --debug-port 12345`                                  |
| Erro ao inicializar SQLite                | Execute `flutter clean` e recrie o projeto                                           |
| Banco de dados não migra corretamente     | Desinstale o app e execute `flutter run` novamente                                   |

---

## Desenvolvimento

### Executar com hot reload (desenvolvimento)

```bash
flutter run
```

Pressione `r` no terminal para hot reload e `R` para restart completo.

### Analisar código

```bash
flutter analyze
```

### Rodar testes (se houver)

```bash
flutter test
```

### Estrutura de navegação

O projeto utiliza `go_router` para navegação declarativa. As principais rotas são:

- `/` — Login (auth)
- `/user/dashboard` — Dashboard do usuário
- `/user/categories` — Lista de categorias para votação
- `/user/category/:id` — Detalhes da categoria e votação
- `/admin/dashboard` — Painel administrativo
- `/admin/categories` — Gerenciamento de categorias
- `/admin/games` — Gerenciamento de jogos

---

## Fluxo de Autenticação

1. Usuário inicia o app e é direcionado para a tela de login
2. Realiza login com suas credenciais
3. Após autenticação bem-sucedida, é redirecionado para o dashboard
4. Dashboard diferenciado para usuários normais e administradores

---

## Notas para Produção

- Sempre teste em modo release antes de publicar
- Verifique `flutter doctor -v` antes de builds finais
- Para Google Play, siga a [documentação oficial](https://flutter.dev/docs/deployment/android)
- Para App Store (iOS), configure certificados no Xcode
- Considere usar `flutter build` com flags de otimização se necessário
- Implemente backup seguro do banco de dados SQLite antes da produção
- Configure endpoints de API real em vez de dados locais se necessário

---

## Autores

Desenvolvido por graduandos em Ciência da Computação da Universidade Federal Fluminense (UFF), Brasil, Rio de Janeiro.


- **Danilo Rios Cerqueira Barbosa**

- **João Vitor Carvalho Cecim**

- **Miguel Barros de Azevedo**

- **Pedro Lucas Almeida dos Santos**

