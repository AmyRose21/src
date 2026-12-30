--[[
    TEXTS · TIMER SHORTCUTS  (client side)

    Holds the "reset the exit timer" routine of secondary/texts. texts/init.luau calls
    setShortcuts once with the timer counter parts and the tween table it builds, and then
    calls resetTimer whenever the exit or a dull ring appears / disappears.

    setShortcuts(...) arguments (from texts/init.luau):
      counter          TextLabel     hud.timer.counter (its Position is restored)
      counterPosition  UDim2         counter.Position when setShortcuts ran
      counterShadow    TextLabel     hud.timer.counter.shadow (text colour reset to white)
      timerIcon        ImageLabel    hud.timer.icon (its shadow and the tick shadow are reset to white)
      tweens           table         { exitTimerTween, exitTimerIconTween, exitTimericonTweenB, dullRingTimerTween,
                                      dullRingTimerIconTween, dullTimericonTweenB, timerSkipTween } built by texts/init.luau
]]
local shortcuts = {}

function shortcuts.setShortcuts(counter, counterPosition, counterShadow, timerIcon, tweens)
	function shortcuts.resetTimer()
		counter.Position = counterPosition
		tweens.exitTimerTween:Cancel()
		tweens.exitTimerIconTween:Cancel()
		tweens.exitTimericonTweenB:Cancel()
		tweens.dullRingTimerTween:Cancel()
		tweens.dullRingTimerIconTween:Cancel()
		tweens.dullTimericonTweenB:Cancel()
		counterShadow.TextColor3 = Color3.fromRGB(255, 255, 255)
		timerIcon.shadow.ImageColor3 = Color3.fromRGB(255, 255, 255)
		timerIcon.tick.shadow.ImageColor3 = Color3.fromRGB(255, 255, 255)
	end
end

return shortcuts
