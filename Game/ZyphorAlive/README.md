# ZYPhor Alive — cliente Godot

Abra `project.godot` com Godot 4.

## Protótipo técnico atual
- Cena 3D de teste com jogador, câmera em terceira pessoa, piso, zumbi e item coletável provisórios.
- Movimento: WASD; corrida: Shift; ataque de teste: F; interagir/coletar: E.
- Sobrevivência: vida, fome e sede em `SurvivalStats.gd`.
- Inventário base com pilhas, capacidade e sinais para futura interface.
- Itens físicos: `WorldPickup.gd`; pontos de loot: `LootSpawnPoint.gd`. O loot só aparece em pontos definidos no cenário quando ativado.
- `NoiseSystem` centraliza ruídos; passos e ações podem atrair zumbis.
- IA inicial: detecta jogador por distância e linha de visão, investiga ruídos, persegue e ataca.
- Os sistemas são preparados para receber modelos, rigs e animações externos.

## Limitações atuais
É uma fundação de protótipo, não uma versão pronta para lançamento. Ainda faltam HUD, controles de toque e controle, navegação em cenários complexos, mais itens e interações, persistência, multiplayer autoritativo, conteúdo 3D e testes no editor Godot. Os modelos e animações finais serão fornecidos pelo colaborador responsável pela arte.
