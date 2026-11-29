--!strict
--[[
	Print hello world to the console. This is used to test if this even works!
--]] 

return function(executor: Player)
	print("Hello World!")
	warn(executor, "Said Hello World!")
end