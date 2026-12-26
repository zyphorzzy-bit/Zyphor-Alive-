# Arquitetura inicial

## Visão geral

O projeto será dividido em cliente, servidor, contratos compartilhados, ferramentas administrativas e documentação.

```text
Game/ZyphorAlive/   Cliente Godot
Server/             Serviços dedicados e autoridade multiplayer
Shared/             DTOs, enums e contratos de rede
Admin/              Ferramentas web administrativas
Docs/               Design, arquitetura e decisões
Tests/              Testes automatizados
```

## Responsabilidades

### Cliente Godot
Renderização, áudio, entrada, câmera, interface, animação e apresentação local do mundo. O cliente envia intenções e recebe o estado validado pelo servidor.

### Servidor dedicado
Autoridade sobre sessões, estado compartilhado, regras, validação, NPCs compartilhados e persistência. Não confiar em valores críticos enviados pelo cliente.

### PostgreSQL
Contas, progresso, inventários, amizades, clãs, mapas publicados, punições e outros dados que precisam sobreviver a reinicializações.

### Arquivos de assets
Modelos, texturas, áudio, animações e cenas ficam em arquivos versionados ou armazenamento de assets apropriado. Não armazenar arquivos 3D pesados em tabelas relacionais.

### Estado em memória
Posições e simulação ativa podem ficar em memória durante a sessão. Alterações duráveis precisam ser salvas no armazenamento persistente.

## Cross-play

O objetivo é manter jogadores de dispositivos diferentes nos mesmos servidores. Isso exige controles adaptáveis, protocolos compatíveis, validação no servidor, testes de rede e conformidade com as regras de cada plataforma. Não é uma capacidade automática da engine.

## Segurança

- Servidor valida movimento, inventário, progresso e ações importantes.
- Permissões administrativas seguem papéis e escopo.
- Ações administrativas geram logs de auditoria.
- Segredos ficam fora do repositório.
- Backups e testes de restauração fazem parte da operação.

## Decisões ainda abertas

- Protocolo final de transporte e topologia de servidores.
- Serviço de autenticação e provedor de contas.
- Infraestrutura e regiões de hospedagem.
- Requisitos de publicação e integração de consoles.
- Especificações finais de desempenho após protótipos e medições.
