# UM Beta — revalidação da integração de loot do Metals and More

**Data:** 2026-11-14  
**Projeto externo:** `Uncompromising-Survival/UncompromisingMode`  
**Branch consultada:** `utw-beta`  
**Commit consultado:** `6b5ce6a91845d37f926001cf76776e18d8b702a8`  
**MAM:** PR #51, HEAD-base `e929a83694c408afdc389260e59aebcc9df2c8dd`

## Evidência confirmada no código atual do UM Beta

1. `modmain.lua` define explicitamente `GLOBAL.UMCommonFns = require("tools/um_commonfns")`. A detecção de MAM por `GLOBAL.UMCommonFns ~= nil` corresponde ao global publicado pelo beta atual consultado.
2. `postinit/prefabs/firehound.lua` e `icehound.lua` registram `AddSimPostInit` para definir as tabelas compartilhadas `hound_fire` e `hound_cold`; ambas incluem a gema correspondente com chance `0.3`.
3. `postinit/prefabs/shark.lua` adiciona `rockjawleather` por `inst.components.lootdropper:AddChanceLoot("rockjawleather", 1)`.
4. `postinit/components/lootdropper.lua` envolve `DropLoot`, chama `GenerateLoot()` quando não recebe uma lista pronta e depois encaminha a lista para o método vanilla. Não substitui `AddChanceLoot` nem elimina a lista de chance do componente.
5. No script DST consultado, `LootDropper:AddChanceLoot` insere entradas em `self.chanceloot`; `GenerateLoot` processa a lista de chance e também o loot de tabela compartilhada. São caminhos distintos que podem coexistir.

## Resultado da auditoria do MAM

- A guarda `M.HasUncompromising()` usa o mesmo global publicado pelo branch atual do UM: **compatível com a interface observada**.
- Hounds em `Auto` cedem ao UM; `Always` adiciona os fragmentos do MAM de propósito. Isso evita duplicação no padrão sem impedir a escolha explícita do host.
- O tubarão recebe `sharkscale` via `AddChanceLoot`, enquanto o UM adiciona `rockjawleather` pelo mesmo mecanismo com prefab diferente. Não há colisão direta entre os nomes.
- O wrapper de `DropLoot` do UM preserva o fluxo de `GenerateLoot` quando não recebe lista pronta. A integração aditiva MAM não substitui esse wrapper.

## Limites e ações

- Esta revisão é leitura estática de fontes, não execução conjunta dentro do DST.
- O teste `loot_rewrite_runtime_test.lua` já simula `GLOBAL.UMCommonFns` e verifica hounds Auto/Always e a preservação das tabelas UM no modo Rewrite.
- A PR #52 adiciona correção separada para atomicidade da migração de receitas. O CI atual de Lua filtra PRs cujo destino é `main`; como #52 tem como destino a branch da #51, não há execução automática confirmada para este patch. Não declarar testes aprovados até executar o harness por uma via válida.
- Sem testes locais do usuário neste período, manter a #51 em draft e não promover a versão como pronta para jogo.
- Revalidar esta evidência sempre que o commit da branch `utw-beta` mudar.

## Revalidação da branch Beta atual — 2026-11-30

Fonte consultada: `Uncompromising-Survival/UncompromisingMode`, branch `utw-beta`, HEAD `c3a707743c579b27d76dc1857621338cc4d360f5` (commit de 2026-11-29). O `modinfo.lua` desta branch declara **On The Rocks! v1.6 Testing v6.0.4**, `api_version = 10`. Isso identifica o snapshot público da branch; não prova qual pacote Workshop está instalado no computador do usuário.

### Blobs relevantes revalidados
- `modmain.lua`: `b35c7bc6821f9ad2fbe800c72ed6548ddb7de00a`; continua publicando `GLOBAL.UMCommonFns`.
- `postinit/prefabs/firehound.lua`: `5bd2cd353e1cb362e18fb9ac5a0e5f309081ba42`; `hound_fire` ainda inclui `redgem` com chance 0.3.
- `postinit/prefabs/icehound.lua`: `d1c63a6adb0b91b6c87b463d6920bd73e6a28c36`; `hound_cold` ainda inclui `bluegem` com chance 0.3.
- `postinit/prefabs/shark.lua`: `74fc44b9f990e7b6d4a4190848b3e0f69ccd7895`; UM ainda adiciona `rockjawleather` via `AddChanceLoot`.
- `postinit/components/lootdropper.lua`: `d8f6edeb9dc2590d3355d9ba32886b6f4f1db819`; o wrapper ativo de `DropLoot` depende de `UM_CONFIG.FIRELOOT > 1`; a versão consultada chama `GenerateLoot()` e preserva `_DropLoot` no caminho normal. A antiga modificação de `GenerateLoot` aparece comentada no arquivo.
- `modinfo.lua`: `448e0581a8a1a0c4c107463aa2f7b31fed415642`; versão atual da branch declara 6.0.4/API 10.

### Impacto para o MAM
- A detecção `GLOBAL.UMCommonFns ~= nil` continua alinhada ao contrato público observado.
- Hounds: em `Auto`, MAM cede os rolls de fragmentos de gema quando UM está presente; `Always` continua sendo uma sobreposição explícita do host. O modo `Rewrite` também cede em `Auto` e só sobrepõe em `Always`.
- Shark: UM adiciona `rockjawleather`, enquanto MAM adiciona `sharkscale`; são prefabs diferentes, sem colisão nominal direta.
- O MAM continua usando `AddChanceLoot` e a guarda de fontes; não edita arquivos nem tabelas do UM no repositório de terceiros.

### Limites da evidência
- Esta é revalidação L1/L2 de fonte pública da branch `utw-beta` 6.0.4 e do código MAM. Não comprova equivalência byte a byte com o Workshop instalado.
- `um_beta_loot_compatibility_test.lua` é harness com stubs; não substitui teste in-game, multiplayer, nem validação com a versão exata instalada.
- Não declarar compatibilidade integral com UM Beta 6.0.4 até testar o conjunto real de mods e a versão exata no DST.
