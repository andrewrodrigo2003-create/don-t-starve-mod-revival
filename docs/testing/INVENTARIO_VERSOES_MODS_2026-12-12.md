# Inventário de versões antigas dos mods — 2026-12-12

Pedido de Andrew: o ChatGPT guardava todas as versões; versões defasadas podem
voltar por engano. Regra nova: por mod, **versão atual + UMA backup** (segunda
mais atual). O resto sai. Excluir arquivo/branch NÃO destrói o passado: os
commits continuam no histórico Git e qualquer versão pode ser recuperada pelo
SHA registrado aqui.

## Onde as versões vivem

Repositório `don-t-starve-mod-revival`: **98 branches remotas**, sem tags,
sem pastas de versão nem zips de mod versionados (os `.zip` em `anim/` são
assets do jogo, não versões). É nas branches que as versões antigas moram.
Workspace do Muse: zips do ModXpector 6.0/6.1/6.2.
Cérebro Secundário: notas/documentação, sem código de mod versionado
(verificação de branches dele não feita nesta rodada — integração sem leitura).

## Por mod

### Metals and More Reforged (MAM)
- **Atual:** candidata 2.9.7 (`feature/full-crafting-rework-localization-2026-11-12`,
  tip `ea2f3cb`) + correções da PR #90 (`fix/mam-297-defeitos-2026-12-12`).
- **Backup:** `main` 2.9.5 (`5932186`).
- 37 branches já estão incorporadas na candidata (ancestrais dela) e 1 é a
  própria `main`: conteúdo todo dentro da atual/backup → **excluir**.
- Branches descendentes da candidata com trabalho NÃO incorporado (07/12):
  `fix/mam-component-namespaces-2026-12-07` (+32, é o N-05/H-01),
  `fix/mam-smelter-snow-cover-localization-2026-12-07` (+8),
  `fix/mam-golden-shovel-global-refs-2026-12-07` (+6),
  `balance/mam-audit-regrow-2026-12-07` (+5),
  `fix/mam-direct-goldnugget-drops-2026-12-07` (+2).
  **Não excluir ainda**: avaliar/incorporar o útil na atual, depois excluir.
- Demais branches soltas antigas (simulador, forge preview, smelter safety,
  auditorias de novembro etc.): trabalho divergente antigo, em grande parte
  superado pela candidata/laboratório novo. Proposta: excluir as de
  novembro sem descendência na candidata, registrando o SHA de cada ponta
  neste documento antes da exclusão (lista completa no anexo do PR).
  Exceções a avaliar antes: `balance/marble-armor-economy-2026-11-18`,
  probes de persistência/listener de dezembro (testes, podem ser úteis).

### ModXpector
- **Atual:** 6.2.0-dev (workspace do Muse, zip + fonte; ainda não está no
  repositório dos mods — registrar lá é passo separado).
- **Backup:** 6.1.0-dev (zip no workspace). O 6.0.0-dev pode sair.
- No repositório só existe o 5.0.14-dev quebrado, em 6 branches:
  `modxpector/5.0.14-dev`, `security/modxpector-5.0.14-opt-in-2026-11-23`
  (PR #76), `security/modxpector-local-bridge-opt-in-2026-11-23`,
  `feature/modxpector/embedded-ai-offline-2026-11-24`,
  `fix/modxpector-lua-scanner-false-positives-2026-11-27`,
  `fix/modxpector-lua-lexical-scan-2026-11-28`,
  `fix/modxpector-lua-string-recovery-2026-12-02`,
  `fix/modxpector-audit-ci-branch-coverage-2026-12-03`.
  A reconstrução 6.x supersede tudo isso (causa-raiz dos crashes era essa
  camada). **Excluir todas**, SHAs registrados. Nada útil não incorporado:
  scanner/lexical foram refeitos no laboratório (`scan_restricted_env.py`).

### Better Lucy PT-BR
- **Atual e única:** 0.6.0-ptbr na `main`. Sem branches nem versões antigas
  guardadas. Backup = histórico Git. Nada a excluir. (Crash de carga dele
  segue pendente, é outro assunto.)

## Onde versão antiga já gerou problema
- MAM: a candidata 2.9.7 nasceu de pilha de dezenas de branches de novembro;
  defeitos C-01..C-21 viviam no legacy herdado e o boot quebrava sem UM —
  exatamente o risco de arrastar versão antiga. Corrigido na PR #90.
- ModXpector 5.0.14: camada escrita fora do ambiente restrito do DST,
  crashes repetidos em novembro; testes antigos mascaravam. Substituído
  pela reconstrução 6.x provada em servidor.

## Proposta de exclusão (aguardando aprovação na lista)
1. 37 branches incorporadas na candidata + 8 do ModXpector 5.0.14.
2. Branches soltas de novembro sem uso (lista com SHA no PR), exceto as
   marcadas "avaliar antes" acima.
3. Zip 6.0.0-dev do workspace.
Manter: `main` (backup MAM/Lucy), candidata 2.9.7, `fix/mam-297...` até a
PR #90 mergear, descendentes de 07/12 até avaliação, ModXpector 6.2 + 6.1.
