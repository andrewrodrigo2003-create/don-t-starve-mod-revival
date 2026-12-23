# Combate — armas migradas do MAM (etapa 1, provisório)

Decisão de Andrew (2026-12-14), execução da etapa 1 em 2026-12-23.
Plano completo: `docs/design/MAM_ARMAS_FORGE_MIGRACAO_COMBATE_2026-12-14.md`
(PR draft #97). Nome/pasta definitivos do mod de combate: **decisão de
Andrew, pendente** — esta pasta é o staging de nascimento.

## Migrados nesta etapa (9/9 grupos)

`forginghammer` (+old), `pithpike` (+old), `spiralspear`,
`blacksmith_edge` (+old), `jagged_armor`, `tfwp_luxury_nox_helm_hat`,
conjunto `cursed_piggy` (+mask, +weapon), `halberd`, `donharpoon`.
Junto: componentes Forge, `modded_forgepack/mace/pithpikemove/playerpost`,
`mod_main`, brain/stategraph do cursed_piggy, FX e assets binários
(manifesto com hash de cópia em `ASSETS_MANIFEST.json`; binários ficam no
staging local porque o conector GitHub só sobe UTF-8).

## Ficam no MAM (intocados nesta etapa)

`scepter`, `forkstick`, `shears` e o núcleo de metais. Nada foi apagado
nem desligado no MAM.

## Limites honestos / etapa 2

- Sem receitas aqui: estação, custo (hoje usa lingotes do MAM) e
  balanceamento no sistema de combate são decisão de desenho (etapa 2).
- Não ativar junto com o MAM antes da etapa 2: prefabs/componentes
  duplicados. Etapa 2 desliga receitas e depois prefabs no MAM.
- Sem prova no lab ainda (build 768999, rodada ModXpector) e sem
  publicação: proveniência/licença item a item pendente.
- Revisão cruzada do Prumo pendente (sem cota até 24/12/2026 12:39).
