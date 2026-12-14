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
