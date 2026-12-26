local Module = {
	name = "RDF",
	tooltip = SteakInfo.tooltip,
	dropdown = CreateFrame("Frame", "SteakInfoRDFDropdown", UIParent, "UIDropDownMenuTemplate"),
	events = {
		"PLAYER_ENTERING_WORLD",
		"LFG_UPDATE",
		"LFG_QUEUE_STATUS_UPDATE",
		"LFG_ROLE_UPDATE",
		"LFG_PROPOSAL_SHOW",
		"LFG_PROPOSAL_FAILED",
		"LFG_PROPOSAL_SUCCEEDED",
		"LFG_COMPLETION_REWARD"
	},
	ShowMenu = function(self)
		local inQueue = GetLFGQueueStats()
		local inDungeon = IsInLFGDungeon()
		local mode = GetLFGMode()

		local menu = {}

		if inQueue then
			table.insert(menu, { text = "Leave Queue", func = function() LeaveLFG() end })
		end

		if mode and mode == "lfgparty" then
			if inDungeon then
				table.insert(menu, { text = "Teleport Out", func = function() LFGTeleport(true) end })
			else
				table.insert(menu, { text = "Teleport In", func = function() LFGTeleport() end })
			end
		end

		EasyMenu(menu, dropdown, "cursor", 0, 0, "MENU", 2)
	end,
	OnClick = function(self, button)
		if button == "RightButton" then
			ShowMenu(self)
		else
			if LFDParentFrame:IsShown() then
				LFDParentFrame:Hide()
			else
				LFDParentFrame:Show()
			end
		end
	end,
	OnEnter = function(self)
		if UnitAffectingCombat("player") then return end

		self.tooltip:SetOwner(self, "ANCHOR_NONE")
		self.tooltip:ClearAllPoints()
		self.tooltip:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 4)

		local inQueue, needLead, needTank, needHeal, needDPS, dungeonID, dungeonName = GetLFGQueueStats()
		local inDungeon = IsInLFGDungeon()

		if inDungeon then
			self.tooltip:AddLine("In Dungeon")
			self.tooltip:AddLine(GetRealZoneText())
		elseif inQueue then
			--local name = dungeonID and GetLFGDungeonInfo(dungeonID) or "Queued"
			local name = dungeonName or "Queued"

			self.tooltip:AddLine("Queued For:")
			self.tooltip:AddLine(name == "Queued" and "Random" or name)
			self.tooltip:AddLine(" ")
			self.tooltip:AddLine("Random Dungeon Finder")
			self.tooltip:AddDoubleLine("Tank", ("%d / 1"):format(1-needTank))
			self.tooltip:AddDoubleLine("Healer", ("%d / 1"):format(1-needHeal))
			self.tooltip:AddDoubleLine("DPS", ("%d / 3"):format(3-needDPS))
		else
			self.tooltip:AddLine("Not in RDF")
		end

		self.tooltip:Show()
	end,
	OnLeave = function(self)
		self.tooltip:Hide()
		self.tooltip:ClearLines()
	end,
	FormatTime = function(self, sec)
		if not sec or sec <= 0 then return "0:00" end

		local m = floor(sec / 60)
		local s = sec % 60

		return ("%d:%02d"):format(m, s)
	end,
	OnUpdate = function(self, elapsed)
		self.timer = (self.timer or 0) + elapsed
		if self.timer < 1 then return end
		self.timer = 0

		local inQueue, needLead, needTank, needHeal, needDPS, dungeonID, dungeonName, _, _, _, _, _, queueStart = GetLFGQueueStats()
		local inDungeon = IsInLFGDungeon()

		if inDungeon then
			self:SetText("RDF: -")
			return
		end

		if inQueue then
			local elapsed = self:FormatTime(GetTime() - queueStart)

			self:SetText(("RDF: |cff8080ff%d|r |cff00ff00%d|r |cffffff00%d|r - %s"):format(1-needTank, 1-needHeal, 3-needDPS, elapsed))

			return
		end

		self:SetText("RDF: -")
	end,
}

SteakInfo:RegisterModule(Module)
