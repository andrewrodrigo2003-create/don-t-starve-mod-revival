"""Contrato da etapa 1 da migracao MAM -> combate (2026-12-23).

Prova estatica: 9/9 grupos migrados presentes no pacote de combate como
copia fiel (byte a byte) do MAM, 3 itens que ficam fora do pacote, MAM
intocado (prefabs e receitas seguem la ate a etapa 2) e manifesto de
assets binarios com hash de copia conferindo contra a origem.
"""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAM = ROOT / "metals_and_reforged"
COMBAT = ROOT / "combate_armas_migradas"

MIGRATED_PREFABS = [
    "forginghammer", "forginghammerold", "pithpike", "pithpikeold",
    "spiralspear", "blacksmith_edge", "blacksmith_edgeold",
    "jagged_armor", "tfwp_hats", "cursed_piggy", "cursed_piggy_mask",
    "cursed_piggy_weapon", "halberd", "donharpoon",
    "forgespear_fx", "weaponsparks_fx",
]
STAYS_IN_MAM = ["scepter", "forkstick", "shears"]

combat_main = (COMBAT / "modmain.lua").read_text(encoding="utf-8")
mam_main = (MAM / "modmain.lua").read_text(encoding="utf-8")

for name in MIGRATED_PREFABS:
    src = MAM / "scripts" / "prefabs" / f"{name}.lua"
    dst = COMBAT / "scripts" / "prefabs" / f"{name}.lua"
    assert dst.exists(), f"prefab migrado ausente no combate: {name}"
    assert dst.read_bytes() == src.read_bytes(), f"copia divergiu da origem: {name}"
    assert f'"{name}"' in combat_main, f"prefab nao registrado no combate: {name}"
    assert f'"{name}"' in mam_main, f"MAM perdeu prefab antes da etapa 2: {name}"

for name in STAYS_IN_MAM:
    assert f'"{name}"' not in combat_main, f"{name} devia ficar so no MAM"
    assert not (COMBAT / "scripts" / "prefabs" / f"{name}.lua").exists()
    assert f'AddRecipe2("{name}"' in mam_main, f"receita de {name} sumiu do MAM"

# Etapa 1 nao registra receita no combate (estacao/custo = etapa 2).
assert "AddRecipe2(" not in combat_main

# Infraestrutura copiada fielmente.
for rel in [
    "initialise/modded_forgepack.lua", "initialise/modded_mace.lua",
    "initialise/modded_pithpikemove.lua", "initialise/modded_playerpost.lua",
    "scripts/mod_main.lua", "scripts/mod_prefab.lua", "scripts/tot_tuning.lua",
    "scripts/brains/cursed_piggybrain.lua",
    "scripts/stategraphs/SGcursed_piggy.lua",
    "scripts/components/aoespell.lua", "scripts/components/aoeweapon_leap.lua",
    "scripts/components/aoeweapon_lunge.lua", "scripts/components/parryweapon.lua",
    "scripts/components/helmsplitter.lua", "scripts/components/multithruster.lua",
]:
    assert (COMBAT / rel).read_bytes() == (MAM / rel).read_bytes(), rel

manifest = json.loads((COMBAT / "ASSETS_MANIFEST.json").read_text(encoding="utf-8"))
assert len(manifest["assets"]) == 32
for entry in manifest["assets"]:
    origin = MAM / entry["path"]
    assert origin.exists(), entry["path"]
    digest = hashlib.sha256(origin.read_bytes()).hexdigest()
    assert digest == entry["sha256_hash_de_copia"], entry["path"]
    assert origin.stat().st_size == entry["bytes"], entry["path"]

print("PASS: migracao etapa 1 - 9/9 grupos no combate (copia fiel), "
      "scepter/forkstick/shears so no MAM, MAM intocado, "
      "32 assets com hash de copia conferido")
