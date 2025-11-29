# FMU Presença

Este é um projeto Flutter desenvolvido para a FMU, que funciona como um sistema de controle de presença. O aplicativo possui um sistema de autenticação robusto com persistência de dados e funcionalidades distintas para administradores e usuários comuns.

## Funcionalidades Principais

- **Sistema de Login:** Autenticação de usuários com e-mail e senha. A sessão do usuário é mantida, direcionando-o para a tela principal se já estiver logado.
- **Persistência de Dados:** Utiliza o pacote `shared_preferences` para armazenar a lista de usuários e os registros de presença, garantindo que os dados não sejam perdidos ao fechar o aplicativo.
- **Dois Tipos de Usuário:**
    - **Admin:** Tem acesso a uma tela de "Gerenciar Usuários", onde pode adicionar, editar e remover outros usuários (tanto admins quanto comuns).
    - **Comum:** Tem acesso a uma tela para registrar sua presença.
- **Tema Personalizado:** O aplicativo utiliza um tema escuro (`dark mode`) com as cores institucionais da FMU (vermelho primário), definido no arquivo `lib/theme.dart`.
- **Arquitetura com Provider:** O gerenciamento de estado é feito com o pacote `provider`, separando a lógica de autenticação (`AuthProvider`) e a lógica de dados (`DataProvider`) da interface de usuário.

## Pré-requisitos

Para executar este projeto, você precisará ter o [Flutter SDK](https://flutter.dev/docs/get-started/install) instalado em sua máquina.

## Como Executar o Projeto

1.  **Abra a pasta do projeto** `fmu_projeto_flutter` no seu editor (Android Studio ou VS Code).

2.  **Instale as dependências** executando o seguinte comando no terminal do seu editor:
    ```sh
    flutter pub get
    ```

---

### Executando no Android Studio

1.  Com o projeto aberto, selecione um dispositivo (emulador ou físico) na barra de ferramentas.
2.  Pressione o botão **Run 'main.dart'** (ícone de play verde ▶️).

### Executando no Visual Studio Code (VS Code)

1.  Com a pasta do projeto aberta, vá para a aba **"Run and Debug"** (ícone de play com um bug na lateral).
2.  Clique em **"Start Debugging"** ou pressione `F5`.

## Usuários Padrão

Na primeira execução, o aplicativo cria os seguintes usuários a partir do `DataProvider`. Você pode usá-los para testar os diferentes fluxos:

| Tipo de Usuário | E-mail              | Senha        | Turma (se aplicável) |
| --------------- | ------------------- | ------------ | -------------------- |
| Administrador   | `admin@admin.com`   | `admin`      | N/A                  |
| Administrador   | `admin@teste.com`   | `123456`     | N/A                  |
| Usuário Comum   | `user@fmu.com`      | `userpassword`| ADS-3-Noturno        |
