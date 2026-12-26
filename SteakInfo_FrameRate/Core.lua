local Module = {
	name = "FPS",
	tooltip = SteakInfo.tooltip,
	events = {
		"PLAYER_ENTERING_WORLD"
	},
	ColorFPS = function(self, fps)
		if fps <= 15 then
			return ("|cFFFF0000%.0f|r FPS"):format(fps)
		elseif fps <= 30 then
			return ("|cFFFF8000%.0f|r FPS"):format(fps)
		elseif fps <= 45 then
			return ("|cFFFFFF00%.0f|r FPS"):format(fps)
		else
			return ("|cFF00FF00%.0f|r FPS"):format(fps)
		end
	end,
	OnUpdate = function(self, elapsed)
		self.timer = (self.timer or 0) + elapsed
		if self.timer < 1 then return end
		self.timer = 0

		self:SetText(self:ColorFPS(GetFramerate()))
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:SetText(self:ColorFPS(GetFramerate()))
	end,
}

SteakInfo:RegisterModule(Module)
