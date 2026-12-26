local Module = {
	name = "Memory",
	tooltip = SteakInfo.tooltip,
	events = {
		"PLAYER_ENTERING_WORLD"
	},
	FormatMemory = function(self, kb)
		if kb >= 1024 then
			return ("%.2f MB"):format(kb / 1024)
		else
			return ("%.2f KB"):format(kb)
		end
	end,
	OnEnter = function(self)
		if UnitAffectingCombat("player") then return end

		self.tooltip:ClearLines()
		self.tooltip:SetOwner(self.frame, "ANCHOR_TOPLEFT")

		self.tooltip:AddLine("AddOn Memory Usage:")
		self.tooltip:AddLine(" ")

		UpdateAddOnMemoryUsage()

		local list = {}

		for i=1, GetNumAddOns() do
			local name, title, notes, enabled = GetAddOnInfo(i)

			if enabled then
				local mem = GetAddOnMemoryUsage(i)

				if mem and mem > 0 then table.insert(list, { title = title or name, memory = mem }) end
			end
		end

		table.sort(list, function(a, b) return a.memory > b.memory end)

		for i, v in ipairs(list) do
			self.tooltip:AddDoubleLine(("%d. %s"):format(i, v.title), FormatMemory(v.memory))
		end

		self.tooltip:Show()
	end,
	OnEnter = function(self)

	end,
	OnLeave = function(self)
		self.tooltip:Hide()
		self.tooltip:ClearLines()
	end,
	OnUpdate = function(self, elapsed)
		self.timer = (self.timer or 0) + elapsed
		if self.timer < 5 then return end
		self.timer = 0

		UpdateAddOnMemoryUsage()

		local total = 0

		for i=1, GetNumAddOns() do
			total = total + GetAddOnMemoryUsage(i)
		end

		self:SetText("Memory: " .. self:FormatMemory(total))
	end,
	PLAYER_ENTERING_WORLD = function(self)
		UpdateAddOnMemoryUsage()

		local total = 0

		for i=1, GetNumAddOns() do
			total = total + GetAddOnMemoryUsage(i)
		end

		self:SetText("Memory: " .. self:FormatMemory(total))
	end,
}

SteakInfo:RegisterModule(Module)
