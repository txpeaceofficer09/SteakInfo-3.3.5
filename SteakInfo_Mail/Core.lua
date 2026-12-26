local Module = {
	name = "Mail",
	tooltip = SteakInfo.tooltip,
	events = {
		"PLAYER_ENTERING_WORLD",
		"UPDATE_PENDING_MAIL"
	},
	Update = function(self)
		local formatStr = "|TInterface\\Minimap\\Tracking\\Mailbox:14:14|t |cff%s%s|r"

		if HasNewMail() then
			self:SetText(formatStr:format("00ff00", "New"))
		else
			self:SetText(formatStr:format("ff8000", "None"))
		end
	end,
	PLAYER_ENTERING_WORLD = function(self)
		self:Update()
	end,
	UPDATE_PENDING_MAIL = function(self)
		self:Update()
	end
}

SteakInfo:RegisterModule(Module)
