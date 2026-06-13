--!strict
--[[
	Example usage of the Ldiddle UI library.
	Place this LocalScript in StarterPlayerScripts and point the require at
	wherever the Ldiddle ModuleScript lives (here: ReplicatedStorage.Ldiddle).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ldiddle = require(ReplicatedStorage:WaitForChild("Ldiddle"))

Ldiddle.SetTheme("Midnight")

local window = Ldiddle.CreateWindow({
	Title = "Ldiddle Demo",
	ToggleKey = Enum.KeyCode.RightShift,
})

local main = window:AddTab("Main")
local settings = window:AddTab("Settings")

main:AddLabel("Welcome to Ldiddle!")

main:AddButton({
	Text = "Say hello",
	Callback = function()
		print("Hello from Ldiddle")
	end,
})

main:AddToggle({
	Text = "Enable feature",
	Default = false,
	Callback = function(value)
		print("Toggle:", value)
	end,
})

main:AddSlider({
	Text = "Walk speed",
	Min = 16,
	Max = 200,
	Default = 16,
	Callback = function(value)
		local char = game.Players.LocalPlayer.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end,
})

main:AddDropdown({
	Text = "Mode",
	Options = { "Easy", "Normal", "Hard" },
	Default = "Normal",
	Callback = function(value)
		print("Mode:", value)
	end,
})

settings:AddTextbox({
	Text = "Username",
	Placeholder = "Type here...",
	Callback = function(value)
		print("Username set to:", value)
	end,
})

settings:AddButton({
	Text = "Close UI",
	Callback = function()
		window:Destroy()
	end,
})
