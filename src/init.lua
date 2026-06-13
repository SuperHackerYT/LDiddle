--!strict
--[[
	Ldiddle
	A lightweight, modular UI library for Roblox written in Luau.

	Usage:
		local Ldiddle = require(path.to.Ldiddle)
		local window = Ldiddle.CreateWindow({ Title = "My Hub" })
		local tab = window:AddTab("Main")
		tab:AddButton({ Text = "Click me", Callback = function() print("clicked") end })
]]

local Ldiddle = {}
Ldiddle.__index = Ldiddle

Ldiddle.Version = "0.1.0"

local Theme = require(script.Theme)
local Util = require(script.Util)
local Window = require(script.components.Window)

export type ThemeName = Theme.ThemeName

-- Active theme shared across all created elements.
Ldiddle.Theme = Theme.Default

--[[
	Swap the active theme. Accepts a named preset or a custom theme table.
]]
function Ldiddle.SetTheme(theme: Theme.ThemeName | Theme.Theme): ()
	if typeof(theme) == "string" then
		Ldiddle.Theme = Theme.Get(theme)
	else
		Ldiddle.Theme = Theme.Merge(Theme.Default, theme)
	end
end

--[[
	Create and mount a new window. Returns the Window controller.
]]
function Ldiddle.CreateWindow(config: Window.WindowConfig?): Window.Window
	return Window.new(Ldiddle.Theme, config or {})
end

-- Re-export helpers so consumers can build custom widgets.
Ldiddle.Util = Util
Ldiddle.Themes = Theme

return Ldiddle
