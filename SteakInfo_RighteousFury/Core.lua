local Module = {
	name = "RighteousFury",
	tooltip = SteakInfo.tooltip,
	units = {},
	events = {
		"PLAYER_ENTERING_WORLD",
		"UNIT_AURA"
	},
	GetNumUnits = function(self)
		local i = 0

		for _ in pairs(self.units) do
			i = i + 1
		end

		return i
	end,
	OnEnter = function(self)
		if UnitAffectingCombat("player") then return end

		self.tooltip:SetOwner(self.frame, "ANCHOR_NONE")
		self.tooltip:ClearAllPoints()
		self.tooltip:SetPoint("BOTTOMLEFT", self.frame, "TOPLEFT", 0, 4)

		self.tooltip:AddLine("Righteous Fury:")
		self.tooltip:AddLine(" ")

		for name, status in pairs(units) do
			if status then
				self.tooltip:AddLine(name)
			end
		end

		self.tooltip:Show()
	end,
	OnLeave = function(self)
		self.tooltip:Hide()
		self.tooltip:ClearLines()
	end,
	UnitHasRF = function(self, unit)
		if not unit then return nil end
		if not UnitExists(unit) then return nil end
		if select(2, UnitClass(unit)) ~= "PALADIN" then return nil end

		local hasRF = false

		for i=1,40 do
			local name, _, _, _, _, _, _, _, _, _, spellID = UnitBuff(unit, i)
			if not name then break end

			if spellID == 25780 then
				hasRF = true
				break
			end
		end

		return hasRF and true or nil
	end,
	ScanUnits = function(self)
		self.units[UnitName("player")] = self:UnitHasRF("player")
		local groupType = GetNumRaidMembers() > 0 and "raid" or "party"
		local groupMembers = groupType == "raid" and GetNumRaidMembers() or GetNumPartyMembers()

		for i=1,groupMembers do
			local unit = ("%s%d"):format(groupType, i)

			if unit and UnitName(unit) then
				self.units[UnitName(unit)] = self:UnitHasRF(unit)
			end
		end

		self:SetText(("Righteous Fury: %d"):format(self:GetNumUnits()))
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:ScanUnits()
	end,
	UNIT_AURA = function(self, unit)
		self:ScanUnits()
	end,
}

SteakInfo:RegisterModule(Module)
