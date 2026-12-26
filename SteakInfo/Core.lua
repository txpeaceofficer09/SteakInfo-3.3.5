SteakInfoDB = SteakInfoDB or {
	order = {},
	side  = {},
}

SteakInfo = {
	frame = CreateFrame("Frame", nil, UIParent),
	tooltip = CreateFrame("GameTooltip", "SteakInfoTooltip", UIParent, "GameTooltipTemplate"),
	moduleDragging = false,
	fontFile = "Interface\\AddOns\\SteakInfo\\Audiowide-Regular.ttf",
	bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
	edgeFile = "Interface\\Buttons\\WHITE8x8",
	statusBarFile = "Interface\\TARGETINGFRAME\\UI-TargetingFrame-BarFill",
	modules = {},
	modulesByName = {},
	events = {
		"VARIABLES_LOADED"
	},
	Init = function(self)
		self.class = select(2, UnitClass("player"))
		self.borderColor = RAID_CLASS_COLORS[self.class]

		self.frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", 1, 20)
		self.frame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -1, 0)

		self.frame:SetBackdrop( { bgFile   = self.statusBarFile, edgeFile = self.edgeFile, tile = true, tileSize = 32, edgeSize = 1, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )
		self.frame:SetBackdropColor(0.2, 0.2, 0.2, 1)
		self.frame:SetBackdropBorderColor(self.borderColor.r, self.borderColor.g, self.borderColor.b, 1)

		self.tooltip:SetOwner(UIParent, "ANCHOR_NONE")

		self.tooltip:SetBackdrop( { bgFile   = self.statusBarFile, edgeFile = self.edgeFile, tile = true, tileSize = 32, edgeSize = 1, insets = { left = 0, right = 0, top = 0, bottom = 0 } } )

		for i=1,5 do
			local left = _G["SteakInfoTooltipTextLeft"..i]
			local right = _G["SteakInfoTooltipTextRight"..i]

			if left then left:SetFont(self.fontFile, 10, "OUTLINE") end
			if right then right:SetFont(self.fontFile, 10, "OUTLINE") end
		end

		self.tooltip:HookScript("OnShow", function(_)
			for i=6,70 do
				local left = _G["SteakInfoTooltipTextLeft"..i]
				local right = _G["SteakInfoTooltipTextRight"..i]

				if left then left:SetFont(self.fontFile, 10, "OUTLINE") end
				if right then right:SetFont(self.fontFile, 10, "OUTLINE") end
			end

			self.tooltip:SetBackdropColor(0, 0, 0, 0.9)
			self.tooltip:SetBackdropBorderColor(self.borderColor.r, self.borderColor.g, self.borderColor.b, 1)
		end)

		self.frame:SetScript("OnEvent", function(_, event, ...)
			if self[event] then
				self[event](self, ...)
			end

			for _, module in ipairs(self.modules) do
				if module[event] then
					module[event](module, ...)
				end
			end
		end)

		for _, event in ipairs(self.events) do
			self:RegisterEvent(event)
		end

		self.frame:SetScript("OnUpdate", function(_, elapsed)
			for _, module in ipairs(self.modules) do
				if module.OnUpdate then
					module.OnUpdate(module, elapsed)
				end
			end
		end)

		hooksecurefunc("UIParent_ManageFramePositions", function()
			local bar = MainMenuBar
			local height = self.frame:GetHeight()

			if not bar:IsShown() then return end

			bar:ClearAllPoints()
			bar:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, height + 2)
		end)
	end,
	LayoutModules = function(self)
		if self.moduleDragging then return end

		local leftAnchor = nil
		local rightAnchor = nil

		for i=#SteakInfoDB.order,1,-1 do
			local name = SteakInfoDB.order[i]
			local module = self.modulesByName[name]

			if module then
				if SteakInfoDB.side[name] == "RIGHT" then
					module.frame:ClearAllPoints()

					if not rightAnchor then
						module.frame:SetPoint("RIGHT", self.frame, "RIGHT", 0, 0)
					else
						module.frame:SetPoint("RIGHT", rightAnchor, "LEFT", 0, 0)
					end
					rightAnchor = module.frame
				end
			end
		end

		for i=1,#SteakInfoDB.order,1 do
			local name = SteakInfoDB.order[i]
			local module = self.modulesByName[name]

			if module then
				if SteakInfoDB.side[name] == "LEFT" then
					module.frame:ClearAllPoints()

					if not leftAnchor then
						module.frame:SetPoint("LEFT", self.frame, "LEFT", 0, 0)
					else
						module.frame:SetPoint("LEFT", leftAnchor, "RIGHT", 0, 0)
					end
					leftAnchor = module.frame
				end
			end
		end
	end,
	SetText = function(self, text)
		self.frame.text:SetJustifyH(SteakInfoDB.side[self.name] or "CENTER")
		self.frame.text:SetText(text or "")
		self.frame:SetWidth(math.max(self.frame:GetWidth(), self.frame.text:GetStringWidth() + 30))
		SteakInfo:LayoutModules()
	end,
	Reorder = function(self, name, target)
		for i, v in ipairs(SteakInfoDB.order) do
			if v == name then
				table.remove(SteakInfoDB.order, i)
				break
			end
		end

		for i, v in ipairs(SteakInfoDB.order) do
			if v == target then
				table.insert(SteakInfoDB.order, i)
				break
			end
		end

		table.insert(SteakInfoDB.order, name)
		self:LayoutModules()
	end,
	DropModule = function(self, module)
		local droppedX = module.frame:GetCenter()
		local frameLeft = module.frame:GetLeft()
		local frameRight = module.frame:GetRight()
		local frameCenter = (frameLeft + frameRight) / 2

		if droppedX < frameCenter then
			SteakInfoDB.side[module.name] = "LEFT"
		else
			SteakInfoDB.side[module.name] = "RIGHT"
		end

		local closest, closestDist = nil, math.huge

		for _, other in ipairs(self.modules) do
			if other ~= module then
				local ox = other.frame:GetCenter()
				local dist = math.abs(droppedX - ox)

				if dist < closestDist then
					closest = other
					closestDist = dist
				end
			end
		end

		if closest then
			self:Reorder(module.name, closest.name)
		end

		self:LayoutModules()
	end,
	CreateFont = function(self, parent, size)
		local text = parent:CreateFontString(nil, "OVERLAY")
		text:SetFont(self.fontFile, size or 9, "OUTLINE")
		text:SetPoint("CENTER", parent, "CENTER", 0, 0)
		return text
	end,
	RegisterModule = function(self, module)
		table.insert(self.modules, module)

		module.SetText = self.SetText
		module.LayoutModules = self.LayoutModules

		if not module.frame then
			module.frame = CreateFrame("Button", nil, self.frame)
			module.frame:SetHeight(self.frame:GetHeight())
		end

		if not module.frame.text then
			module.frame.text = self:CreateFont(module.frame, 9)
		end

		module.frame:SetMovable(true)
		module.frame:EnableMouse(true)
		module.frame:RegisterForDrag("LeftButton")

		module.frame:SetScript("OnDragStart", function(frame)
			self.moduleDragging = true

			local lp, anchor, rp = module.frame:GetPoint()

			for _, module in pairs(self.modules) do
				if select(2, module.frame:GetPoint()) == frame then
					module.frame:ClearAllPoints()
					module.frame:SetPoint(lp, anchor, rp, 0, 0)
					break
				end
			end

			frame:StartMoving()
		end)

		module.frame:SetScript("OnDragStop", function(frame)
			self.moduleDragging = false
			frame:StopMovingOrSizing()
			self:DropModule(module)
		end)

		if module.OnClick then
			module.frame:SetScript("OnClick", function(_)
				module.OnClick(module)
			end)
		end

		if module.OnEnter then
			module.frame:SetScript("OnEnter", function(_)
				module.OnEnter(module)
			end)
		end

		if module.OnLeave then
			module.frame:SetScript("OnLeave", function(_)
				module.OnLeave(module)
			end)
		end

		if not SteakInfoDB.side[module.name] then
			SteakInfoDB.side[module.name] = "LEFT"
		end

		local exists = false

		for _, name in ipairs(SteakInfoDB.order) do
			if name == module.name then
				exists = true
				break
			end
		end

		if not exists then table.insert(SteakInfoDB.order, module.name) end
		self.modulesByName[module.name] = module

		if module.events then
			for _, event in ipairs(module.events) do
				self:RegisterEvent(event)
			end
		end

		if module.Init then
			module.Init(module)
		end

		self:LayoutModules()
	end,
	RegisterEvent = function(self, event)
		self.registeredEvents = self.registeredEvents or {}

		for _, ev in ipairs(self.registeredEvents) do
			if ev == event then return end
		end

		self.frame:RegisterEvent(event)
		table.insert(self.registeredEvents, event)
	end,
	VARIABLES_LOADED = function(self)
		SteakInfoDB = SteakInfoDB or {}
		SteakInfoDB[UnitName("player")] = SteakInfoDB[UnitName("player")] or {}
		SteakInfoDB.order= SteakInfoDB.order or {}
		SteakInfoDB.side = SteakInfoDB.side or {}
	end,
}

SteakInfo:Init()
