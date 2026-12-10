# Belíssima Shopping — Flutter/Dart

Site de apresentação da Belíssima Shopping convertido para Flutter.
Um código só gera **versão web** e **APK Android**, com a logo dela
de ícone (sem símbolo de terceiros).

## O que tem

- Página inicial igual ao site atual: abertura roxa (#441559) com logo +
  nome, Ver Demo, faixa "Clientes de diversos segmentos" com carrossel,
  "Veja como a sua loja pode ficar" com os 20 celulares de categorias em
  carrossel automático em loop, "Entenda como te ajuda a vender" 1-2-3,
  vitrine online, sacolinha do Instagram, planos Professional/Premium
  (preço "Consulte", Comece agora abre o WhatsApp (88) 99404-5274 com a
  mensagem do plano), garantia de 7 dias, depoimentos, FAQ e rodapé.
- Página de afiliado completa, com formulário (nome, email,
  telefone/WhatsApp, estado).
- Termos de Uso e Políticas de Privacidade (texto do site atual).

## Banco de dados

O formulário de afiliado salva no **Firestore** (coleção separada
`belissima_afiliados`) via REST, sem misturar com a hamburgueria.
Falta ativar: criar projeto Firebase novo "Belíssima Shopping" na conta
belissimashopping@gmail.com, criar o Firestore, adicionar app Web e
colar `projectId` + `apiKey` em `lib/config.dart` (passo a passo e
regras de segurança estão comentados nesse arquivo).
Enquanto isso, o formulário conclui pelo WhatsApp, como hoje.

## Como compilar (GitHub Actions, igual ao Tô Brocado)

1. Criar repositório novo no GitHub (ex.: `belissima-shopping`) — só com
   autorização do Leandro.
2. Subir esta pasta `flutter/` como raiz do repositório.
3. O workflow `.github/workflows/build.yml` roda sozinho e gera dois
   artefatos para baixar: `belissima-shopping-web` (site pronto, pasta
   `build/web`) e `belissima-shopping-apk` (app Android).

## Como publicar a versão web

Subir o conteúdo de `build/web` em qualquer hospedagem estática
(Firebase Hosting no mesmo projeto Firebase é o caminho natural:
`firebase deploy --only hosting`). Aí vira link web de verdade, e
"Adicionar à tela inicial" no Chrome usa a logo da Belíssima de ícone.

## Como o Leandro testa

- APK: baixar o artefato `belissima-shopping-apk` do GitHub Actions,
  extrair e instalar no celular.
- Web: abrir o link depois de publicado; antes disso, o site atual
  continua valendo.
