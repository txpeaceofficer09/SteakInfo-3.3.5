local Module = {
	name = "Money",
	events = {
		"PLAYER_ENTERING_WORLD",
		"PLAYER_MONEY",
		"VARIABLES_LOADED"
	},
	tooltip = SteakInfo.tooltip,
	GetCoinTextureString = function(self, copper)
		local gold = math.floor(copper / 10000)
		local silver = math.floor((copper % 10000) / 100)
		local remainingCopper = copper % 100

		local goldTexture   = "Interface\\MoneyFrame\\UI-GoldIcon"
		local silverTexture = "Interface\\MoneyFrame\\UI-SilverIcon"
		local copperTexture = "Interface\\MoneyFrame\\UI-CopperIcon"

		return ("%d|T%s:0|t %d|T%s:0|t %d|T%s:0|t"):format(gold, goldTexture, silver, silverTexture, remainingCopper, copperTexture)
	end,
	OnEnter = function(self)
		if UnitAffectingCombat("player") then return end

		self.tooltip:SetOwner(frame, "ANCHOR_NONE")
		self.tooltip:ClearAllPoints()
		self.tooltip:SetPoint("BOTTOMLEFT", self.frame, "TOPLEFT", 0, 4)

		self.tooltip:AddLine("Money:")
		self.tooltip:AddLine(" ")

		local Money = 0

		for character, copper in pairs(SteakInfoDB.Money) do
			self.tooltip:AddDoubleLine(character, self:GetCoinTextureString(copper or 0))
			Money = Money + (copper or 0)
		end

		self.tooltip:AddLine("-----------------------")
		self.tooltip:AddDoubleLine("Total", self:GetCoinTextureString(Money))
		self.tooltip:Show()
	end,
	OnLeave = function(self)
		self.tooltip:Hide()
		self.tooltip:ClearLines()
	end,
	OnClick = function(self)
		ToggleCharacter("TokenFrame")
	end,
	Update = function(self)
		self:SetText(self:GetCoinTextureString(GetMoney()))
		SteakInfoDB.Money[UnitName("player")] = GetMoney()
	end,
	VARIABLES_LOADED = function(self)
		SteakInfoDB.Money = SteakInfoDB.Money or {}
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:Update()
	end,
	PLAYER_MONEY = function(self)
		self:Update()
	end
}

SteakInfo:RegisterModule(Module)
