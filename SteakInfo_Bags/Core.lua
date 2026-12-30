local Module = {
	name = "Bags",
	tooltip = SteakInfo.tooltip,
	events = {
		"PLAYER_ENTERING_WORLD",
		"BAG_UPDATE",
		"BAG_UPDATE_DELAYED"
	},
	currencyLines = {},
	Init = function(self)
		self.playerClass = select(2, UnitClass("player"))
		self.classColor = RAID_CLASS_COLORS[self.playerClass]
		self.faction = UnitFactionGroup("player")

		self.currencyFrame = CreateFrame("Frame", nil, UIParent)
		self.currencyFrame:SetBackdrop( { bgFile = SteakInfo.bgFile, edgeFile = SteakInfo.edgeFile, edgeSize = 1, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )
		self.currencyFrame:SetBackdropColor(0, 0, 0, 0.9)
		self.currencyFrame:SetBackdropBorderColor(self.classColor.r, self.classColor.g, self.classColor.b, 1)
		self.currencyFrame:SetClampedToScreen(true)
		self.currencyFrame:SetFrameStrata("TOOLTIP")
		self.currencyFrame:Hide()
	end,
	FormatNumber = function(self, n)
		if not n then return "0" end

		local left, num, right = n:match('^[^%d]*%d)(%d*)(.-)$')

		return left .. (num:reverse():gsub('(%d%d%d)', '%1,'):reverse()) .. right
	end,
	BuildList = function(self)
		local list = {}
		local size = GetCurrencyListSize()

		if size == 0 then return list end

		local collapsed = {}

		for i=1, size do
			local name, isHeader, isExpanded = GetCurrencyListInfo(i)

			if isHeader and not isExpanded then
				collapsed[i] = true
				ExpandCurrencyList(i, 1)
			end
		end

		for i=1, GetCurrencyListSize() do
			local name, isHeader, isExpanded, isUnused, isWatched, count, _, icon = GetCurrencyListInfo(i)

			if name == "Conquest" then
				icon = ("Interface\\PVPFrame\\PVPCurrency-%s-%s"):format(name, faction)
			end

			if not isHeader and name and count then
				list[#list+1] = {
					name = name,
					count = count,
					icon = icon or "Interface\\Icons\\INV_Misc_QuestionMark",
				}
			end
		end

		for i = 1, GetCurrencyListSize() do
			if collapsed[i] then
				ExpandCurrencyList(i, 0)
			end
		end

		return list
	end,
	OnEnter = function(self)
		local list = self:BuildList()

		if #list == 0 then
			self.currencyFrame:Hide()
			return
		end

		for _, line in ipairs(self.currencyLines) do line:Hide() end

		local y = -6
		local maxName = 0
		local maxValue = 0

		for _, data in ipairs(list) do
			maxName = math.max(maxName, self:GetStringWidth(data.name, 12))
			maxValue = math.max(maxValue, self:GetStringWidth(data.count, 12))
		end

		maxName = maxName + 10
		maxValue = maxValue + 10

		local index = 1

		for _, data in ipairs(list) do
			local line = self.currencyLines[index]

			if not line then
				line = CreateFrame("Frame", nil, self.currencyFrame)

				line.icon = line:CreateTexture(nil, "ARTWORK")
				line.icon:SetSize(14, 14)
				line.icon:SetPoint("LEFT", line, "LEFT", 4, 0)

				line.name = line:CreateFontString(nil, "OVERLAY")
				line.name:SetFont(SteakInfo.fontFile, 12, "OUTLINE")
				line.name:SetJustifyH("LEFT")

				line.value = line:CreateFontString(nil, "OVERLAY")
				line.value:SetFont(SteakInfo.fontFile, 12, "OUTLINE")
				line.value:SetJustifyH("RIGHT")

				self.currencyLines[index] = line
			end

			line.icon:SetTexture(data.icon)
			line.name:SetText(data.name)
			line.value:SetText(self:FormatNumber(data.count))

			line:SetPoint("TOPLEFT", self.currencyFrame, "TOPLEFT", 4, y)
			line:SetSize(maxName + maxValue + 40, 16)

			line.name:SetPoint("LEFT", line.icon, "RIGHT", 6, 0)
			line.name:SetWidth(maxName)

			line.value:SetPoint("LEFT", line.name, "RIGHT", 10, 0)
			line.value:SetWidth(maxValue)

			line:Show()

			y = y - 18
			index = index + 1
		end

		local height = math.abs(y) + 6
		local width = maxName + maxValue + 40

		self.currencyFrame:SetSize(width, height)
		self.currencyFrame:ClearAllPoints()
		self.currencyFrame:SetPoint("BOTTOM", self.frame, "TOP", 0, 4)
		self.currencyFrame:Show()
	end,
	OnLeave = function(self)
		self.currencyFrame:Hide()
	end,
	GetStringWidth = function(self, text, size)
		local tempString = tempString or UIParent:CreateFontString(nil, "OVERLAY")
		tempString:SetFont(SteakInfo.fontFile, size or 12, "OUTLINE")

		tempString:SetText(text)

		return tempString:GetStringWidth()
	end,
	GetBagSpace = function(self)
		local free, total = 0, 0

		for bag = 0, 4 do
			local slots = GetContainerNumSlots(bag)
			if slots and slots > 0 then
				total = total + slots
				free = free + GetContainerNumFreeSlots(bag)
			end
		end

		return free, total
	end,
	FormatBagString = function(self, free, total)
		return ("|T%s:16:16:0:0|t %d / %d"):format("Interface\\Buttons\\Button-Backpack-Up", free, total)
	end,
	Update = function(self)
		local free, total = self:GetBagSpace()

		self:SetText(self:FormatBagString(free, total))
	end,
	OnClick = function(self)
		OpenAllBags()
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:Update()
	end,
	BAG_UPDATE = function(self)
		self:Update()
	end,
	BAG_UPDATE_DELAYED = function(self)
		self:Update()
	end
}

SteakInfo:RegisterModule(Module)
