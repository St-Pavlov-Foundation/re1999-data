-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191WheelOuterItem.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191WheelOuterItem", package.seeall)

local Act191WheelOuterItem = class("Act191WheelOuterItem", LuaCompBase)

function Act191WheelOuterItem:ctor(view)
	self.view = view
end

function Act191WheelOuterItem:init(go)
	self.go = go
	self.transform = go.transform
	self.goRotate = gohelper.findChild(go, "content")
	self.blockTbl = {}

	for i = 1, 3 do
		local item = self:getUserDataTb_()

		item.go = gohelper.findChild(self.goRotate, "block" .. i)
		item.image = gohelper.findChildImage(item.go, "")
		self.blockTbl[i] = item
	end

	self.imageIcon = gohelper.findChildImage(self.goRotate, "image_Icon")
	self.btnClick = gohelper.findButtonWithAudio(go)

	self:addClickCb(self.btnClick, self._btnOnClick, self)

	self._originPosX, self._originPosY = recthelper.getAnchor(self.transform)

	CommonDragHelper.instance:registerDragObj(self.go, self._dragBegin, self._onDrag, self._dragEnd, self._checkDrag, self, nil, true)

	self.anim = gohelper.findComponentAnim(self.go)
end

function Act191WheelOuterItem:onDestroy()
	ZProj.TweenHelper.KillByObj(self.transform)
	CommonDragHelper.instance:setGlobalEnabled(true)
	CommonDragHelper.instance:unregisterDragObj(self.go)
	TaskDispatcher.cancelTask(self.playBless, self)
end

function Act191WheelOuterItem:_btnOnClick()
	if self._dragging then
		return
	end

	local param = {
		openType = Act191WheelTipView.OpenType.Wheel,
		partsMo = self.data.parts,
		position = self.data.position
	}

	ViewMgr.instance:openView(ViewName.Act191WheelTipView, param)
end

function Act191WheelOuterItem:setData(data)
	self:_resetToOriginPos(true)

	self.data = data
	self.config = data.parts.config

	local offset = -90 + Activity191Enum.SectorAngle / 2 * self.config.cost
	local angle = (data.position - 1) * Activity191Enum.SectorAngle + offset

	transformhelper.setLocalRotation(self.transform, 0, 0, angle)

	self._originRotation = angle

	local config = data.parts.config

	if config then
		local cost = config.cost

		for k, v in ipairs(self.blockTbl) do
			if k == cost then
				local resName = string.format("act174_wheel_outer%d_%d", config.cost, config.color)

				UISpriteSetMgr.instance:setAct1742Sprite(v.image, resName)
			end

			gohelper.setActive(v.go, k == cost)
		end

		if string.nilorempty(config.res) then
			gohelper.setActive(self.imageIcon, false)
		else
			Activity191Helper.setWheelPartRes(self.imageIcon, config)
			gohelper.setActive(self.imageIcon, true)
		end
	end
end

function Act191WheelOuterItem:_calcCenterOffset()
	local parentTr = self.transform.parent
	local rootLocal = parentTr:InverseTransformPoint(self.transform.position)
	local sumX, sumY, cnt = 0, 0, 0

	for _, v in ipairs(self.blockTbl) do
		if v.go.activeSelf then
			local tr = v.go.transform
			local w = recthelper.getWidth(tr)
			local h = recthelper.getHeight(tr)
			local pv = tr.pivot
			local centerWorld = tr:TransformPoint((0.5 - pv.x) * w, (0.5 - pv.y) * h, 0)
			local centerLocal = parentTr:InverseTransformPoint(centerWorld)

			sumX = sumX + centerLocal.x
			sumY = sumY + centerLocal.y
			cnt = cnt + 1
		end
	end

	if cnt == 0 then
		return nil
	end

	return sumX / cnt - rootLocal.x, sumY / cnt - rootLocal.y
end

function Act191WheelOuterItem:_checkDrag()
	return not self.config or self.config.disassemble == 1
end

function Act191WheelOuterItem:_dragBegin(_, pointerEventData)
	self._dragging = true

	self.view:setDragStatus(true, self.config.type)
	gohelper.setAsLastSibling(self.go)

	local offsetX, offsetY = self:_calcCenterOffset()

	if offsetX then
		local target = recthelper.screenPosToAnchorPos(pointerEventData.position, self.transform.parent)

		ZProj.TweenHelper.DOAnchorPos(self.transform, target.x - offsetX, target.y - offsetY, 0.2)
	end
end

function Act191WheelOuterItem:_onDrag(_, pointerEventData)
	if not self.view then
		return
	end

	local wheelLocal = recthelper.screenPosToAnchorPos(pointerEventData.position, self.view._goWheel.transform)
	local angle = math.deg(math.atan2(wheelLocal.y, wheelLocal.x)) - 90 - self._originRotation

	transformhelper.setLocalRotation(self.goRotate.transform, 0, 0, angle)

	local offsetX, offsetY = self:_calcCenterOffset()

	if offsetX then
		local target = recthelper.screenPosToAnchorPos(pointerEventData.position, self.transform.parent)

		ZProj.TweenHelper.KillByObj(self.transform)
		recthelper.setAnchor(self.transform, target.x - offsetX, target.y - offsetY)
	end

	local partType, blockIndex = self.view:getWheelAreaByScreenPos(pointerEventData.position)

	if self.config.type == partType and blockIndex then
		local indexList = Activity191Helper.buildCenterSpreadPosList(blockIndex, self.data.parts.config.cost)

		self.view:setPutArea(self.config.type, indexList)
	else
		self.view:setPutArea(self.config.type, nil)
	end
end

function Act191WheelOuterItem:_dragEnd(_, pointerEventData)
	if not self.view then
		return
	end

	transformhelper.setLocalRotation(self.goRotate.transform, 0, 0, 0)
	self.view:setPutArea(Activity191Enum.WheelPartType.Outer, nil)
	self.view:setDragStatus(false, self.config.type)

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()
	local rouletteInfo = gameInfo and gameInfo.rouletteInfo
	local roulette = rouletteInfo and rouletteInfo.roulette
	local blockType = self.data.parts.config.type
	local partType, blockIndex = self.view:getWheelAreaByScreenPos(pointerEventData.position)

	if partType then
		if partType == blockType then
			if self.data.position ~= blockIndex then
				local sets, replaceCnt = roulette:getReplaceSets(partType, self.data.position, blockIndex)

				if sets then
					if rouletteInfo:isWarehouseFull(replaceCnt - 1) then
						GameFacade.showToast(ToastEnum.Act191ReplaceWarehouseFull)
						self:_resetToOriginPos()
					else
						local actId = Activity191Model.instance:getActId()

						Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, blockType, sets)
						gohelper.setActive(self.go, false)
					end
				else
					self:_resetToOriginPos()
				end
			else
				self:_resetToOriginPos()
			end
		else
			self:_resetToOriginPos()
		end
	else
		local isWarehouseFull = rouletteInfo:isWarehouseFull()

		if isWarehouseFull then
			GameFacade.showToast(ToastEnum.Act191UnequipWarehouseFull)
			self:_resetToOriginPos()
		else
			local sets = roulette:getUnequipSets(blockType, self.data.position)
			local actId = Activity191Model.instance:getActId()

			AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_common)
			Activity191Rpc.instance:sendSet191RoulettePartsRequest(actId, blockType, sets)
			gohelper.setActive(self.go, false)
		end
	end

	self._dragging = false
end

function Act191WheelOuterItem:_resetToOriginPos(immediate)
	ZProj.TweenHelper.KillByObj(self.transform)

	if immediate then
		recthelper.setAnchor(self.transform, self._originPosX, self._originPosY)
	else
		CommonDragHelper.instance:setGlobalEnabled(false)
		ZProj.TweenHelper.DOAnchorPos(self.transform, self._originPosX, self._originPosY, 0.2, self._onResetDone, self)
	end
end

function Act191WheelOuterItem:_onResetDone()
	CommonDragHelper.instance:setGlobalEnabled(true)
end

function Act191WheelOuterItem:playAdd()
	self.anim:Play("add", 0, 0)

	if self.config.tag == "enhance" then
		TaskDispatcher.runDelay(self.playBless, self, 0.5)
	end
end

function Act191WheelOuterItem:playBless()
	self.anim:Play("bless", 0, 0)
end

return Act191WheelOuterItem
