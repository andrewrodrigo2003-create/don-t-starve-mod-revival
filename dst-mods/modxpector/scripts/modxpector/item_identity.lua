-- Read-only, fail-closed snapshots of client-visible item identity.
-- This module never mutates entities, inventories, containers, or stack sizes.
local M = {}
local MAX_COLLECTION_ENTRIES = 512

local function safe_call(protected_call, fn, ...)
    if type(protected_call) ~= "function" or type(fn) ~= "function" then
        return false, nil
    end
    return protected_call(fn, ...)
end

local function finite_number(value)
    return type(value) == "number" and value == value
        and value ~= math.huge and value ~= -math.huge
end

local function valid_entity(entity, protected_call)
    if entity == nil or type(entity.IsValid) ~= "function" then
        return false, "entity validity API unavailable"
    end
    local ok, valid = safe_call(protected_call, entity.IsValid, entity)
    if not ok or valid ~= true then
        return false, "entity is invalid or validity check failed"
    end
    return true
end

local function stack_size(entity, protected_call)
    local replica = entity.replica
    local stackable = type(replica) == "table" and replica.stackable or nil
    if stackable == nil then
        return 1, "not-replicated"
    end
    if type(stackable.StackSize) ~= "function" then
        return nil, "stack size API unavailable"
    end
    local ok, value = safe_call(protected_call, stackable.StackSize, stackable)
    if not ok or not finite_number(value) or value < 1 or value ~= math.floor(value) then
        return nil, "stack size is invalid"
    end
    return value, "replicated"
end

local function new_snapshot(kind)
    return {
        schema = "modxpector/item-identity-snapshot/v1",
        kind = kind,
        complete = true,
        items = {},
        by_guid = {},
        errors = {},
        item_count = 0,
    }
end

local function fail(snapshot, message)
    snapshot.complete = false
    snapshot.errors[#snapshot.errors + 1] = message
end

local function append_item(snapshot, entity, source, slot, protected_call)
    local valid, reason = valid_entity(entity, protected_call)
    if not valid then
        fail(snapshot, source .. ": " .. reason)
        return
    end

    local guid = entity.GUID
    if not finite_number(guid) or guid < 1 or guid ~= math.floor(guid) then
        fail(snapshot, source .. ": entity GUID is unavailable or invalid")
        return
    end
    if type(entity.prefab) ~= "string" or entity.prefab == "" then
        fail(snapshot, source .. ": entity prefab is unavailable")
        return
    end

    local size, size_source = stack_size(entity, protected_call)
    if size == nil then
        fail(snapshot, source .. ": " .. size_source)
        return
    end
    if snapshot.by_guid[guid] ~= nil then
        fail(snapshot, source .. ": duplicate GUID " .. tostring(guid))
        return
    end

    local item = {
        guid = guid,
        prefab = entity.prefab,
        stack_size = size,
        stack_size_source = size_source,
        source = source,
        slot = slot,
        entity = entity,
    }
    snapshot.items[#snapshot.items + 1] = item
    snapshot.by_guid[guid] = item
    snapshot.item_count = snapshot.item_count + 1
end

local function append_collection(snapshot, collection, source, protected_call)
    if type(collection) ~= "table" then
        fail(snapshot, source .. ": item collection is unavailable")
        return
    end
    local visited = 0
    for slot, entity in pairs(collection) do
        visited = visited + 1
        if visited > MAX_COLLECTION_ENTRIES then
            fail(snapshot, source .. ": collection exceeds the 512-entry safety limit")
            break
        end
        if entity ~= nil then
            append_item(snapshot, entity, source, slot, protected_call)
        end
    end
end

local function capture_inventory(inventory, protected_call)
    local snapshot = new_snapshot("player_inventory")
    if type(inventory) ~= "table" then
        fail(snapshot, "inventory replica unavailable")
        return snapshot
    end

    local classified = inventory.classified
    if type(classified) ~= "table" or type(classified.IsBusy) ~= "function" then
        fail(snapshot, "inventory classified busy-state API unavailable")
        return snapshot
    end
    local classified_ok, classified_busy = safe_call(protected_call, classified.IsBusy, classified)
    if not classified_ok or classified_busy ~= false then
        fail(snapshot, "inventory classified is busy or its state is unavailable")
        return snapshot
    end

    if type(inventory.GetItems) ~= "function" then
        fail(snapshot, "inventory GetItems API unavailable")
    else
        local ok, items = safe_call(protected_call, inventory.GetItems, inventory)
        if not ok then fail(snapshot, "inventory GetItems call failed")
        else append_collection(snapshot, items, "inventory_slot", protected_call) end
    end

    if type(inventory.GetEquips) ~= "function" then
        fail(snapshot, "inventory GetEquips API unavailable")
    else
        local ok, equips = safe_call(protected_call, inventory.GetEquips, inventory)
        if not ok then fail(snapshot, "inventory GetEquips call failed")
        else append_collection(snapshot, equips, "equipment_slot", protected_call) end
    end

    if type(inventory.GetActiveItem) ~= "function" then
        fail(snapshot, "inventory GetActiveItem API unavailable")
    else
        local ok, item = safe_call(protected_call, inventory.GetActiveItem, inventory)
        if not ok then fail(snapshot, "inventory GetActiveItem call failed")
        elseif item ~= nil then append_item(snapshot, item, "active_item", "active", protected_call) end
    end

    if type(inventory.GetOverflowContainer) ~= "function" then
        fail(snapshot, "inventory GetOverflowContainer API unavailable")
    else
        local ok, overflow = safe_call(protected_call, inventory.GetOverflowContainer, inventory)
        if not ok then
            fail(snapshot, "inventory GetOverflowContainer call failed")
        elseif overflow ~= nil then
            if type(overflow.IsBusy) ~= "function" then
                fail(snapshot, "overflow container busy-state API unavailable")
            else
                local busy_ok, is_busy = safe_call(protected_call, overflow.IsBusy, overflow)
                if not busy_ok or is_busy ~= false then
                    fail(snapshot, "overflow container is busy or its state is unavailable")
                elseif type(overflow.GetItems) ~= "function" then
                    fail(snapshot, "overflow container GetItems API unavailable")
                else
                    local items_ok, items = safe_call(protected_call, overflow.GetItems, overflow)
                    if not items_ok then fail(snapshot, "overflow container GetItems call failed")
                    else append_collection(snapshot, items, "overflow_slot", protected_call) end
                end
            end
        end
    end

    table.sort(snapshot.items, function(a, b)
        if a.source ~= b.source then return a.source < b.source end
        local a_slot, b_slot = tostring(a.slot), tostring(b.slot)
        if a_slot ~= b_slot then return a_slot < b_slot end
        return a.guid < b.guid
    end)
    return snapshot
end

local function capture_target(target, player, protected_call)
    local snapshot = new_snapshot("target_container")
    local valid, reason = valid_entity(target, protected_call)
    if not valid then
        fail(snapshot, "target: " .. reason)
        return snapshot
    end

    local container = target.replica ~= nil and target.replica.container or nil
    if type(container) ~= "table" then
        fail(snapshot, "target container replica unavailable")
        return snapshot
    end
    if type(container.IsBusy) ~= "function" then
        fail(snapshot, "target container busy-state API unavailable")
        return snapshot
    end
    local busy_ok, is_busy = safe_call(protected_call, container.IsBusy, container)
    if not busy_ok or is_busy ~= false then
        fail(snapshot, "target container is busy or its state is unavailable")
        return snapshot
    end
    if type(container.IsOpenedBy) ~= "function" then
        fail(snapshot, "target container open-state API unavailable")
        return snapshot
    end
    local open_ok, is_open = safe_call(protected_call, container.IsOpenedBy, container, player)
    if not open_ok or is_open ~= true then
        fail(snapshot, "target container is not confirmed open by the player")
        return snapshot
    end
    if type(container.GetItems) ~= "function" then
        fail(snapshot, "target container GetItems API unavailable")
        return snapshot
    end
    local items_ok, items = safe_call(protected_call, container.GetItems, container)
    if not items_ok then
        fail(snapshot, "target container GetItems call failed")
    else
        append_collection(snapshot, items, "container_slot", protected_call)
    end

    table.sort(snapshot.items, function(a, b)
        local a_slot, b_slot = tostring(a.slot), tostring(b.slot)
        if a_slot ~= b_slot then return a_slot < b_slot end
        return a.guid < b.guid
    end)
    return snapshot
end

function M.Capture(inventory, player, target, protected_call)
    local result = {
        schema = "modxpector/item-identity-capture/v1",
        complete = false,
        player = capture_inventory(inventory, protected_call),
        target = target ~= nil and capture_target(target, player, protected_call) or nil,
    }
    result.complete = result.player.complete
        and (result.target == nil or result.target.complete)
    return result
end

function M.ClassifyReplicaEvent(event_name, data, event_entity, protected_call)
    if type(data) ~= "table" then
        return "unverified", "event payload is unavailable"
    end

    if event_name == "itemget" then
        if data.ignore_stacksize_anim ~= true then
            return "preview_or_unverified", "itemget lacks the network-sync marker"
        end
        local valid = valid_entity(data.item, protected_call)
        if valid ~= true or type(data.slot) ~= "number"
            or data.slot < 1 or data.slot ~= math.floor(data.slot) then
            return "unverified", "network-shaped itemget lacks a valid entity or slot"
        end
        return "network_shape_candidate", "itemget carries the client classified sync marker"
    end

    if event_name == "itemlose" then
        if data.item ~= nil or data.prev_item ~= nil then
            return "preview_or_unverified", "itemlose includes a preview item reference"
        end
        if type(data.slot) ~= "number" or data.slot < 1
            or data.slot ~= math.floor(data.slot) then
            return "unverified", "itemlose slot is invalid"
        end
        return "network_shape_candidate", "itemlose has the slot-only client classified shape"
    end

    if event_name == "stacksizechange" then
        local item = event_entity or data.item
        local valid = valid_entity(item, protected_call)
        if valid ~= true or not finite_number(data.stacksize)
            or data.stacksize < 1 or data.stacksize ~= math.floor(data.stacksize) then
            return "unverified", "stacksizechange lacks a valid entity or stack size"
        end
        return "network_shape_candidate", "stacksizechange uses the network-synced event channel"
    end

    if event_name == "stacksizepreview" then
        return "preview_or_unverified", "stacksizepreview is a client prediction event"
    end

    return "unverified", "event type is outside the supported replica event set"
end

local function inconclusive(reason)
    return {
        outcome = "inconclusive",
        reason = reason,
    }
end

function M.CompareExactMove(before, after, selected_guid, protected_call)
    if type(before) ~= "table" or before.schema ~= "modxpector/item-identity-capture/v1"
        or type(after) ~= "table" or after.schema ~= "modxpector/item-identity-capture/v1" then
        return inconclusive("snapshot schema is unavailable or unsupported")
    end
    if before.complete ~= true or after.complete ~= true
        or type(before.player) ~= "table" or before.player.complete ~= true
        or type(after.player) ~= "table" or after.player.complete ~= true
        or type(before.target) ~= "table" or before.target.complete ~= true
        or type(after.target) ~= "table" or after.target.complete ~= true
        or type(before.player.by_guid) ~= "table" or type(after.player.by_guid) ~= "table"
        or type(before.target.by_guid) ~= "table" or type(after.target.by_guid) ~= "table" then
        return inconclusive("one or more snapshots are incomplete or malformed")
    end
    if not finite_number(selected_guid) or selected_guid < 1
        or selected_guid ~= math.floor(selected_guid) then
        return inconclusive("selected item GUID is invalid")
    end

    local source_item = before.player.by_guid[selected_guid]
    if source_item == nil then
        return inconclusive("selected item was not present in the baseline player inventory")
    end
    if source_item.source ~= "inventory_slot" then
        return inconclusive("only items from normal inventory slots are supported")
    end
    if before.target.by_guid[selected_guid] ~= nil then
        return inconclusive("selected item already appeared in the target baseline")
    end

    local received_item = after.target.by_guid[selected_guid]
    if received_item == nil then
        return inconclusive("the same GUID was not observed in the target after the action")
    end
    if after.player.by_guid[selected_guid] ~= nil then
        return inconclusive("selected item is still present in the player snapshot")
    end
    if received_item.source ~= "container_slot" then
        return inconclusive("received item was not observed in a normal target container slot")
    end
    if received_item.entity ~= source_item.entity then
        return inconclusive("GUID matched but the local entity reference changed")
    end
    local source_valid = valid_entity(source_item.entity, protected_call)
    local received_valid = valid_entity(received_item.entity, protected_call)
    if source_valid ~= true or received_valid ~= true then
        return inconclusive("the captured item entity is no longer valid")
    end
    if received_item.prefab ~= source_item.prefab then
        return inconclusive("item prefab changed during the observed move")
    end
    if received_item.stack_size ~= source_item.stack_size
        or received_item.stack_size_source ~= source_item.stack_size_source then
        return inconclusive("stack quantity evidence changed or is not comparable")
    end

    return {
        outcome = "observed_move_candidate",
        reason = "same entity reference and GUID moved from a normal player slot to a normal target slot",
        guid = selected_guid,
        prefab = source_item.prefab,
        stack_size = source_item.stack_size,
        before_slot = source_item.slot,
        after_slot = received_item.slot,
        evidence = "client_replica_snapshot_only",
        causality = "unproven",
        server_authority = "unverified",
    }
end



local PICKUP_CAPTURE_SCHEMA = "modxpector/pickup-identity-capture/v1"

local function capture_pickup_target(item, protected_call)
    local snapshot = new_snapshot("pickup_target")
    append_item(snapshot, item, "pickup_target", nil, protected_call)
    return snapshot
end

function M.CapturePickupBefore(inventory, player, target_item, protected_call)
    local result = {
        schema = PICKUP_CAPTURE_SCHEMA,
        complete = false,
        player = capture_inventory(inventory, protected_call),
        target = capture_pickup_target(target_item, protected_call),
    }
    result.complete = result.player.complete and result.target.complete
    return result
end

function M.CapturePickupAfter(inventory, protected_call)
    local player_snapshot = capture_inventory(inventory, protected_call)
    return {
        schema = PICKUP_CAPTURE_SCHEMA,
        complete = player_snapshot.complete,
        player = player_snapshot,
        target = nil,
    }
end

function M.CompareExactPickup(before, after, selected_guid, selected_entity, protected_call)
    if type(before) ~= "table" or before.schema ~= PICKUP_CAPTURE_SCHEMA
        or type(after) ~= "table" or after.schema ~= PICKUP_CAPTURE_SCHEMA then
        return inconclusive("pickup snapshot schema is unavailable or unsupported")
    end
    if before.complete ~= true or after.complete ~= true
        or type(before.player) ~= "table" or before.player.complete ~= true
        or type(after.player) ~= "table" or after.player.complete ~= true
        or type(before.target) ~= "table" or before.target.complete ~= true
        or type(before.player.by_guid) ~= "table" or type(after.player.by_guid) ~= "table"
        or type(before.target.by_guid) ~= "table" then
        return inconclusive("one or more pickup identity snapshots are incomplete or malformed")
    end
    if not finite_number(selected_guid) or selected_guid < 1
        or selected_guid ~= math.floor(selected_guid) then
        return inconclusive("selected pickup GUID is invalid")
    end

    local target_item = before.target.by_guid[selected_guid]
    if target_item == nil or target_item.source ~= "pickup_target" then
        return inconclusive("selected item was not captured as the pickup target before the action")
    end
    if selected_entity == nil or target_item.entity ~= selected_entity then
        return inconclusive("selected pickup entity reference changed before comparison")
    end
    if before.player.by_guid[selected_guid] ~= nil then
        return inconclusive("selected item was already present in the player inventory baseline")
    end

    local received_item = after.player.by_guid[selected_guid]
    if received_item == nil then
        return inconclusive("the exact selected GUID was not observed in the player inventory after the action")
    end
    if received_item.source ~= "inventory_slot" and received_item.source ~= "overflow_slot" then
        return inconclusive("the selected item was not observed in a supported player inventory location")
    end
    if received_item.entity ~= target_item.entity or received_item.entity ~= selected_entity then
        return inconclusive("GUID matched but the local item entity reference changed")
    end
    local item_valid = valid_entity(received_item.entity, protected_call)
    if item_valid ~= true then
        return inconclusive("the selected item entity is no longer valid after pickup")
    end
    if received_item.prefab ~= target_item.prefab then
        return inconclusive("selected item prefab changed during the pickup observation")
    end
    if received_item.stack_size ~= target_item.stack_size
        or received_item.stack_size_source ~= target_item.stack_size_source then
        return inconclusive("stack quantity evidence changed or is not comparable")
    end

    return {
        outcome = "observed_pickup_candidate",
        reason = "same entity reference and GUID appeared in the player inventory after being absent from its baseline",
        guid = selected_guid,
        prefab = target_item.prefab,
        stack_size = target_item.stack_size,
        after_source = received_item.source,
        after_slot = received_item.slot,
        evidence = "client_replica_snapshot_only",
        causality = "unproven",
        server_authority = "unverified",
    }
end

return M
