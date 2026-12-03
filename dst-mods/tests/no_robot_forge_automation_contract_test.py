from pathlib import Path

root = Path("dst-mods/metals_and_reforged")
modinfo = (root / "modinfo.lua").read_text(encoding="utf-8")
config = (root / "scripts/mam/config.lua").read_text(encoding="utf-8")
component = (root / "scripts/components/smelter.lua").read_text(encoding="utf-8")
prefab = (root / "scripts/prefabs/metal_smelter.lua").read_text(encoding="utf-8")
smelting = (root / "scripts/smelting.lua").read_text(encoding="utf-8")
automation_doc = Path("docs/design/WOBOT_METALLURGY_AUTOMATION.md").read_text(encoding="utf-8")
integrated_296 = Path("docs/design/INTEGRATED_METALLURGY_SYSTEM_2.9.6.md").read_text(encoding="utf-8")
master_plan = Path("docs/METALS_AND_MORE_REFORGED_MASTER_PLAN.md").read_text(encoding="utf-8")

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

# Historical architecture documents must not be mistaken for current requirements.
assert "ARQUIVO HISTÓRICO" in automation_doc
assert "PROPOSTA RETIRADA EM 2026-11-30" in automation_doc
assert "historical snapshot of the 2.9.6 test branch" in integrated_296
assert "[HISTÓRICO — SUPERSEDIDO EM 2026-11-30]" in master_plan
assert "automação MAM da forja por W.O.B.O.T./W.I.N.bot e containers foi retirada" in master_plan
print("PASS: robot forge automation remains removed; batch smelting is preserved and stale docs are marked historical")
