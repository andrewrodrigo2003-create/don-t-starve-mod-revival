# MAM — armas/itens Forge: decisão e plano de migração pro mod de combate

**Decisão de Andrew (2026-12-14):** armas/itens quebrados do Metals and More
Reforged vão pro **mod de combate** (guardados lá, balanceados no sistema
novo). No MAM fica só o que conversa com **metal/progressão**. Nada é apagado
nesta etapa — este documento inventaria, classifica e planeja.

**Base inventariada:** candidata 2.9.7 (PR #51 + correções #90/#93), código em
`dst-mods/metals_and_reforged/`. Valores lidos na origem
(`initialise/modded_forgepack.lua`, `scripts/prefabs/*.lua`,
`scripts/tot_tuning.lua`, receitas no `modmain.lua`).

**Referência vanilla:** lança 34 · tentacle spike 51 · ham bat 59,5 ·
dark sword/glass cutter 68 · football helmet 80% absorção/315 HP ·
log suit 80%/450 · marble suit 95%/735 com −30% velocidade.

## Vai pro mod de combate (quebrado / sistema de combate, não progressão)

| Item | Força/efeito atual | Por quê sai |
|---|---|---|
| `forginghammer` (+`old`) | 20 base; especial AoE elétrico ~30, raio 4,1, cooldown 18s, **durabilidade 0 = infinita** por padrão | Habilidade Forge (leap/AoE) é sistema de combate; é um dos componentes que sombreavam vanilla e crashavam magia/invocação/arremesso |
| `pithpike` (+`old`) | 25 base; especial em linha 25, dist. 6,5, cooldown 12s, durabilidade infinita | Idem — lunge Forge |
| `spiralspear` | 30 base; especial arremesso 75 em área, alcance 16, cooldown 12s, durabilidade infinita | Arremesso + AoE: combate puro, dano especial acima da dark sword sem custo |
| `blacksmith_edge` (+`old`) | 30 base; helmsplit 100, parry 5s, cooldown 12s, durabilidade infinita | Parry/helmsplit são o coração do mod de combate (parry/stamina) |
| `halberd` | 51 base, **102** em condição especial; receita barata (2 log, 3 iron_ingot, 1 rope) | Dano dobrado acima de qualquer arma vanilla por custo de início de progressão |
| `donharpoon` | 68 (dark sword) **à distância** (projétil vel. 30); receita barata (2 marble, 3 flint, 2 iron_ingot) | Dano de endgame ranged sem custo equivalente |
| `jagged_armor` | 85% absorção, 1500 HP, **+10% velocidade** | Melhor que marble suit em tudo, sem o tradeoff de velocidade |
| `tfwp_luxury_nox_helm` | 85% absorção, 1250 HP, **+15% dano e +10% velocidade** | Capacete Forge com buff ofensivo — combate |
| Conjunto `cursed_piggy` (+`mask`, `weapon` 55 dano, criatura 2000 HP/50 dano, debuffs) | Boss/miniboss + arma | Conteúdo de combate/criatura, não progressão de metal |

Junto vão a infraestrutura deles: `initialise/modded_forgepack.lua`
(tuning/aba "The Forge Event"), `scripts/mod_main.lua` (habilidades legacy,
atrás de `legacy_forge_weapon_abilities`, default off), componentes
sombreados `aoespell`/`aoeweapon_leap`/`aoeweapon_lunge`/`parryweapon`
(correção de compatibilidade na PR #96 continua valendo enquanto estiverem
no MAM) e os FX `forgespear_fx`/`weaponsparks_fx`.

## Fica no MAM (metal/progressão, força compatível)

| Item | Força/efeito | Por quê fica |
|---|---|---|
| `scepter` | 32 dano, velocidade de bengala; 3 gold_ingot + purplegem + 2 livinglog | Abaixo da lança, custo de metal/gema — item de progressão |
| `forkstick` | Dano de lança vanilla (34); 3 gold_ingot + 3 sharkscale + gnarwail_horn | Baseline vanilla declarada no código, custo alto |
| `shears` | 17 dano, ferramenta de colheita | Ferramenta, não arma |
| `mam_stone_chisel`, `warworkbench`, `metal_smelter`, baús, metais/lingotes, livros | — | Núcleo do MAM |

## Plano de migração (sem apagar nada ainda)

1. **Agora:** este registro. Nenhum prefab/receita removido; comportamento
   inalterado.
2. **Congelar:** itens "vai-combate" não recebem balanceamento novo no MAM;
   só correção de crash/compatibilidade (ex.: PR #96).
3. **Mod de combate nasce** (quando Andrew mandar): copiar prefabs, tuning,
   assets e componentes pro repositório/pasta do mod de combate, já
   reancorados no sistema novo (stamina/parry/roll), com durabilidade e
   custo reais. Proveniência/licença conferida item a item antes de publicar
   (D5 segue valendo).
4. **Desligar no MAM em duas etapas:** primeiro remover receitas/aba Forge
   (itens somem do craft, saves antigos não quebram), depois — só após um
   ciclo sem relato — remover prefabs. Cada etapa via PR draft + teste no
   servidor offline (dois boots, VP) e revisão cruzada.
5. **Compatibilidade:** se os dois mods estiverem ativos, o de combate é o
   dono das armas; o MAM não registra os mesmos prefabs.

## Decisão complementar (Andrew, 2026-12-14)

- `halberd` e `donharpoon` **migram pro mod de combate também** — sem versão
  nerfada no MAM. Classificação da tabela acima confirmada integralmente.

## Pendências de decisão (Andrew, sem urgência)

- Nome/pasta do mod de combate quando ele nascer.
