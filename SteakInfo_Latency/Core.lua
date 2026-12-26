local Module = {
	name = "Latency",
	tooltip = SteakInfo.tooltip,
	events = {
		"PLAYER_ENTERING_WORLD"
	},
	ColorForLatency = function(self, ms)
		if ms <= 200 then
			return 0, 255, 0       -- green
		elseif ms <= 300 then
			return 255, 255, 0     -- yellow
		elseif ms <= 400 then
			return 255, 128, 0     -- orange
		else
			return 255, 0, 0       -- red
		end
	end,
	OnUpdate = function(self, elapsed)
		self.timer = (self.timer or 0) + elapsed
		if self.timer < 1 then return end
		self.timer = 0

		self:Update()
	end,
	PLAYER_ENTERING_WORLD = function(self)
	end,
	Update = function(self)
		local _, _, home = GetNetStats()
		local r, g, b = self:ColorForLatency(home)

		self:SetText(("|cff%02x%02x%02x%d|r MS"):format(r, g, b, home))
	end,
}

SteakInfo:RegisterModule(Module)
