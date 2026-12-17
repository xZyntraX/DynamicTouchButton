--!strict
--!optimize 2

--[[
	DynamicTouchButton - Roblox Mobile TouchGui Button Library
	Created by: Zyntra (lucasrtt132)

	This module allows developers to easily create and manage custom mobile
	buttons inside Roblox's TouchGui system.

	All documentation, usage examples, and updates are available on GitHub:
	https://github.com/xZyntraX/DynamicTouchButton

	Open Source Project: Feel free to use or modify, just keep credits please.
]]

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterPlayer = game:GetService("StarterPlayer")

local LocalPlayer = Players.LocalPlayer
local playerGui = LocalPlayer.PlayerGui

local Packages = script.Packages

-- MODULES
local Types = require(script.Types)
local Janitor = require(Packages.Janitor)
local Signal = require(Packages.Signal)
require(script.Credits)

-- TYPES
type AlignmentType = Types.AlignmentType
type DynamicTouchButtonConfig = Types.DynamicTouchButtonConfig
type DynamicTouchButton = Types.DynamicTouchButton

local DynamicTouchButton = {}
DynamicTouchButton.__index = DynamicTouchButton

-- MODULE STATE
local GlobalButtons: { DynamicTouchButton } = {}
local AlignmentsFrames: { [string]: Frame } = {}
local ActiveInputs: { [InputObject]: DynamicTouchButton } = {}
local IgnoredInputs: { [InputObject]: boolean } = {}
local CameraDragInputs: { [InputObject]: boolean } = {}

local jumpJanitor = Janitor.new()
local jumpEnabled = true

local analogJanitor = Janitor.new()
local analogEnabled = true

local nativeInputHooked = false

local texturesModes = table.freeze({
	background = "rbxassetid://14112658774",
	border = "rbxassetid://6256840888",
})

local ANALOGS = table.freeze({
	"DynamicThumbstickFrame",
	"ThumbstickFrame",
	"ClassicThumbstickFrame",
})

-- ENVIRONMENT & LOGGING HELPERS
local function IsRunningStudio(): boolean
	return RunService:IsStudio()
end

local function GetPlayerPlatform(): number
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return 0
	elseif UserInputService.GamepadEnabled then
		return 1
	else
		return 2
	end
end

local function SafeLog(self: DynamicTouchButton, funcName: string, text: string)
	if IsRunningStudio() then
		print(`({self.name}) / [{funcName}]: {text}`)
	end
end

-- TOUCHGUI AND ALIGNMENT HELPERS
local function isPointInsideGui(gui: GuiObject?, pos: Vector3): boolean
	if not gui or not gui.Visible then
		return false
	end

	local absPos = gui.AbsolutePosition
	local absSize = gui.AbsoluteSize
	return pos.X >= absPos.X
		and pos.X <= absPos.X + absSize.X
		and pos.Y >= absPos.Y
		and pos.Y <= absPos.Y + absSize.Y
end

local function isPointInsideAnyDynamicButton(pos: Vector3): boolean
	for _, btn in ipairs(GlobalButtons) do
		local gui = btn.State and btn.State.Button
		if gui and isPointInsideGui(gui, pos) then
			return true
		end
	end
	return false
end

local function hookNativeTouchControls(touchControlFrame: GuiObject)
	if nativeInputHooked then
		return
	end
	nativeInputHooked = true

	UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		local jumpButton = touchControlFrame:FindFirstChild("JumpButton") :: GuiObject?
		local dynamicStick = touchControlFrame:FindFirstChild("DynamicThumbstickFrame") :: GuiObject?
		local classicStick = touchControlFrame:FindFirstChild("ThumbstickFrame") :: GuiObject?

		if
			isPointInsideGui(jumpButton, input.Position)
			or isPointInsideGui(dynamicStick, input.Position)
			or isPointInsideGui(classicStick, input.Position)
		then
			IgnoredInputs[input] = true
			return
		end

		if not isPointInsideAnyDynamicButton(input.Position) then
			CameraDragInputs[input] = true
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if IgnoredInputs[input] then
			IgnoredInputs[input] = nil
		end
		if CameraDragInputs[input] then
			CameraDragInputs[input] = nil
		end
	end)
end

local function AlignmentFrameworkCreate(
	name: string,
	layoutType: Enum.FillDirection,
	parent: GuiObject,
	horizontalAlign: Enum.HorizontalAlignment,
	verticalAlign: Enum.VerticalAlignment,
	size: UDim2,
	position: UDim2
): Frame
	local frame = (parent:FindFirstChild(name) :: Frame?) or Instance.new("Frame", parent)
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.Size = size
	frame.Position = position
	frame.ZIndex = 11

	local layout: UIListLayout = (frame:FindFirstChild(name .. "Layout") :: UIListLayout?)
		or Instance.new("UIListLayout", frame)
	layout.Name = name .. "Layout"
	layout.FillDirection = layoutType
	layout.Padding = UDim.new(0.05, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = horizontalAlign
	layout.VerticalAlignment = verticalAlign

	return frame
end

local function ensureAlignmentFrames(touchControlFrame: GuiObject, jumpButton: GuiObject)
	local customFrame = (touchControlFrame:FindFirstChild("Custom") :: Frame?)
		or Instance.new("Frame", touchControlFrame)
	customFrame.Name = "Custom"
	customFrame.BackgroundTransparency = 1
	customFrame.Size = UDim2.fromScale(1, 1)
	customFrame.ZIndex = 11

	-- RIGHT
	local jumpAbove = AlignmentFrameworkCreate(
		"JumpAbove",
		Enum.FillDirection.Vertical,
		touchControlFrame,
		Enum.HorizontalAlignment.Center,
		Enum.VerticalAlignment.Bottom,
		UDim2.new(jumpButton.Size.X.Scale, jumpButton.Size.X.Offset, 0.5, 0),
		UDim2.new(
			jumpButton.Position.X.Scale,
			jumpButton.Position.X.Offset,
			jumpButton.Position.Y.Scale - 0.53,
			jumpButton.Position.Y.Offset
		)
	)

	local jumpLeft = AlignmentFrameworkCreate(
		"JumpLeft",
		Enum.FillDirection.Horizontal,
		touchControlFrame,
		Enum.HorizontalAlignment.Right,
		Enum.VerticalAlignment.Center,
		UDim2.new(0.3, 0, jumpButton.Size.Y.Scale, jumpButton.Size.Y.Offset),
		UDim2.new(
			jumpButton.Position.X.Scale - 0.32,
			jumpButton.Position.X.Offset,
			jumpButton.Position.Y.Scale,
			jumpButton.Position.Y.Offset
		)
	)

	-- LEFT
	local mirroredJumpXScale = math.clamp(1 - jumpButton.Position.X.Scale - jumpButton.Size.X.Scale, 0, 1)
	local mirroredJumpXOffset = -jumpButton.Position.X.Offset

	local stickAbove = AlignmentFrameworkCreate(
		"StickAbove",
		Enum.FillDirection.Vertical,
		touchControlFrame,
		Enum.HorizontalAlignment.Center,
		Enum.VerticalAlignment.Bottom,
		UDim2.new(jumpButton.Size.X.Scale, jumpButton.Size.X.Offset, 0.5, 0),
		UDim2.new(
			2 * mirroredJumpXScale,
			mirroredJumpXOffset,
			jumpButton.Position.Y.Scale - 0.53,
			jumpButton.Position.Y.Offset
		)
	)

	local stickRight = AlignmentFrameworkCreate(
		"StickRight",
		Enum.FillDirection.Horizontal,
		touchControlFrame,
		Enum.HorizontalAlignment.Left,
		Enum.VerticalAlignment.Center,
		UDim2.new(0.3, 0, jumpButton.Size.Y.Scale, jumpButton.Size.Y.Offset),
		UDim2.new(
			mirroredJumpXScale + jumpButton.Size.X.Scale + 0.02,
			mirroredJumpXOffset,
			jumpButton.Position.Y.Scale,
			jumpButton.Position.Y.Offset
		)
	)

	AlignmentsFrames.JumpAbove = jumpAbove
	AlignmentsFrames.JumpLeft = jumpLeft
	AlignmentsFrames.StickAbove = stickAbove
	AlignmentsFrames.StickRight = stickRight
	AlignmentsFrames.Custom = customFrame
end

local function getTouchContext(useWait: boolean): (GuiObject?, GuiObject?)
	local touchGui = if useWait
		then playerGui:WaitForChild("TouchGui", 10)
		else playerGui:FindFirstChild("TouchGui")
	if not touchGui then
		return nil, nil
	end

	local touchControlFrame = if useWait
		then touchGui:WaitForChild("TouchControlFrame", 10) :: GuiObject?
		else touchGui:FindFirstChild("TouchControlFrame") :: GuiObject?
	if not touchControlFrame then
		return nil, nil
	end

	local jumpButton = if useWait
		then touchControlFrame:WaitForChild("JumpButton", 10) :: GuiObject?
		else touchControlFrame:FindFirstChild("JumpButton") :: GuiObject?

	return touchControlFrame, jumpButton
end

local function getAnalogGuis(touchControlFrame: GuiObject): { GuiObject }
	local found: { GuiObject } = {}
	for _, name in ipairs(ANALOGS) do
		local obj = touchControlFrame:FindFirstChild(name, true)
		if obj and obj:IsA("GuiObject") then
			table.insert(found, obj)
		end
	end
	return found
end

local function isAnalogName(name: string): boolean
	for _, analogName in ipairs(ANALOGS) do
		if name == analogName then
			return true
		end
	end
	return false
end

local function getCurrentTouchMovementMode(): Enum.TouchMovementMode
	local devMode = StarterPlayer.DevTouchMovementMode
	if devMode ~= Enum.DevTouchMovementMode.UserChoice then
		local mapped = Enum.TouchMovementMode:FromName(devMode.Name)
		if mapped then
			return mapped
		end
	end

	local ok, mode = pcall(function()
		return UserSettings().GameSettings.TouchMovementMode
	end)

	if ok and typeof(mode) == "EnumItem" and mode.EnumType == Enum.TouchMovementMode then
		if mode == Enum.TouchMovementMode.Default then
			return Enum.TouchMovementMode.DynamicThumbstick
		end
		return mode
	end

	return Enum.TouchMovementMode.DynamicThumbstick
end

local function isGuiActiveForMovementMode(gui: GuiObject, mode: Enum.TouchMovementMode): boolean
	if mode == Enum.TouchMovementMode.Thumbstick then
		return gui.Name == "ThumbstickFrame" or gui.Name == "ClassicThumbstickFrame"
	elseif mode == Enum.TouchMovementMode.DynamicThumbstick then
		return gui.Name == "DynamicThumbstickFrame"
	end
	return false
end

local function bindAnalogLock(gui: GuiObject)
	if analogEnabled then
		local mode = getCurrentTouchMovementMode()
		gui.Visible = isGuiActiveForMovementMode(gui, mode)
		return
	end

	gui.Visible = false
	analogJanitor:Add(
		gui:GetPropertyChangedSignal("Visible"):Connect(function()
			if not analogEnabled and gui.Visible then
				gui.Visible = false
			end
		end),
		"Disconnect"
	)
end

local function applyAnalogState(touchControlFrame: GuiObject?)
	analogJanitor:Cleanup()
	if not touchControlFrame then
		return
	end

	for _, stickGui in ipairs(getAnalogGuis(touchControlFrame)) do
		bindAnalogLock(stickGui)
	end

	analogJanitor:Add(
		touchControlFrame.DescendantAdded:Connect(function(desc: Instance)
			if desc:IsA("GuiObject") and isAnalogName(desc.Name) then
				bindAnalogLock(desc)
			end
		end),
		"Disconnect"
	)
end

local function applyJumpState(jumpButton: GuiObject?)
	jumpJanitor:Cleanup()
	if not jumpButton then
		return
	end

	if jumpEnabled then
		jumpButton.Visible = true
		return
	end

	jumpButton.Visible = false
	jumpJanitor:Add(
		jumpButton:GetPropertyChangedSignal("Visible"):Connect(function()
			if not jumpEnabled and jumpButton.Visible then
				jumpButton.Visible = false
			end
		end),
		"Disconnect"
	)
end

local function clampPositionToParent(btn: ImageButton, parentGui: GuiObject, targetPos: UDim2): UDim2
	local parentSize = parentGui.AbsoluteSize
	local btnSize = btn.AbsoluteSize
	local anchor = btn.AnchorPoint

	local rawOffsetX = targetPos.X.Scale * parentSize.X + targetPos.X.Offset
	local rawOffsetY = targetPos.Y.Scale * parentSize.Y + targetPos.Y.Offset

	local topLeftX = rawOffsetX - btnSize.X * anchor.X
	local topLeftY = rawOffsetY - btnSize.Y * anchor.Y

	local maxTopLeftX = math.max(0, parentSize.X - btnSize.X)
	local maxTopLeftY = math.max(0, parentSize.Y - btnSize.Y)

	local clampedTopLeftX = math.clamp(topLeftX, 0, maxTopLeftX)
	local clampedTopLeftY = math.clamp(topLeftY, 0, maxTopLeftY)

	local finalOffsetX = clampedTopLeftX + btnSize.X * anchor.X
	local finalOffsetY = clampedTopLeftY + btnSize.Y * anchor.Y

	return UDim2.fromOffset(finalOffsetX, finalOffsetY)
end

-- BUTTON INSTANCE HELPERS
local function _WaitForButton(self: DynamicTouchButton): ImageButton
	if not self.State then
		error("DynamicTouchButton destroyed")
	end

	local start = os.clock()
	while self.State and not self.State.Button and os.clock() - start < 5 do
		task.wait(0.03)
	end

	if not self.State then
		error("DynamicTouchButton destroyed while waiting for button")
	end

	if not self.State.Button then
		error("Button not created")
	end

	return self.State.Button
end

local function VibrationEffect(self: DynamicTouchButton)
	local vibration = self.Vibration
	if not vibration then
		return
	end

	local pressEffectType: Enum.HapticEffectType?, hoverHapticEffect: Enum.HapticEffectType? =
		vibration.PressHapticEffect,
		vibration.HoverHapticEffect
	if not pressEffectType and not hoverHapticEffect then
		return
	end

	local button: ImageButton = _WaitForButton(self)
	local folder = (button:FindFirstChild("HapticEffects") :: Folder?) or Instance.new("Folder", button)
	folder.Name = "HapticEffects"

	local effect: HapticEffect = (folder:FindFirstChild("HapticClick") :: HapticEffect?)
		or Instance.new("HapticEffect", folder)
	effect.Name = "HapticClick"
	effect.Type = pressEffectType
	effect.Looped = false

	local hoverEffect: HapticEffect = (folder:FindFirstChild("HapticHover") :: HapticEffect?)
		or Instance.new("HapticEffect", folder)
	hoverEffect.Name = "HapticHover"
	hoverEffect.Type = hoverHapticEffect
	hoverEffect.Looped = false

	button.PressHapticEffect = effect
	button.HoverHapticEffect = hoverEffect
end

local function safeColor(color: Color3?): Color3
	return if typeof(color) == "Color3" then color else Color3.fromRGB(255, 255, 255)
end

local function deriveAutoColor(base: Color3): Color3
	local factor = 0.55
	return Color3.new(
		math.clamp(base.R * factor, 0, 1),
		math.clamp(base.G * factor, 0, 1),
		math.clamp(base.B * factor, 0, 1)
	)
end

local function getActiveColor(self: DynamicTouchButton): Color3
	local base = safeColor(self.BackgroundColor)
	if typeof(self.SelectedColor) == "Color3" then
		return self.SelectedColor
	end
	if self.AutoColorButton then
		return deriveAutoColor(base)
	end
	return base
end

local function restColor(self: DynamicTouchButton): Color3
	local base = safeColor(self.BackgroundColor)
	local selected = self.State and self.State.Selected
	if selected == true then
		return getActiveColor(self)
	end
	return base
end

local function holdPreviewColor(self: DynamicTouchButton): Color3
	local base = safeColor(self.BackgroundColor)
	local active = getActiveColor(self)
	local selected = self.State and self.State.Selected

	if type(selected) == "boolean" then
		return if selected == false then active else base
	end

	return active
end

local function applySelectionBackground(btn: ImageButton, self: DynamicTouchButton)
	local selected: boolean? = self.State and self.State.Selected
	local mode = self.SelectedColorMode

	btn.PressedImage = "rbxassetid://0"
	btn.ImageColor3 = restColor(self)

	if mode == "border" then
		btn.Image = texturesModes.border
	else
		btn.Image = if selected == true then texturesModes.background else texturesModes.border
	end
end

local function updateDescription(self: DynamicTouchButton)
	if not self.State then
		return
	end

	local btn: ImageButton = _WaitForButton(self)
	local descState = self.DescriptionState
	local desc = btn:FindFirstChild("Description") :: TextLabel?

	if not descState or not descState.Enabled then
		if desc then
			desc.Visible = false
		end
		return
	end

	if not desc then
		local newDesc = Instance.new("TextLabel")
		newDesc.Name = "Description"
		newDesc.Interactable = false
		newDesc.BackgroundTransparency = 1
		newDesc.ZIndex = 2
		newDesc.TextWrapped = true
		newDesc.TextScaled = true

		local sizeConstraint = Instance.new("UITextSizeConstraint")
		sizeConstraint.Name = "DescriptionSizeConstraint"
		sizeConstraint.MinTextSize = 8
		sizeConstraint.MaxTextSize = 18
		sizeConstraint.Parent = newDesc

		newDesc.Parent = btn
		desc = newDesc
	end

	local alignY: Enum.TextYAlignment = descState.Align or Enum.TextYAlignment.Bottom
	local padPx = math.max(2, math.round(btn.AbsoluteSize.Y * 0.04))

	if alignY == Enum.TextYAlignment.Top then
		desc.AnchorPoint = Vector2.new(0.5, 0)
		desc.Position = UDim2.new(0.5, 0, 0, padPx)
		desc.Size = UDim2.new(0.88, 0, 0.26, 0)
	elseif alignY == Enum.TextYAlignment.Center then
		desc.AnchorPoint = Vector2.new(0.5, 0.5)
		desc.Position = UDim2.fromScale(0.5, 0.5)
		desc.Size = UDim2.new(0.88, 0, 0.30, 0)
	else
		desc.AnchorPoint = Vector2.new(0.5, 1)
		desc.Position = UDim2.new(0.5, 0, 1, -padPx)
		desc.Size = UDim2.new(0.88, 0, 0.26, 0)
	end

	local constraint = desc:FindFirstChildOfClass("UITextSizeConstraint")
	if constraint then
		constraint.MaxTextSize = math.clamp(math.round(btn.AbsoluteSize.Y * 0.24), 10, 20)
	end

	desc.Visible = true
	desc.Text = descState.Text
	desc.TextColor3 = safeColor(descState.TextColor3)
	desc.Font = descState.Font
	desc.TextYAlignment = alignY
	desc.TextXAlignment = Enum.TextXAlignment.Center
	desc.TextStrokeTransparency = descState.TextStrokeTransparency
end

local function updateAppearance(self: DynamicTouchButton)
	if not self.State then
		return
	end

	local btn: ImageButton = _WaitForButton(self)
	local image: ImageLabel? = btn:FindFirstChild("ReferenceIMG") :: ImageLabel?
	if not image then
		return
	end

	local _, jumpButton = getTouchContext(true)
	local parentBtn = AlignmentsFrames[self.alignment]
	if not parentBtn then
		error("Invalid alignment: " .. tostring(self.alignment))
	end

	if jumpButton then
		btn.Size = UDim2.new(
			0,
			jumpButton.Size.X.Offset * self.size / 100,
			0,
			jumpButton.Size.Y.Offset * self.size / 100
		)
	end

	btn.Name = self.name
	btn.Visible = self.State.Enabled
	btn.LayoutOrder = self.order
	btn.Position = self.position
	btn.ZIndex = self.ZIndex
	btn.Parent = parentBtn

	applySelectionBackground(btn, self)

	image.Image = "rbxassetid://" .. tostring(self.imageID)
	image.ImageTransparency = self.ImageTransparency
	image.Size = if typeof(self.imgSize) == "number" then UDim2.fromScale(self.imgSize, self.imgSize) else self.imgSize

	updateDescription(self)
	VibrationEffect(self)
end

local function btnAdd(self: DynamicTouchButton)
	if not self.State then
		return
	end

	if self.btnJanitor then
		self.btnJanitor:Destroy()
		self.btnJanitor = nil
	end
	if self.State.Button then
		self.State.Button:Destroy()
		self.State.Button = nil
	end

	local touchControlFrame, jumpButton = getTouchContext(true)
	if not touchControlFrame or not jumpButton then
		return
	end
		
	hookNativeTouchControls(touchControlFrame)
	applyJumpState(jumpButton)
	applyAnalogState(touchControlFrame)
	ensureAlignmentFrames(touchControlFrame, jumpButton)

	local parentBtn = AlignmentsFrames[self.alignment]
	if not parentBtn then
		error("Invalid alignment: " .. tostring(self.alignment))
	end

	local Button: ImageButton = Instance.new("ImageButton")
	Button.Name = self.name
	Button.LayoutOrder = self.order
	Button.BackgroundTransparency = 1
	Button.ImageTransparency = 0
	Button.ImageColor3 = safeColor(self.BackgroundColor)
	Button.Position = self.position
	Button.ZIndex = self.ZIndex
	Button.Size = UDim2.new(
		0,
		jumpButton.Size.X.Offset * self.size / 100,
		0,
		jumpButton.Size.Y.Offset * self.size / 100
	)
	Button.Parent = parentBtn

	applySelectionBackground(Button, self)
	self.State.Button = Button

	local ReferenceIMG: ImageLabel = Instance.new("ImageLabel", Button)
	ReferenceIMG.Name = "ReferenceIMG"
	ReferenceIMG.Interactable = false
	ReferenceIMG.BackgroundTransparency = 1
	ReferenceIMG.ImageTransparency = self.ImageTransparency
	ReferenceIMG.Image = "rbxassetid://" .. tostring(self.imageID)
	ReferenceIMG.AnchorPoint = Vector2.new(0.5, 0.5)
	ReferenceIMG.Position = UDim2.fromScale(0.5, 0.5)
	ReferenceIMG.Size = if typeof(self.imgSize) == "number" then UDim2.fromScale(self.imgSize, self.imgSize) else self.imgSize

	updateDescription(self)

	local heldInput: InputObject? = nil
	local heldJanitor = Janitor.new()

	self.btnJanitor = Janitor.new()
	self.btnJanitor:Add(heldJanitor, "Destroy")
	self.btnJanitor:Add(function()
		if heldInput and ActiveInputs[heldInput] == self then
			ActiveInputs[heldInput] = nil
		end
		heldInput = nil
	end, true)

	local function applyVisual(isHolding: boolean)
		local btn: ImageButton? = self.State and self.State.Button
		if not btn then
			return
		end

		local selected = self.State and self.State.Selected
		local mode = self.SelectedColorMode

		local Sh = self.ShadingSmoothness

		btn.PressedImage = "rbxassetid://0"

		if isHolding then
			btn.ImageColor3 = holdPreviewColor(self)

			if mode == "border" then
				btn.Image = texturesModes.border
			else
				btn.Image = texturesModes.background
			end

			local nextSelected = if type(selected) == "boolean" then not selected else true
			if self.AutoColorImage then
				ReferenceIMG.ImageColor3 = if nextSelected then Color3.new(Sh, Sh, Sh) else Color3.new(1, 1, 1)
			end
		else
			applySelectionBackground(btn, self)
			if self.AutoColorImage then
				ReferenceIMG.ImageColor3 = if selected == true then Color3.new(Sh, Sh, Sh) else Color3.new(1, 1, 1)
			end
		end
	end

	local function endHold(input: InputObject)
		if heldInput ~= input then
			return
		end

		heldInput = nil
		if ActiveInputs[input] == self then
			ActiveInputs[input] = nil
		end
		heldJanitor:Cleanup()

		if self.State and self.State.Enabled then
			self._inputEndedCallback:Fire(input, self.State.Selected)
		end

		applyVisual(false)
	end

	self.btnJanitor:Add(
		Button.InputBegan:Connect(function(input: InputObject)
			if not self.State or not self.State.Enabled then
				return
			end
			if input.UserInputState ~= Enum.UserInputState.Begin then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			if
				heldInput ~= nil
				or ActiveInputs[input] ~= nil
				or IgnoredInputs[input]
				or CameraDragInputs[input]
			then
				return
			end

			heldInput = input
			ActiveInputs[input] = self

			applyVisual(true)
			self._inputBeganCallback:Fire(input, self.State.Selected)

			heldJanitor:Cleanup()
			heldJanitor:Add(
				UserInputService.InputEnded:Connect(function(endedInput: InputObject)
					if endedInput == heldInput then
						endHold(endedInput)
					end
				end),
				"Disconnect"
			)
		end),
		"Disconnect"
	)

	self.btnJanitor:Add(
		Button.MouseButton1Click:Connect(function()
			if not self.State or not self.State.Enabled then
				return
			end
			if self.State.Selected ~= nil then
				self.State.Selected = not self.State.Selected
			end
			applyVisual(false)
			self._clickedCallback:Fire(self.State.Selected)
		end),
		"Disconnect"
	)
end

local function resetDetection(self: DynamicTouchButton)
	if self.State.resetDetect then
		self.State.resetDetect:Destroy()
		self.State.resetDetect = nil
	end
	self.State.resetDetect = Janitor.new()

	self.State.resetDetect:Add(
		LocalPlayer.CharacterAdded:Connect(function()
			if not self.State then
				return
			end

			SafeLog(self, "resetDetection", "Player restarted")

			task.defer(function()
				if not self.State then
					return
				end
				btnAdd(self)
			end)
		end),
		"Disconnect"
	)
end

-- INSTANCE METHODS
function DynamicTouchButton:setName(Name: string): DynamicTouchButton
	if type(Name) ~= "string" then
		error("The Name must be a string")
	end
	self.name = Name
	SafeLog(self, "setName", "name changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setDescription(text: string): DynamicTouchButton
	if type(text) ~= "string" then
		error("The text must be a string")
	end

	if self.DescriptionState then
		self.DescriptionState.Text = text
		self.DescriptionState.Enabled = text ~= ""
	end

	SafeLog(self, "setDescription", "description changed")
	updateAppearance(self)

	return self
end

function DynamicTouchButton:setAlignDescription(align: Enum.TextYAlignment): DynamicTouchButton
	if typeof(align) ~= "EnumItem" or align.EnumType ~= Enum.TextYAlignment then
		error("The align must be a Enum.TextYAlignment")
	end

	if self.DescriptionState then
		self.DescriptionState.Align = align
	end

	SafeLog(self, "setAlignDescription", "alignDescription changed")
	updateAppearance(self)

	return self
end

function DynamicTouchButton:setFontDescription(font: Enum.Font): DynamicTouchButton
	if typeof(font) ~= "EnumItem" or font.EnumType ~= Enum.Font then
		error("The font must be a Enum.Font")
	end

	if self.DescriptionState then
		self.DescriptionState.Font = font
	end

	SafeLog(self, "setText", "text changed")
	updateAppearance(self)

	return self
end

function DynamicTouchButton:setDescriptionColor(color: Color3) : DynamicTouchButton
	if typeof(color) ~= "Color3" then
		error("The color must be a Color3")
	end

	self.DescriptionState.TextColor3 = color

	SafeLog(self, "setDescriptionColor", "descriptionColor changed")
	updateAppearance(self)

	return self
end

function DynamicTouchButton:setImage(imageID: number): DynamicTouchButton
	if type(imageID) ~= "number" then
		error("The imageID must be a number")
	end
	self.imageID = imageID
	SafeLog(self, "setImage", "image changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setImageSize(size: UDim2 | number): DynamicTouchButton
	if type(size) ~= "number" and typeof(size) ~= "UDim2" then
		error("The size must be a UDim2 or number")
	end

	self.imgSize = size
	SafeLog(self, "setImageSize", "imageSize changed")
	updateAppearance(self)

	return self
end
function DynamicTouchButton:autoImageColor(enabled: boolean): DynamicTouchButton
	if type(enabled) ~= "boolean" then
		error("The enabled must be a boolean")
	end

	self.AutoColorImage = enabled

	SafeLog(self, "setAutoColor", "autoColor changed")
	updateAppearance(self)

	return self
end

function DynamicTouchButton:autoButtonColor(enabled: boolean): DynamicTouchButton
	if type(enabled) ~= "boolean" then
		error("The enabled must be a boolean")
	end

	self.AutoColorButton = enabled
	SafeLog(self, "autoColorButton", "autoColorButton changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:imageShadingSmoothness(smoothness: number): DynamicTouchButton
	if type(smoothness) ~= "number" then
		error("The smoothness must be a number")
	end
	
	self.ShadingSmoothness = math.clamp(smoothness, 0, 1)
	SafeLog(self, "setshadingSmoothness", "shadingSmoothness changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setImageTransparency(transparency: number): DynamicTouchButton
	if type(transparency) ~= "number" then
		error("The transparency must be a number")
	end
	self.ImageTransparency = transparency
	SafeLog(self, "setImageTransparency", "imageTransparency changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setBackgroundColor(Color: Color3): DynamicTouchButton
	if typeof(Color) ~= "Color3" then
		error("The color must be a Color3")
	end
	self.BackgroundColor = Color
	SafeLog(self, "setBackgroundColor", "BackgroundColor changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:buttonColorMode(mode: string): DynamicTouchButton
	if type(mode) ~= "string" then
		error("The mode must be a string")
	end

	local normalized = mode:lower()
	if normalized ~= "background" and normalized ~= "border" then
		error("The mode must be 'background' or 'border'")
	end

	self.SelectedColorMode = normalized
	SafeLog(self, "setColorMode", "colorMode changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setActivationColor(color: Color3): DynamicTouchButton
	if typeof(color) ~= "Color3" then
		error("The color must be a Color3")
	end

	self.SelectedColor = color

	SafeLog(self, "setActivationColor", "activationColor changed")
	updateAppearance(self)

	return self
end

function DynamicTouchButton:setOrder(order: number): DynamicTouchButton
	if type(order) ~= "number" then
		error("The order must be a number")
	end
	self.order = order
	SafeLog(self, "setOrder", "order changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setZIndex(zIndex: number): DynamicTouchButton
	if type(zIndex) ~= "number" then
		error("The zIndex must be a number")
	end
	self.ZIndex = zIndex
	SafeLog(self, "setZIndex", "zIndex changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setAlignButton(align: AlignmentType): DynamicTouchButton
	if not AlignmentsFrames[align] then
		error(`Invalid or not initialized alignment: {align}`)
	end
	self.alignment = align
	SafeLog(self, "setAlign", "alignment changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setSize(size: number): DynamicTouchButton
	if type(size) ~= "number" then
		error("The size must be a number")
	end
	self.size = math.clamp(size, 1, 100)
	SafeLog(self, "setSize", "size changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setPosition(position: UDim2): DynamicTouchButton
	if typeof(position) ~= "UDim2" then
		error("The position must be a UDim2")
	end

	local finalPos = position
	if self.limitPositionEnabled and self.State and self.State.Button then
		local btn = self.State.Button
		local parentGui = btn.Parent
		if parentGui and parentGui:IsA("GuiObject") then
			finalPos = clampPositionToParent(btn, parentGui, position)
		end
	end

	self.position = finalPos
	SafeLog(self, "setPosition", "position changed")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:limitPosition(enabled: boolean): DynamicTouchButton
	if type(enabled) ~= "boolean" then
		error("limitPosition expects a boolean")
	end

	self.limitPositionEnabled = enabled
	SafeLog(self, "limitPosition", tostring(enabled))

	self:setPosition(self.position)
	return self
end

function DynamicTouchButton:setEnabled(enabled: boolean): DynamicTouchButton
	if type(enabled) ~= "boolean" then
		error("The enabled must be a boolean")
	end
	if self.State.BTNEnabledJanitor then
		self.State.BTNEnabledJanitor:Destroy()
	end

	self.State.Enabled = enabled
	self.State.BTNEnabledJanitor = Janitor.new()

	SafeLog(self, "setEnabled", "adjusted")
	updateAppearance(self)
	return self
end

function DynamicTouchButton:setVibration(
	PressHapticEffect: Enum.HapticEffectType,
	HoverHapticEffect: Enum.HapticEffectType
): DynamicTouchButton
	if typeof(PressHapticEffect) ~= "EnumItem" or PressHapticEffect.EnumType ~= Enum.HapticEffectType
		or typeof(HoverHapticEffect) ~= "EnumItem" or HoverHapticEffect.EnumType ~= Enum.HapticEffectType
	then
		error("The haptic effect must be a HapticEffectType")
	end
	self.Vibration = {
		PressHapticEffect = PressHapticEffect,
		HoverHapticEffect = HoverHapticEffect,
	}
	SafeLog(self, "setVibration", "vibration changed")
	return self
end

function DynamicTouchButton:oneClick(): DynamicTouchButton
	self.State.Selected = nil
	return self
end

-- GETTERS
function DynamicTouchButton:getInstance(): ImageButton
	return _WaitForButton(self)
end

function DynamicTouchButton:getPosition(): UDim2
	return self.position
end

function DynamicTouchButton:getSize(): number
	return self.size
end

function DynamicTouchButton:isEnabled(): boolean
	return if self.State then self.State.Enabled else false
end

-- EVENTS
function DynamicTouchButton:Clicked(func: (boolean) -> ()): DynamicTouchButton
	if type(func) ~= "function" then
		error("Clicked expects a function")
	end
	self._clickedCallback:Connect(func)
	return self
end

function DynamicTouchButton:InputBegan(func: (InputObject, boolean) -> ()): DynamicTouchButton
	if type(func) ~= "function" then
		error("InputBegan expects a function")
	end
	self._inputBeganCallback:Connect(func)
	return self
end

function DynamicTouchButton:InputEnded(func: (InputObject, boolean) -> ()): DynamicTouchButton
	if type(func) ~= "function" then
		error("InputEnded expects a function")
	end
	self._inputEndedCallback:Connect(func)
	return self
end

-- CLEANUP
function DynamicTouchButton:Destroy(): ()
	if not self.State then
		return
	end

	for i, btn in ipairs(GlobalButtons) do
		if btn == self then
			table.remove(GlobalButtons, i)
			break
		end
	end

	if self.State.BTNEnabledJanitor then
		self.State.BTNEnabledJanitor:Destroy()
		self.State.BTNEnabledJanitor = nil
	end
	if self.btnJanitor then
		self.btnJanitor:Destroy()
		self.btnJanitor = nil
	end
	if self.State.resetDetect then
		self.State.resetDetect:Destroy()
		self.State.resetDetect = nil
	end
	if self.State.Button then
		self.State.Button:Destroy()
		self.State.Button = nil
	end

	self.State = nil
end

-- STATIC
function DynamicTouchButton.DynamicButtonsEnabled(enabled: boolean): ()
	for _, btn in pairs(GlobalButtons) do
		if btn.State then
			btn.State.Enabled = enabled
			updateAppearance(btn)
		end
	end

	for _, frameName in ipairs({ "JumpLeft", "JumpAbove", "StickRight", "StickAbove" }) do
		local frame = AlignmentsFrames[frameName]
		if frame then
			frame.Visible = enabled
		end
	end
end

function DynamicTouchButton.jumpButtonActive(enabled: boolean): ()
	if type(enabled) ~= "boolean" then
		error("The enabled must be a boolean")
	end

	jumpEnabled = enabled
	local _, jumpButton = getTouchContext(true)
	applyJumpState(jumpButton)
end

function DynamicTouchButton.analogStickEnabled(enabled: boolean): ()
	if type(enabled) ~= "boolean" then
		error("The enabled must be a boolean")
	end

	analogEnabled = enabled
	local touchControlFrame = getTouchContext(true)
	applyAnalogState(touchControlFrame)
end

function DynamicTouchButton.setAllEnabled(enabled: boolean): ()
	if type(enabled) ~= "boolean" then
		error("The enabled must be a boolean")
	end

	DynamicTouchButton.DynamicButtonsEnabled(enabled)

	local customFrame = AlignmentsFrames.Custom
	if customFrame then
		customFrame.Visible = enabled
	end

	DynamicTouchButton.jumpButtonActive(enabled)
	DynamicTouchButton.analogStickEnabled(enabled)
end

function DynamicTouchButton.getButtons(): { DynamicTouchButton }
	return GlobalButtons
end


function DynamicTouchButton.get(Name: string): DynamicTouchButton?
	for _, btn in pairs(GlobalButtons) do
		if btn.name == Name then
			return btn
		end
	end
	return nil
end

function DynamicTouchButton.new(): DynamicTouchButton?
	if GetPlayerPlatform() ~= 0 then
		if IsRunningStudio() then
			warn("The dynamic button was not activated because the client input is not compatible with the system.")
		end
		if not IsRunningStudio() then
			return nil
		end
	end

	local self = setmetatable({}, DynamicTouchButton)

	self.name = ""
	self.imageID = 0
	self.size = 100
	self.imgSize = 0.7
	self.position = UDim2.new(0, 0, 0, 0)

	self._clickedCallback = Signal.new()
	self._inputBeganCallback = Signal.new()
	self._inputEndedCallback = Signal.new()

	self.btnJanitor = nil

	self.AutoColorImage = true
	self.AutoColorButton = true
	self.ShadingSmoothness = 0

	self.ImageTransparency = 0.5
	self.BackgroundColor = Color3.fromRGB(255, 255, 255)

	self.SelectedColorMode = "background"
	self.SelectedColor = nil

	self.order = 1
	self.ZIndex = 1
	self.alignment = "JumpAbove"

	self.Vibration = nil

	self.limitPositionEnabled = false

	self.DescriptionState = {
		Enabled = false,
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.Roboto,
		TextSize = 14,
		TextStrokeTransparency = 0.5,
		Align = Enum.TextYAlignment.Bottom,
	}

	self.State = {
		resetDetect = nil,
		Button = nil,
		BTNEnabledJanitor = nil,
		Enabled = true,
		Selected = false,
	}

	btnAdd(self)
	resetDetection(self)

	table.insert(GlobalButtons, self)

	return self
end

return DynamicTouchButton