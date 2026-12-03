-- Exercise the real MAM MapScreen wrapper with a base callback returning
-- multiple values, including a trailing nil. This guards Lua 5.1 tuple arity.
local map_screen = {
    OnControl = function(_, control)
        if control == "multiple" then
            return true, nil, "trailing-sentinel"
        end
        return false
    end,
}
local map_widget = {
    OnZoomIn = function() end,
    OnZoomOut = function() end,
}

GLOBAL = {
    select = select,
    unpack = unpack,
    require = function(name)
        if name == "screens/mapscreen" then return map_screen end
        if name == "widgets/mapwidget" then return map_widget end
        error("unexpected require: " .. tostring(name))
    end,
}
AddClassPostConstruct = function(name, callback)
    assert(name == "widgets/controls")
    assert(type(callback) == "function")
end

dofile("dst-mods/metals_and_reforged/initialise/modded_map.lua")

local first, second, third = map_screen.OnControl({}, "multiple", false)
assert(first == true, "first return value must be preserved")
assert(second == nil, "interior nil return value must be preserved")
assert(third == "trailing-sentinel", "return values after nil must be preserved")

local single = map_screen.OnControl({}, "single", false)
assert(single == false, "single false return value must remain unchanged")

io.write("PASS: MapScreen.OnControl preserves Lua 5.1 return arity\n")
