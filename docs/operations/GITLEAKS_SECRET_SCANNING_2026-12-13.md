# Gitleaks — secret scanning no repositório DST — 2026-12-13

## Contexto verificado

- Repositório: `andrewrodrigo2003-create/don-t-starve-mod-revival` (público).
- Repositórios públicos têm secret scanning nativo do GitHub disponível gratuitamente. O workflow Gitleaks foi adicionado para manter um scanner explícito e o mesmo padrão operacional usado no repositório privado.
- Referências: [GitHub Docs — enabling secret scanning](https://docs.github.com/en/code-security/how-tos/secure-your-secrets/detect-secret-leaks/enable-secret-scanning) e [Gitleaks Action](https://github.com/gitleaks/gitleaks-action).

## Workflow adicionado

- `.github/workflows/gitleaks.yml`: PR para `main`, push em `main` e execução manual.
- Checkout de histórico completo (`fetch-depth: 0`).
- Gitleaks Action v3.0.0, Node 24, SHA `e0c47f4f8be36e29cdc102c57e68cb5cbf0e8d1e`.
- Checkout v7.0.1, SHA `3d3c42e5aac5ba805825da76410c181273ba90b1`.
- Permissão mínima `contents: read`; comentários e upload de artifacts desabilitados.
- Sem licença paga, token adicional, allowlist ou supressão de achados.

## Evidência e limites

- O diff foi conferido na branch deste PR.
- A execução Gitleaks foi observada no run 49062209255 e concluiu com success; o resultado e o escopo limitado ao intervalo da PR estão detalhados abaixo.
- Nenhuma alteração em arquivos do mod, assets, configuração de jogo ou dados de usuário.

## Resultado da execução desta PR

- Run [49062209255](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/49062209255): job concluído com success; o checkout e o passo Gitleaks realmente executaram.
- Log do scanner: Gitleaks 8.24.3, 2 commits e aproximadamente 2,20 KB examinados; resultado explícito: “no leaks found”.
- Escopo: evento pull_request, somente o intervalo de commits da PR. O fetch-depth=0 disponibiliza o histórico para resolver a base, mas esta execução não é uma varredura retroativa completa de todo o histórico.

- O run foi associado ao HEAD original 04d3d3000ba42fa834ddb1278697366f7031d92d; o HEAD atual da PR é 95a49d71ea2edaebbdf1cfd4b6a91e2a0b612388 após commits somente documentais. Não houve rerun no HEAD documental atual.
