--!strict
--[[
	Toggle
	A boolean switch with a sliding knob.
]]

local Util = require(script.Parent.Parent.Util)

local Toggle = {}
Toggle.__index = Toggle

export type ToggleConfig = {
	Text: string?,
	Default: boolean?,
	Callback: ((value: boolean) -> ())?,
}

function Toggle.new(tab: any, config: ToggleConfig): any
	local self = setmetatable({}, Toggle)
	local theme = tab.Theme
	local callback = config.Callback
	self.Value = config.Default or false

	local frame = Util.create("Frame", {
		Name = "Toggle",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = tab.Page,
	}) :: Frame
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	Util.create("TextLabel", {
		Size = UDim2.new(1, -64, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = config.Text or "Toggle",
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = frame,
	})

	local track = Util.create("TextButton", {
		Name = "Track",
		Size = UDim2.fromOffset(40, 20),
		Position = UDim2.new(1, -52, 0.5, -10),
		BackgroundColor3 = theme.Stroke,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Parent = frame,
	}) :: TextButton
	Util.corner(track, UDim.new(1, 0))

	local knob = Util.create("Frame", {
		Name = "Knob",
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = theme.Text,
		BorderSizePixel = 0,
		Parent = track,
	}) :: Frame
	Util.corner(knob, UDim.new(1, 0))

	local function render(animated: boolean)
		local on = self.Value
		local knobGoal = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
		local trackGoal = on and theme.Accent or theme.Stroke
		if animated then
			Util.tween(knob, { Position = knobGoal }, 0.12)
			Util.tween(track, { BackgroundColor3 = trackGoal }, 0.12)
		else
			knob.Position = knobGoal
			track.BackgroundColor3 = trackGoal
		end
	end

	local function flip()
		self.Value = not self.Value
		render(true)
		if callback then
			task.spawn(callback, self.Value)
		end
	end

	track.MouseButton1Click:Connect(flip)
	render(false)

	self.Instance = frame
	self._render = render
	self._callback = callback
	return self
end

--[[
	Set the toggle value programmatically and fire the callback.
]]
function Toggle:Set(value: boolean): ()
	self.Value = value
	self._render(true)
	if self._callback then
		task.spawn(self._callback, value)
	end
end

return Toggle
