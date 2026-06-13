--!strict
--[[
	Window
	The root draggable container. Holds a title bar and a tab system.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Util = require(script.Parent.Parent.Util)
local Tab = require(script.Parent.Tab)

local Window = {}
Window.__index = Window

export type WindowConfig = {
	Title: string?,
	Size: UDim2?,
	Position: UDim2?,
	ToggleKey: Enum.KeyCode?,
}

export type Window = typeof(setmetatable({} :: {
	Gui: ScreenGui,
	Root: Frame,
	Content: Frame,
	TabBar: Frame,
	Theme: any,
	Tabs: { any },
	ActiveTab: any?,
}, Window))

local function getParentGui(): Instance
	local player = Players.LocalPlayer
	if player then
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if pg then
			return pg
		end
	end
	-- Fallback for non-player contexts (e.g. plugin / studio testing).
	return game:GetService("CoreGui")
end

--[[
	Make a frame draggable by a handle GuiObject.
]]
local function makeDraggable(handle: GuiObject, target: GuiObject): ()
	local dragging = false
	local dragStart: Vector3
	local startPos: UDim2

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

function Window.new(theme: any, config: WindowConfig): Window
	local self = setmetatable({}, Window)
	self.Theme = theme
	self.Tabs = {}
	self.ActiveTab = nil

	local gui = Util.create("ScreenGui", {
		Name = "Ldiddle",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}) :: ScreenGui

	local root = Util.create("Frame", {
		Name = "Root",
		Size = config.Size or UDim2.fromOffset(520, 360),
		Position = config.Position or UDim2.new(0.5, -260, 0.5, -180),
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		Parent = gui,
	}) :: Frame
	Util.corner(root, theme.CornerRadius)
	Util.stroke(root, theme.Stroke, 1)

	-- Title bar
	local titleBar = Util.create("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = root,
	}) :: Frame
	Util.corner(titleBar, theme.CornerRadius)

	Util.create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = config.Title or "Ldiddle",
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize + 2,
		Parent = titleBar,
	})

	-- Tab bar (left column)
	local tabBar = Util.create("ScrollingFrame", {
		Name = "TabBar",
		Size = UDim2.new(0, 130, 1, -44),
		Position = UDim2.fromOffset(8, 40),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = root,
	}) :: ScrollingFrame
	Util.corner(tabBar, theme.CornerRadius)
	Util.listLayout(tabBar, 4)
	Util.create("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
		Parent = tabBar,
	})

	-- Content area (right column, one page per tab)
	local content = Util.create("Frame", {
		Name = "Content",
		Size = UDim2.new(1, -154, 1, -44),
		Position = UDim2.fromOffset(146, 40),
		BackgroundTransparency = 1,
		Parent = root,
	}) :: Frame

	self.Gui = gui
	self.Root = root
	self.TabBar = tabBar
	self.Content = content

	makeDraggable(titleBar, root)

	-- Optional toggle key to show/hide the window.
	local toggleKey = config.ToggleKey
	if toggleKey then
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed then return end
			if input.KeyCode == toggleKey then
				root.Visible = not root.Visible
			end
		end)
	end

	gui.Parent = getParentGui()
	return self
end

--[[
	Add a tab. Returns the Tab controller for adding widgets.
]]
function Window:AddTab(name: string): any
	local tab = Tab.new(self, name)
	table.insert(self.Tabs, tab)
	if not self.ActiveTab then
		self:SelectTab(tab)
	end
	return tab
end

--[[
	Show the given tab and hide the rest.
]]
function Window:SelectTab(tab: any): ()
	for _, other in self.Tabs do
		other.Page.Visible = (other == tab)
		other:SetActive(other == tab)
	end
	self.ActiveTab = tab
end

--[[
	Destroy the window and all its connections.
]]
function Window:Destroy(): ()
	self.Gui:Destroy()
	self.Tabs = {}
	self.ActiveTab = nil
end

return Window
