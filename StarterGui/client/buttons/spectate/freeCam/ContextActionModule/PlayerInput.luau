-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local l_UserInputService_0 = game:GetService("UserInputService")
local v1 = {
    InputTypes = {
        KEYBOARD_MOUSE = "keyboard/mouse", 
        TOUCH = "touch", 
        GAMEPAD = "gamepad"
    }, 
    InputTypeChanged = Instance.new("BindableEvent"), 
    CurrentInput = nil
}
local function GetInputType(v2) --[[ Line: 17 ]] --[[ Name: GetInputType ]]
    -- upvalues: v1 (copy)
    if v2 == Enum.UserInputType.MouseButton1 or v2 == Enum.UserInputType.MouseButton2 or v2 == Enum.UserInputType.MouseButton3 or v2 == Enum.UserInputType.MouseWheel or v2 == Enum.UserInputType.MouseMovement or v2 == Enum.UserInputType.Keyboard then
		return v1.InputTypes.KEYBOARD_MOUSE
	end
    if v2 == Enum.UserInputType.Touch or v2 == Enum.UserInputType.Accelerometer or v2 == Enum.UserInputType.Gyro then
		return v1.InputTypes.TOUCH
	end
    if v2 == Enum.UserInputType.Gamepad1 or v2 == Enum.UserInputType.Gamepad2 or v2 == Enum.UserInputType.Gamepad3 or v2 == Enum.UserInputType.Gamepad4 or v2 == Enum.UserInputType.Gamepad5 or v2 == Enum.UserInputType.Gamepad6 or v2 == Enum.UserInputType.Gamepad7 or v2 == Enum.UserInputType.Gamepad8 then
        return v1.InputTypes.GAMEPAD
	end
	return nil
end
local function SetPlayerInputType(v4) --[[ Line: 48 ]] --[[ Name: SetPlayerInputType ]]
    -- upvalues: v3 (copy), v1 (copy)
	local v5 = GetInputType(v4)
    if v5 and v5 ~= v1.CurrentInput then
        v1.CurrentInput = v5
        v1.InputTypeChanged:Fire(v5)
    end
end
local v7 = GetInputType((l_UserInputService_0:GetLastInputType()))
if v7 and v7 ~= v1.CurrentInput then
    v1.CurrentInput = v7
    v1.InputTypeChanged:Fire(v7)
end
l_UserInputService_0.LastInputTypeChanged:Connect(SetPlayerInputType)
return v1