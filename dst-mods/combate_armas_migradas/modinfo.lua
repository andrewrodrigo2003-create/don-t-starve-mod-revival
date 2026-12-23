-- PROVISORIO (etapa 1 da migracao MAM -> combate, 2026-12-23).
-- Nome/pasta definitivos do mod de combate ainda sao decisao de Andrew.
-- Nao publicar: proveniencia/licenca item a item pendente (D5).
name = "Combate - Armas Migradas (provisorio)"
description = "Armas/itens quebrados migrados do Metals and More Reforged para o mod de combate. Etapa 1: prefabs e infraestrutura copiados; receitas/balanceamento e desligamento no MAM sao a etapa 2."
author = "Andrew"
version = "0.1.0-dev"
forumthread = ""
api_version = 10
dst_compatible = true
all_clients_require_mod = true
client_only_mod = false
configuration_options = {
    {
        name = "legacy_forge_weapon_abilities",
        label = "Habilidades das armas da Forja / Forge weapon abilities",
        hover = "Liga as habilidades especiais (leap/lunge/parry/arremesso) das armas migradas.",
        options = {
            { description = "Ligado / On", data = true },
            { description = "Desligado / Off", data = false },
        },
        default = true,
    },
    {
        name = "cursedpig",
        label = "Invocar o Porco Amaldicoado? / Summon Cursed Pig?",
        hover = "Ativado: um Porco Amaldicoado aparece ao matar porcos comuns.",
        options = {
            { description = "Desligado / Off", data = false },
            { description = "Ligado / On", data = true },
        },
        default = false,
    },
}
