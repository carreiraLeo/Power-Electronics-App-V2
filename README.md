# Aplicativo Didático de Eletrônica de Potência

<p align="center">
  <img src="assets/mobile.png" alt="Screenshot do Aplicativo" height="350">
</p>

## 📖 Sobre o Projeto

Este é um aplicativo educacional multiplataforma, desenvolvido em Flutter, com o objetivo de auxiliar estudantes de Engenharia Elétrica, de Controle e Automação e áreas correlatas no estudo de Eletrônica de Potência.

O projeto é uma migração e expansão de uma aplicação legada, originalmente desenvolvida em Java para Android. A nova versão foi completamente reescrita em Dart/Flutter para oferecer:
-   **Acesso Multiplataforma:** Funciona em Android, iOS, Web, Windows, macOS e Linux.
-   **Interface Moderna:** Uma experiência de usuário aprimorada, com componentes intuitivos.
-   **Valor Didático Expandido:** Além das calculadoras, inclui um módulo de quiz interativo para autoavaliação.

## ✨ Funcionalidades

### 📐 Ferramenta de Dimensionamento (Calculadoras)
-   **Conversores CA/CC (Retificadores):**
    -   Cálculos para topologias Monofásicas (meia onda, onda completa) e Trifásicas.
    -   Suporte para cargas R, RL e RC.
-   **Conversores CC/CC (Chopper Buck):**
    -   Análise para cargas R, RL e com filtro LC.
-   **Conversores CC/CA (Inversores):**
    -   Cálculos para inversores monofásicos e trifásicos (ligação Estrela e Delta).
-   **Interface Didática:**
    -   Exibição dinâmica do diagrama do circuito correspondente à seleção do usuário.
    -   Visualização das fórmulas matemáticas (renderizadas em LaTeX) utilizadas em cada cálculo.
    -   Validação inteligente dos campos de entrada.

### 🧠 Quiz Interativo
-   **Seleção por Categoria:** O usuário pode escolher uma ou mais categorias para testar seus conhecimentos.
-   **Aleatoriedade Dupla:** As perguntas e suas respectivas alternativas são embaralhadas a cada nova tentativa para evitar a memorização por padrão.
-   **Feedback Completo:** Ao final do quiz, o usuário pode revisar todas as suas respostas, com a interface destacando visualmente as respostas corretas e as incorretas.

## 🛠️ Tecnologias Utilizadas
-   **Framework:** Flutter 3.x
-   **Linguagem:** Dart
-   **Gerenciamento de Estado:** Provider (ChangeNotifier)
-   **Dependências Notáveis:**
    -   `flutter_math_fork`: Para renderização de fórmulas matemáticas em LaTeX.
    -   `provider`: Para o gerenciamento de estado desacoplado no módulo de quiz.

## 🚀 Como Começar

Siga os passos abaixo para configurar e executar o projeto em seu ambiente de desenvolvimento.

### Pré-requisitos
Certifique-se de ter o **Flutter SDK** instalado em sua máquina. Para instruções detalhadas, consulte a [documentação oficial do Flutter](https://docs.flutter.dev/get-started/install).

### Instalação e Configuração

1.  **Clone o repositório:**
    ```bash
    git clone https://github.com/seu-usuario/nome-do-repositorio.git
    cd nome-do-repositorio
    ```

2.  **Configure o Arquivo de Dados do Quiz:**
    Este projeto utiliza um arquivo `quiz_data.json` para armazenar as questões, que não está incluído no repositório.
    -   Navegue até a pasta `assets/`.
    -   Faça uma cópia do arquivo `quiz_data.example.json`.
    -   Renomeie a cópia para `quiz_data.json`.
    -   Popule o `quiz_data.json` com as questões desejadas, seguindo o formato do exemplo.

3.  **Instale as dependências:**
    ```bash
    flutter pub get
    ```

### Rodando em Desenvolvimento

Para executar o aplicativo em um dispositivo ou emulador, utilize o comando `flutter run`. Você pode especificar o alvo com a flag `-d`.

```bash
# Executar no Chrome (Web)
flutter run -d chrome

# Executar em um dispositivo Android conectado
flutter run -d android

# Executar no Windows Desktop (se habilitado)
flutter run -d windows
```

## 📦 Gerando Builds para Produção

Para gerar os pacotes de instalação padrão para cada plataforma, utilize os seguintes comandos. Para builds com segurança aprimorada, consulte a seção seguinte.

### 📱 Android
```bash
flutter build apk
```
O resultado estará em `build/app/outputs/`.

### 📱 iOS
**Requisito:** macOS e Xcode.
```bash
flutter build ipa
```
O resultado estará em `build/ios/archive/`.

### 🌐 Web
```bash
flutter build web```
O resultado estará em `build/web/`.

### 🖥️ Windows
**Requisito:** Suporte a desktop habilitado.
```bash
flutter build windows
```
O resultado estará em `build/windows/runner/Release/`.

### 🖥️ macOS
**Requisito:** macOS e Xcode.
```bash
flutter build macos
```
O resultado estará em `build/macos/Build/Products/Release/`.

### 🐧 Linux
**Requisito:** Dependências do Linux instaladas.
```bash
flutter build linux
```
O resultado estará em `build/linux/<arch>/release/bundle/`.

---

## 🛡️ Gerando Builds Seguros (Ofuscados)

Para proteger o código-fonte contra engenharia reversa e dificultar a análise do aplicativo compilado, o Flutter oferece a ferramenta de **ofuscação**. Ela renomeia classes, métodos e variáveis, tornando o código de máquina extremamente difícil de ser lido por humanos.

**Importante:** Ao ofuscar, os relatórios de erro (stack traces) se tornam ilegíveis. É crucial salvar os mapas de símbolos para poder depurar crashes da versão de produção.

Para gerar um build ofuscado, adicione as flags `--obfuscate` e `--split-debug-info` ao comando de build.

### Exemplo para Android (APK)

```bash
flutter build apk --obfuscate --split-debug-info=build/app_symbols
```
-   `--obfuscate`: Ativa a ofuscação do código Dart.
-   `--split-debug-info`: Salva os mapas de símbolos na pasta `build/app_symbols`. **Guarde esta pasta em um local seguro!**

Você pode aplicar essas mesmas flags para qualquer outra plataforma (`ipa`, `web`, `windows`, etc.) para obter o mesmo nível de proteção de código.

---

## 🏗️ Estrutura do Projeto
O código-fonte está organizado de forma modular para garantir a separação de responsabilidades:
-   `lib/models/`: Contém as classes de modelo de dados (`Question`, `CaccInputData`, etc.).
-   `lib/services/`: Camada de serviço responsável por abstrair o acesso aos dados (ex: `QuizService`).
-   `lib/controllers/`: Gerenciadores de estado e lógica de negócio (ex: `QuizController`).
-   `lib/screens/`: Widgets que representam as telas da aplicação.
-   `lib/utils/`: Classes e constantes de utilidade (`AppStrings`, `TextFormats`).
-   `assets/`: Arquivos estáticos como imagens e o JSON do quiz.

## 📄 Licença e Direitos Autorais

**Copyright (c) 2025 Leonardo Carreira Costa, Gustavo Henrique Tostes, e Profa. Dra. Silvia Costa Ferreira. Todos os Direitos Reservados.**

Este projeto é um software proprietário desenvolvido no âmbito acadêmico da Universidade Federal de Lavras (UFLA). A propriedade intelectual é compartilhada entre os desenvolvedores e a orientadora do projeto.

-   **Gustavo Henrique Tostes:** Desenvolvedor da base conceitual e da primeira versão do aplicativo para Android (2024).
-   **Leonardo Carreira Costa:** Responsável pela migração para Flutter, modernização da interface, implementação de novas funcionalidades e desenvolvimento da versão atual (2025).
-   **Profa. Dra. Silvia Costa Ferreira:** Orientadora e supervisora acadêmica de ambos os trabalhos.

O código-fonte não é de domínio público e não pode ser copiado, modificado, distribuído, ou utilizado para quaisquer fins comerciais ou não acadêmicos sem a permissão explícita e por escrito dos detentores dos direitos autorais.

A visualização do código neste repositório é permitida apenas para fins de avaliação acadêmica no contexto do Trabalho de Conclusão de Curso.