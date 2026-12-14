-- Targeted contract for wanted_tiles indexing (PR #85 incorporation) and the
-- gold drop rename gold_ore -> goldnugget 0.05 (PR #85/#88).
-- Run from the repository root with Lua 5.1:
--   lua5.1 dst-mods/tests/modded_regrow_wanted_tiles_test.lua

local passed = 0
local function check(condition, label)
    assert(condition, label)
    passed = passed + 1
end

-- ---------------------------------------------------------------------------
-- Gold drop contract: goldnugget 0.05 in both files, no active gold_ore.
-- ---------------------------------------------------------------------------
local function read_file(path)
    local f = assert(io.open(path, "r"))
    local text = f:read("*a")
    f:close()
    return text
end

for _, path in ipairs({
    "dst-mods/metals_and_reforged/initialise/modded_drops.lua",
    "dst-mods/metals_and_reforged/scripts/prefabs/newrocks.lua",
}) do
    local found = false
    for line in read_file(path):gmatch("[^\n]+") do
        local code = line:gsub("%-%-.*$", "")
        assert(code:find("gold_ore", 1, true) == nil,
            path .. ": no active gold_ore drop: " .. line)
        if code:find("goldnugget", 1, true) and code:find("0%.05") then
            found = true
        end
    end
    check(found, path .. ": goldnugget 0.05 drop present")
end

-- ---------------------------------------------------------------------------
-- wanted_tiles: only tiles of active spawners are indexed / spawned on.
-- ---------------------------------------------------------------------------
local DESERT, ROCKY, FOREST = 1, 2, 99
-- Grid coords 0..4 x 0..4. Desert: (0,0),(1,0). Rocky: row y=1.
-- Everything else forest (irrelevant); (4,4) invalid -> GetTile returns nil.
local grid = {}
local function set_tile(x, y, tile)
    grid[x .. "," .. y] = tile
end
for x = 0, 4 do
    for y = 0, 4 do
        set_tile(x, y, FOREST)
    end
    set_tile(x, 1, ROCKY)
end
set_tile(0, 0, DESERT)
set_tile(1, 0, DESERT)
grid["4,4"] = nil

local gettile_calls = {}
local spawned = {}

GLOBAL = {
    TILE_SCALE = 4,
    WORLD_TILES = { DESERT_DIRT = DESERT, ROCKY = ROCKY },
    STRINGS = { NAMES = { MIGRATION_PORTAL = "migration_portal" } },
    TheNet = { GetIsServer = function() return true end },
    Vector3 = function(x, y, z)
        return { x = x, y = y, z = z, Get = function(self) return self.x, self.y, self.z end }
    end,
    SpawnPrefab = function(prefab)
        local inst = { prefab = prefab }
        inst.Transform = {
            SetPosition = function(_, x, y, z)
                inst.pos = { x = x, z = z }
                table.insert(spawned, inst)
            end,
        }
        return inst
    end,
    TheWorld = {
        state = { time = 0, cycles = 2, iswinter = false },
        Map = {
            GetSize = function() return 4, 4 end,
            GetTile = function(_, x, y)
                table.insert(gettile_calls, { x = x, y = y })
                return grid[x .. "," .. y]
            end,
            IsPassableAtPoint = function() return true end,
        },
    },
}
TUNING = { TOTAL_DAY_TIME = 480, SEG_TIME = 30 }

-- Deterministic randomness: first indexed tile, centre of tile.
local real_random = math.random
math.random = function(a, b)
    if a == nil then return 0.5 end
    return a
end

local callbacks = {}
AddPrefabPostInit = function(prefab, fn)
    callbacks[prefab] = fn
end

dofile("dst-mods/metals_and_reforged/initialise/modded_regrow.lua")

local init_task, periodic_task
local world = {
    ismastersim = true,
    DoTaskInTime = function(_, _, fn) init_task = fn end,
    DoPeriodicTask = function(_, _, fn) periodic_task = fn end,
}
check(type(callbacks.world) == "function", "world post-init registered")
callbacks.world(world)
check(init_task ~= nil, "indexing task scheduled")
init_task()
check(periodic_task ~= nil, "periodic spawner task scheduled")

local function tile_of_spawn(inst)
    -- point = (tile - halfworld(2)) * TILE_SCALE with centred random
    return math.floor(inst.pos.x / 4 + 2), math.floor(inst.pos.z / 4 + 2)
end

local function assert_spawns_on_wanted_tiles(label)
    for _, inst in ipairs(spawned) do
        local tx, ty = tile_of_spawn(inst)
        local tile = grid[tx .. "," .. ty]
        if inst.prefab == "spikyrock" then
            check(tile == DESERT, label .. ": spikyrock only on desert, got " .. tostring(tile))
        else
            check(tile == ROCKY, label .. ": " .. inst.prefab .. " only on rocky, got " .. tostring(tile))
        end
    end
end

-- segage = cycles*480/30 = 32 -> all non-winter spawners fire.
periodic_task()
check(#spawned >= 1, "spawners fired on indexed wanted tiles")
assert_spawns_on_wanted_tiles("initial")

-- Relevant -> irrelevant: desert becomes forest after indexing. Stale entries
-- must be dropped, never reinserted under the irrelevant tile, never spawn.
set_tile(0, 0, FOREST)
set_tile(1, 0, FOREST)
spawned = {}
GLOBAL.TheWorld.state.cycles = 4 -- segage 64
periodic_task()
for _, inst in ipairs(spawned) do
    check(inst.prefab ~= "spikyrock", "no spikyrock spawn after desert turned forest")
end
assert_spawns_on_wanted_tiles("relevant-to-irrelevant")

-- Irrelevant -> relevant after indexing: not indexed until reindex, so the
-- new desert tile must not be used (and must not crash anything).
set_tile(3, 3, DESERT)
spawned = {}
GLOBAL.TheWorld.state.cycles = 6 -- segage 96
periodic_task()
for _, inst in ipairs(spawned) do
    local tx, ty = tile_of_spawn(inst)
    check(not (tx == 3 and ty == 3), "unindexed new desert tile is not used")
    check(inst.prefab ~= "spikyrock", "spikyrock still has no indexed desert tile")
end
assert_spawns_on_wanted_tiles("irrelevant-to-relevant")

-- No invalid coordinates ever reached GetTile: numeric AND inside the
-- mock grid bounds (coords 0..4 x 0..4; (4,4) is the invalid nil tile,
-- which may be probed but nothing outside the grid may be).
for _, call in ipairs(gettile_calls) do
    check(type(call.x) == "number" and type(call.y) == "number",
        "GetTile always called with numeric coordinates")
    check(call.x >= 0 and call.x <= 4 and call.y >= 0 and call.y <= 4,
        "GetTile coordinates within map bounds")
    check(call.x == math.floor(call.x) and call.y == math.floor(call.y),
        "GetTile coordinates are whole tile indices")
end

math.random = real_random
print(string.format("Regrow wanted_tiles + gold drops: %d passed / 0 failed", passed))
