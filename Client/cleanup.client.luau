--!strict
--[[
	This is to cleanup the evidence of these scripts inside of here.
	We do this because of exploiters who try to decompile the game and find the antiDecompileIntegration.
--]]

task.wait()
game.StarterPlayer.StarterPlayerScripts:ClearAllChildren()
script:Destroy()