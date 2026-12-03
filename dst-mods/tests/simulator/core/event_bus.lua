-- Small deterministic event contract with explicit listener ownership.
-- Push preserves payload-only utility events; PushFrom models DST source/data callbacks.
local EventBus = {}
EventBus.__index = EventBus

function EventBus.new()
    return setmetatable({ listeners = {}, sequence = 0 }, EventBus)
end

function EventBus:Listen(event, callback, owner)
    assert(type(event) == "string" and event ~= "", "event name required")
    assert(type(callback) == "function", "event callback required")
    self.sequence = self.sequence + 1
    local listener = { callback = callback, owner = owner, sequence = self.sequence, active = true }
    local bucket = self.listeners[event] or {}
    self.listeners[event] = bucket
    bucket[#bucket + 1] = listener
    return listener
end

function EventBus:Remove(event, callback_or_token, owner)
    local bucket = self.listeners[event]
    if bucket == nil then return 0 end
    local removed = 0
    for _, listener in ipairs(bucket) do
        if listener.active
            and (listener == callback_or_token or listener.callback == callback_or_token)
            and (owner == nil or listener.owner == owner) then
            listener.active = false
            removed = removed + 1
        end
    end
    return removed
end

function EventBus:RemoveOwner(owner)
    local removed = 0
    for _, bucket in pairs(self.listeners) do
        for _, listener in ipairs(bucket) do
            if listener.active and listener.owner == owner then
                listener.active = false
                removed = removed + 1
            end
        end
    end
    return removed
end

function EventBus:RemoveAll()
    local owners = {}
    for _, bucket in pairs(self.listeners) do
        for _, listener in ipairs(bucket) do
            listener.active = false
            if type(listener.owner) == "table" then
                owners[listener.owner] = true
            end
        end
    end

    -- Mirror RemoveAllEventCallbacks in both directions: clear this source's
    -- listeners and remove this bus from every observer's subscription index.
    for owner in pairs(owners) do
        if owner._subscriptions ~= nil then
            local remaining = {}
            for _, subscription in ipairs(owner._subscriptions) do
                if subscription.bus ~= self then
                    remaining[#remaining + 1] = subscription
                end
            end
            owner._subscriptions = remaining
        end
    end

    self.listeners = {}
end

local function compact_current_bucket(self, event)
    -- A re-entrant Push may have compacted/replaced the bucket already.
    -- Always compact the current bucket, never overwrite it with a stale outer reference.
    local current = self.listeners[event]
    if current == nil then return end
    local compact = {}
    for _, listener in ipairs(current) do
        if listener.active then compact[#compact + 1] = listener end
    end
    self.listeners[event] = #compact > 0 and compact or nil
end

local function dispatch(self, event, ...)
    local bucket = self.listeners[event]
    if bucket == nil then return 0 end

    -- Vanilla snapshots callback functions before invoking them. Removing a listener
    -- during this dispatch affects later/re-entrant dispatches, not this snapshot.
    local snapshot = {}
    for _, listener in ipairs(bucket) do
        if listener.active then snapshot[#snapshot + 1] = listener.callback end
    end

    local delivered = 0
    for _, callback in ipairs(snapshot) do
        delivered = delivered + 1
        callback(...)
    end

    compact_current_bucket(self, event)
    return delivered
end

function EventBus:Push(event, data)
    return dispatch(self, event, data or {})
end

function EventBus:PushFrom(event, source, data, ...)
    assert(source ~= nil, "event source required")
    return dispatch(self, event, source, data or {}, ...)
end

function EventBus:Count(event)
    if event ~= nil then
        local count = 0
        for _, listener in ipairs(self.listeners[event] or {}) do
            if listener.active then count = count + 1 end
        end
        return count
    end
    local total = 0
    for _, bucket in pairs(self.listeners) do
        for _, listener in ipairs(bucket) do
            if listener.active then total = total + 1 end
        end
    end
    return total
end

return EventBus
