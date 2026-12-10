-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelWarehouseItem.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelWarehouseItem", package.seeall)

local Act191WheelWarehouseItem = class("Act191WheelWarehouseItem", LuaCompBase)

function Act191WheelWarehouseItem:ctor(view)
	self.view = view
end

function Act191WheelWarehouseItem:init(go)
	self.go = go
	self.transform = go.transform
	self.goProp = gohelper.findChild(go, "go_Prop")
	self.propItem = MonoHelper.addNoUpdateLuaComOnceToGo(self.goProp, Act191WheelPropItem)
	self.btnClick = gohelper.findChildButton(go, "btn_Click")

	self:addClickCb(self.btnClick, self._btnOnClick, self)

	self.btnSell = gohelper.findChildButton(go, "btn_Sell")

	self:addClickCb(self.btnSell, self._btnOnSell, self)

	self._originPosX, self._originPosY = recthelper.getAnchor(self.transform)

	CommonDragHelper.instance:registerDragObj(self.go, self._dragBegin, self._onDrag, self._dragEnd, self._checkDrag, self, nil, true)

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()

	self.rouletteInfo = gameInfo and gameInfo.rouletteInfo
	self.roulette = self.rouletteInfo and self.rouletteInfo.roulette
	self.maskGraphics = go:GetComponentsInChildren(typeof(UnityEngine.UI.MaskableGraphic), true)
	self.goBg = gohelper.findChild(go, "go_Prop/bg")
	self.goCost = gohelper.findChild(go, "go_Prop/Cost")
end

function Act191WheelWarehouseItem:onDestroy()
	CommonDragHelper.instance:unregisterDragObj(self.go)
end

function Act191WheelWarehouseItem:_btnOnClick()
	if self.sortIndex then
		return
	end

	local param = {
		openType = Act191WheelTipView.OpenType.Warehouse,
		partsMo = self.data
	}

	ViewMgr.instance:openView(ViewName.Act191WheelTipView, param)
end

function Act191WheelWarehouseItem:_btnOnSell()
	if self.data.config.price == 0 then
		return
	end

	GameFacade.showOptionMessageBox(MessageBoxIdDefine.Act191WheelPartsSellConfirm, MsgBoxEnum.BoxType.Yes_No, MsgBoxEnum.optionType.Daily, self._yesCallback, nil, nil, self)
end

function Act191WheelWarehouseItem:_yesCallback()
	local actId = Activity191Model.instance:getActId()

	AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_sale)
	Activity191Rpc.instance:sendSell191RoulettePartsRequest(actId, self.data.uid)
end

function Act191WheelWarehouseItem:setData(data)
	self.data = data
	self.itemType = data.config.type

	self.propItem:setData(data)
	gohelper.setActive(self.btnSell, self.data.config.price ~= 0)
end

function Act191WheelWarehouseItem:_checkDrag()
	return not self.data or not self.data.config
end

function Act191WheelWarehouseItem:_dragBegin()
	gohelper.setActive(self.goBg, false)
	gohelper.setActive(self.goCost, false)
	gohelper.setActive(self.btnSell, false)

	self.sortIndex = gohelper.getSibling(self.go)

	local parentTr = self.transform.parent
	local parentPivot = parentTr.pivot

	self.transform.anchorMin = parentPivot
	self.transform.anchorMax = parentPivot

	CommonDragHelper.instance:refreshParent(self.go)

	self._originPosX, self._originPosY = recthelper.getAnchor(self.transform)

	self:setMaskable(false)

	self.view.layoutWarehouse.enabled = false

	gohelper.setAsLastSibling(self.view._goWarehouse)
	gohelper.setAsLastSibling(self.go)

	self._preLightType = self.data.config.type

	self.view:setPreLightVisible(self._preLightType, true)
end

function Act191WheelWarehouseItem:_onDrag(_, pointerEventData)
	local pos = recthelper.screenPosToAnchorPos(pointerEventData.position, self.transform.parent)

	recthelper.setAnchor(self.transform, pos.x, pos.y)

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
		local indexList = Activity191Helper.buildCenterSpreadPosList(blockIndex, self.data.config.cost)

		self.view:setPutArea(self.itemType, indexList)
	else
		self.view:setPutArea(self.itemType, nil)
	end
end

function Act191WheelWarehouseItem:_dragEnd(_, pointerEventData)
	gohelper.setActive(self.goBg, true)
	gohelper.setActive(self.goCost, true)
	gohelper.setActive(self.btnSell, self.data.config.price ~= 0)
	transformhelper.setLocalRotation(self.transform, 0, 0, 0)

	if not self.view then
		return
	end

	self.view:setPreLightVisible(self._preLightType, false)
	self.view:setPutArea(self._preLightType, nil)

	self._preLightType = nil

	local partType, blockIndex = self.view:getWheelAreaByScreenPos(pointerEventData.position)

	if partType then
		local type = self.data.config.type

		if type == Activity191Enum.WheelPartType.Ball then
			local sets = self.roulette:getBallEquipSets(self.data)

			if sets then
				if self.roulette:isLockBall(self.data) and self.roulette.region.beginPos == 0 then
					self.view:beginLockRegionSelect(sets)
				else
					local actId = Activity191Model.instance:getActId()

					AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
					Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, type, sets)
				end
			end
		elseif type == partType then
			local sets, count = self.roulette:getEquipSets(type, blockIndex, self.data)

			if sets then
				local isWarehouseFull = self.rouletteInfo:isWarehouseFull(count - 2)

				if isWarehouseFull then
					GameFacade.showToast(ToastEnum.Act191EquipWarehouseFull)
				else
					local actId = Activity191Model.instance:getActId()

					AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
					Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, type, sets)
				end
			end
		end
	end

	self:_resetToOriginPos()
	gohelper.setSibling(self.go, self.sortIndex)

	self.sortIndex = nil

	self:setMaskable(true)

	self.view.layoutWarehouse.enabled = true
end

function Act191WheelWarehouseItem:_resetToOriginPos()
	ZProj.TweenHelper.KillByObj(self.transform)
	recthelper.setAnchor(self.transform, self._originPosX, self._originPosY)
end

function Act191WheelWarehouseItem:setMaskable(maskable)
	for i = 0, self.maskGraphics.Length - 1 do
		self.maskGraphics[i].maskable = maskable
	end
end

return Act191WheelWarehouseItem
