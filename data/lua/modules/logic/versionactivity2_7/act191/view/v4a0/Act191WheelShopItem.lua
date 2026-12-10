-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelShopItem.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelShopItem", package.seeall)

local Act191WheelShopItem = class("Act191WheelShopItem", LuaCompBase)

function Act191WheelShopItem:ctor(view)
	self.view = view
end

function Act191WheelShopItem:init(go)
	self.go = go
	self.transform = go.transform
	self.goProp = gohelper.findChild(go, "go_Prop")
	self.propItem = MonoHelper.addNoUpdateLuaComOnceToGo(self.goProp, Act191WheelPropItem)
	self.btnClick = gohelper.findChildButtonWithAudio(go, "btn_Click")
	self.goSoldOut = gohelper.findChild(go, "go_SoldOut")

	self:addClickCb(self.btnClick, self._btnOnClick, self)

	self._originPosX, self._originPosY = recthelper.getAnchor(self.go.transform)

	CommonDragHelper.instance:registerDragObj(self.go, self._dragBegin, self._onDrag, self._dragEnd, self._checkDrag, self)

	self.goBg = gohelper.findChild(go, "go_Prop/bg")
	self.goCost = gohelper.findChild(go, "go_Prop/Cost")
end

function Act191WheelShopItem:onDestroy()
	CommonDragHelper.instance:unregisterDragObj(self.go)
end

function Act191WheelShopItem:_btnOnClick()
	local param = {
		openType = Act191WheelTipView.OpenType.Shop,
		partsMo = self.data.parts
	}

	ViewMgr.instance:openView(ViewName.Act191WheelTipView, param)
end

function Act191WheelShopItem:setData(data)
	self.data = data
	self.itemType = data.parts.config.type

	self.propItem:setData(data.parts, true)
	gohelper.setActive(self.btnClick, data.status == 0)
	gohelper.setActive(self.goSoldOut, data.status == 1)
end

function Act191WheelShopItem:_checkDrag()
	return self.data and self.data.status == 1
end

function Act191WheelShopItem:_dragBegin()
	gohelper.setActive(self.goBg, false)
	gohelper.setActive(self.goCost, false)
	gohelper.setAsLastSibling(self.view._goShop)
	gohelper.setAsLastSibling(self.go)
	self.view:setPreLightVisible(self.itemType, true)
	self.view:setCoinPreview(true, self.propItem.buyCost)
end

function Act191WheelShopItem:_onDrag(_, pointerEventData)
	if not self.view then
		return
	end

	if self.itemType == Activity191Enum.WheelPartType.Ball then
		return
	end

	local wheelLocal = recthelper.screenPosToAnchorPos(pointerEventData.position, self.view._goWheel.transform)
	local angle = math.deg(math.atan2(wheelLocal.y, wheelLocal.x)) - 90

	transformhelper.setLocalRotation(self.transform, 0, 0, angle)

	local partType, blockIndex = self.view:getWheelAreaByScreenPos(pointerEventData.position)

	if self.itemType == partType and blockIndex then
		local indexList = Activity191Helper.buildCenterSpreadPosList(blockIndex, self.data.parts.config.cost)

		self.view:setPutArea(self.itemType, indexList)
	else
		self.view:setPutArea(self.itemType, nil)
	end
end

function Act191WheelShopItem:_dragEnd(_, pointerEventData)
	gohelper.setActive(self.goBg, true)
	gohelper.setActive(self.goCost, true)
	transformhelper.setLocalRotation(self.transform, 0, 0, 0)

	if not self.view then
		return
	end

	self.view:setPreLightVisible(self.itemType, false)
	self.view:setCoinPreview(false)
	self.view:setPutArea(self.itemType, nil)

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()
	local rouletteInfo = gameInfo and gameInfo.rouletteInfo
	local roulette = rouletteInfo and rouletteInfo.roulette
	local partType, blockIndex = self.view:getWheelAreaByScreenPos(pointerEventData.position)

	if partType then
		local buyCost = self.propItem.buyCost or self.data.parts.config.price

		if buyCost > gameInfo.coin then
			GameFacade.showToast(ToastEnum.Act174CoinNotEnough)
		else
			local goodsType = self.data.parts.config.type

			if goodsType == Activity191Enum.WheelPartType.Ball then
				local sets = roulette:getBallEquipSets(self.data.parts)

				if sets then
					if roulette:isLockBall(self.data.parts) and roulette.region.beginPos == 0 then
						self.view:beginLockRegionSelect(sets)
					else
						local actId = Activity191Model.instance:getActId()

						AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
						Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, goodsType, sets)
					end
				end
			elseif goodsType == partType then
				local sets, count = roulette:getEquipSets(goodsType, blockIndex, self.data.parts)

				if sets then
					if rouletteInfo:isWarehouseFull(count - 1) then
						GameFacade.showToast(ToastEnum.Act191WarehouseFull)
					else
						local actId = Activity191Model.instance:getActId()

						AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
						Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, goodsType, sets)
					end
				end
			end
		end
	elseif self.view:isScreenPosInWarehouse(pointerEventData.position) then
		local buyCost = self.propItem.buyCost or self.data.parts.config.price

		if buyCost > gameInfo.coin then
			GameFacade.showToast(ToastEnum.Act174CoinNotEnough)
		elseif rouletteInfo:isWarehouseFull() then
			GameFacade.showToast(ToastEnum.Act191WarehouseFull)
		else
			local actId = Activity191Model.instance:getActId()

			AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_common)
			Activity191Rpc.instance:sendBuy191RoulettePartsRequest(actId, self.data.parts.uid)
		end
	end

	self:_resetToOriginPos(true)
end

function Act191WheelShopItem:_resetToOriginPos(immediate)
	ZProj.TweenHelper.KillByObj(self.transform)

	if immediate then
		recthelper.setAnchor(self.transform, self._originPosX, self._originPosY)
	else
		CommonDragHelper.instance:setGlobalEnabled(false)
		ZProj.TweenHelper.DOAnchorPos(self.transform, self._originPosX, self._originPosY, 0.2, self._onResetDone, self)
	end
end

function Act191WheelShopItem:_onResetDone()
	CommonDragHelper.instance:setGlobalEnabled(true)
end

return Act191WheelShopItem
