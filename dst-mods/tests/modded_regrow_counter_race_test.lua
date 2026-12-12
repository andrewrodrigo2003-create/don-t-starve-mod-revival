-- Regression harness for the regrowth ground-counter race (PR #90 review):
-- a second ondropped used to cancel the pending accounting task while
-- onground was already true, so the increment was lost forever.
local callbacks = {}

GLOBAL = {
    TILE_SCALE = 4,
    STRINGS = { NAMES = { MIGRATION_PORTAL = "migration_portal" } },
    TheNet = { GetIsServer = function() return true end },
}
WORLD_TILES = { DESERT_DIRT = 1, ROCKY = 2 }

AddPrefabPostInit = function(prefab, fn)
    callbacks[prefab] = fn
end

dofile("dst-mods/metals_and_reforged/initialise/modded_regrow.lua")

local passed = 0
local function check(value, message)
    if not value then
        error("FAIL: " .. message)
    end
    passed = passed + 1
end

local function count()
    return simpleregrowth.prefab_count_on_ground.spikyrock
end

-- Entity with a manual task queue: DoTaskInTime only runs on flush(),
-- and Cancel() really prevents execution, like the engine.
local function make_entity(owner)
    local ent = {
        components = { inventoryitem = { owner = owner } },
        tasks = {},
        listeners = {},
    }
    function ent:DoTaskInTime(_, fn)
        local task = { fn = fn, cancelled = false }
        function task:Cancel()
            self.cancelled = true
        end
        table.insert(self.tasks, task)
        return task
    end
    function ent:ListenForEvent(event, fn)
        self.listeners[event] = fn
    end
    function ent:flush()
        local pending = self.tasks
        self.tasks = {}
        for _, task in ipairs(pending) do
            if not task.cancelled then
                task.fn()
            end
        end
    end
    function ent:drop()
        self.components.inventoryitem.owner = nil
        self.listeners.ondropped()
    end
    function ent:pickup()
        self.components.inventoryitem.owner = {}
        self.listeners.onpickup()
    end
    callbacks.spikyrock(ent)
    return ent
end

check(type(simpleregrowth.spawn_stats) == "table", "attempts/spawns stats table exposed")
check(count() == 0, "counter starts at zero")

-- A: two ondropped before the accounting task runs -> exactly one increment.
local a = make_entity({})
a:drop()
a:drop()
a:flush()
check(count() == 1, "two ondropped before task count once, got " .. count())

-- B: drop -> pickup -> drop, all before any task runs -> counted once.
local b = make_entity({})
b:drop()
b:pickup()
b:drop()
b:flush()
check(count() == 2, "drop-pickup-drop before task counts once, got " .. count())

-- C: counted entity picked up and dropped again -> 1 -> 0 -> 1 for it.
a:pickup()
check(count() == 1, "pickup of counted entity decrements, got " .. count())
a:drop()
a:flush()
check(count() == 2, "re-drop after pickup counts again, got " .. count())

-- D: drop then pickup before the task: no increment, no negative count.
local d = make_entity({})
d:drop()
d:pickup()
d:flush()
check(count() == 2, "pickup before task leaves counter untouched, got " .. count())

-- E: removal of a counted entity decrements; removal while pending does not.
a.listeners.onremove()
check(count() == 1, "onremove of counted entity decrements, got " .. count())
local e = make_entity({})
e:drop()
e.listeners.onremove()
e:flush()
check(count() == 1, "onremove while pending does not decrement, got " .. count())

-- F: entity spawned on the ground (no owner) is counted by the initial task.
local f = make_entity(nil)
f:flush()
check(count() == 2, "ground spawn counted once, got " .. count())
f:drop()
f:flush()
check(count() == 2, "redundant drop of counted entity does not inflate, got " .. count())

print("Regrowth counter race: " .. passed .. " passed / 0 failed")
