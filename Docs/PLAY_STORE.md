# Android e Google Play — ZYPhor Alive

## Objetivo
Gerar builds Android de teste e, depois, preparar um Android App Bundle (AAB) para publicação. Criar o projeto ou um preset não significa que o app já esteja pronto para a loja.

## Identidade provisória
- Nome: ZYPhor Alive
- ID de pacote sugerido: `com.zyphor.zyphoralive`
- Orientação: paisagem
- Versão inicial interna: 0.1.0 (protótipo)
- Ícone, screenshots, banner e textos finais: pendentes de arte e aprovação.

O identificador do pacote deve ser confirmado antes de qualquer publicação, pois mudar depois pode exigir publicar outro aplicativo.

## Exportação pelo Godot
1. Instalar os templates de exportação da mesma versão do Godot usada no projeto.
2. Configurar Android SDK, JDK e caminhos no editor.
3. Configurar assinatura de release com uma chave privada protegida.
4. Exportar APK para instalação de teste.
5. Exportar AAB assinado para distribuição na Google Play.
6. Testar em aparelhos reais, incluindo desempenho, toque, rede, suspensão e retomada.

Nunca colocar keystore, senhas ou tokens no GitHub. Usar armazenamento seguro e secrets de CI quando a automação estiver pronta.

## Antes de enviar à Play Console
- Conta de desenvolvedor e verificação exigidas pelo Google.
- Política de privacidade publicada e acessível.
- Formulário Data safety coerente com os dados realmente coletados.
- Classificação indicativa e declarações de conteúdo.
- Público-alvo e regras para usuários menores, se aplicável.
- Permissões justificadas e minimizadas.
- Ícone, screenshots, feature graphic, descrição e contato de suporte.
- Testes internos/fechados e eventuais requisitos de teste impostos à conta.
- AAB assinado e target API exigido pelo Google no momento do envio.
- Teste de login, exclusão de conta/dados quando houver conta, compras se forem adicionadas, e conectividade.

## Atenção
Os requisitos da Play Store mudam. Conferir a documentação oficial antes de cada lançamento:
https://support.google.com/googleplay/android-developer/
https://developer.android.com/studio/publish
https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

Não publicar uma versão com servidores fictícios, botões sem função ou dados de demonstração apresentados como reais.
