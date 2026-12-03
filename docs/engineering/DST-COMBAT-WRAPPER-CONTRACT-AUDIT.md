# DST Combat Wrapper Contract Audit — Metals and More Reforged

**Date:** 2026-11-10  
**Status:** Static compatibility findings; no gameplay patch applied  
**Scope:** Imported Forge combat framework in `dst-mods/metals_and_reforged/scripts/mod_main.lua`

## Reference profile and confidence

The comparison profile comes from the public DST combat API reference, documented as build 722832 (last updated 2026-04-21), and the public `vietnd69/dst-scripts` mirror. This is not the user's installed `scripts.zip`; signatures must be checked against the exact installed build before a runtime fix is approved.

- API reference: https://vietnd69.github.io/dst-api-webdocs/docs/game-scripts/components/combat
- Source mirror: https://github.com/vietnd69/dst-scripts/blob/main/components/combat.lua
- Lua multiple-return semantics: https://www.lua.org/manual/5.1/manual.html

## Findings

| MAM method | MAM implementation | Public API profile | Static risk |
|---|---|---|---|
| `CalcDamage` | Lines 162–184: captures `old_calc_damage(...)` into one local and returns one value | Returns `damage, spdamage` | Second result can be truncated; special/planar damage may be lost |
| `DoAttack` | Lines 242–247: accepts and forwards five arguments after `self`; transforms the instance multiplier | Accepts seven arguments after `self`, including `instrangeoverride` and `instpos` | Optional range and position overrides are not accepted/forwarded |
| `GetAttacked` | Lines 248–252: accepts and forwards four arguments after `self` | Accepts five arguments after `self`, including `spdamage` | Incoming special/planar damage may be dropped |
| `DoAreaAttack` | Lines 254–267: direct replacement, no captured previous implementation; accepts six arguments after `self` | Accepts seven arguments after `self`, including `onlyontarget`; returns hit count | Single-target-only mode may be ignored; custom implementation bypasses prior wrappers |

### Interacting special-damage loss

The MAM area attack currently calls:

`y.components.combat:GetAttacked(self.inst, self:CalcDamage(y, z, J), z, x)`

The `CalcDamage` call is not the final expression in the argument list. Under Lua 5.1, a function call in a non-final expression-list position contributes only its first result. Therefore `spdamage` is not forwarded by this call even before considering the `GetAttacked` wrapper's missing parameter.

This is a concrete source-level explanation for a possible special-damage loss path:
1. MAM `CalcDamage` wrapper captures only the first return.
2. MAM `DoAreaAttack` uses the result as a non-final call argument.
3. MAM `GetAttacked` wrapper does not accept/forward `spdamage`.

## Severity and confidence

- **High-priority compatibility candidates:** CalcDamage tuple truncation; GetAttacked missing spdamage; DoAttack missing optional trailing parameters.
- **High-priority behavior candidate:** DoAreaAttack ignores the public `onlyontarget` parameter and replaces the prior method.
- **Static confidence:** high that the MAM source has the described signatures and call expressions.
- **Installed-build confidence:** not yet established; the reference is public and may differ from the user's installed game version.
- **Runtime effect:** unverified. No L4 game runtime, character mod stack, Uncompromising Mode Beta, or multiplayer test was performed for these findings.

## Proposed minimal correction direction — not applied

After verifying against the installed scripts:
1. Capture and return both values from `old_calc_damage`, preserving the custom normal-damage calculation while returning the original `spdamage`.
2. Add and forward `instrangeoverride` and `instpos` in the DoAttack wrapper.
3. Add and forward `spdamage` in the GetAttacked wrapper.
4. Decide whether the custom DoAreaAttack should honor `onlyontarget` itself or delegate to the previous implementation in the appropriate path. Preserve the mod's intended area-attack balance and target filtering.
5. Add regression coverage for special/planar damage, optional attack range/position, single-target area attacks, and ordinary melee/projectile paths.

Do not apply these changes as a blind patch: the four methods interact, and a partial correction could leave the special-damage path broken or change area-attack behavior.

## Reproducible verification plan

1. Inspect the exact installed DST `scripts.zip` version and extract the corresponding `components/combat.lua` signatures.
2. Create a disposable QA world and backup; do not use the user's primary save.
3. Test weapon special damage and planar damage through ordinary `DoAttack`.
4. Test incoming special damage through `GetAttacked` with armor, saddle and damage resistance present.
5. Test MAM `DoAreaAttack` with `onlyontarget=true` and with normal area targeting.
6. Test `instrangeoverride` and `instpos` callers.
7. Repeat with the character/mod compatibility set and Uncompromising Mode Beta.
8. Compare logs and expected damage breakdown; only then prepare a minimal gameplay patch PR.

## Relationship to the AST auditor

The optional `tools/dst_wrapper_audit.py` now has a public-reference contract profile for `CalcDamage`, `DoAttack`, `GetAttacked` and `DoAreaAttack`. It can identify parameter-count mismatches, captured single-result patterns, and direct overrides without a same-block capture. The expanded API-profile implementation is now CI-verified by run #25 (ID 42843372770): 30 tests passed; the actual MAM scan covered 92 Lua files / 520,131 bytes and found 24 wrapper/direct-override candidates with zero parse errors and zero skipped files. Artifact ID 13775209661: https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/42843372770/artifacts/13775209661. This still does not verify the public API profile against the user's installed scripts.zip or establish runtime effects.


## Relevance to Woodie - Better Skill Tree (Workshop 3516850707)

The public Workshop description and pinned detailed-change discussion document:
- Lucy can be thrown in a Forge-like attack;
- the mastered Werebeaver tail attack creates a shadow ring dealing 90 planar damage;
- Lunar items add planar damage to normal attacks and Lucy's third thrown hit.

Sources:
- https://steamcommunity.com/sharedfiles/filedetails/?id=3516850707
- https://steamcommunity.com/workshop/filedetails/discussion/3516850707/599657301526191078/

This makes the MAM `CalcDamage`/`GetAttacked` special-damage contract candidates especially relevant to a **combat behavior compatibility test** with Woodie - Better Skill Tree. If that mod routes its planar attacks through the affected DST combat methods, dropped `spdamage` could suppress those effects. Its exact call path is not publicly verified, so this remains a test hypothesis.

This does **not** explain the reported game-start failure by itself. A startup failure is more likely to require inspection of the local mod's `modmain.lua`, action registration, StateGraph registrations, dependencies, and load-time errors. The Workshop page currently says the item was removed from the community and incompatible with DST, but its local installed source has not yet been supplied. Do not infer the crash cause from the description alone.


### Public compatibility history relevant to startup failure

The Workshop page currently shows version 0.5, 336.599 KB, updated 18 Apr 2026, and Steam marks the item removed from the community/incompatible with DST. More importantly, a public comment dated 3 Nov 2025 reports that the game would not open when Woodie - Better Skill Tree and Feast and Famine were enabled together; the author replied on 4 Nov 2025 that they could investigate compatibility.

This is evidence that the mod has had at least one reported startup compatibility conflict with another mod. It does **not** establish that MAM is the cause, nor that the same conflict exists in the user's installed copy. It strengthens the reason to inspect the exact local `modmain.lua`, dependencies, Action/StateGraph registrations, and first startup error rather than focusing only on in-world combat APIs.

Source: https://steamcommunity.com/sharedfiles/filedetails/?id=3516850707 (page metadata, compatibility status, and dated comments).


## Validade da referência e auditoria atual — 2026-12-03

**Aviso de validade:** as referências de contrato deste documento são históricas. O perfil usado na auditoria anterior apontava para API reference build `722832` (21/04/2026). O build DST observado no mapa de pesquisa em 03/12/2026 é `27075228`; o espelho público consultado em `4aece413` não foi confirmado como equivalente ao build instalado. Portanto, as afirmações específicas de assinatura/retorno deste documento não devem ser tratadas como contrato atual nem usadas isoladamente para alterar wrappers.

### Evidência estática atual do MAM

- Código auditado: branch da PR #51 após sincronização com main, HEAD `d32e308b9a5954c5870cabd9ca55d5b00b88eb8a` (633 commits à frente, 0 atrás; PR draft).
- `MAM wrapper AST audit`: run `47126497136`; 30 testes aprovados; 100 arquivos Lua analisados, 0 erros de parsing e 0 arquivos ignorados. Foram encontrados 40 candidatos: 22 chamadas anteriores que já são a última expressão de retorno, 16 chamadas anteriores não retornadas diretamente, 1 captura de múltiplos resultados seguida de retorno e 1 resultado capturado não localizado no retorno. **Não há mais candidato de truncamento de tupla em `MapScreen.OnControl`**. Todos os achados restantes são revisão, confiança média; `api_contract_evidence` está ausente. O AST não prova defeito de runtime.
- Correção defensiva: `initialise/modded_map.lua` agora usa `pack_returns` e `unpack_returns` no wrapper `MapScreen.OnControl`, preservando todos os valores retornados pela função base, inclusive nils intermediários/finais. O primeiro retorno continua sendo usado para a condição de visibilidade.
- Teste de integração real do wrapper: `dst-mods/tests/minimap_return_arity_test.lua` carrega o arquivo MAM com uma função base que retorna `true, nil, "trailing-sentinel"` e confirma a preservação dos três valores; também verifica que um retorno único `false` continua inalterado. A suíte passou em Lua 5.1 no run `47126497242`.
- Único candidato restante de retorno capturado: `scripts/mod_main.lua:355`, callback `self.altdamagecalc`; o código seleciona um valor de dano/fallback. O contrato do callback precisa ser confirmado antes de qualquer mudança. Os 16 wrappers que não retornam diretamente a chamada anterior podem ser deliberadamente void/side-effect; não foram alterados por inferência lexical.

### Inventário estático e CI atual

- `DST forensic toolkit checks`: run `47126497154`; 13 testes aprovados.
- `DST minimap performance contract`: run `47126497127`; 8 testes aprovados.
- Artefato de inventário: 246 arquivos, 100 arquivos Lua, 173 sinais lexicais e 56 candidatos de registro; 0 conflitos cross-mod potenciais e 0 erros de leitura. Os sinais são pistas de revisão, não 173 defeitos. O verificador de sintaxe interno desse inventário estava indisponível; a sintaxe foi coberta separadamente pela CI do MAM.
- `Metals and More Lua checks`: run `47126497242`; parsing Lua 5.1 de todos os arquivos MAM e do simulador aprovado; runner DST Lab com 35 suites; configuração com 335 verificações; contratos de habilidade 19/19, integração Forge 15/15, StateGraph 10/10, container widget 7/7, listener simulator EVT-01–EVT-14 (14/14) e regrowth save references 11/11. Assets, empacotamento e verificação do pacote também passaram.
- Artefato de pacote CI `metals-and-more-reforged-2.9.7.zip`, artifact `15732801052`, SHA-256 `6ee7af2b3b619a1323777de849a4342df8bedee82b43deef13d5edd27cba13a6`. É artefato de validação da PR, não publicação/release.

### Decisão técnica

A única alteração de wrapper feita nesta rodada foi a preservação genérica da aridade de retorno em `MapScreen.OnControl`, independente de suposição sobre o contrato atual. Nenhum outro wrapper foi alterado com base na referência antiga ou nos sinais AST isolados. Próximo passo correto: obter o contrato correspondente ao build DST efetivamente instalado (ou evidência de runtime atual) para revisar `self.altdamagecalc` e os demais candidatos. Até lá, manter os achados como hipóteses. Esta auditoria continua em nível L2 de CI/harness; não demonstra L4 in-game nem L5 multiplayer.
