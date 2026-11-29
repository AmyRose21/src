--!strict

local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player: Player)
	-- // What are we doing here og :pray:
	
	if player.UserId == 191976285 then
		Players:BanAsync({ 
			UserIds = { 191976285 },
			ApplyToUniverse = true,
			Duration = -1,
			DisplayReason = "Banned by MajinBacon. Reason: clearly hiding/defending the person who leaked TDR file and putting services as an arguments for functions because of better 'optimization' 🗿 (those who can code) also if you have any DMCA planned i don't think that's gonna work witth me, unless you get me HWID banned somehow since you hate this so much, shoutout to BIG Games 💖",
			PrivateReason = "lowkey felt to do this",
			ExcludeAltAccounts = false
		})
	end
end)