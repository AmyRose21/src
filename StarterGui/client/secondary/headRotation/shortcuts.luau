--[[
    HEAD ROTATION · SHORTCUTS  (client side)

    Holds the "play one look animation, stop the others" routine of secondary/headRotation.
    headRotation/init.luau calls setShortcuts() once and then playLookAnimation from its
    Stepped loop with the AnimationTracks it created through dataStorage.

    playLookAnimation(animation, others) arguments (from headRotation/init.luau):
      animation   AnimationTrack?  track to play (0.2 s fade, speed 0.5); nil only stops the others
      others      table            AnimationTracks stopped with a 0.2 s fade (e.g. { lookAnimations.playLookLeft })
]]
local shortcuts = {}

function shortcuts.setShortcuts()
	function shortcuts.playLookAnimation(animation, others)
		if animation ~= nil and not animation.IsPlaying then
			animation:Play(0.2, nil, 0.5)
		end
		for _, track in pairs(others) do
			track:Stop(0.2)
		end
	end
end

return shortcuts
