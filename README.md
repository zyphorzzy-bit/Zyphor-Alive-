# ZYPhor Alive

**Um mundo, todos os jogadores.**

ZYPhor Alive é um projeto de sobrevivência multiplayer em mundo aberto, planejado para PC, dispositivos móveis e, futuramente, consoles compatíveis com os requisitos de publicação de cada plataforma.

## Estado do projeto

O repositório está no início. A primeira etapa é estabelecer uma base técnica pequena, testável e expansível — não simular que todos os sistemas já estão prontos.

- Engine: Godot 4
- Cliente do jogo: GDScript
- Multiplayer planejado: servidores dedicados e autoridade no servidor
- Persistência planejada: PostgreSQL para dados duráveis
- Ferramentas web planejadas: TypeScript
- Cross-play: objetivo de projeto; depende de implementação, testes e regras de cada plataforma

## Estrutura

- `Game/ZyphorAlive`: projeto Godot e conteúdo do cliente.
- `Server`: serviços de sessão, validação e persistência (etapa futura).
- `Shared`: contratos e modelos compartilhados (etapa futura).
- `Admin`: ferramentas administrativas (etapa futura).
- `Docs`: decisões de design e arquitetura.

## Como abrir

1. Instale uma versão estável do Godot 4.
2. Abra o gerenciador de projetos.
3. Importe `Game/ZyphorAlive/project.godot`.
4. Execute a cena principal.

Os elementos visuais provisórios serão substituídos pelos modelos, animações, sons e cenários finais.

## Princípios técnicos

- O servidor será a autoridade sobre estado compartilhado e dados importantes.
- O cliente não poderá decidir sozinho inventário, progresso, recompensas ou resultados de partidas.
- Dados que precisam sobreviver a reinicializações serão persistidos.
- Modelos, texturas, áudio e outros arquivos grandes ficarão como assets, não dentro do banco relacional.
- Recursos provisórios serão identificados e substituídos antes de uma versão pública.

## Documentação

Consulte `Docs/ROADMAP.md` e `Docs/ARCHITECTURE.md`.
