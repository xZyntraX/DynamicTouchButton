--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local DynamicTouchButton = require(ReplicatedStorage:WaitForChild("DynamicTouchButton"))

local stickAboveBtn = DynamicTouchButton.new()
if stickAboveBtn then
	stickAboveBtn
		:setName("sprint_quick")
		:setOrder(1)
		:setImage(70627586472131)
		:setImageTransparency(0.2)
		:setBackgroundColor(Color3.fromRGB(0, 255, 0))
		:setAlign("StickAbove")
		:oneClick()
		:Clicked(function()
			print("Sprint acionado")
		end)
end

local toggleJumpBtn = DynamicTouchButton.new()
if toggleJumpBtn then
	toggleJumpBtn
		:setName("toggle_jump")
		:setOrder(1)
		:setVibration(Enum.HapticEffectType.UIClick, Enum.HapticEffectType.UIHover)
		:setImage(70627586472131)
		:setBackgroundColor(Color3.fromRGB(0, 255, 247))
		:setAlign("StickRight")
		:Clicked(function(selected: boolean?)
			local active = selected == true
			DynamicTouchButton.jumpButtonActive(active)
			print("JumpButton ativo:", active)
		end)
end

local holdActionBtn = DynamicTouchButton.new()
if holdActionBtn then
	holdActionBtn
		:setName("guard_hold")
		:setOrder(1)
		:setVibration(Enum.HapticEffectType.UIClick, Enum.HapticEffectType.UIHover)
		:setImage(70627586472131)
		:setBackgroundColor(Color3.fromRGB(238, 0, 255))
		:setAlign("JumpLeft")
		:oneClick()
		:InputBegan(function(_input: InputObject, _selected: boolean?)
			print("Segurando ação")
		end)
		:InputEnded(function(_input: InputObject, _selected: boolean?)
			print("Soltou ação")
		end)
end

local jumpAboveBtn = DynamicTouchButton.new()
if jumpAboveBtn then
	jumpAboveBtn
		:setName("dash_above")
		:setOrder(1)
		:setVibration(Enum.HapticEffectType.UIClick, Enum.HapticEffectType.UIHover)
		:setImage(70627586472131)
		:setBackgroundColor(Color3.fromRGB(0, 255, 0))
		:setAlign("JumpAbove")
		:oneClick()
		:Clicked(function()
			print("Dash acionado")
		end)
end

local editBtn = DynamicTouchButton.new()
if editBtn then
	editBtn
		:setName("edit_skill")
		:setOrder(1)
		:setZIndex(12)
		:setImage(6723742952)
		:setBackgroundColor(Color3.fromRGB(255, 255, 0))
		:setAlign("Custom")
		:limitPosition(true)
		:setPosition(UDim2.fromScale(0.5, 0.35))

	local instance = editBtn:getInstance()
	instance.AnchorPoint = Vector2.new(0.5, 0.5)

	local dragConn: RBXScriptConnection? = nil

	local function stopDrag()
		if dragConn then
			dragConn:Disconnect()
			dragConn = nil
		end
	end

	editBtn:InputBegan(function(input: InputObject)
		stopDrag()

		editBtn:setPosition(UDim2.fromOffset(input.Position.X, input.Position.Y))

		dragConn = UserInputService.InputChanged:Connect(function(changedInput: InputObject)
			if changedInput == input then
				editBtn:setPosition(UDim2.fromOffset(changedInput.Position.X, changedInput.Position.Y))
			end
		end)
	end)

	editBtn:InputEnded(function()
		stopDrag()
	end)
end
