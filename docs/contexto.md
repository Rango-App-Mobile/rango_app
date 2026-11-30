# Rango — contexto do projeto

> **Fonte canônica** de produto, regras, arquitetura e decisões. Specs, rules, skills e PRs citam este
> arquivo **pela seção** (ex.: "contexto.md §7"). Mudou algo relevante? Atualize aqui no mesmo PR e
> registre em §11.
>
> Origem: [acordo de projeto](acordo-projeto.md) (v1.1). Responsável: Antônio Cláudio Costa Junior.

## Sumário

1. [Produto e dor](#1-produto-e-dor)
2. [Benchmark](#2-benchmark)
3. [Diferenciais](#3-diferenciais)
4. [Stack](#4-stack)
5. [Arquitetura](#5-arquitetura)
6. [Fluxo do MVP](#6-fluxo-do-mvp)
7. [Regras de negócio](#7-regras-de-negócio)
8. [Modelo de dados](#8-modelo-de-dados)
9. [Escopo: MVP vs. futuro](#9-escopo-mvp-vs-futuro)
10. [Cronograma e sprints](#10-cronograma-e-sprints)
11. [Decisões](#11-decisões)
12. [Em aberto](#12-em-aberto)

---

## 1. Produto e dor

Nos apps de delivery (iFood, Rappi, Uber Eats), o usuário precisa decidir **o que** comer antes de
decidir **onde** pedir. É nessa primeira etapa que está a maior fricção, a *decision fatigue*, que
piora quando a decisão é em grupo ("sei lá, você escolhe"). Os apps de delivery resolvem "onde
pedir", não "o que pedir".

**Objetivo:** resolver a etapa anterior ao pedido com uma sessão curta de escolhas binárias por
swipe. A sessão começa ampla (salgado vs. doce) e converge até um tipo de comida específico. No
mesmo fluxo, o app recomenda restaurantes reais e próximos que servem esse tipo, prontos para abrir
no delivery de preferência.

## 2. Benchmark

Nenhum concorrente direto junta as duas etapas (convergir o gosto e descobrir o restaurante real). Cada um resolve metade.

| App | Mecânica | Ponto forte | Lacuna que o Rango explora |
|---|---|---|---|
| WhatToEat — Food Picker | Swipe individual em pratos, filtros de dieta/orçamento | Onboarding visual, bons filtros | Para no "quero isso"; não acha restaurante; sem grupo |
| imdecisive | Sessão em grupo por código, swipe por categoria de refeição | Multiplayer nativo | Só EUA/Coreia; sem restaurante real |
| BiteSwipe (CleverCraft) | Swipe em grupo por restaurante real, filtros robustos | Fecha o loop no restaurante | Não converge o tipo de comida antes; tração ínfima |
| BiteSwipe (Allset) | Mesmo conceito do anterior | Confirma a validação do mercado | Nome duplicado, sem avaliações |
| Food Swipe | Sessão compartilhada até dar match num restaurante | Simples e social | Sem convergência de tipo; app novo |

O detalhamento completo está no [acordo](acordo-projeto.md#2-benchmark-de-concorrentes-diretos).

## 3. Diferenciais

- **Fluxo unificado:** convergência de gosto + restaurante real no mesmo fluxo.
- **Foco no Brasil:** nenhum concorrente tem presença ou catálogo aqui.
- **Sem cadastro:** autenticação anônima, então a sessão começa na hora.
- **Pronto para evoluir:** MVVM + Firebase desde o MVP permite adicionar o modo grupo sem redesenhar o backend.
- **Foco local:** comércios da região cadastrados pelo próprio time, com a posição de cada um no nosso banco (decisão de 2026-11-05 no §11).

## 4. Stack

| Camada | Tecnologia | Função |
|---|---|---|
| Cliente | Flutter (Dart) | Código único iOS + Android |
| Estado | Riverpod | Camada ViewModel do MVVM (Notifier/AsyncNotifier) |
| Dados | Cloud Firestore | Sessões, histórico de escolhas, preferências |
| Auth | Firebase Authentication (anônima) | Identifica a sessão sem cadastro |
| Mapa | `flutter_map` + OpenStreetMap | Mapa real, sem chave e sem cartão |
| Restaurantes | Cloud Firestore (`FirestoreRestaurantRepository`) | Os do time, vindos da planilha, por comida e distância |
| Futuro | Cloud Functions | Orquestração do modo grupo em tempo real |

## 5. Arquitetura

MVVM com uma camada Repository/Service, organizada **por telas**: cada tela tem
a sua pasta com View e ViewModel lado a lado; models e repositórios ficam em
pastas compartilhadas, porque várias telas usam os mesmos dados.

```
lib/
├─ app/                 # MaterialApp, rotas (go_router), ThemeData (theme/app_theme.dart)
├─ core/                # config/env, erros (Failure), tokens do tema (theme/), widgets compartilhados
├─ models/              # dados do domínio, imutáveis, Dart puro (sem Flutter)
├─ data/                # repositórios/serviços: único lugar que fala com Firebase/HTTP/GPS
└─ screens/<tela>/
   ├─ <tela>_screen.dart      # View: renderiza o estado e captura interação
   ├─ <tela>_view_model.dart  # ViewModel: Notifier Riverpod (estado + ações da tela)
   ├─ <tela>_state.dart       # estado da tela (freezed), quando precisar
   └─ widgets/                # widgets usados só por essa tela
```

| Camada | Onde | Responsabilidade | Pode depender de | Não pode depender de |
|---|---|---|---|---|
| View | `screens/<tela>/<tela>_screen.dart` | Renderizar e capturar interação | o ViewModel da própria tela, models, `core/widgets` | `data/`, Firebase, HTTP |
| ViewModel | `screens/<tela>/<tela>_view_model.dart` | Estado da tela, orquestrar as ações | models, interfaces de `data/` | widgets, `BuildContext`, Firebase/HTTP diretamente, o ViewModel de outra tela |
| Model | `models/` | Dados imutáveis e regras de negócio (FoodCategory, CategoryTree, SwipeChoice, Session, Restaurant) | nada além de Dart | Flutter |
| Data | `data/` | Abstrair a origem dos dados (CategoryRepository, FirestoreRepository, RestaurantRepository) | models, SDKs externos | `screens/` |

Telas previstas (numeração do Figma): `swipe` (01–03, Sprint 2), `result` (04)
e `restaurants` (05, 08, Sprint 3), `restaurant_contact` (06) e `login` (13–15, Sprint 4),
`history` (07, 10, Sprint 4), `history_detail` (12) e o Profile Sheet (11, Sprint 4–5).
A sessão anônima não tem tela: é um repositório em `data/`. Como montar a estrutura: [guia de setup](guia-setup.md), passo 3.

## 6. Fluxo do MVP

Telas em alta fidelidade e protótipo: [Figma do Rango](https://www.figma.com/design/s7aWG29SRZn5tjGGzY6svm)
(página 📱 Telas; design system e componentes nas páginas de Design System e Components).

1. O usuário abre o app como **visitante**: a sessão anônima é criada automaticamente, sem cadastro.
2. A primeira escolha é ampla (salgado vs. doce). Depois as comidas da lista escolhida aparecem uma por vez, num card único no centro, como no Tinder: arrastar para a direita (ou o botão de coração) curte, para a esquerda (ou o botão X) passa. A primeira comida a somar três curtidas é a escolhida (ex.: Salgado → Pizza).
3. Ao convergir num tipo específico ("Deu match!"), o app busca restaurantes próximos que servem esse tipo. Eles vêm do Firestore, cadastrados pelo time (decisão de 2026-11-05 no §11).
4. O usuário vê os restaurantes **no mapa** (nome, nota, distância), escolhe um e decide como pedir: delivery, mapa ou ligação.
5. Quem **entra com conta** (pelo perfil) tem as decisões salvas no **Histórico** já no match (R6), além de estatísticas e preferências. O visitante usa o fluxo inteiro, mas nada dele é salvo.

## 7. Regras de negócio

> Preencher conforme as specs forem aprovadas. Cada regra cita a spec de origem.

- **R1:** toda sessão pertence a um usuário do Firebase Auth: anônimo (visitante) ou com conta. Só sessões de usuário com conta são salvas no Firestore; do visitante não se grava histórico, estatística nem preferência. *(E1, decisão de 2026-09-30)*
- **R2:** a primeira escolha é Salgado vs. Doce; depois, um card por vez com as comidas da lista escolhida (16 em cada), em ordem aleatória. Curtir soma 1 curtida à comida, e as curtidas não zeram; a primeira a chegar em 3 curtidas encerra a sessão nessa comida, sem limite de cards. Passar tira a comida da sessão. Quando o baralho acaba, as comidas que sobraram são embaralhadas de novo (a última mostrada não abre a nova rodada); se todas foram passadas, as 16 voltam. *(E2-S1, decisão de 2026-11-04; substitui o duelo de 2026-10-24)*
- **R3:** a busca usa o id da comida do match: aparecem os restaurantes cuja lista `foods` contém esse id. Não há termo de busca por texto. *(E3-S7, decisão de 2026-11-12)*
- **R4:** o mapa abre com os restaurantes a até **10 km** da localização atual, ordenados do mais perto ao mais longe, com o mais perto selecionado. Quando a pessoa arrasta ou dá zoom, passam a aparecer os da **área visível**, mesmo além dos 10 km; "Centralizar em você" volta aos 10 km. A distância mostrada é sempre a partir da pessoa. A posição é usada só na busca e não é salva. *(E3-S3, decisão de 2026-11-30; substitui o raio fixo de 3 km de 2026-10-29)*
- **R5:** "Pedir no delivery" abre o link do iFood cadastrado para o restaurante; sem ele, o primeiro outro link cadastrado; sem nenhum, uma busca "<nome> delivery" no Google. Só links `https` saem do app. *(E3-S5, decisão de 2026-10-29)*
- **R6:** a decisão de quem tem conta entra no Histórico no **match** (a comida que chega a 3 curtidas), só com a comida e a hora. Se a pessoa então tocar em "Pedir no delivery" ou "Ligar", o **mesmo** registro ganha o restaurante e o canal; um novo pedido a partir do mesmo match substitui o anterior. Um pedido feito sem match (a partir do detalhe do Histórico) cria um registro próprio. *(E2-S4, decisão de 2026-11-30)*

## 8. Modelo de dados

> Rascunho, a validar na spec de persistência (E2-S4).

```
users/{uid}                       # só usuário com conta (visitante não grava)
  createdAt
  preferences: { deliveryApp, notifications }
  termsVersion, termsAcceptedAt                   # aceite dos termos (cadastro ou tela "Quase lá")
users/{uid}/sessions/{id}         # uma por decisão, criada no match (R6)
  foodId                                          # id da comida do match
  restaurantId?, restaurantName?, cuisine?        # só depois de pedir ou ligar
  channel?: delivery | call                       # idem; alimenta o "Pedir de novo"
  decidedAt                                       # hora do servidor da última gravação; leitura: 100 mais recentes
restaurants/{placeId}             # vem da planilha do time (ou à mão); o app só lê
  name, location (geopoint), foods: [id da comida], cuisine, address, rating?, phone?
  deliveryLinks: { ifood?, others: [url] }        # R5: iFood → outros → busca no Google
  active, source: sheet, updatedAt                # active falso: saiu da planilha
```

Os restaurantes reais entram pela sincronização da planilha (`docs/restaurantes.md`). O app não mostra dados de exemplo: sem as chaves do Firebase, só avisa que elas faltam.

Cardápio (raiz, Salgado e Doce, e 16 comidas em cada): dado local versionado no app, no `LocalCategoryRepository` (`lib/data/`). Mover para o Firestore é decisão futura (§12).

## 9. Escopo: MVP vs. futuro

| MVP (fase 1) | Evolução futura |
|---|---|
| Sessão solo como visitante, sem cadastro | Sessão em grupo (vários usuários votando, via Firebase/Functions) |
| Entrar com conta (opcional) para salvar os rangos | Onboarding que sugere o login na primeira abertura |
| Convergência de gosto por swipe binário | Favoritos |
| Recomendação de restaurante no mapa, primeiro com dados fictícios e depois com os do time | Lista de restaurantes como visualização alternativa ao mapa (Sprint 5) |
| Histórico de rangos, estatísticas e preferências (com conta) | Filtros avançados (preço, dieta, distância) e envio de notificações |

## 10. Cronograma e sprints

Sprints de **2 semanas**, sempre terminando na aula de review. O backlog de cada sprint está em
[`.github/backlog/backlog.yml`](../.github/backlog/backlog.yml) e no board do GitHub Projects.

| Aula | Data | Conteúdo previsto | Sprint |
|---|---|---|---|
| 01 | 06/08 | Contexto e simulação profissional | — |
| 02 | 13/08 | Formação das equipes e integração (conjunta) | — |
| 03 | 20/08 | Ideação e Design Thinking (conjunta) | — |
| 04 | 27/08 | Benchmarking, visão do produto e definição do MVP | — |
| 05 | 03/09 | Backlog e modelagem inicial | — |
| 06 | 10/09 | Arquitetura e planejamento da Sprint 1 (conjunta) | Planning S1 |
| 07 | 17/09 | Sprint 1: construção do primeiro incremento | S1 |
| 08 | 24/09 | Review e retrospectiva da Sprint 1 | Review S1 · Planning S2 |
| 09 | 01/10 | Sprint 2: evolução do fluxo principal | S2 |
| 10 | 08/10 | Review e retrospectiva da Sprint 2 | Review S2 · Planning S3 |
| 11 | 15/10 | Sprint 3: consolidação para o seminário | S3 |
| 12 | 22/10 | Seminário de andamento e Review da Sprint 3 (conjunta) | Review S3 · Planning S4 |
| 13 | 29/10 | Sprint 4: evolução orientada por feedback | S4 |
| 14 | 05/11 | Review da Sprint 4, estratégia e validação (conjunta) | Review S4 · Planning S5 |
| 15 | 12/11 | Sprint 5: consolidação funcional e técnica | S5 |
| 16 | 19/11 | Review e retrospectiva da Sprint 5 | Review S5 · Planning S6 |
| 17 | 26/11 | Sprint 6: estabilização e preparação do pitch | S6 |
| 18 | 03/12 | Apresentação final e encerramento da Sprint 6 (conjunta) | Review S6 |
| 19 | 10/12 | Feedback 360° e encerramento avaliativo | — |
| 20 | 17/12 | Fechamento dos conceitos e do diário de classe | — |

| Sprint | Período | Meta |
|---|---|---|
| 1 | 10/09 → 24/09 | Fundação: repo, gestão, arquitetura, frentes do time |
| 2 | 24/09 → 08/10 | Firebase + sessão anônima, árvore de categorias, swipe convergente; posicionamento e identidade |
| 3 | 08/10 → 22/10 | Localização + Places + lista: **fluxo completo para o seminário**; landing page e slides |
| 4 | 22/10 → 05/11 | Feedback do seminário: detalhe, abrir no delivery, persistência; pesquisa com usuários |
| 5 | 05/11 → 19/11 | Erros e estados vazios, regras do Firestore, testes; pré-lançamento |
| 6 | 19/11 → 03/12 | Estabilização, build de release, pitch e vídeo demo |

Rituais e frentes: [time-e-rituais.md](time-e-rituais.md).

## 11. Decisões

| Data | Decisão | Motivo |
|---|---|---|
| 2026-09-24 | ~~Organização feature-first dentro do MVVM~~ (substituída em 2026-09-28) | Cada pessoa pega uma feature com menos conflito de merge |
| 2026-09-24 | Backlog versionado em `backlog.yml` + GitHub Issues/Projects | Fonte única editável por PR, sincronizada por Actions |
| 2026-09-24 | Branches `main` (entregas) e `dev` (integração) | Mesmo fluxo do the-final-backend; `main` só recebe o que foi para review |
| 2026-09-24 | Firebase entra na Sprint 2, não no scaffold | O app deve compilar e passar no CI sem depender do projeto Firebase do time |
| 2026-09-24 | Time dividido em frentes (Dev, Marketing e divulgação, Produto/UX) | Divulgação e validação com usuários fazem parte da avaliação |
| 2026-09-28 | Branch padrão do repositório é a `dev` | O `Closes #N` só fecha issues em merge na branch padrão, e os PRs vão para a `dev` |
| 2026-09-28 | MVVM organizado **por telas** (`screens/<tela>/` com View + ViewModel), com `models/` e `data/` compartilhados; substitui o feature-first | Mais simples para o time entender: a pasta espelha o que o usuário vê. Dados são usados por várias telas, então não pertencem a uma só. Mesmo desenho da documentação oficial de arquitetura do Flutter |
| 2026-09-30 | Histórico entra no MVP (aba Home/Histórico, como no Figma) | O Figma de Produto/UX pôs o Histórico na navegação principal; é o que dá motivo para voltar ao app |
| 2026-09-30 | Visitante (anônimo) não salva nada; login opcional salva escolhas, histórico, estatísticas e preferências no Firebase | Separa quem só quer decidir agora de quem quer acompanhar os rangos. Onboarding sugerindo o login fica para o futuro |
| 2026-11-24 | Onboarding de três telas na primeira abertura (doce ou salgado, curtir ou passar, restaurantes de Porto Alegre), reaberto por "Como funciona o app" no Perfil; o "já viu" fica salvo só no aparelho | Ensina a mecânica e que os restaurantes são locais logo no começo. Local porque o visitante não grava nada online (R1). Detalhes em `docs/onboarding.md` |
| 2026-09-30 | Restaurantes aparecem primeiro no mapa; a lista vem depois só como outra visualização | Segue o Figma (tela 05); o mapa mostra na hora o que está perto |
| 2026-09-30 | A tela de detalhe do restaurante vira "Opções de contato" (delivery, mapa, ligar) | Segue o Figma (tela 06): a pessoa já escolheu, falta só decidir como pedir |
| 2026-10-15 | Tokens do design system em `lib/core/theme/` (ThemeExtensions `AppColors`, `AppTextStyles`, `FoodColors` e constantes `AppSpace`/`AppRadius`/`AppShadows`); `lib/app/theme/app_theme.dart` só monta o `ThemeData` | Os widgets compartilhados de `lib/core/widgets/` precisam dos tokens, e `core/` não importa `app/` |
| 2026-10-24 | O voltar das telas de escolha sai do fluxo e volta à Home com a sessão zerada (não desfaz a última escolha); a Tab Bar só aparece na Home (nível 1) e no Histórico | Segue a doc da Top Bar do Figma: o fluxo é curto (três escolhas) e recomeçar é mais simples que desfazer passo a passo. A Tab Bar some nas escolhas como no mock da tela 02 e na E8-S5 |
| 2026-10-24 | As chaves de API do Firebase saem do git e vêm do `env.json` (`FIREBASE_ANDROID_API_KEY`, `FIREBASE_IOS_API_KEY`); `google-services.json`, `GoogleService-Info.plist` e `firebase.json` não são mais versionados e o `firebase_options.dart` passa a ser escrito à mão. Sem as chaves o app roda com `FakeAuthRepository` | O secret scanning do GitHub abriu alertas para as chaves commitadas. Elas foram trocadas e restringidas por app no Google Cloud; mantê-las fora do git evita novos alertas e segue o padrão de `env.json` + `--dart-define-from-file` já previsto para chaves |
| 2026-11-05 | `firebase.json` é versionado somente para apontar `firestore.rules` e definir as portas dos emuladores Auth e Firestore; não adicionar o bloco `flutter` gerado pelo FlutterFire | A suíte das regras precisa carregar a configuração dos emuladores no CI, mantendo fora do git a configuração FlutterFire gerada e credenciais |
| 2026-10-24 | A árvore binária (Salgado → Massa → Macarrão) dá lugar a Salgado vs. Doce seguido de duelos "quem ganha fica" em listas planas de 16 comidas cada (R2); o repositório local passa a se chamar `LocalCategoryRepository`, porque o cardápio no app é a implementação real, não um fake | Com a árvore, cada comida nova exigia um nível intermediário e a sessão era sempre o mesmo caminho de três escolhas. O duelo aceita 32 comidas sem novos níveis e só termina quando a pessoa confirma o gosto três vezes seguidas |
| 2026-10-24 | A `PLACES_API_KEY` sai do `env.example.json` e do `Env` até a história que trouxer a busca de restaurantes | O app ainda não usa o Places; nenhuma credencial fica configurada sem uso. A fonte dos restaurantes (Places ou base própria) volta a ser discutida nessa história |
| 2026-10-29 | Mapa com `google_maps_flutter`; restaurantes do Google Places (API New, Text Search) chamado direto do app com `dio`. Uma chave por plataforma no `env.json` (`GOOGLE_ANDROID_API_KEY`, `GOOGLE_IOS_API_KEY`, `ANDROID_CERT_SHA1`), restrita por app, serve ao Maps SDK e ao Places | A política do Places proíbe mostrar os resultados num mapa que não seja do Google. Chamar direto evita o plano Blaze e o deploy de Functions; a chave restrita por app é o risco aceito |
| 2026-10-29 | Sem chave do Google, o app mostra um mapa creme desenhado (estilo do Map base do Figma) com restaurantes fake ao redor da pessoa; o CI e os widget tests rodam assim | O app tem que rodar sem `env.json` (CLAUDE.md), e no iOS o SDK do Google Maps derruba o app sem chave |
| 2026-10-29 | Raio de 3 km, ordem por distância, o mais perto já selecionado (R4) | Igual ao chip do Figma ("N lugares em até 3 km"); a pessoa quer o que está perto |
| 2026-10-29 | "Pedir no delivery" segue iFood → outros links → busca no Google (R5), com os links na coleção `restaurants/{placeId}` do Firestore (`cloud_firestore`) | O Places não informa link de delivery; cadastrar à mão dá o link certo para os restaurantes que o time conhece, e a busca no Google cobre o resto |
| 2026-10-29 | A tela 06 não tem "Abrir no mapa" | A pessoa já está vindo de um mapa; sobram Pedir no delivery e Ligar |
| 2026-10-29 | Enquanto não houver login, a tela 06 não mostra o chip "Salvo no seu histórico" nem "Ir para o histórico"; salvar a escolha fica com a E2-S4 | Hoje todos são visitantes (R1) |
| 2026-10-29 | O iOS passa a usar CocoaPods junto com o Swift Package Manager (`ios/Podfile`, alvo mínimo iOS 15) | O `google_maps_flutter_ios` só é distribuído por CocoaPods; quem roda no iOS precisa do `pod` instalado |
| 2026-11-04 | O duelo "quem ganha fica" (dois cards) dá lugar a um card único estilo Tinder: direita curte, esquerda passa, botões X e coração como alternativa; 3 curtidas somadas na mesma comida dão match, e comida passada não volta na sessão (R2). `DuelGame` vira `LikeGame` | Dois cards disputando a tela não ficaram bonitos nem claros. Um card por vez é um gesto que todo mundo já conhece, mostra a foto grande e deixa a decisão mais leve |
| 2026-11-04 | O Histórico é uma pilha de cards estilo carteira: o mais recente embaixo e na frente, os antigos acima mostrando só a faixa do título; ao rolar, os cards que chegam ao topo param e se empilham em vez de sair da tela. Até a E2-S4, o `FakeHistoryRepository` com decisões de exemplo é o padrão | Segue o Figma 07d e deixa a última decisão em destaque sem perder o resto de vista |
| 2026-11-04 | O Histórico sai do subtítulo "N rangos decididos desde <mês>" para os rótulos de mês do Figma (mês e contagem): o último card de cada mês aparece inteiro, seguido de uma pausa com o rótulo no fundo creme, e o rótulo do mês na pilha fica fixo acima dela | Separar por mês diz mais do que um total só, e segue o componente Month Header |
| 2026-11-04 | O conteúdo rola por trás da Top Bar e da Tab Bar, sob um blur progressivo, e voltar e perfil viram vidro (`color/glass/*`). A Top Bar das abas perde o nome do app e fica só com o perfil. No mapa não há blur nem degradê: ele vai limpo até o topo | O corte do conteúdo formava uma linha no topo das telas, e repetir o nome do app o tempo todo não acrescentava nada. Blur sobre o mapa nativo do Google não é confiável, principalmente no Android |
| 2026-11-05 | Saem o Google Maps e o Google Places (substitui as decisões de 2026-10-29 sobre eles). O mapa passa a usar `flutter_map` com o OpenStreetMap, nas cores originais e com o crédito sempre visível. Até a E3-S7, os restaurantes são os fictícios do `FakeRestaurantRepository`. Saem as chaves `GOOGLE_*` e `ANDROID_CERT_SHA1`, e o `dio` | O Google exige uma forma de pagamento cadastrada mesmo dentro da cota gratuita, e o time decidiu não usar cartão. O OpenStreetMap não pede chave nem cartão, e a proibição de mostrar dados do Places fora do mapa do Google deixa de valer. O servidor público de mapas não tem garantia de disponibilidade: se atrapalhar, trocar de provedor é mudar uma URL |
| 2026-11-05 | Os restaurantes reais serão cadastrados pelo time no Firestore, vindos de uma planilha, cada um com sua posição e as comidas que serve. O app mostra os que servem a comida do match a até 3 km da pessoa, sem busca por texto. O Rango é um app local: fora da região cadastrada, mostra "Nenhum lugar perto" | É um app para os comércios da região, sem API paga e com os dados sob controle do time. O acordo do projeto ainda cita o Google Places: fica para o time alinhar com o professor |
| 2026-11-05 | A planilha é sincronizada com o Firestore por um Google Apps Script instalado nela, uma vez por dia e por um botão no menu. O código fica em `tools/restaurant_sync/`, e a chave da conta de serviço nas propriedades do script. As comidas são deduzidas do texto da planilha, com uma coluna opcional de correção. Linha que sai da planilha desativa o restaurante em vez de apagá-lo | Rotina agendada no Firebase exige Cloud Functions, que só funciona no plano Blaze, com cartão. O Apps Script é gratuito e fica à mão de quem cuida da planilha, ao custo de o código rodar fora do repositório e de quem edita a planilha poder ler a chave |
| 2026-11-06 | O login opcional é por e-mail e senha, Google e Apple. As telas estão no Figma, no fluxo 06 (13 Entrar, 14 Criar conta, 15 Recuperar senha) | Apple e Google entram com um toque, e o e-mail atende quem não quer usar nenhum dos dois. Já existe uma conta Apple Developer, e a App Store pede uma opção como a da Apple de quem oferece o login do Google |
| 2026-11-06 | No Profile Sheet, o visitante vê só o convite para entrar e o Sobre, sem estatísticas nem preferências. O desenho antigo mostrava números e dizia que o histórico ficava salvo no aparelho | Segue R1: sem conta nada é salvo, então não há número para mostrar |
| 2026-11-10 | O login entra em duas partes: e-mail e senha primeiro (E1-S3); Google e Apple depois, numa story própria. Até lá, os dois botões aparecem desligados | Google e Apple pedem dois pacotes novos e configuração no console do Firebase e na conta da Apple. O e-mail já entrega a conta sem depender disso |
| 2026-11-12 | O app passa a ler os restaurantes do Firestore (E3-S7): consulta por `foods` contendo o id da comida, até 500 documentos, e o corte de 3 km é feito no celular. Sai o termo de busca das comidas (`placesKeyword`) | Uma região tem poucas dezenas de lugares; ler os da comida e filtrar no celular evita índice geográfico. Se a base crescer, a troca é uma consulta por geohash |
| 2026-11-12 | A decisão de quem tem conta é salva em `users/{uid}/sessions` quando a pessoa toca em "Pedir no delivery" ou "Ligar" na tela 06, uma vez por abertura da tela, com comida, restaurante, canal e hora. As escolhas de cada swipe (`choices`) não são salvas por enquanto, e o Histórico lê as 100 decisões mais recentes | Tocar em pedir ou ligar é o momento em que a decisão de fato aconteceu. Sem uso para as escolhas intermediárias, gravá-las só gastaria leituras e escrita; o limite segura o custo por leitura até haver paginação |
| 2026-11-12 | Google e Apple (E1-S4) entram com um pacote novo só, o `google_sign_in`. A Apple usa o próprio `firebase_auth` (`AppleAuthProvider`), sem `sign_in_with_apple`, e o botão dela aparece só no iOS. O visitante liga a conta ao seu `uid`; se a conta já existe, entra nela e o visitante fica para trás | Um pacote a menos para manter: o `firebase_auth` já abre a folha da Apple no iOS. No Android, entrar com a Apple pediria configuração extra e quase ninguém usa. O visitante não tem nada salvo (R1), então trocar de `uid` não perde nada |
| 2026-11-12 | O Flutter do projeto e do CI sobe de 3.44.4 para 3.47.9 (substitui a versão fixada no #95) | O `google_sign_in_ios` compatível com o Firebase iOS SDK 13 (o 6.4.0, com GoogleSignIn 10) exige o Flutter 3.47; com o 6.3.8 o build do iOS não resolve as dependências (`gtm-session-fetcher` 3 contra 4). Quem roda o app precisa atualizar o Flutter local |
| 2026-11-14 | O botão da Apple passa a ser o nativo do iOS (`ASAuthorizationAppleIDButton`, por platform view), e o do Google segue o guia de marca com o "G" oficial; os dois com 44 de altura. Entra o `sign_in_with_apple`, só como botão de reserva fora do iOS. O login continua pelo `AppleAuthProvider` (substitui em parte a decisão de 2026-11-12) | A App Store exige o botão aprovado pela Apple, e o desenhado pelo pacote saía com a fonte grande demais. 44 é a altura recomendada pela HIG |
| 2026-11-14 | Splash nativa (`flutter_native_splash`) e tela de carregamento animada do Figma (00 Loading: o xis montado em loop, no verde pistache), na abertura e durante qualquer login. Entra o `flutter_svg` para as camadas. A splash fica no verde, não no creme previsto na E8-S6 | Segue o Figma; a splash e a animação usam o mesmo fundo e o mesmo xis, sem salto visual |
| 2026-11-14 | Criar conta pede Nome, e-mail e senha confirmados e o aceite dos Termos de Uso e da Política de Privacidade (switch, texto num modal). Qualquer login de conta sem aceite passa pela tela "Quase lá" (nome + termos); recusar volta a visitante. O aceite fica em `users/{uid}` (`termsVersion`, `termsAcceptedAt`). O e-mail de verificação é enviado, mas não bloqueia o uso | A App Store e a Play Store pedem termos e política aceitos; Google e Apple nem sempre mandam o nome, que aparecia como e-mail. O texto está em `docs/termos-e-privacidade.md` (e em PDF para as lojas) e pode ser lido a qualquer momento no Profile Sheet |
| 2026-11-14 | "Excluir conta" no Profile Sheet, direto: confirmação, carregamento em tela cheia, apaga `users/{uid}` e o histórico e apaga a conta, voltando a visitante. Não pede login de novo: se o último login tem mais de uns 5 minutos, só o Google renova em silêncio; Apple e senha pedem para sair e entrar de novo. O token da Apple não é revogado | Exigência da App Store (5.1.1(v)) e pedido de um fluxo sem etapas. O Firebase só apaga conta com login recente, e revogar a Apple precisa da folha dela; contornar os dois exige servidor (Cloud Functions, plano Blaze com cartão) |
| 2026-11-14 | As leituras do Firestore do Histórico desligam o retry automático do Riverpod, e as regras de `firestore.rules` são publicadas pelo `firebase deploy --only firestore:rules` (`.firebaserc` aponta para o `rango-f0485`) | O retry deixava o Histórico carregando por minutos e escondia o erro; as regras do console não eram as do repositório e recusavam tudo |
| 2026-11-30 | A decisão de quem tem conta passa a ser salva no match, e o pedido completa o mesmo registro com o restaurante (R6); substitui a gravação só no "Pedir no delivery"/"Ligar" de 2026-11-12 | Na versão das lojas, quem decidia e não tocava em pedir via o Histórico vazio e entendia que o app não salvava |
| 2026-11-30 | O raio padrão vai de 3 km para 10 km e o mapa passa a mostrar os restaurantes da área visível enquanto a pessoa navega, sem o limite de 20 resultados (R4) | Com 3 km sobravam poucos lugares. Os restaurantes da comida já são baixados de uma vez, então navegar no mapa não custa leituras novas |
| 2026-11-30 | O app em execução usa só dados reais: sem as chaves do Firebase, mostra "Faltam as chaves do Firebase" e não abre. Os repositórios falsos ficam só para os testes (substitui o modo sem chave de 2026-10-24 e 2026-10-29) | Os restaurantes de exemplo caíam em lugares impossíveis (no meio do Guaíba), e um build sem chave podia chegar à loja mostrando dados inventados |

## 12. Em aberto

- Integrantes e frente de cada um (reunião de 24/09 à noite).
- Árvore de categorias local ou no Firestore (editável sem publicar o app).
- O que as notificações avisam (a preferência existe no perfil; o envio é futuro).
- Fotos das comidas: licença das fotos do Figma ou banco próprio (E8-S7).
- Nome definitivo e identidade (frente de marketing, Sprint 2).
