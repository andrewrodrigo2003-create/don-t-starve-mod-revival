-- Static contract for globals used by the golden shovel post-init callback.
-- DST modmain runs in a restricted environment; engine globals must be accessed
-- through the explicitly exposed GLOBAL table.
local file = assert(io.open("dst-mods/metals_and_reforged/modmain.lua", "r"))
local source = file:read("*a")
file:close()

local start_at = assert(source:find("local function FinishedWork(owner, data)", 1, true),
    "golden shovel FinishedWork callback is missing")
local end_at = assert(source:find("\n\tlocal function onequipgold", start_at, true),
    "golden shovel FinishedWork callback boundary is missing")
local body = source:sub(start_at, end_at)

assert(body:find("GLOBAL.CAMERASHAKE.SIDE", 1, true),
    "camera shake must use GLOBAL.CAMERASHAKE")
assert(body:find("GLOBAL.TheSim:FindEntities", 1, true),
    "entity search must use GLOBAL.TheSim")
assert(body:find('GLOBAL.SpawnPrefab("shovel_dirt")', 1, true),
    "dirt prefab spawn must use GLOBAL.SpawnPrefab")

assert(body:find("[^%.%w_]CAMERASHAKE%.SIDE") == nil,
    "unqualified CAMERASHAKE reference remains")
assert(body:find("[^%.%w_]TheSim:FindEntities") == nil,
    "unqualified TheSim reference remains")
assert(body:find("[^%.%w_]SpawnPrefab%(") == nil,
    "unqualified SpawnPrefab reference remains")

print("Golden shovel global namespace contract: passed")
