from pathlib import Path

root = Path("dst-mods/metals_and_reforged")
modinfo = (root / "modinfo.lua").read_text(encoding="utf-8")
config = (root / "scripts/mam/config.lua").read_text(encoding="utf-8")
component = (root / "scripts/components/smelter.lua").read_text(encoding="utf-8")
prefab = (root / "scripts/prefabs/metal_smelter.lua").read_text(encoding="utf-8")
smelting = (root / "scripts/smelting.lua").read_text(encoding="utf-8")

# The MAM-specific collector-robot integration must stay removed.
for source in (modinfo, config, component, prefab):
    for identifier in (
        "mam_robot_smelting",
        "TryStartRobotBatch",
        "TryAutoHarvestToStorage",
        "has_active_collector_robot",
        "storagerobot",
        "winona_storage_robot",
    ):
        assert identifier not in source, f"removed automation identifier returned: {identifier}"

# Manual batch smelting remains an active, configurable feature.
assert 'name = "mam_batch"' in modinfo
assert "mam_batch" in config
assert "batch_count_for" in smelting
assert "CalculateSmelterPlan" in smelting
assert "ForecastSmelterPlan" in smelting
assert "StartSmelting" in component
assert "TryStartRobotBatch" not in component
assert "TryAutoHarvestToStorage" not in component
print("PASS: robot forge automation remains removed; manual batch smelting is preserved")
