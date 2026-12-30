local Module = {
	name = "Durability",
	tooltip = SteakInfo.tooltip,
	slots = {
		[1]  = "Head",
		[2]  = "Neck",
		[3]  = "Shoulder",
		[5]  = "Chest",
		[6]  = "Waist",
		[7]  = "Legs",
		[8]  = "Feet",
		[9]  = "Wrist",
		[10] = "Hands",
		[16] = "Main Hand",
		[17] = "Off Hand",
		[18] = "Ranged"
	},
	events = {
		"UPDATE_INVENTORY_DURABILITY",
		"PLAYER_ENTERING_WORLD"
	},
	GetDurabilityData = function(self)
		local totalCur, totalMax = 0, 0
		local perSlot = {}

		for slotID, slotName in pairs(self.slots) do
			local cur, max = GetInventoryItemDurability(slotID)

			if cur and max then
				totalCur = totalCur + cur
				totalMax = totalMax + max

				perSlot[#perSlot+1] = {
					name = slotName,
					cur = cur,
					max = max,
					pct = (cur / max) * 100
				}
			end
		end

		local pct = totalMax > 0 and (totalCur / totalMax) * 100 or 100

		return pct, perSlot
	end,
	OnEnter = function(self)
		local pct, perSlot = self:GetDurabilityData()

		self.tooltip:SetOwner(self.frame, "ANCHOR_NONE")
		self.tooltip:ClearAllPoints()
		self.tooltip:SetPoint("BOTTOM", self.frame, "TOP", 0, 4)

		self.tooltip:ClearLines()
		self.tooltip:AddLine("Durability")

		for _, data in ipairs(perSlot) do
			local colorStr

			if data.pct > 70 then
				colorStr = "|cff00ff00%.0f%%|r"
			elseif data.pct > 40 then
				colorStr = "|cffffff00%.0f%%|r"
			else
				colorStr = "|cffff0000%.0f%%|r"
			end

			self.tooltip:AddDoubleLine(data.name, colorStr:format(data.pct))
		end

		self.tooltip:Show()
	end,
	OnLeave = function(self)
		self.tooltip:Hide()
	end,
	Update = function(self)
		local pct, perSlot = self:GetDurabilityData()
		local colorStr

		if pct > 70 then
			colorStr = "Durability: |cff00ff00%.0f%%|r"
		elseif pct > 40 then
			colorStr = "Durability: |cffffff00%.0f%%|r"
		else
			colorStr = "Durability: |cffff0000%.0f%%|r"
		end

		self:SetText(colorStr:format(pct))
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:Update()
	end,
	UPDATE_INVENTORY_DURABILITY = function(self)
		self:Update()
	end
}

SteakInfo:RegisterModule(Module)
