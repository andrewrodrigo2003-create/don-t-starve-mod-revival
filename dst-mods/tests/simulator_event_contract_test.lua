-- Source-backed regression suite for DST EntityScript listener contracts.
package.path = "dst-mods/tests/?.lua;dst-mods/tests/?/init.lua;" .. package.path

local Simulator = require("simulator.bootstrap")
local EventBus = Simulator.EventBus
local Entity = Simulator.Entity
local passed = 0

local function check(id, fn)
    fn()
    passed = passed + 1
    print(id .. " PASS")
end

check("EVT-01", function()
    local bus, calls = EventBus.new(), 0
    bus:Listen("single", function() calls = calls + 1 end, {})
    assert(bus:Push("single") == 1 and calls == 1)
end)

check("EVT-02", function()
    local bus, calls, owner = EventBus.new(), 0, {}
    local function callback() calls = calls + 1 end
    bus:Listen("duplicate", callback, owner)
    bus:Listen("duplicate", callback, owner)
    assert(bus:Push("duplicate") == 2 and calls == 2,
        "duplicate registrations must each be delivered")
end)

check("EVT-03", function()
    local bus, calls, owner_a, owner_b = EventBus.new(), 0, {}, {}
    local function shared() calls = calls + 1 end
    bus:Listen("remove-duplicates", shared, owner_a)
    bus:Listen("remove-duplicates", shared, owner_a)
    bus:Listen("remove-duplicates", shared, owner_b)
    assert(bus:Remove("remove-duplicates", shared, owner_a) == 2,
        "removal must remove all duplicate references owned by the caller")
    assert(bus:Count("remove-duplicates") == 1)
    assert(bus:Push("remove-duplicates") == 1 and calls == 1,
        "removal by one owner must preserve another owner's callback")
end)

check("EVT-04", function()
    local bus, order, owner_a, owner_b = EventBus.new(), {}, {}, {}
    local token_b
    bus:Listen("snapshot-remove", function()
        order[#order + 1] = "A"
        bus:Remove("snapshot-remove", token_b, owner_b)
    end, owner_a)
    token_b = bus:Listen("snapshot-remove", function()
        order[#order + 1] = "B"
    end, owner_b)
    assert(bus:Push("snapshot-remove") == 2)
    assert(table.concat(order) == "AB",
        "a callback removed during dispatch must remain in the current snapshot")
    order = {}
    assert(bus:Push("snapshot-remove") == 1)
    assert(table.concat(order) == "A",
        "the removed callback must be absent from subsequent dispatches")
end)

check("EVT-05", function()
    local bus, order, owner = EventBus.new(), {}, {}
    local added = false
    bus:Listen("snapshot-add", function()
        order[#order + 1] = "A"
        if not added then
            added = true
            bus:Listen("snapshot-add", function() order[#order + 1] = "C" end, owner)
        end
    end, owner)
    bus:Listen("snapshot-add", function() order[#order + 1] = "B" end, owner)
    bus:Push("snapshot-add")
    assert(table.concat(order) == "AB", "new callback entered the active snapshot")
    order = {}
    bus:Push("snapshot-add")
    assert(table.concat(order) == "ABC", "new callback missing from the next dispatch")
end)

check("EVT-06", function()
    local bus, order, owner = EventBus.new(), {}, {}
    local reentered = false
    bus:Listen("reentrant", function()
        order[#order + 1] = "A"
        if not reentered then
            reentered = true
            bus:Listen("reentrant", function() order[#order + 1] = "C" end, owner)
            bus:Push("reentrant")
        end
    end, owner)
    bus:Listen("reentrant", function() order[#order + 1] = "B" end, owner)
    bus:Push("reentrant")
    assert(table.concat(order) == "AABCB",
        "re-entrant dispatch must use a fresh snapshot without corrupting the outer bucket")
    assert(bus:Count("reentrant") == 3,
        "outer dispatch must not overwrite the listener registered during re-entrancy")
end)

check("EVT-07", function()
    local world = Simulator.World.new()
    local entity = world:SpawnEntity("onremove_probe")
    local handle = entity:DoTaskInTime(5, function() error("cancelled task executed") end)
    local task_cancelled_during_onremove
    entity:ListenForEvent("onremove", function(source, data)
        assert(source == entity and type(data) == "table")
        task_cancelled_during_onremove = handle:IsCancelled()
    end)
    assert(world:RemoveEntity(entity))
    assert(task_cancelled_during_onremove == false,
        "pending tasks must still exist while onremove listeners execute")
    assert(handle:IsCancelled(), "pending entity tasks must be cancelled after onremove")
end)

check("EVT-08", function()
    local bus, later_called = EventBus.new(), false
    bus:Listen("callback-error", function() error("expected callback failure") end, {})
    bus:Listen("callback-error", function() later_called = true end, {})
    local ok, err = pcall(function() bus:Push("callback-error") end)
    assert(not ok and tostring(err):find("expected callback failure", 1, true))
    assert(not later_called, "dispatcher must not swallow a callback error or continue")
end)

check("EVT-09", function()
    local bus, order, owner = EventBus.new(), {}, {}
    bus:Listen("local-order", function() order[#order + 1] = "first" end, owner)
    bus:Listen("local-order", function() order[#order + 1] = "second" end, owner)
    bus:Push("local-order")
    assert(table.concat(order, ",") == "first,second",
        "callbacks for one listener must preserve registration order")
end)

check("EVT-10", function()
    local source, observer = Entity.new("source"), Entity.new("observer")
    local seen_source, seen_data, seen_extra
    local payload = { value = 42 }
    observer:ListenForEvent("payload", function(event_source, data, extra)
        seen_source, seen_data, seen_extra = event_source, data, extra
    end, source)
    source:PushEvent("payload", payload, "extra-argument")
    assert(seen_source == source)
    assert(seen_data == payload and seen_data.value == 42)
    assert(seen_extra == "extra-argument")
end)

check("EVT-11", function()
    local source = Entity.new("shared_source")
    local observer_a, observer_b = Entity.new("observer_a"), Entity.new("observer_b")
    local calls = 0
    local function shared_callback() calls = calls + 1 end
    observer_a:ListenForEvent("shared", shared_callback, source)
    observer_b:ListenForEvent("shared", shared_callback, source)
    assert(observer_a:RemoveEventCallback("shared", shared_callback, source) == 1)
    source:PushEvent("shared")
    assert(calls == 1,
        "removing a callback from one observer must not remove another observer's registration")
end)

check("EVT-12", function()
    local source, observer = Entity.new("cleanup_source"), Entity.new("cleanup_observer")
    local calls = 0
    observer:ListenForEvent("cleanup", function() calls = calls + 1 end, source)
    assert(source.events:Count("cleanup") == 1)
    assert(observer:Remove())
    assert(not observer:Remove(), "entity removal must be idempotent")
    source:PushEvent("cleanup")
    assert(calls == 0 and source.events:Count("cleanup") == 0,
        "removed observer must not retain a subscription on another entity")
end)

check("EVT-13", function()
    local source, observer = Entity.new("removed_source"), Entity.new("source_observer")
    local calls = 0
    observer:ListenForEvent("watched", function() calls = calls + 1 end, source)
    assert(#observer._subscriptions == 1)
    assert(source:Remove())
    assert(source.events:Count() == 0,
        "removing an event source must clear its listener table")
    assert(#observer._subscriptions == 0,
        "source removal must clear the observer's reverse subscription reference")
    source:PushEvent("watched")
    observer:Remove()
    assert(calls == 0)
end)

check("EVT-14", function()
    local removing, observer = Entity.new("removing"), Entity.new("late_observer")
    removing:ListenForEvent("onremove", function()
        observer:ListenForEvent("late", function() error("late listener must be detached") end, removing)
    end)
    assert(removing:Remove())
    assert(removing.events:Count("late") == 0,
        "listeners added during onremove must be cleared by final lifecycle cleanup")
    assert(#observer._subscriptions == 0,
        "late onremove registration must not leave reverse bookkeeping behind")
    observer:Remove()
end)

check("EVT-15", function()
    local source = Entity.new("source_removed_during_dispatch")
    local remover, observer = Entity.new("remover"), Entity.new("observer")
    local observer_called = false
    remover:ListenForEvent("remove-source", function() source:Remove() end, source)
    observer:ListenForEvent("remove-source", function() observer_called = true end, source)
    source:PushEvent("remove-source")
    assert(observer_called,
        "callbacks already copied into the dispatch snapshot must still run after source removal")
    assert(source.events:Count() == 0)
end)

check("EVT-16", function()
    local source_a, source_b = Entity.new("source_a"), Entity.new("source_b")
    local observer = Entity.new("multi_source_observer")
    local calls = 0
    local function callback() calls = calls + 1 end
    observer:ListenForEvent("multi", callback, source_a)
    observer:ListenForEvent("multi", callback, source_b)
    assert(#observer._subscriptions == 2)
    source_a:Remove()
    assert(#observer._subscriptions == 1,
        "removing one source must prune only that source's reverse subscription")
    source_b:PushEvent("multi")
    source_a:PushEvent("multi")
    assert(calls == 1, "other source subscription must remain active")
    observer:Remove()
    source_b:Remove()
end)

print("DST listener contract suite: " .. passed .. "/16 passed; simulator " ..
    Simulator.version .. "; evidence L2-contract-simulation")
