# Hardening de GitHub Actions — DST — 2026-12-13

## Auditoria

- Base: `main` em `7017bc49ecba0994ad9eff19e5e2865758604939`.
- Foram inspecionados os cinco workflows versionados em `.github/workflows/`.
- Os cinco já declaravam `permissions: contents: read`; nenhuma permissão de escrita era necessária.
- As referências de actions estavam em tags mutáveis/major sem SHA: checkout v4, setup-python v5 e upload-artifact v4.

## Alterações

- `actions/checkout` → v7.0.1, SHA `3d3c42e5aac5ba805825da76410c181273ba90b1`.
- `actions/setup-python` → v7.1.0, SHA `6d4fd22b20465ccc0f7354476588e8df7c9ca0e0`.
- `actions/upload-artifact` → v7.0.2, SHA `cf430e030ddbb5b0abf93d22962f4752f3646cd9` (runtime Node 24).
- Escopo: cinco workflows; somente referências de actions foram alteradas. Os comandos de testes, scripts Lua, relatórios de auditoria e artifacts produzidos foram preservados.
- Permissões mínimas `contents: read` mantidas; não foi adicionada permissão de escrita.

## Validação

- Diff e SHAs de origem conferidos.
- Os quatro workflows próprios foram executados no HEAD desta PR e concluíram com success; os nomes, runs e steps estão detalhados abaixo. Isso não representa teste in-game.
- Nenhum código Lua, arquivo do mod, asset, secret, configuração de jogo ou dado de usuário foi alterado.
- Nenhuma instalação local, serviço pago, billing ou deployment foi usado.

## Resultado dos checks desta PR

- Quatro workflows no HEAD de9c2edb589e3c83ed8ad95a63d07a4567ff4630 concluíram com success:
  - [Metallurgy configuration checks — 49062303480](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/49062303480): validação de configuração, parse de Lua e harness executados.
  - [DST forensic toolkit checks — 49062303515](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/49062303515): teste da ferramenta read-only, inventário e upload executados.
  - [DST Lua wrapper AST audit — 49062303473](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/49062303473): regressões AST, auditoria de wrappers e upload executados.
  - [Metals and More Lua checks — 49062303560](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/49062303560): parse de todos os Lua, harnesses, empacotamento e upload executados.
- Resultado 4/4 workflows próprios aprovados no HEAD da PR. Isso não equivale a teste in-game de DST.

- Os quatro runs foram associados ao HEAD original de9c2edb589e3c83ed8ad95a63d07a4567ff4630; o HEAD atual da PR é e25977d6fee6b157a7c219d96085701f32249348 após commits somente documentais. Não houve rerun no HEAD documental atual.
