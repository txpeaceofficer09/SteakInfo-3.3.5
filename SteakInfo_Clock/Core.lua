local Module = {
	name = "Clock",
	tooltip = SteakInfo.tooltip,
	events = {
		"PLAYER_ENTERING_WORLD",
	},
	OnEnter = function(self)
		if UnitAffectingCombat("player") then return end

		self.tooltip:SetOwner(self.frame, "ANCHOR_NONE")
		self.tooltip:ClearAllPoints()
		self.tooltip:SetPoint("BOTTOMLEFT", self.frame, "TOPLEFT", 0, 4)

		local hour, minute = GetGameTime()

		self.tooltip:AddLine("Server Time")
		self.tooltip:AddLine(("%02d:%02d"):format(hour, minute))

		self.tooltip:Show()
	end,
	OnLeave = function(self)
		self.tooltip:Hide()
		self.tooltip:ClearLines()
	end,
	OnUpdate = function(self, elapsed)
		self.timer = (self.timer or 0) + elapsed
		if self.timer < 1 then return end
		self.timer = 0

		local timestamp = date("*t", time())

		self:SetText(("[%02d:%02d:%02d]"):format(timestamp.hour, timestamp.min, timestamp.sec))
	end,
	PLAYER_ENTERING_WORLD = function(self)
		TimeManagerClockButton:HookScript("OnShow", function(self) self:Hide() end)
		TimeManagerClockButton:Hide()
	end,
}

SteakInfo:RegisterModule(Module)
