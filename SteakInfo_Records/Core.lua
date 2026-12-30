local Module = {
	name = "Records",
	playerName = UnitName("player"),
	playerClass = select(2, UnitClass("player")),
	mode = "damage", -- "damage", "healing", "absorbs"
	bars = {},
	header = nil,
	schoolColors = {
		[1] = { r = 0.80, g = 0.80, b = 0.80 }, -- Physical
		[2] = { r = 1.00, g = 0.90, b = 0.50 }, -- Holy
		[4] = { r = 1.00, g = 0.50, b = 0.00 }, -- Fire
		[8] = { r = 0.30, g = 1.00, b = 0.30 }, -- Nature
		[16] = { r = 0.50, g = 1.00, b = 1.00 }, -- Frost
		[32] = { r = 0.70, g = 0.30, b = 0.90 }, -- Shadow
		[64] = { r = 0.60, g = 0.80, b = 1.00 }, -- Arcane
	},
	events = {
		"VARIABLES_LOADED",
		"COMBAT_LOG_EVENT_UNFILTERED"
	},
	recordsFrame = CreateFrame("Frame", nil, UIParent),
	Init = function(self)
		self.classColor = RAID_CLASS_COLORS[self.playerClass] or { r = 1, g = 1, b = 1 }

		self.recordsFrame:SetClampedToScreen(true)
		self.recordsFrame:SetBackdrop( { bgFile = SteakInfo.bgFile, edgeFile = SteakInfo.edgeFile, edgeSize = 1, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )
		self.recordsFrame:SetBackdropColor(0, 0, 0, 0.9)
		self.recordsFrame:SetBackdropBorderColor(self.classColor.r, self.classColor.g, self.classColor.b, 1)
		self.recordsFrame:SetFrameStrata("TOOLTIP")
		self.recordsFrame:Hide()

		self:UpdateModuleText()
	end,
	GetSchoolColor = function(self, school)
		return self.schoolColors[school] or { r = 0.8, g = 0.8, b = 0.8 }
	end,
	IsDomination = function(self)
		for i=1,40 do
			if UnitAura("player", i) == "Domination's Supremacy" then return true end
		end

		return false
	end,
	EnsureSpellRecord = function(self, event, spellID, spellName, spellSchool)
		--local key = ("%d:%s"):format(spellID, event)
		local key = event:match("_PERIODIC_DAMAGE$") and spellName.." (DoT)" or event:match("_PERIODIC_HEAL$") and spellName.." (HoT)" or spellName
		local record = SteakInfoDB.Records[self.playerName][key]

		if not record then
			record = {
				--spellID = spellID,
				name = key or ("Spell "..spellID),
				school = spellSchool or 1,
				damage = { normal = 0, normalTarget = "", crit = 0, critTarget = "" },
				healing = { normal = 0, normalTarget = "", crit = 0, critTarget = "" },
				absorbs = { normal = 0, normalTarget = "", crit = 0, critTarget = "" }
			}

			SteakInfoDB.Records[self.playerName][key] = record
		end

		return record
	end,
	UpdateRecord = function(self, event, spellID, spellName, spellSchool, kind, amount, critical, target)
		if not spellID or not amount or amount <= 0 then return end
		if not IsSpellKnown(spellID) then return end
		if self:IsDomination() then return end

		local record = self:EnsureSpellRecord(event, spellID, spellName, spellSchool)
		local data = record[kind]

		if not data then return end

		if critical then
			if amount > data.crit then data.critTarget = target end
			data.crit = math.max(amount, data.crit)
		else
			if amount > data.normal then data.normalTarget = target end
			data.normal = math.max(amount, data.normal)
		end

		self:UpdateModuleText()
	end,
	BuildList = function(self)
		local list = {}

		for spellID, record in pairs(SteakInfoDB.Records[self.playerName]) do
			local data = record[self.mode]

			if data and (data.normal > 0 or data.crit > 0) then
				list[#list+1] = { spellID = spellID, name = record.name, school = record.school, normal = data.normal, normalTarget = data.normalTarget, crit = data.crit, critTarget = data.critTarget }
			end
		end

		table.sort(list, function(a, b)
			if a.crit ~= b.crit then
				return a.crit > b.crit
			end

			return a.normal > b.normal
		end)

		return list
	end,
	ShowRecords = function(self)
		local abilities = self:BuildList()

		if #abilities == 0 then
			self.recordsFrame:Hide()
			return
		end

		self.temp = UIParent:CreateFontString(nil, "OVERLAY")
		self.temp:SetFont(SteakInfo.fontFile, 8, "OUTLINE")

		local maxName, maxNormal, maxNormalTarget, maxCrit, maxCritTarget = 0, 0, 0, 0, 0
		local PAD = 10

		for _, a in ipairs(abilities) do
			self.temp:SetText(a.name or "")
			maxName = math.max(maxName, self.temp:GetStringWidth())

			self.temp:SetText(a.normal > 0 and tostring(a.normal) or "-")
			maxNormal = math.max(maxNormal, self.temp:GetStringWidth())

			self.temp:SetText(a.normalTarget or "")
			maxNormalTarget = math.max(maxNormalTarget, self.temp:GetStringWidth())

			self.temp:SetText(a.crit > 0 and tostring(a.crit) or "-")
			maxCrit = math.max(maxCrit, self.temp:GetStringWidth())

			self.temp:SetText(a.critTarget or "")
			maxCritTarget = math.max(maxCritTarget, self.temp:GetStringWidth())
		end

		self.temp:SetText("Ability")
		maxName = math.max(maxName, self.temp:GetStringWidth()) + PAD

		self.temp:SetText("Normal")
		maxNormal = math.max(maxNormal, self.temp:GetStringWidth()) + PAD

		self.temp:SetText("Normal Target")
		maxNormalTarget = math.max(maxNormalTarget, self.temp:GetStringWidth()) + PAD

		self.temp:SetText("Critical")
		maxCrit = math.max(maxCrit, self.temp:GetStringWidth()) + PAD

		self.temp:SetText("Critical Target")
		maxCritTarget = math.max(maxCritTarget, self.temp:GetStringWidth()) + PAD

		for _, bar in ipairs(self.bars) do bar:Hide() end

		if not self.header then
			self.header = CreateFrame("Frame", nil, self.recordsFrame)
			self.header:SetHeight(16)
			self.header:SetPoint("TOPLEFT", self.recordsFrame, "TOPLEFT", 2, -2)
			self.header:SetPoint("TOPRIGHT", self.recordsFrame, "TOPRIGHT", -2, -2)

			self.header.name = self.header:CreateFontString(nil, "OVERLAY")
			self.header.name:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
			self.header.name:SetText("Ability")
			self.header.name:SetJustifyH("LEFT")
			self.header.name:SetWidth(maxName)
			self.header.name:SetPoint("LEFT", self.header, "LEFT", 0, 0)

			self.header.normal = self.header:CreateFontString(nil, "OVERLAY")
			self.header.normal:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
			self.header.normal:SetText("Normal")
			self.header.normal:SetJustifyH("RIGHT")
			self.header.normal:SetWidth(maxNormal)
			self.header.normal:SetPoint("LEFT", self.header.name, "RIGHT", 0, 0)

			self.header.normalTarget = self.header:CreateFontString(nil, "OVERLAY")
			self.header.normalTarget:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
			self.header.normalTarget:SetText("Normal Target")
			self.header.normalTarget:SetJustifyH("LEFT")
			self.header.normalTarget:SetWidth(maxNormalTarget)
			self.header.normalTarget:SetPoint("LEFT", self.header.normal, "RIGHT", 0, 0)

			self.header.crit = self.header:CreateFontString(nil, "OVERLAY")
			self.header.crit:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
			self.header.crit:SetText("Critical")
			self.header.crit:SetJustifyH("RIGHT")
			self.header.crit:SetWidth(maxCrit)
			self.header.crit:SetPoint("LEFT", self.header.normalTarget, "RIGHT", 0, 0)

			self.header.critTarget = self.header:CreateFontString(nil, "OVERLAY")
			self.header.critTarget:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
			self.header.critTarget:SetText("Critical Target")
			self.header.critTarget:SetJustifyH("LEFT")
			self.header.critTarget:SetWidth(maxCritTarget)
			self.header.critTarget:SetPoint("LEFT", self.header.crit, "RIGHT", 0, 0)
		else
			self.header.name:SetWidth(maxName)
			self.header.normal:SetWidth(maxNormal)
			self.header.crit:SetWidth(maxCrit)
			self.header:Show()
		end

		local maxValue = 0

		for _, a in ipairs(abilities) do
			local v = math.max(a.normal or 0, a.crit or 0)

			if v > maxValue then maxValue = v end
		end
		if maxValue <= 0 then maxValue = 1 end

		local rowIndex = 1

		for _, a in ipairs(abilities) do
			local bar = self.bars[rowIndex]

			if not bar then
				bar = CreateFrame("StatusBar", nil, self.recordsFrame)
				bar:SetMinMaxValues(0, 1)
				bar:SetHeight(16)
				bar:SetStatusBarTexture("Interface\\TARGETINGFRAME\\UI-StatusBar")
				self.bars[rowIndex] = bar

				bar.nameText = bar:CreateFontString(nil, "OVERLAY")
				bar.nameText:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
				bar.nameText:SetJustifyH("LEFT")

				bar.normalText = bar:CreateFontString(nil, "OVERLAY")
				bar.normalText:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
				bar.normalText:SetJustifyH("RIGHT")

				bar.normalTargetText = bar:CreateFontString(nil, "OVERLAY")
				bar.normalTargetText:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
				bar.normalTargetText:SetJustifyH("LEFT")

				bar.critText = bar:CreateFontString(nil, "OVERLAY")
				bar.critText:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
				bar.critText:SetJustifyH("RIGHT")

				bar.critTargetText = bar:CreateFontString(nil, "OVERLAY")
				bar.critTargetText:SetFont(SteakInfo.fontFile, 8, "OUTLINE")
				bar.critTargetText:SetJustifyH("LEFT")
			end

			bar:ClearAllPoints()

			if rowIndex == 1 then
				bar:SetPoint("TOPLEFT", self.header, "BOTTOMLEFT", 0, -1)
				bar:SetPoint("TOPRIGHT", self.header, "BOTTOMRIGHT", 0, -1)
			else
				bar:SetPoint("TOPLEFT", self.bars[rowIndex - 1], "BOTTOMLEFT", 0, -1)
				bar:SetPoint("TOPRIGHT", self.bars[rowIndex - 1], "BOTTOMRIGHT", 0, -1)
			end

			local schoolColor = self:GetSchoolColor(a.school)
			bar:SetStatusBarColor(schoolColor.r, schoolColor.g, schoolColor.b, 0.8)

			local value = math.max(a.normal or 0, a.crit or 0)
			bar:SetMinMaxValues(0, maxValue)
			bar:SetValue(value)

			bar.nameText:SetPoint("LEFT", bar, "LEFT", 0, 0)
			bar.nameText:SetWidth(maxName)
			bar.nameText:SetText(a.name or ("Spell "..a.spellID))

			bar.normalText:SetPoint("LEFT", bar.nameText, "RIGHT", 0, 0)
			bar.normalText:SetWidth(maxNormal)
			bar.normalText:SetText(a.normal > 0 and tostring(a.normal) or "-")

			bar.normalTargetText:SetPoint("LEFT", bar.normalText, "RIGHT", 0, 0)
			bar.normalTargetText:SetWidth(maxNormalTarget)
			bar.normalTargetText:SetText(a.normalTarget ~= "" and a.normalTarget or "-")

			bar.critText:SetPoint("LEFT", bar.normalTargetText, "RIGHT", 0, 0)
			bar.critText:SetWidth(maxCrit)
			bar.critText:SetText(a.crit > 0 and tostring(a.crit) or "-")

			bar.critTargetText:SetPoint("LEFT", bar.critText, "RIGHT", 0, 0)
			bar.critTargetText:SetWidth(maxCritTarget)
			bar.critTargetText:SetText(a.critTarget ~= "" and a.critTarget or "-")

			bar:Show()
			rowIndex = rowIndex + 1
		end

		local totalRows = rowIndex - 1
		local totalWidth = maxName + maxNormal + maxNormalTarget + maxCrit + maxCritTarget + 4
		local totalHeight = 16 + 2 + totalRows * 17 + 4

		self.recordsFrame:SetSize(totalWidth, totalHeight)
		self.recordsFrame:ClearAllPoints()
		self.recordsFrame:SetPoint("BOTTOM", self.frame, "TOP", 0, 4)
		self.recordsFrame:Show()
	end,
	GetTopAbilityForMode = function(self)
		local abilities = self:BuildList()
		return abilities[1]
	end,
	UpdateModuleText = function(self)
		local top = self:GetTopAbilityForMode()
		local label = (self.mode == "damage" and "Damage") or (self.mode == "healing" and "Healing") or "Absorbs"

		if top then
			local best = math.max(top.normal or 0, top.crit or 0)

			self:SetText(string.format("%s: %s (%s)", label, top.name, best))
		else
			self:SetText(label..": -")
		end
	end,
	OnEnter = function(self)
		if UnitAffectingCombat("player") then return end

		self:ShowRecords()
	end,
	OnLeave = function(self)
		self.recordsFrame:Hide()
	end,
	OnClick = function(self, button)
		if button == "LeftButton" then
			if self.mode == "damage" then
				self.mode = "healing"
			elseif self.mode == "healing" then
				self.mode = "absorbs"
			else
				self.mode = "damage"
			end

			self:UpdateModuleText()

			if self.recordsFrame:IsShown() then
				self:ShowRecords()
			end
		end
	end,
	VARIABLES_LOADED = function(self)
		SteakInfoDB = SteakInfoDB or {}
		SteakInfoDB.Records = SteakInfoDB.Records or {}
		SteakInfoDB.Records[self.playerName] = SteakInfoDB.Records[self.playerName] or {}
	end,
	COMBAT_LOG_EVENT_UNFILTERED = function(self, timestamp, event, sourceGUID, sourceName, sourceFlags, destGUID, destName, destFlags, ...)
		if sourceGUID ~= UnitGUID("player") then return end

		if event == "SPELL_DAMAGE" or event == "SPELL_PERIODIC_DAMAGE" then
			local spellID, spellName, spellSchool, amount, _, _, _, _, _, critical = ...

			if event:match("periodic") then spellName = spellName.." (DoT)" end

			self:UpdateRecord(event, spellID, spellName, spellSchool, "damage", amount, critical, destName)
		elseif event == "SPELL_HEAL" or event == "SPELL_PERIODIC_HEAL" then
			local spellID, spellName, spellSchool, amount, _, _, critical = ...

			if event:match("periodic") then spellName = spellName.." (HoT)" end

			self:UpdateRecord(event, spellID, spellName, spellSchool, "healing", amount, critical, destName)
		elseif event == "SPELL_ABSORBED" then
			local spellID, spellName, spellSchool, amount = ...

			if type(spellID) == "number" and type(amount) == "number" then
				self:UpdateRecord(event, spellID, spellName, spellSchool, "absorbs", amount, false, destName)
			end
		end
	end,
}

SteakInfo:RegisterModule(Module)
