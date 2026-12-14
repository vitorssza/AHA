<div align="center">

  <img src="https://github.com/user-attachments/assets/ac5ae91b-e889-47a7-8b74-c94ad59fc266" alt="AHA! Icon" width="130" height="130" style="border-radius: 28px;" />

  # AHA!

  <p><b>Reúna os amigos, entre na sala e comece a diversão.</b></p>
  <p><i>Um party game multiplayer local e offline para iOS.</i></p>

  <p>
    <img src="https://img.shields.io/badge/Swift-FA7343?style=for-the-badge&logo=swift&logoColor=white" alt="Swift" />
  </p>

</div>

---

## Jogos Disponíveis

- **Jogo do Impostor:** Todos recebem a mesma palavra secreta, exceto o Impostor, que recebe apenas o tema como dica. Dê pistas sem se entregar, debata e vote em quem está blefando.
- **Quem Sou Eu?:** Descubra qual palavra ou personagem foi atribuído a você vendo apenas as palavras dos outros jogadores e fazendo perguntas ao grupo.
- **Jogo da Mímica:** Um jogador é sorteado por rodada para interpretar a palavra secreta usando apenas gestos, enquanto os outros tentam adivinhar.

## Funcionalidades

- **Multiplayer Local Offline:** Conexão automática entre aparelhos próximos via Bonjour e TCP peer-to-peer (`Network` framework).
- **Salas para até 8 jogadores:** Personalização de nome e avatar com atribuição automática de cores.
- **Sequência de Partidas:** O anfitrião monta uma playlist com até 3 jogos seguidos, definindo rodadas (1 a 10) e temas (`Geral`, `Animais`, `Profissões`, `Comidas`, `Personagens`, `Ações` e `Lugares`).
- **Tutoriais e Catálogo:** Regras ilustradas antes das partidas e guia rápido de cada jogo na tela inicial.

## Tecnologias e Arquitetura

- **Swift & SwiftUI** com gerenciamento de estado via `@Observable`
- **Arquitetura MVVM + Coordinator + Modular**
- **Apple `Network` Framework** (`NWListener`, `NWBrowser`, `NWConnection` e `NWProtocolFramer` customizado)
- **Swift Testing** para testes unitários e de rede local

```text
AHA/
├── App/
│   ├── Coordinator/      # Navegação centralizada (AppRouter)
│   ├── Core/             # Modelos de domínio, catálogo de palavras e protocolos
│   ├── DesignSystem/     # Componentes visuais, fontes e extensões
│   ├── Features/         # Fluxos de Home, Host e Guest
│   ├── Games/            # Módulos dos jogos (Impostor, Quem Sou Eu?, Mímica)
│   └── Infrastructure/   # Camada de rede Bonjour / TCP e framing de pacotes
├── AHATests/             # Testes de rede e protocolo
└── AHAUITests/           # Testes de interface
```
