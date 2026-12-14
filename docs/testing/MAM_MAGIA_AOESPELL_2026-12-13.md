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
