# ZYPhor Anti-Cheat — primeira etapa

## O que entrou nesta etapa

`Game/ZyphorAlive/Scripts/AntiCheat/ServerGuard.gd` é um módulo de validação para executar **somente no servidor autoritativo**.

Ele oferece:
- validação básica de deslocamento usando posição anterior, tempo, velocidade máxima e tolerância definidos pelo servidor;
- limitação de frequência para ações nomeadas;
- registro de ocorrências e sinal `suspicion_detected`;
- limpeza de sessão e atualização de posição após teleporte/respawn autorizado.

## Limites importantes

- Este módulo não é um anti-cheat completo e não detecta todos os programas externos.
- O multiplayer dedicado ainda precisa ser implementado e integrado ao jogo.
- O cliente nunca deve ser a fonte de verdade para velocidade, inventário, recompensas, dano, construção ou progresso.
- Não aplicar banimento automático com base em uma ocorrência. Analisar logs e contexto para evitar punir jogadores por lag ou bugs.
- Chamadas de validação devem receber dados e limites calculados/definidos pelo servidor, não valores de confiança enviados pelo cliente.

## Integração futura

1. Instanciar o nó no processo do servidor dedicado.
2. Chamar `register_player(peer_id, spawn_position)` após autenticação e entrada na sessão.
3. Validar pedidos de movimento e ações no servidor antes de aceitar alterações.
4. Chamar `reset_position` apenas após teleporte ou respawn aprovado pelo servidor.
5. Chamar `unregister_player` ao encerrar a sessão.
6. Encaminhar `suspicion_detected` para logs protegidos e revisão administrativa.

## Testes ainda necessários

O projeto precisa ser aberto no Godot 4 para validar sintaxe e integração. Também será necessário testar latência, perda de pacotes, mudanças de cena, respawn e diferentes velocidades legítimas antes de ativar qualquer punição.
