local require = GLOBAL.require
local select_returns = GLOBAL.select or select
local unpack_returns = GLOBAL.unpack or unpack

local function pack_returns(...)
    return { n = select_returns("#", ...), ... }
end

local mapscale = 1
local position_str = "top_center"
local margin_size_x = 0
local margin_size_y = 0
local ups = 0

local dir_vert = 0
local dir_horiz = 0
local anchor_vert = 0
local anchor_horiz = 0
local margin_dir_vert = 0
local margin_dir_horiz = 0
local y_align, x_align = position_str:match("(%a+)_(%a+)")

if x_align == "left" then
	dir_horiz = -1
	anchor_horiz = 1
	margin_dir_horiz = 1
elseif x_align == "center" then
	dir_horiz = 0
	anchor_horiz = 0
	margin_dir_horiz = 0
elseif x_align == "right" then
	dir_horiz = 1
	anchor_horiz = -1
	margin_dir_horiz = -1
end

if y_align == "top" then
	dir_vert = 0
	anchor_vert = -1
	margin_dir_vert = -1
elseif y_align == "middle" then
	dir_vert = -1
	anchor_vert = 0
	margin_dir_vert = 0
elseif y_align == "bottom" then
	dir_vert = -2
	anchor_vert = 1
	margin_dir_vert = 1
end


local function PositionMiniMap(controls, screenw_full, screenh_full)
	local hudscale = controls.top_root:GetScale()
	local screenw = screenw_full/hudscale.x
	local screenh = screenh_full/hudscale.y
	controls.minimap_small:SetPosition(
		(anchor_horiz*controls.minimap_small.mapsize.w/2)+(dir_horiz*screenw/2)+(margin_dir_horiz*margin_size_x), 
		(anchor_vert*controls.minimap_small.mapsize.h/2)+(dir_vert*screenh/2)+(margin_dir_vert*margin_size_y), 
		0
	)
end

-- holds the minimap widget once its added to the controls widget
local minimap_small = nil

-- create a minimap widget as a child of the controls widget
local function AddMiniMap(controls)

	-- for some reason, without this the game would crash without an error when calling controls.topright_root:AddChild
	-- too lazy to track down the cause, so just using this workaround
	
	controls.inst:DoTaskInTime( 0, function()

		-- add the minimap widget and set its position
		local MiniMapWidget = require "widgets/minimapwidget"

		controls.minimap_small = controls.top_root:AddChild( MiniMapWidget( mapscale ) )
		local screenw, screenh = GLOBAL.TheSim:GetScreenSize()
		PositionMiniMap(controls, screenw, screenh)

		local OnUpdate_base = controls.OnUpdate
		controls.OnUpdate = function(self, dt)
			OnUpdate_base(self, dt)

			-- The vanilla Controls:OnUpdate updates these cached dimensions when
			-- the screen size changes. Reuse them instead of querying TheSim and
			-- allocating a temporary table a second time every frame.
			local curscreenw, curscreenh = self._scrnw, self._scrnh
			if curscreenw == nil or curscreenh == nil then
				-- Compatibility fallback for game builds without the cached fields.
				curscreenw, curscreenh = GLOBAL.TheSim:GetScreenSize()
			end

			if curscreenw ~= screenw or curscreenh ~= screenh then
				screenw, screenh = curscreenw, curscreenh
				PositionMiniMap(self, screenw, screenh)
			end
		end

		-- show and hide the minimap whenever the map gets toggled
		local ToggleMap_base = controls.ToggleMap
		controls.ToggleMap = function( self )
			if controls.minimap_small:getItenControl() or not GetModConfigData("Disable Normal Map")  then
				ToggleMap_base( self )
			end
		end

		controls.minimap_small:SetUPS(ups)

		minimap_small = controls.minimap_small

	end)

end

AddClassPostConstruct( "widgets/controls", AddMiniMap )

-- special case: ToggleMap gets bypassed when the map gets hidden while on the map screen
local MapScreen = require "screens/mapscreen"

local MapScreen_OnControl_base = MapScreen.OnControl
MapScreen.OnControl = function( self, control, down )
	local results = pack_returns(MapScreen_OnControl_base(self, control, down))
	local ret = results[1]

	if minimap_small and ret and (control == GLOBAL.CONTROL_MAP or control == GLOBAL.CONTROL_CANCEL) then
		--minimap_small:Show()
		minimap_small:setFirstTime(true)
	end

	return unpack_returns(results, 1, results.n)
end

-- keep track of zooming while on the map screen
local MapWidget = require "widgets/mapwidget"

local MapWidget_OnZoomIn_base = MapWidget.OnZoomIn
MapWidget.OnZoomIn = function(self)
	MapWidget_OnZoomIn_base( self )
	if minimap_small and self.shown then
		minimap_small.mapscreenzoom = math.max(0,minimap_small.mapscreenzoom-1)
	end
end

local MapWidget_OnZoomOut_base = MapWidget.OnZoomOut
MapWidget.OnZoomOut = function(self)
	MapWidget_OnZoomOut_base( self )
	if minimap_small and self.shown then
		minimap_small.mapscreenzoom = minimap_small.mapscreenzoom+1
	end
end