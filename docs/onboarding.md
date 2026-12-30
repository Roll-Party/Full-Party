# Guia de entrada para quem vai contribuir

Escrito em 30/12/2026. Este repositório é **público**: nada de segredo, dado pessoal, número financeiro ou plano comercial entra aqui. O que for sensível fica fora do Git, com o dono do projeto.

## O que estamos construindo

Full Party (o nome de exibição pode virar Roll Party) é um **web app** que combate a solidão juntando pessoas de 20 a 35 anos, por afinidade, em **encontros presenciais semanais em pequenos grupos**. Começa com jogos de tabuleiro e depois cresce para outras atividades.

Em uma frase: a pessoa se cadastra, nós formamos o grupo, escolhemos um lugar público e avisamos dia e hora. Ninguém da nossa equipe fica na mesa, e cada um paga o que consumir no local.

O resumo completo do produto, das decisões e das regras está no [`CLAUDE.md`](../CLAUDE.md). **Leia-o inteiro antes de mexer em qualquer coisa**: ele diz o que não se muda sem perguntar ao dono.

A primeira cidade é **Recife** (decidido em 30/12/2026). São Paulo, Belo Horizonte e Rio de Janeiro ficam para depois.

## O que já existe

- Cadastro em duas etapas em `/cadastro` (formulário curto e depois seis perguntas de toque), gravado no Postgres por `POST /api/signup`.
- Contrato da API em `api/openapi.yaml` (fonte da verdade), com código gerado para Go e TypeScript.
- Painel de administração básico.
- Site no Cloudflare e API no Render, ambos **provisórios**. A hospedagem definitiva vai para a AWS (proposta em revisão no PR #11, ainda não aplicada).

O que **não** existe ainda: Recife como cidade no banco e no app (hoje só há as cidades antigas), login (link mágico e "Continuar com Google"), pagamento, formação de grupos, a tela de revelação do encontro.

## Como começar

1. Aceite o convite da organização no GitHub e clone o repositório.
2. Leia o `CLAUDE.md` e a seção "Run locally" do [`README.md`](../README.md).
3. Peça ao dono o acesso ao **seu próprio branch do banco no Neon**. Cada pessoa tem o seu, para não pisar no banco do outro. Você recebe só os dados de desenvolvimento, **nunca** dados ou segredos de produção.
4. Copie `api/.env.example` para `api/.env` e `web/.env.example` para `web/.env`. Esses arquivos nunca vão para o Git.
5. Rode `scripts\migrate.ps1` (Windows) ou `make migrate`, e depois `scripts\dev.ps1` ou `make dev`. A API sobe em `:8080` e o site em `http://127.0.0.1:5173`.
6. Antes de abrir um PR: `scripts\test.ps1` e `scripts\lint.ps1` (ou `make test` e `make lint`).

## Como trabalhamos

- Uma branch por tarefa, com PR. **Nunca** push direto na `main`.
- Termine toda tarefa com commit e `git push` da sua branch. Nada fica só na máquina.
- Commits em inglês, no formato Conventional Commits (`feat:`, `fix:`, `docs:`).
- Código, nomes e README em inglês. Textos da interface em pt-BR e en-US, sempre pelo i18n.
- Mudança no banco é uma migração **nova**. Nunca edite uma migração que já existe.
- Dinheiro é inteiro em centavos mais a moeda. Nunca decimal.
- Mudou `api/openapi.yaml`? Rode a geração de código e inclua o resultado no commit. O CI reprova se faltar.
- Não crie contas, não faça deploy e não gaste dinheiro sem o dono pedir.

## Por onde começar (primeiras tarefas)

1. **Mapear o projeto.** Leia o código com o prompt abaixo e devolva ao dono um resumo curto, com as dúvidas que sobraram.
2. **Adicionar Recife como cidade**, com fuso `America/Recife`, moeda BRL e idioma pt-BR. No banco, só com uma migração **nova**; no app, pelo i18n. Confira antes com o dono se a cidade entra como ativa ou como lista de espera.
3. **Login sem senha**, por link mágico e por Google. Peça ao dono o escopo antes de começar, porque ele depende de contas e segredos que só o dono configura.
4. **Verificação de identidade.** É decisão em aberto, não tarefa de código ainda. O Google não comprova idade, e documento de identidade é dado sensível pela LGPD. Antes de implementar, levante opções e riscos e traga para conversa.

Também há trabalho **fora do código**, como a pesquisa de lugares para os encontros. Ele é combinado direto com o dono e acompanhado fora deste repositório.

## Prompt para mapear o projeto

Cole isto no Claude Code, com o repositório clonado:

```text
Você vai me ajudar a entender este repositório antes de eu mexer nele. Não altere nenhum arquivo e não leia nenhum arquivo .env.

1. Leia CLAUDE.md, README.md, docs/ e api/openapi.yaml.
2. Faça um mapa curto, em português: o que o produto faz, a arquitetura (web, api, banco, hospedagem) e as decisões que não posso mudar sem perguntar ao dono.
3. Liste, separando em três grupos, o que já está pronto, o que está pela metade e o que ainda não existe.
4. Diga como rodo o projeto na minha máquina e quais contas ou segredos vou precisar pedir ao dono.
5. Aponte inconsistências entre os documentos e o código, e os riscos que você enxerga.
6. Termine com as 5 perguntas mais importantes que devo fazer ao dono antes de começar.

Não invente nada: quando não achar a resposta no repositório, diga que não achou.
```
