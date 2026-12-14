# MAM — crash do sistema de magia (aoespell) 2026-12-13

Relato de Andrew: interação com o novo sistema de magia crasha o jogo com outro mod (nome incerto, "batter wood work three" — não localizado em logs/arquivos conhecidos nem na Oficina com esse nome).

## Causa isolada (ModXpector + servidor offline)
`dst-mods/metals_and_reforged/scripts/components/aoespell.lua` sombreia o componente vanilla de mesmo nome, mas só implementava a API Forge do MAM (`SetAOESpell`). A API vanilla de magia (`SetSpellFn`/`spellfn`) não existia: qualquer outro mod ou prefab do jogo que use a API vanilla crasha ao carregar/usar.

Reprodução no motor real (antes): `MAGIA_SETSPELLFN=nil`, `attempt to call method 'SetSpellFn' (a nil value)`.

## Correção
`aoespell.lua` vira superconjunto compatível: mantém API MAM (SetAOESpell, gate rechargeable, reticule_spawner, evento aoe_casted, OnSpellCast/SetSpellType) e restaura API vanilla (SetSpellFn, spellfn com retorno success/reason, CanCast com spellbook/fueled/rider/CanCastAtPoint, evento oncastaoespell). Nenhum código de outro mod copiado.

## Validação
Dois boots no servidor dedicado offline com ModXpector: boot limpo, zero erro Lua; probe `MAGIA_FIX_SETSPELLFN=function CALLED=true OK=true`, `MAGIA_FIX_CANCAST=true` nos dois boots (segundo com save reaproveitado).

## Sugestões
- Mesmo padrão nos outros componentes que sombreiam vanilla: `aoeweapon_leap`, `aoeweapon_lunge`, `parryweapon` (conferir API vanilla × MAM).
- Confirmar nome/ID do mod de woodwork com Andrew para teste de compatibilidade direto.

## Revisão cruzada (ChatGPT) — bloqueadores corrigidos
CanCast divergia do contrato vanilla e CastSpell executava os dois callbacks se ambos definidos. Correção conferida contra o `scripts.zip` do servidor: spellfn definido = caminho vanilla exato (spellbook/GetGrandOwner/fueled:IsEmpty/isplayer/rider/CanCastAtPoint); caminho MAM só com spellfn nil; ambos definidos = só spellfn executa. Revalidação: dois boots limpos (2º com save), zero erro Lua, probe `MAGIA2_BOTH spellfn=true aoe=false ok=true`, `MAGIA2_CANCAST=true`.

## Evidência completa (revisão PR #96, reexecutado 2026-12-14)

### SHA testado
- PR #96 HEAD testado: `0a6c0f8892c34bce771cf457e00ce9437c399acb` (branch `fix/mam-magia-aoespell-2026-12-13`), base candidata 2.9.7 `9ba363d65f632388cc6f6f3cffea1894c9c7c297` (PR #51).
- Arquivo sob teste `dst-mods/metals_and_reforged/scripts/components/aoespell.lua`: blob `f5589e2a70d9093ef2e5246114f7424e892a22d8`, sha256 `b7e450bc92931234944a35bed8a51ae1f25b3456110b8c215abaa978cbe5adc8` — conferido idêntico entre o HEAD da PR (leitura na origem) e a cópia instalada no servidor de teste (`/tmp/mam-test`, MAM 2.9.7 da candidata + este arquivo).
- Nota: este commit de evidência altera só `docs/testing/`; o código testado é o do HEAD acima.

### Ambiente / dependências
- Servidor dedicado DST offline (sem token Klei), build `765779` (`server/version.txt`), binário `dontstarve_dedicated_server_nullrenderer_x64`, cluster isolado `MAGIA96`, `-offline -console -skip_update_server_mods`, `LD_PRELOAD=udp_shim.so` do lab.
- Mods carregados (log): `metals_and_reforged` (Metals and More Reforged) Version 2.9.7; `modxpector` (ModXpector) Version 6.2.0-dev (`test_mode=true`). Nenhum outro mod.
- Host: Linux 7.0.0-56-generic x86_64, Python 3.12.3 (runner). Sem cliente gráfico — prova server-side apenas; HUD/visual fora do escopo.

### Procedimento reproduzível
1. Montar `/tmp/mam-test`: cópia de `dst-mods/metals_and_reforged` da candidata 2.9.7 + `aoespell.lua` do HEAD testado (sha256 acima).
2. Runner e probe versionados junto à evidência: `evidencia-magia-aoespell-2026-12-13/run_magia96.py` e `cmds_probe.txt` (caminhos do lab do Muse: servidor em `~/workspace/dst-server/server`, ModXpector em `~/workspace/modxpector/modxpector`).
3. Boot 1 (save novo): `python3 run_magia96.py --mam-dir /tmp/mam-test --label magia96-boot1 --cmds-file cmds_probe.txt`
4. Boot 2 (save reaproveitado): mesmo comando com `--label magia96-boot2 --keep-save`.
5. Probe (console do servidor): localiza ponto em terra firme, spawna `grass` + `aoespell`, define `spellfn` e `aoe_cast`, chama `CastSpell`/`CanCast` e imprime marcadores `MAGIA_*`; shutdown via `c_shutdown(true)`.

### Resultado (2026-12-14, dois boots)
- Boot 1: `ready=true, crashed_boot=false, rc=0, done=true, lua_errors=0`; mundo gerado seed `1354384011`.
- Boot 2: `ready=true, crashed_boot=false, rc=0, done=true, lua_errors=0` (save do boot 1 reaproveitado).
- Marcadores idênticos nos dois boots:
  - `MAGIA2_BOTH spellfn=true aoe=false ok=true` (ambos definidos → só spellfn executa)
  - `MAGIA2_CANCAST=true`
  - `MAGIA_API SetSpellFn=function SetAOESpell=function`
- Zero ocorrências de `LUA ERROR` nos dois `server_log.txt`.

### Logs brutos
Em `docs/testing/evidencia-magia-aoespell-2026-12-13/` (integrais, sem edição):
`boot1_server_log.txt` (sha256 `c776c8092db7916b765f78ab0132b3f09fa32919bb1b768580e901b78911d115`),
`boot2_server_log.txt` (sha256 `7bf1f02b32361df0702dea9e895959644ea9d281979c67f854d063ca78531db8`),
`boot1_stdout.log`, `boot2_stdout.log`, `boot1_summary.json`, `boot2_summary.json`,
`cmds_probe.txt`, `run_magia96.py`.
