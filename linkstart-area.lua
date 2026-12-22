-- linkstart area handler
-- Keeps AreaClient's Remotes.ClientError calls (raised on Lighting.FogEnd / Atmosphere Density
-- changes) local to this machine. Runs once; needs an executor with metamethod hooks, else a no-op.

local env = type(getgenv) == "function" and getgenv() or nil
if not env then return end
if env.__lsAreaInit then return end

if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then return end

local ok, remotes = pcall(function()
	return game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 30)
end)
if not ok or not remotes then return end

local clientError = remotes:FindFirstChild("ClientError")
if not clientError then return end

env.__lsAreaInit = true

local wrap = type(newcclosure) == "function" and newcclosure or function(fn) return fn end

pcall(function()
	local old
	old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
		if self == clientError and getnamecallmethod() == "FireServer" then
			local _, _, source = ...
			if source == "AreaClient" then
				return
			end
		end
		return old(self, ...)
	end))
end)
