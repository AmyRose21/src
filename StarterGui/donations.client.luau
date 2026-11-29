--local player
local localPlayer= game.Players.LocalPlayer;

--humanoid
local character= (localPlayer.Character or localPlayer.CharacterAdded:Wait()):WaitForChild("Humanoid");

--game folder
local gameFolder = workspace:WaitForChild("game")

--donations board
local donationsPart= gameFolder:WaitForChild("donations");

--donations handle
local donationsHandler= donationsPart:WaitForChild("donationsHandler")

--donation remote
local donateRemote= donationsHandler:WaitForChild("donateRemote");

--donations gui
local donationsGui= donationsPart:WaitForChild("gui");

--products gui
local products= donationsGui:WaitForChild("products");

for i, product in pairs(products:GetChildren()) do

	if product.ClassName== "TextButton" then

		local connection= nil;

		connection= product.MouseButton1Click:Connect(function()

			print(product.Name .. "!");

			donateRemote:FireServer(product.Name);

		end);

	end;

end;