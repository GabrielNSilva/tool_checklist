# Guia de Desenvolvimento

## 🚀 Começando

### Pré-requisitos
- Flutter SDK 3.0+
- Android Studio ou VS Code
- Git
- Emulador Android ou dispositivo físico

### Configuração Inicial

1. **Clone o repositório**
```bash
git clone <url-do-repositorio>
cd tool_checklist
```

2. **Instale as dependências**
```bash
flutter pub get
```

3. **Verifique se há dispositivos disponíveis**
```bash
flutter devices
```

4. **Execute o aplicativo**
```bash
flutter run
```

## 📁 Estrutura do Projeto

```
lib/
├─ main.dart                          # Ponto de entrada e navegação principal
├─ data/
│   ├─ database_helper.dart           # Configuração do SQLite
│   ├─ models/                        # Modelos de dados
│   │   ├─ servico.dart               # Modelo de Serviço
│   │   ├─ ferramenta.dart            # Modelo de Ferramenta
│   │   └─ checklist.dart             # Modelos de Checklist
│   └─ repositories/                  # Camada de acesso a dados (DAO)
│       ├─ servico_repository.dart    # CRUD de Serviços
│       ├─ ferramenta_repository.dart # CRUD de Ferramentas
│       └─ checklist_repository.dart  # CRUD de Checklists
├─ providers/                         # Gerenciamento de estado (Provider)
│   ├─ servico_provider.dart
│   ├─ ferramenta_provider.dart
│   └─ checklist_provider.dart
├─ screens/                           # Telas do aplicativo
│   ├─ servico_list_screen.dart       # Lista de serviços
│   ├─ servico_form_screen.dart       # Formulário de serviço
│   ├─ ferramenta_list_screen.dart    # Lista de ferramentas
│   ├─ checklist_select_screen.dart   # Seleção de serviços
│   └─ checklist_screen.dart          # Visualização do checklist
└─ widgets/                           # Componentes reutilizáveis
    ├─ custom_button.dart
    └─ custom_list_item.dart
```

## 🔧 Comandos Úteis

### Desenvolvimento
```bash
# Executar em modo debug
flutter run

# Executar em modo debug com hot reload
flutter run --hot

# Executar em dispositivo específico
flutter run -d <device-id>

# Modo verbose (debug detalhado)
flutter run -v
```

### Análise e Testes
```bash
# Analisar código
flutter analyze

# Verificar formatação
flutter format --dry-run .

# Formatar código
flutter format .

# Verificar dependências desatualizadas
flutter pub outdated
```

### Build
```bash
# Build APK de debug
flutter build apk --debug

# Build APK de release
flutter build apk --release

# Build App Bundle (recomendado para Play Store)
flutter build appbundle --release

# Build com split por ABI (APKs menores)
flutter build apk --split-per-abi --release
```

### Limpeza
```bash
# Limpar cache de build
flutter clean

# Reinstalar dependências
flutter pub get
```

## 🗄️ Banco de Dados

O aplicativo usa **SQLite** para armazenamento local. O banco é criado automaticamente na primeira execução.

### Localização do Banco
- Android: `/data/data/com.example.tool_checklist/databases/tool_checklist.db`

### Visualizar Banco (Debug)
Para inspecionar o banco durante desenvolvimento:

1. Acesse o device via adb:
```bash
adb shell
run-as com.example.tool_checklist
cd databases
cat tool_checklist.db
```

2. Ou copie para o computador:
```bash
adb exec-out run-as com.example.tool_checklist cat databases/tool_checklist.db > local_db.db
```

## 🎨 Customização de Cores

As cores principais estão definidas em `main.dart`:

```dart
theme: ThemeData(
  primarySwatch: Colors.blue,  // Cor principal
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,    // Cor base do tema
    brightness: Brightness.light,
  ),
),
```

## 📱 Testando em Dispositivo Físico

1. Ative o modo desenvolvedor no Android
2. Ative a depuração USB
3. Conecte o dispositivo via USB
4. Execute:
```bash
flutter devices  # Verifique se o dispositivo aparece
flutter run
```

## 🐛 Debug

### Ver logs em tempo real
```bash
flutter logs
```

### Debug no VS Code
1. Abra o projeto
2. Pressione F5
3. Selecione o dispositivo

### Debug no Android Studio
1. Abra o projeto
2. Clique em "Run" > "Debug 'main.dart'"
3. Selecione o dispositivo

## 🔄 Adicionando Novas Dependências

1. Adicione no `pubspec.yaml`:
```yaml
dependencies:
  nova_dependencia: ^1.0.0
```

2. Execute:
```bash
flutter pub get
```

## 📊 Arquitetura

O app segue uma arquitetura em camadas:

1. **UI Layer** (screens + widgets)
   - Responsável pela interface do usuário
   - Utiliza Provider para gerenciamento de estado

2. **Business Logic Layer** (providers)
   - Gerencia estado da aplicação
   - Orquestra chamadas aos repositórios

3. **Data Layer** (repositories + models)
   - Acesso ao banco de dados
   - Transformação de dados

4. **Database Layer** (database_helper)
   - Configuração e inicialização do SQLite

## 🚀 Fluxo de Dados

```
UI (Screen) 
    ↓ (user action)
Provider 
    ↓ (call method)
Repository 
    ↓ (query)
Database 
    ↓ (result)
Repository 
    ↓ (transform to model)
Provider 
    ↓ (notifyListeners)
UI (rebuild)
```

## ✅ Checklist de Desenvolvimento

Antes de fazer commit:
- [ ] Código analisado (`flutter analyze`)
- [ ] Código formatado (`flutter format .`)
- [ ] Testado em emulador
- [ ] Testado em dispositivo físico (se possível)
- [ ] Sem erros no console
- [ ] Sem warnings importantes

Antes de fazer release:
- [ ] Versão atualizada em `pubspec.yaml`
- [ ] Build testado (`flutter build apk --release`)
- [ ] APK instalado e testado
- [ ] README atualizado
- [ ] CHANGELOG atualizado

## 🎯 Próximos Passos

- [ ] Implementar testes unitários
- [ ] Implementar testes de widget
- [ ] Adicionar CI/CD
- [ ] Melhorar acessibilidade
- [ ] Adicionar suporte a i18n (internacionalização)
- [ ] Implementar tema escuro
- [ ] Adicionar animações

