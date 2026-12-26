# ZYPhor Alive — cliente Godot

Abra `project.godot` com Godot 4.

## Protótipo técnico atual
- Cena 3D de teste com jogador, câmera em terceira pessoa, piso e zumbi provisório.
- Movimento de teclado: WASD; corrida: Shift; ataque corpo a corpo de teste: F.
- Sobrevivência: vida, fome e sede em `SurvivalStats.gd`.
- Inventário base com pilhas, limite de espaços e sinais para futura interface.
- `NoiseSystem` centraliza ruídos; passos e ações podem atrair zumbis.
- IA inicial: percebe o jogador por distância/linha de visão, investiga ruídos, persegue e ataca.
- Os sistemas são preparados para substituir as cápsulas por modelos e animações externos.

## Importante
Esta é uma fundação de protótipo, não uma versão pronta para lançamento. Ainda faltam HUD, controles de toque e controle, navegação por cenários complexos, itens coletáveis, persistência, multiplayer autoritativo, conteúdo 3D e testes no editor Godot. Os modelos e animações finais serão fornecidos pelo colaborador responsável pela arte.
