-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelTipView.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelTipView", package.seeall)

local Act191WheelTipView = class("Act191WheelTipView", BaseView)

function Act191WheelTipView:onInitView()
	self._goProp = gohelper.findChild(self.viewGO, "#go_Prop")
	self._txtDesc = gohelper.findChildText(self.viewGO, "scroll_Desc/Viewport/Content/#txt_Desc")
	self._txtName = gohelper.findChildText(self.viewGO, "#txt_Name")
	self._btnBuy = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Buy")
	self._txtBuyCost = gohelper.findChildText(self.viewGO, "#btn_Buy/#txt_BuyCost")
	self._btnSell = gohelper.findChildButtonWithAudio(self.viewGO, "layout/#btn_Sell")
	self._btnEquip = gohelper.findChildButtonWithAudio(self.viewGO, "layout/#btn_Equip")
	self._btnUnequip = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_Unequip")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191WheelTipView:addEvents()
	self._btnBuy:AddClickListener(self._btnBuyOnClick, self)
	self._btnSell:AddClickListener(self._btnSellOnClick, self)
	self._btnEquip:AddClickListener(self._btnEquipOnClick, self)
	self._btnUnequip:AddClickListener(self._btnUnequipOnClick, self)
end

function Act191WheelTipView:removeEvents()
	self._btnBuy:RemoveClickListener()
	self._btnSell:RemoveClickListener()
	self._btnEquip:RemoveClickListener()
	self._btnUnequip:RemoveClickListener()
end

Act191WheelTipView.OpenType = {
	Warehouse = 2,
	Shop = 1,
	Wheel = 3
}

function Act191WheelTipView:onClickModalMask()
	self:closeThis()
end

function Act191WheelTipView:_btnBuyOnClick()
	if not self.buyCost then
		return
	end

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()

	if gameInfo.coin < self.buyCost then
		GameFacade.showToast(ToastEnum.Act174CoinNotEnough)

		return
	end

	local rouletteInfo = gameInfo and gameInfo.rouletteInfo
	local isWarehouseFull = rouletteInfo:isWarehouseFull()

	if isWarehouseFull then
		GameFacade.showToast(ToastEnum.Act191WarehouseFull)
	else
		AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_common)
		Activity191Rpc.instance:sendBuy191RoulettePartsRequest(self.actId, self.partsMo.uid)
		self:closeThis()
	end
end

function Act191WheelTipView:_btnSellOnClick()
	AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_sale)
	Activity191Rpc.instance:sendSell191RoulettePartsRequest(self.actId, self.partsMo.uid)
	self:closeThis()
end

function Act191WheelTipView:_btnEquipOnClick()
	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()
	local rouletteInfo = gameInfo and gameInfo.rouletteInfo
	local roulette = rouletteInfo and rouletteInfo.roulette

	if roulette then
		local config = self.partsMo.config

		if config.type == Activity191Enum.WheelPartType.Ball then
			local sets = roulette:getBallEquipSets(self.partsMo)

			if sets then
				if roulette:isLockBall(self.partsMo) and roulette.region.beginPos == 0 then
					self:closeThis()

					if ViewMgr.instance:isOpen(ViewName.Act191BallEquipView) then
						ViewMgr.instance:closeView(ViewName.Act191BallEquipView)
					end

					local container = ViewMgr.instance:getContainer(ViewName.Act191WheelView)
					local wheelView = container and container._views and container._views[1]

					if wheelView then
						wheelView:beginLockRegionSelect(sets)
					end
				else
					local actId = Activity191Model.instance:getActId()

					AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
					Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, config.type, sets)
					self:closeThis()
				end
			end
		else
			local hasEmpty, pos = roulette:findEmptySpan(config.type, config.cost)

			if hasEmpty then
				local sets = roulette:getEquipSets(config.type, pos, self.partsMo)

				if sets then
					AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
					Activity191Rpc.instance:sendSet191RoulettePartsRequest(self.actId, config.type, sets)
					self:closeThis()
				end
			else
				GameFacade.showToast(ToastEnum.Act191EquipNotEmpty)
			end
		end
	end
end

function Act191WheelTipView:_btnUnequipOnClick()
	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()
	local rouletteInfo = gameInfo and gameInfo.rouletteInfo
	local rolutte = rouletteInfo and rouletteInfo.roulette
	local isWarehouseFull = rouletteInfo:isWarehouseFull()

	if isWarehouseFull then
		GameFacade.showToast(ToastEnum.Act191UnequipWarehouseFull)
	else
		local type = self.partsMo.config.type
		local sets

		if type == Activity191Enum.WheelPartType.Ball then
			sets = rolutte:getBallUnequipSets(self.viewParam.position)
		else
			sets = rolutte:getUnequipSets(type, self.viewParam.position)
		end

		if sets then
			AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_common)
			Activity191Rpc.instance:sendSet191RoulettePartsRequest(self.actId, type, sets)
			self:closeThis()
		end
	end
end

function Act191WheelTipView:_editableInitView()
	self.actId = Activity191Model.instance:getActId()
	self.propItem = MonoHelper.addNoUpdateLuaComOnceToGo(self._goProp, Act191WheelPropItem)
end

function Act191WheelTipView:onOpen()
	if not self.viewParam then
		return
	end

	self.partsMo = self.viewParam.partsMo

	local price = 0
	local disassemble = 1
	local openType = self.viewParam.openType
	local isBuy = openType == Act191WheelTipView.OpenType.Shop
	local config = self.partsMo.config

	if config then
		self._txtName.text = config.name
		self._txtDesc.text = config.desc

		if isBuy then
			local count = Activity191Helper.getFreeBuyCount()

			self.buyCost = count == 0 and config.price or 0
			self._txtBuyCost.text = self.buyCost
		end

		self.propItem:setData(self.partsMo, isBuy)

		price = config.price
		disassemble = config.disassemble
	end

	gohelper.setActive(self._btnBuy, isBuy)
	gohelper.setActive(self._btnSell, openType == Act191WheelTipView.OpenType.Warehouse and price ~= 0)
	gohelper.setActive(self._btnEquip, openType == Act191WheelTipView.OpenType.Warehouse)
	gohelper.setActive(self._btnUnequip, openType == Act191WheelTipView.OpenType.Wheel and disassemble ~= 1)
end

return Act191WheelTipView
