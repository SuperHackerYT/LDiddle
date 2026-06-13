--!strict
--[[
	Util
	Small instance/tween helpers used throughout the library.
]]

local TweenService = game:GetService("TweenService")

local Util = {}

--[[
	Create an Instance, apply a property table, and parent supplied children.
	Children are provided in the special `Children` array key.
]]
function Util.create(className: string, props: { [string]: any }?): Instance
	local inst = Instance.new(className)
	if props then
		local children = props.Children
		for key, value in props do
			if key ~= "Children" and key ~= "Parent" then
				(inst :: any)[key] = value
			end
		end
		if children then
			for _, child in children :: { Instance } do
				child.Parent = inst
			end
		end
		if props.Parent then
			inst.Parent = props.Parent
		end
	end
	return inst
end

--[[
	Apply a UICorner to a GuiObject.
]]
function Util.corner(parent: Instance, radius: UDim?): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = radius or UDim.new(0, 8)
	c.Parent = parent
	return c
end

--[[
	Apply a UIStroke to a GuiObject.
]]
function Util.stroke(parent: Instance, color: Color3, thickness: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

--[[
	Apply a vertical UIListLayout with padding.
]]
function Util.listLayout(parent: Instance, padding: number?): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 6)
	layout.Parent = parent
	return layout
end

--[[
	Tween an instance to the goal properties. Returns the running Tween.
]]
function Util.tween(inst: Instance, goal: { [string]: any }, duration: number?, style: Enum.EasingStyle?): Tween
	local info = TweenInfo.new(duration or 0.15, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local t = TweenService:Create(inst, info, goal)
	t:Play()
	return t
end

--[[
	Clamp a number between min and max.
]]
function Util.clamp(value: number, min: number, max: number): number
	if value < min then return min end
	if value > max then return max end
	return value
end

--[[
	Linearly interpolate between a and b.
]]
function Util.lerp(a: number, b: number, alpha: number): number
	return a + (b - a) * alpha
end

return Util
