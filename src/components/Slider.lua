--!strict
--[[
	Slider
	A draggable numeric slider with min/max bounds.
]]

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Util = require(script.Parent.Parent.Util)

local Slider = {}
Slider.__index = Slider

export type SliderConfig = {
	Text: string?,
	Min: number?,
	Max: number?,
	Default: number?,
	Decimals: number?,
	Callback: ((value: number) -> ())?,
}

local function round(value: number, decimals: number): number
	local mult = 10 ^ decimals
	return math.floor(value * mult + 0.5) / mult
end

function Slider.new(tab: any, config: SliderConfig): any
	local self = setmetatable({}, Slider)
	local theme = tab.Theme
	local min = config.Min or 0
	local max = config.Max or 100
	local decimals = config.Decimals or 0
	local callback = config.Callback
	self.Value = Util.clamp(config.Default or min, min, max)

	local frame = Util.create("Frame", {
		Name = "Slider",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = tab.Page,
	}) :: Frame
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	local label = Util.create("TextLabel", {
		Size = UDim2.new(1, -24, 0, 20),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Text = config.Text or "Slider",
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = frame,
	}) :: TextLabel

	local valueLabel = Util.create("TextLabel", {
		Size = UDim2.new(0, 60, 0, 20),
		Position = UDim2.new(1, -72, 0, 6),
		BackgroundTransparency = 1,
		Text = tostring(self.Value),
		TextColor3 = theme.MutedText,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = frame,
	}) :: TextLabel

	local track = Util.create("Frame", {
		Name = "Track",
		Size = UDim2.new(1, -24, 0, 6),
		Position = UDim2.fromOffset(12, 34),
		BackgroundColor3 = theme.Stroke,
		BorderSizePixel = 0,
		Parent = frame,
	}) :: Frame
	Util.corner(track, UDim.new(1, 0))

	local fill = Util.create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		Parent = track,
	}) :: Frame
	Util.corner(fill, UDim.new(1, 0))

	local function setFromAlpha(alpha: number, fire: boolean)
		alpha = Util.clamp(alpha, 0, 1)
		local raw = Util.lerp(min, max, alpha)
		self.Value = round(raw, decimals)
		fill.Size = UDim2.fromScale((self.Value - min) / (max - min), 1)
		valueLabel.Text = tostring(self.Value)
		if fire and callback then
			task.spawn(callback, self.Value)
		end
	end

	local dragging = false

	local function updateFromInput()
		local mouse = UserInputService:GetMouseLocation()
		local alpha = (mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
		setFromAlpha(alpha, true)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	RunService.RenderStepped:Connect(function()
		if dragging then
			updateFromInput()
		end
	end)

	-- Initialise visuals without firing the callback.
	setFromAlpha((self.Value - min) / (max - min), false)

	self.Instance = frame
	self._setFromAlpha = setFromAlpha
	self._min = min
	self._max = max
	return self
end

--[[
	Set the slider value programmatically.
]]
function Slider:Set(value: number): ()
	local alpha = (Util.clamp(value, self._min, self._max) - self._min) / (self._max - self._min)
	self._setFromAlpha(alpha, true)
end

return Slider
