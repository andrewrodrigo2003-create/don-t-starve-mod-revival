# MAM candidata 2.9.7 — evidência da re-auditoria e correções (2026-12-12)

Evidência enxuta versionada em `docs/testing/evidencia-mam297-2026-12-12/`
(markers + summary por boot, ~10 KB no total). Logs brutos do servidor não
são versionados; ficam no laboratório local de quem executou.

## Ambiente de todos os boots

- Servidor dedicado offline (sem token Klei), cluster `MAM297`, shard Master,
  preset `SURVIVAL_TOGETHER`, `pause_when_empty=false`, tick_rate 15.
- Build do servidor: **765779** (linha `Version: 765779` do server_log).
- Mods: Metals and More Reforged (candidata 2.9.7 + correções desta branch) e
  ModXpector 6.2.0-dev em `test_mode` (Virtual Player server-side; não prova
  input, HUD, replicação nem cliente gráfico).
- Save: mundo novo por boot, exceto `regressao_boot2` e
  `revalidacao_pr90_boot2`, que reaproveitam o save do boot anterior
  (`--keep-save`).

## Boots e resultado

| Boot | Config | Resultado |
| --- | --- | --- |
| `reaudit_boot_sem_patch` | candidata sem correção | Boot quebrado reproduzido: `loot_guard` sem Uncompromising Mode desabilita o mod (4 LUA ERROR, `done=false`) |
| `lote0_boot_bateria` | após lote 0 (boot) | Boot limpo + bateria/VP, 0 LUA ERROR |
| `probe_n02_n03` | default | Probe N-02/N-03, 0 LUA ERROR |
| `lote12_legacy` | `legacy_forge_weapon_abilities` ligado | Lotes dano/crashes validados, 0 LUA ERROR |
| `lote34_default` | default | Lotes perda/compatibilidade + VP 13/13, 0 LUA ERROR |
| `regressao_boot2` | default, save reaproveitado | PASS, 0 LUA ERROR |
| `revalidacao_pr90_boot1` | default, após correções da revisão da PR #90 | Boot limpo, ingredientes dos overrides conferidos (`armor_sanity=adamantium_ingotx2+papyrusx3`, `nightsword=adamantium_ingotx2+livinglogx1`), VP `vp_mam` PASS 13/13, 0 LUA ERROR |
| `revalidacao_pr90_boot2` | default, save reaproveitado | VP PASS 13/13, 0 LUA ERROR |

Cada linha tem `<boot>_markers.txt` (linhas de marcador extraídas do log,
sem chunks JSON nem caminhos locais) e `<boot>_summary.json`
(`ready`, `crashed_boot`, `rc`, `done`, `lua_errors`) na pasta de evidência.

## Correções da revisão da PR #90 cobertas aqui

- Corrida do contador de regrowth: regressão automatizada em
  `dst-mods/tests/modded_regrow_counter_race_test.lua` (dois `ondropped`
  antes da tarefa; drop→pickup→drop; pickup antes da tarefa; remoção).
- Matriz de receitas reconhece `mam_override_vanilla_recipe`
  (`armor_sanity`, `nightsword`) validando ingredientes exatos:
  `tests/test_mam_crafting_balance_contract.py`.
- Regrowth com contadores separados de tentativas × spawns reais
  (`simpleregrowth.spawn_stats`).
