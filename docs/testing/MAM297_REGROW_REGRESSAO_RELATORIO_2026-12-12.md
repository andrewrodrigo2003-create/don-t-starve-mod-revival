# Regressão do contador de regrowth — relatório reproduzível (PR #90)

Data: 2026-12-12. Autorização: Andrew autorizou expressamente executar o
`run_lab.py` da branch de correção do MAM neste ambiente.

## Identificação

- PR: #90 (`don-t-starve-mod-revival`), branch `fix/mam-297-defeitos-2026-12-12`
- HEAD remoto testado: `31348dcc375f4949e0db8a98de2518866d358a7d`
- Worktree local: `d1557f5d7266cb4c4b769b14438e685ffa200249` — a única diferença
  para o HEAD remoto é 1 linha em `.github/workflows/metals-and-more-lua-checks.yml`
  (registro da regressão nova), que a integração não tem permissão para publicar.
  Os arquivos testados abaixo têm SHA-256 idêntico ao conteúdo da branch remota,
  conferido via API do GitHub em 2026-12-12.

| Arquivo | SHA-256 |
|---|---|
| `dst-mods/tests/modded_regrow_counter_race_test.lua` | `753cd76b78892c58c5b484cc453df42616cb7ebc1f14dcf0a7fc1e712e5d33a8` |
| `dst-mods/metals_and_reforged/initialise/modded_regrow.lua` | `cf04e87e3401dd2633ddc44a3f0a8c9af7a9f5795a3af511f9702be8b7589cdc` |
| `dst-mods/tests/run_lab.py` | `51c482d2eab515371430928b79d2ec16ed731dcfcad98ff42e7a2a405b38740b` |

Integridade: hashes antes e depois da execução idênticos; o `run_lab.py`
registrou `source-integrity: passed`.

## Execução

Ambiente sem `lua5.1`/`luac5.1` instalados. Portanto:

1. `python3 dst-mods/tests/run_lab.py --output <relatorio>.json --timeout 60`
   executou e registrou honestamente: checks Lua `blocked` (Lua 5.1
   indisponível, sem instalação automática), 8 checks Python `passed`,
   `source-integrity: passed`. Duas falhas locais registradas:
   - `tests/test_dst_lab_runner.py`: esperava 35 suítes Lua, registro tem 36
     (a regressão nova) — corrigido neste mesmo commit (contagem 36 + nome da
     regressão na lista), 17 testes OK localmente.
   - `dst-mods/tests/mod_asset_reference_test.py`: falta o PNG do ícone que só
     o passo KTools do CI gera; falha local de ambiente, não do código.
2. A regressão Lua foi executada via lupa (Lua 5.5 embutido, Python) sobre os
   arquivos com os hashes acima, a partir da raiz do repositório:
   saída `Regrowth counter race: 11 passed / 0 failed`.

Reprodução com Lua 5.1 (como no CI), da raiz do repositório:

```
lua5.1 dst-mods/tests/modded_regrow_counter_race_test.lua
# esperado: Regrowth counter race: 11 passed / 0 failed
```

## Os 11 checks (todos passed)

1. attempts/spawns stats table exposed
2. counter starts at zero
3. two ondropped before task count once
4. drop-pickup-drop before task counts once
5. pickup of counted entity decrements
6. re-drop after pickup counts again
7. pickup before task leaves counter untouched
8. onremove of counted entity decrements
9. onremove while pending does not decrement
10. ground spawn counted once
11. redundant drop of counted entity does not inflate

O harness aborta no primeiro check que falha (`error("FAIL: ...")`), então
`11 passed / 0 failed` implica cada um dos 11 checks acima aprovado, na ordem.

## Pendência de CI (declarada)

O workflow remoto ainda não lista `modded_regrow_counter_race_test.lua` na
etapa "Run all Metals and More regression harnesses", e
`test_registry_stays_in_sync_with_ci_workflow` compara o registro do
`run_lab.py` com o workflow — por isso o job `metals-and-more` falha no HEAD
`31348dc` mesmo com a contagem corrigida. A integração não tem permissão para
arquivos de workflow (403). Um mantenedor precisa adicionar 1 linha ao
workflow, após `modded_regrow_save_reference_test.lua`:

```
            dst-mods/tests/modded_regrow_counter_race_test.lua \
```

Até lá: evidência histórica verificável atendida; regressão executada e
registrada; execução da regressão pelo CI ainda não atendida. Não declarar
CI verde.
