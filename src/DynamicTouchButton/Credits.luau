--!strict

--[[
	DynamicTouchButton - Roblox Mobile TouchGui Button Library
	Created by: Zyntra (@lucasrtt132)

	By using DynamicTouchButton in your experience or application, you agree to:
	1. Keep this Attribute module unchanged, or
	2. Credit DynamicTouchButton / @lucasrtt132 in your experience description.

	GitHub: https://github.com/xZyntraX/DynamicTouchButton
	Open Source Project: Feel free to use or modify, just keep credits please.
]]

local RunService = game:GetService("RunService")


task.defer(function()
	if not RunService:IsStudio() then
		print(`📱 Running DynamicTouchButton v1.1.3 by @lucasrtt132`)
		return
	end

end)

return {}