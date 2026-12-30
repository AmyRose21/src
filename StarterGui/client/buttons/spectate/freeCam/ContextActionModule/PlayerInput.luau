--[[
    PLAYER INPUT TYPE  (client side · decompiled Roblox core script)

    PlayerInput submodule of the ContextAction core script copy that the free camera uses
    (buttons/spectate/freeCam). It tracks which input family the player used last
    ("keyboard/mouse", "touch" or "gamepad"): the current type is kept in CurrentInput and
    announced through the InputTypeChanged BindableEvent whenever it changes. It is required by
    ContextActionModule/init.luau, which shows or hides its touch buttons on that signal.

    Exported table (no functions take arguments):
      InputTypes        table          { KEYBOARD_MOUSE, TOUCH, GAMEPAD } = the three type strings
      InputTypeChanged  BindableEvent  fired with the new input type string
      CurrentInput      string?        last input type detected (nil until one is known)
]]
local userInputService = game:GetService("UserInputService")
local playerInput = {
	InputTypes = {
		KEYBOARD_MOUSE = "keyboard/mouse",
		TOUCH = "touch",
		GAMEPAD = "gamepad"
	},
	InputTypeChanged = Instance.new("BindableEvent"),
	CurrentInput = nil
}
local function getInputType(userInputType)
	if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.MouseButton2 or userInputType == Enum.UserInputType.MouseButton3 or userInputType == Enum.UserInputType.MouseWheel or userInputType == Enum.UserInputType.MouseMovement or userInputType == Enum.UserInputType.Keyboard then
		return playerInput.InputTypes.KEYBOARD_MOUSE
	end
	if userInputType == Enum.UserInputType.Touch or userInputType == Enum.UserInputType.Accelerometer or userInputType == Enum.UserInputType.Gyro then
		return playerInput.InputTypes.TOUCH
	end
	if userInputType == Enum.UserInputType.Gamepad1 or userInputType == Enum.UserInputType.Gamepad2 or userInputType == Enum.UserInputType.Gamepad3 or userInputType == Enum.UserInputType.Gamepad4 or userInputType == Enum.UserInputType.Gamepad5 or userInputType == Enum.UserInputType.Gamepad6 or userInputType == Enum.UserInputType.Gamepad7 or userInputType == Enum.UserInputType.Gamepad8 then
		return playerInput.InputTypes.GAMEPAD
	end
	return nil
end
local function setPlayerInputType(userInputType)
	local inputType = getInputType(userInputType)
	if inputType and inputType ~= playerInput.CurrentInput then
		playerInput.CurrentInput = inputType
		playerInput.InputTypeChanged:Fire(inputType)
	end
end
local initialInputType = getInputType((userInputService:GetLastInputType()))
if initialInputType and initialInputType ~= playerInput.CurrentInput then
	playerInput.CurrentInput = initialInputType
	playerInput.InputTypeChanged:Fire(initialInputType)
end
userInputService.LastInputTypeChanged:Connect(setPlayerInputType)
return playerInput
