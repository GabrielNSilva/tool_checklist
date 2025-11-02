# Checklist de Ferramentas

Aplicativo Android para gerenciamento de ferramentas necessárias para serviços. Permite cadastrar serviços, suas ferramentas e gerar checklists consolidados para facilitar a organização do trabalho.

## 🚀 Características

- ✅ **Offline First**: Funciona completamente offline com SQLite
- 🔧 **Gestão de Ferramentas**: Cadastre e organize suas ferramentas
- 📋 **Serviços**: Crie serviços e associe as ferramentas necessárias
- ✔️ **Checklist Inteligente**: Gere checklists consolidados sem duplicatas
- 📊 **Acompanhamento**: Visualize o progresso em tempo real
- 🎨 **Interface Moderna**: UI limpa e intuitiva

## 🛠️ Tecnologias

- **Flutter** 3.0+
- **SQLite** (sqflite)
- **Provider** (gerenciamento de estado)
- **Material Design 3**

## 📱 Funcionalidades

### Gerenciamento de Ferramentas
- Adicionar, editar e excluir ferramentas
- Busca rápida de ferramentas
- Validação de nomes únicos

### Gerenciamento de Serviços
- Criar serviços com descrição
- Associar múltiplas ferramentas
- Busca e seleção fácil de ferramentas
- Criar ferramentas diretamente do formulário

### Checklist
- Selecionar múltiplos serviços
- Geração automática de checklist consolidado
- Remoção de ferramentas duplicadas
- Marcar ferramentas como "separadas" ou "pendentes"
- Visualização de progresso em tempo real
- Limpeza de checklist

## 🏗️ Estrutura do Projeto

```
lib/
├─ main.dart                          # Entry point
├─ data/
│   ├─ database_helper.dart           # Configuração SQLite
│   ├─ models/                        # Modelos de dados
│   │   ├─ servico.dart
│   │   ├─ ferramenta.dart
│   │   └─ checklist.dart
│   └─ repositories/                  # Camada de acesso a dados
│       ├─ servico_repository.dart
│       ├─ ferramenta_repository.dart
│       └─ checklist_repository.dart
├─ providers/                         # Gerenciamento de estado
│   ├─ servico_provider.dart
│   ├─ ferramenta_provider.dart
│   └─ checklist_provider.dart
├─ screens/                           # Telas do aplicativo
│   ├─ servico_list_screen.dart
│   ├─ servico_form_screen.dart
│   ├─ ferramenta_list_screen.dart
│   ├─ checklist_select_screen.dart
│   └─ checklist_screen.dart
└─ widgets/                           # Componentes reutilizáveis
    ├─ custom_button.dart
    └─ custom_list_item.dart
```

## 🗄️ Estrutura do Banco de Dados

### Tabelas

**SERVICO**
- id (PK)
- nome
- descricao

**FERRAMENTA**
- id (PK)
- nome (UNIQUE)

**SERVICO_FERRAMENTA**
- id (PK)
- servico_id (FK)
- ferramenta_id (FK)

**CHECKLIST**
- id (PK)
- data_criacao

**CHECKLIST_FERRAMENTA**
- id (PK)
- checklist_id (FK)
- ferramenta_id (FK)
- status ('pendente' | 'ok')

## 🚀 Como Executar

### Pré-requisitos

- Flutter SDK 3.0 ou superior
- Android Studio / VS Code
- Dispositivo Android ou Emulador

### Instalação

1. Clone o repositório:
```bash
git clone <url-do-repositorio>
cd tool_checklist
```

2. Instale as dependências:
```bash
flutter pub get
```

3. Execute o aplicativo:
```bash
flutter run
```

### Build para Produção

```bash
flutter build apk --release
```

O APK será gerado em: `build/app/outputs/flutter-apk/app-release.apk`

## 📖 Como Usar

1. **Cadastre Ferramentas**
   - Acesse a aba "Ferramentas"
   - Adicione suas ferramentas (ex: Chave 13, Alicate, Martelo)

2. **Crie Serviços**
   - Acesse a aba "Serviços"
   - Crie um serviço (ex: Troca de Pneu)
   - Associe as ferramentas necessárias

3. **Gere um Checklist**
   - Toque no botão "Criar Checklist"
   - Selecione os serviços que vai realizar
   - Confirme para gerar o checklist consolidado

4. **Use o Checklist**
   - Marque as ferramentas conforme as separa
   - Acompanhe o progresso em tempo real
   - Limpe o checklist quando concluir

## 🎯 Casos de Uso

### Exemplo Prático

**Cenário**: Técnico de manutenção que vai realizar 3 serviços

1. Serviço A precisa: Chave 10, Chave 13, Alicate
2. Serviço B precisa: Chave 13, Martelo, Furadeira
3. Serviço C precisa: Alicate, Furadeira, Trena

**Checklist Gerado** (sem duplicatas):
- [ ] Chave 10
- [ ] Chave 13
- [ ] Alicate
- [ ] Martelo
- [ ] Furadeira
- [ ] Trena

## 🤝 Contribuindo

Contribuições são bem-vindas! Sinta-se à vontade para abrir issues e pull requests.

## 📄 Licença

Este projeto é de código aberto e está disponível sob a licença MIT.

## ✨ Melhorias Futuras

- [ ] Export/Import de dados
- [ ] Backup automático
- [ ] Categorias de ferramentas
- [ ] Histórico de checklists
- [ ] Compartilhamento de checklists
- [ ] Fotos das ferramentas
- [ ] Notificações de lembrete

---

Desenvolvido com ❤️ usando Flutter

