-- Behavioral entity/component lifecycle used by simulator scenarios.
local EventBus = require("simulator.core.event_bus")
local Entity = {}
Entity.__index = Entity

function Entity.new(prefab, id)
    assert(type(prefab) == "string" and prefab ~= "", "prefab name required")
    return setmetatable({
        prefab = prefab,
        GUID = id,
        valid = true,
        components = {},
        events = EventBus.new(),
        tags = {},
        position = { x = 0, y = 0, z = 0 },
        _subscriptions = {},
        _tasks = {},
    }, Entity)
end

function Entity:IsValid() return self.valid end
function Entity:AddTag(tag) self.tags[tag] = true end
function Entity:RemoveTag(tag) self.tags[tag] = nil end
function Entity:HasTag(tag) return self.tags[tag] == true end
function Entity:AddComponent(name, component)
    assert(self.valid, "cannot add component to removed entity")
    assert(self.components[name] == nil, "component already exists: " .. name)
    self.components[name] = component or {}
    self.components[name].inst = self
    return self.components[name]
end
function Entity:RemoveComponent(name) self.components[name] = nil end
function Entity:ListenForEvent(event, callback, source)
    local bus = source and source.events or self.events
    local token = bus:Listen(event, callback, self)
    self._subscriptions[#self._subscriptions + 1] = { bus = bus, event = event, token = token }
    return token
end
function Entity:RemoveEventCallback(event, callback, source)
    local bus = source and source.events or self.events
    local removed = bus:Remove(event, callback, self)
    if removed > 0 then
        local remaining = {}
        for _, subscription in ipairs(self._subscriptions) do
            local token = subscription.token
            local matches = subscription.bus == bus
                and subscription.event == event
                and token.callback == callback
            if not matches then remaining[#remaining + 1] = subscription end
        end
        self._subscriptions = remaining
    end
    return removed
end
function Entity:PushEvent(event, data, ...)
    return self.events:PushFrom(event, self, data, ...)
end
function Entity:DoTaskInTime(delay, callback)
    assert(self.valid, "cannot schedule a task for a removed entity")
    assert(self.world ~= nil, "entity is not attached to a simulated world")
    assert(type(callback) == "function", "task callback must be a function")
    local handle
    handle = self.world.scheduler:Schedule(delay, function()
        self._tasks[handle] = nil
        if self.valid then callback(self) end
    end)
    self._tasks[handle] = true
    return handle
end
function Entity:GetPosition() return self.position end
function Entity:SetPosition(x, y, z)
    self.position = { x = x or 0, y = y or 0, z = z or 0 }
end
function Entity:Remove()
    if not self.valid then return false end
    self.valid = false

    -- DST emits onremove before clearing listeners and cancelling pending tasks.
    self.events:PushFrom("onremove", self, {})

    for handle in pairs(self._tasks) do
        handle:Cancel()
    end
    self._tasks = {}

    for _, subscription in ipairs(self._subscriptions) do
        subscription.bus:Remove(subscription.event, subscription.token)
    end
    self._subscriptions = {}

    -- Removing a source also detaches every observer and clears its reverse bookkeeping.
    local detached = self.events:RemoveAll()
    for _, record in ipairs(detached) do
        local owner = record.listener.owner
        if owner and owner._subscriptions then
            local remaining = {}
            for _, subscription in ipairs(owner._subscriptions) do
                local matches = subscription.bus == self.events
                    and subscription.event == record.event
                    and subscription.token == record.listener
                if not matches then remaining[#remaining + 1] = subscription end
            end
            owner._subscriptions = remaining
        end
    end
    for _, component in pairs(self.components) do
        if type(component.OnRemoveFromEntity) == "function" then
            component:OnRemoveFromEntity()
        end
    end
    self.components = {}
    return true
end

return Entity
