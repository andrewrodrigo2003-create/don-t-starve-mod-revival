# Compatibilidade MAM × Woodie - Better Skill Tree + magia vanilla (2026-12-13)

Mod auditado: Woodie - Better Skill Tree (Oficina 3516850707, v0.5), baixado anonimamente da Oficina. Sem cópia de código alheio; correções só do lado do MAM.

## Causa comum
O MAM sombreia componentes vanilla com versões Forge-era sem a API atual do jogo. Qualquer invocação/arremesso/magia (vanilla ou de mod) que use a API nova crasha:
- `aoespell.lua` — sem `SetSpellFn` (Lucy do Woodie Better Skill Tree chama `aoespell:SetSpellFn`, modmain.lua:1405). Corrigido antes nesta PR.
- `aoeweapon_leap.lua` — sem `SetAOERadius/SetOnPreLeapFn/SetOnLeaptFn`.
- `aoeweapon_lunge.lua` — sem `SetSideRange/SetOnPreLungeFn/SetOnLungedFn/SetTrailFX/SetSound` (lança relâmpago da Wigfrid usa).
- `parryweapon.lua` — sem `SetParryArc/SetOnPreParryFn/SetOnParryFn/EnterParryState` (escudo da Wigfrid usa).

## Correção
Os três viraram superconjuntos compatíveis (mesmo padrão do aoespell): implementação vanilla + API Forge do MAM (SetRange/SetOnLeapFn, SetWidth/SetOnLungeFn, SetOnParryStartFn/duration/max_angle), com despacho por alt-attack/onparrystart — caminho MAM só quando a arma do MAM pede, vanilla nos demais casos.

## Evidência (servidor offline, ModXpector 6.2, MAM 2.9.7 + Woodie Better Skill Tree)
- Boot 1 (legacy Forge off) e boot 2 (legacy on, save reaproveitado): prontos, `lua_errors: 0`, sem crash.
- Lucy: `AOESPELL=true SPELLFN=function` — arremesso/magia do mod carrega.
- Vanilla aoespell: waxwelljournal/abigail_flower/willow_ember/winona_remote/spear_wathgrithr_lightning spawnam com componente; CastSpell chama spellfn (`called=true ok=true`).
- Magia vanilla: firestaff/icestaff/book_horticulture/book_sleep spawnam sem erro.
- AOE: spear_wathgrithr_lightning (lunge), wathgrithr_shield (parry), forginghammer/spiralspear (leap), pithpike (lunge), blacksmith_edge (parry) com componentes presentes nos dois modos.
- APIs vanilla e MAM presentes nos três componentes (probe `type(...)==function`).

Limite: headless não prova animação/HUD/cliente gráfico; skill tree do Woodie em si não foi exercitada com jogador real.

## Probes reproduzíveis leap/lunge/parry no SHA final (2026-12-14)
Revisão pediu exercitar APIs vanilla e Forge (não só presença). Executado no servidor dedicado offline build 765779, ModXpector 6.2.0-dev, MAM 2.9.7 da candidata + arquivos exatos do HEAD `b8e917b006bbe879d1625a3262952e4e6f3e190c` (sha256: aoespell `b7e450bc…`, aoeweapon_leap `92ea348e…`, aoeweapon_lunge `5d76a5d4…`, parryweapon corrigido abaixo `f7e675f2…`).

Bug achado pelo probe: `parryweapon.lua` TryParry Forge referenciava `DAMAGETYPES` nu — variável não declarada no env do componente (DAMAGETYPES vive no env do mod, mod_main.lua), crash ao exercitar. Correção neste commit: `rawget` com fallback `{PHYSICAL=1, MAGIC=2}` espelhando mod_main.

Procedimento: `run_magia96.py --mam-dir /tmp/mam-test96 --label probe96-boot1 --cmds-file cmds_probe96.txt`; boot2 igual com `--keep-save`. Probe e runner em `evidencia-probe96-2026-12-14/` com logs brutos integrais (boot1 sha256 `4f643821ac10bacc152050aafb48c947f50733aeee90ce8cb3c16e327d52afca`, boot2 `235b158382f8b4c1484a8e0214ca5cd78ad5df65bd4b55182c89877e7566f79e`).

Marcadores idênticos nos dois boots, `lua_errors=0`, rc=0:
- `PROBE96_AOESPELL spellfn=true aoe=false ok=true cancast=true`
- `PROBE96_LEAP_VANILLA ok=true ret=true pre=true leapt=true radius=4` (SetAOERadius/SetOnPreLeapFn/SetOnLeaptFn/DoLeap)
- `PROBE96_LEAP_FORGE ok=true ret=true alt=true onleap=true range=5 radius=5` (SetRange/SetOnLeapFn/alt-attack)
- `PROBE96_LUNGE_VANILLA ok=true ret=true pre=true lunged=true siderange=1.5` (SetSideRange/SetTrailFX/SetSound/SetOnPreLungeFn/SetOnLungedFn/DoLunge)
- `PROBE96_LUNGE_FORGE alt=true onlunge=true` (SetWidth/SetOnLungeFn/alt-attack agendado)
- `PROBE96_PARRY_VANILLA ok=true ret=true pre=true onparry=true arc=178` (SetParryArc/SetOnPreParryFn/SetOnParryFn/TryParry)
- `PROBE96_PARRY_FORGE okpre=true ok=true ret=true onparrystart=true duration=2 max_angle=70` (SetOnParryStartFn/TryParry Forge)

## Correção despacho parry Forge (revisão, 2026-12-14)
Revisão apontou: despacho Forge condicionado só a `onparrystart` — arma só com `ontryparry` caía no caminho vanilla e `start_parry`/`try_parry` não eram emitidos sem o callback de start. Correção: modo Forge = `onparrystart` OU `ontryparry`; `OnPreParry` emite `start_parry` nos dois casos; `TryParry` emite `try_parry` e honra `ontryparry`; novo setter `SetOnTryParryFn`. parryweapon sha256 `c32b44f6f612a434bef26da5648a2f384b9de530cc34c828cfee75f031e4d188`.
Revalidado dois boots (save novo + reaproveitado), `lua_errors=0`, rc=0, marcadores idênticos, evidência em `evidencia-probe96b-2026-12-14/`:
- `PROBE96_PARRY_TRYONLY ok=true ret=true ontryparry=true start_parry=true try_parry=true`
- `PROBE96_PARRY_STARTONLY ok=true ret=true onparrystart=true start_parry=true try_parry=true`
- vanilla e Forge anteriores inalterados.
