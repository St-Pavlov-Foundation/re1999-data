-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/comp/NgqzElementItem.lua

module("modules.logic.versionactivity4_2.ngqz.view.comp.NgqzElementItem", package.seeall)

local NgqzElementItem = class("NgqzElementItem", ListScrollCellExtend)

function NgqzElementItem:onInitView()
	self._transform = self.viewGO.transform
	self._imageElementIcon = gohelper.findChildImage(self.viewGO, "#image_ElementIcon")
	self._goHitEffect = gohelper.findChild(self.viewGO, "#go_ElementEffect/hit")
	self._goLeaveEffect = gohelper.findChild(self.viewGO, "#go_ElementEffect/leave")
	self._goGetEffect = gohelper.findChild(self.viewGO, "#go_ElementEffect/get")
	self._goGateEffect = gohelper.findChild(self.viewGO, "#go_ElementEffect/gate_loop")

	self:resetEffect()
end

function NgqzElementItem:addEvents()
	self:addEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self._onGameReset, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMonsterDefeated, self._onMonsterDefeated, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnKeyPicked, self._onKeyPicked, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnMechanismUnlocked, self._onMechanismUnlocked, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnPlayerReachExit, self._onPlayerReachExit, self)
end

function NgqzElementItem:removeEvents()
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self._onGameReset, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMonsterDefeated, self._onMonsterDefeated, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnKeyPicked, self._onKeyPicked, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnMechanismUnlocked, self._onMechanismUnlocked, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnPlayerReachExit, self._onPlayerReachExit, self)
end

function NgqzElementItem:setUnitData(gameMo, elementData, cellData)
	if not elementData then
		return
	end

	if self._elementData ~= elementData then
		self:resetEffect()
	end

	self._gameMo = gameMo
	self._elementData = elementData
	self._cellData = cellData

	TaskDispatcher.cancelTask(self._hideSelf, self)
	self:_updateLocalPosition()
	self:_refreshIcon()
	self:_refreshGray()
	gohelper.setActive(self._goGateEffect, self._elementData.type == NgqzEnum.ElementType.Door)
end

function NgqzElementItem:_refreshIcon()
	local resName = NgqzConfig.instance:getElementResName(self._elementData.typeId)

	UISpriteSetMgr.instance:setV4a2NgqzSprite(self._imageElementIcon, resName, true)
	gohelper.setActive(self._imageElementIcon.gameObject, true)
end

function NgqzElementItem:_refreshGray()
	if not self._gameMo or not self._elementData then
		return
	end

	local isUsed = self._elementData.type == NgqzEnum.ElementType.Key and self._gameMo:isLockUnlocked(self._elementData.typeId)

	ZProj.UGUIHelper.SetGrayscale(self._imageElementIcon.gameObject, isUsed)
end

function NgqzElementItem:_updateLocalPosition()
	if not self._elementData or not self._elementData.pos then
		return
	end

	local pos = self._elementData.pos
	local offsetX, offsetY = NgqzHelper.getBlockLocalPixelOffset(pos.x, pos.y, NgqzEnum.UnitBaseBoardSize)

	recthelper.setAnchor(self._transform, offsetX, offsetY)
end

function NgqzElementItem:_onGameReset()
	self:resetEffect()
end

function NgqzElementItem:_onMonsterDefeated(smallX, smallY)
	if not self:_isAtSmallPos(smallX, smallY) then
		return
	end

	self:_playEffect(self._goHitEffect)
	gohelper.setActive(self._imageElementIcon.gameObject, false)
	AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.KillEnemy)
	TaskDispatcher.runDelay(self._hideSelf, self, NgqzEnum.MonsterHitDuration)
end

function NgqzElementItem:_onKeyPicked(smallX, smallY)
	if not self:_isAtSmallPos(smallX, smallY) then
		return
	end

	self:_playEffect(self._goGetEffect)
end

function NgqzElementItem:_onMechanismUnlocked(lockId)
	if not self._elementData or self._elementData.type ~= NgqzEnum.ElementType.Key then
		return
	end

	if self._elementData.typeId ~= lockId then
		return
	end

	self:_refreshGray()
	AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.UnlockObstacle)
end

function NgqzElementItem:_onPlayerReachExit(smallX, smallY)
	if not self:_isAtSmallPos(smallX, smallY) then
		return
	end

	self:_playEffect(self._goLeaveEffect)
	AudioMgr.instance:trigger(AudioEnum4_2.Ngqz.ArriveDoor)
end

function NgqzElementItem:_isAtSmallPos(smallX, smallY)
	if not self._elementData or not self._cellData then
		return false
	end

	local absX, absY = NgqzHelper.getAbsSmallPos(self._cellData.pos.x, self._cellData.pos.y, self._elementData.pos.x, self._elementData.pos.y)

	return absX == smallX and absY == smallY
end

function NgqzElementItem:_playEffect(effectGo)
	if not effectGo then
		return
	end

	gohelper.setActive(effectGo, false)
	gohelper.setActive(effectGo, true)
end

function NgqzElementItem:_hideSelf()
	self:resetEffect()
	gohelper.setActive(self.viewGO, false)
end

function NgqzElementItem:resetEffect()
	gohelper.setActive(self._goHitEffect, false)
	gohelper.setActive(self._goLeaveEffect, false)
	gohelper.setActive(self._goGetEffect, false)
	gohelper.setActive(self._goGateEffect, false)
end

function NgqzElementItem:onDestroyView()
	TaskDispatcher.cancelTask(self._hideSelf, self)
end

return NgqzElementItem
