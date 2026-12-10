-- chunkname: @modules/logic/versionactivity4_2/ngqz/view/comp/NgqzCharacterItem.lua

module("modules.logic.versionactivity4_2.ngqz.view.comp.NgqzCharacterItem", package.seeall)

local NgqzCharacterItem = class("NgqzCharacterItem", ListScrollCellExtend)

function NgqzCharacterItem:onInitView()
	self._imageCharacterBody = gohelper.findChildImage(self.viewGO, "#image_CharacterBody")
	self._goCharacterEffect = gohelper.findChild(self.viewGO, "#go_CharacterEffect")
	self._goBornEffect = gohelper.findChild(self.viewGO, "#go_CharacterEffect/born")
	self._goTrail = gohelper.findChild(self.viewGO, "#go_Trail")
	self._transform = self.viewGO.transform

	gohelper.setActive(self._goTrail, false)

	if self._editableInitView then
		self:_editableInitView()
	end
end

function NgqzCharacterItem:addEvents()
	self:addEventCb(NgqzController.instance, NgqzEvent.OnCharacterPixelPos, self.setPixelPos, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnCharacterMoveState, self._onCharacterMoveState, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnCellDragged, self._onCellDragged, self)
	self:addEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self._onGameReset, self)
end

function NgqzCharacterItem:removeEvents()
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnCharacterPixelPos, self.setPixelPos, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnCharacterMoveState, self._onCharacterMoveState, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnCellDragged, self._onCellDragged, self)
	self:removeEventCb(NgqzController.instance, NgqzEvent.OnGameReset, self._onGameReset, self)
end

function NgqzCharacterItem:setUnitData(gameMo, characterData)
	if not characterData then
		return
	end

	self._gameMo = gameMo
	self._characterData = characterData

	self:_refreshIcon()
	self:_refreshScale()
	self:_updatePosition()
	self:_playBornEffectOnce()
end

function NgqzCharacterItem:_playBornEffectOnce()
	if self._hasPlayedBorn then
		return
	end

	self._hasPlayedBorn = true

	self:_playBornEffect()
end

function NgqzCharacterItem:_onGameReset()
	self:_refreshFaceDir()
	self:_playBornEffect()
end

function NgqzCharacterItem:_playBornEffect()
	TaskDispatcher.cancelTask(self._hideBornEffect, self)
	gohelper.setActive(self._goBornEffect, false)
	gohelper.setActive(self._goBornEffect, true)
	TaskDispatcher.runDelay(self._hideBornEffect, self, NgqzEnum.CharacterBornDuration)
end

function NgqzCharacterItem:_hideBornEffect()
	gohelper.setActive(self._goBornEffect, false)
end

function NgqzCharacterItem:_refreshIcon()
	local resName = NgqzConfig.instance:getElementResName(self._characterData.unitId)

	UISpriteSetMgr.instance:setV4a2NgqzSprite(self._imageCharacterBody, resName)
end

function NgqzCharacterItem:_refreshScale()
	local scaleX, scaleY = NgqzHelper.getUnitScale(self._gameMo.boardSize)

	transformhelper.setLocalScale(self._transform, scaleX, scaleY, 1)
	self:_refreshFaceDir()
end

function NgqzCharacterItem:_refreshFaceDir()
	local scaleX, scaleY, scaleZ = transformhelper.getLocalScale(self._imageCharacterBody.transform)
	local absScaleX = math.abs(scaleX)
	local targetX = absScaleX

	if self._gameMo and self._gameMo.faceDirection == NgqzEnum.Direction.Left then
		targetX = -absScaleX
	end

	if targetX == scaleX then
		return
	end

	transformhelper.setLocalScale(self._imageCharacterBody.transform, targetX, scaleY, scaleZ)
end

function NgqzCharacterItem:refreshPosition()
	if not self._characterData or not self._characterData.pos then
		return
	end

	self:_updatePosition()
end

function NgqzCharacterItem:_onCellDragged(largeX, largeY, offsetX, offsetY)
	if not self._characterData or not self._characterData.pos then
		return
	end

	local charX, charY = NgqzHelper.getLargeCellCoord(self._characterData.pos.x, self._characterData.pos.y)

	if charX ~= largeX or charY ~= largeY then
		return
	end

	self:_updatePosition(offsetX, offsetY)
end

function NgqzCharacterItem:_updatePosition(offsetX, offsetY)
	if not self._characterData or not self._characterData.pos or not self._gameMo then
		return
	end

	local pos = self._characterData.pos
	local x, y = NgqzHelper.smallCellToPixelPos(pos.x, pos.y, self._gameMo.boardSize)

	self:setPixelPos(x + (offsetX or 0), y + (offsetY or 0))
end

function NgqzCharacterItem:_onCharacterMoveState(isMoving)
	gohelper.setActive(self._goTrail, isMoving)
end

function NgqzCharacterItem:setPixelPos(pixelX, pixelY)
	recthelper.setAnchor(self._transform, pixelX, pixelY)
	self:_refreshFaceDir()
end

function NgqzCharacterItem:_editableInitView()
	return
end

function NgqzCharacterItem:onDestroyView()
	TaskDispatcher.cancelTask(self._hideBornEffect, self)
end

return NgqzCharacterItem
