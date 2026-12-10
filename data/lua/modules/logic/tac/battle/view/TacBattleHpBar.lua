-- chunkname: @modules/logic/tac/battle/view/TacBattleHpBar.lua

module("modules.logic.tac.battle.view.TacBattleHpBar", package.seeall)

local TacBattleHpBar = class("TacBattleHpBar", LuaCompBase)
local ChessType = TacBattleAssetEnum.ChessType
local WidthMultiplierByChessType = {
	[ChessType.HeroCommander] = 1.6,
	[ChessType.MeleeBoss] = 1.6,
	[ChessType.RangedBoss] = 1.6
}

local function getShieldFill(shield, maxHp)
	return shield > 0 and maxHp > 0 and math.min(shield / maxHp, 1) or 0
end

function TacBattleHpBar:init(viewGO)
	self.viewGO = viewGO
	self.transform = viewGO.transform
	self.actor = nil
	self._battleView = nil
	self._rootOffset = nil
	self._hpCanvasTr = viewGO.transform.parent
	self._topOffsetY = 0.2
	self._scale = 1.2
	self._defaultWidth = recthelper.getWidth(self.transform)
	self._worldWidth = nil
	self._imageGreen = gohelper.findChildImage(viewGO, "hpBkg/green")
	self._imageRed = gohelper.findChildImage(viewGO, "hpBkg/red")
	self._imageHit = gohelper.findChildImage(viewGO, "hpBkg/hit")
	self._hpHitTween = TacFillAmountTween.New(self._imageHit, TacBattleEnum.HpHitTweenDuration)
	self._imageFill = nil
	self._imageShield = gohelper.findChildImage(viewGO, "shield")

	gohelper.setActive(self._imageShield.gameObject, true)

	self._imageShield.fillAmount = 0

	self:_getShieldHitTween()

	self._hpDirty = false
	self._hpAnimate = false
	self._shieldDirty = false
	self._posDirty = false
	self.dirtyIndex = nil
	self._lastHpPercent = nil
	self._lastShieldFill = 0
	self._lastWorldX = nil
	self._lastWorldY = nil
	self._lastWorldZ = nil
end

function TacBattleHpBar:_getShieldHitTween()
	if not self._shieldHitTween then
		local shieldGo = self._imageShield.gameObject
		local hitGo = gohelper.cloneInPlace(shieldGo, "shieldHit")

		gohelper.setSiblingBefore(hitGo, shieldGo)

		local image = hitGo:GetComponent(gohelper.Type_Image)

		image.color = GameUtil.parseColor(TacBattleEnum.ShieldHitColor)
		self._shieldHitTween = TacFillAmountTween.New(image, TacBattleEnum.HpHitTweenDuration)

		self._shieldHitTween:setValue(self._lastShieldFill or 0, false)
	end

	return self._shieldHitTween
end

function TacBattleHpBar:onDestroy()
	self:_clearActor()
end

function TacBattleHpBar:show(actor, battleView)
	self.actor = actor
	self._battleView = battleView
	self._lastHpPercent = nil
	self._lastShieldFill = nil
	self._lastShieldValue = nil
	self._lastShieldMaxHp = nil
	self._lastWorldX = nil
	self._lastWorldY = nil
	self._lastWorldZ = nil

	self:_cacheRootOffset()

	self._worldWidth = self._defaultWidth * actor.world.mapMgr.pixelToWorldScale

	self:_refreshColor()
	gohelper.setActive(self.viewGO, true)
	self:_bindActorEvents()
	self:refreshHp()
	self:refreshShield()
	self:refreshLayout()
end

function TacBattleHpBar:hide()
	self:_clearActor()
	gohelper.setActive(self.viewGO, false)
end

function TacBattleHpBar:_clearActor()
	self._hpHitTween:stop()

	if self._battleView then
		self._battleView:removeHpHitTween(self._hpHitTween)

		if self._shieldHitTween then
			self._shieldHitTween:stop()
			self._battleView:removeHpHitTween(self._shieldHitTween)
		end

		self._battleView:removeDirtyHpBar(self)
	end

	self:_unbindActorEvents()

	self._hpDirty = false
	self._hpAnimate = false
	self._shieldDirty = false
	self._posDirty = false
	self._lastHpPercent = nil
	self._lastShieldFill = nil
	self._lastShieldValue = nil
	self._lastShieldMaxHp = nil
	self._lastWorldX = nil
	self._lastWorldY = nil
	self._lastWorldZ = nil
	self.actor = nil
	self._battleView = nil
	self._rootOffset = nil
	self._worldWidth = nil
end

function TacBattleHpBar:_bindActorEvents()
	self:addEventCb(self.actor, TacBattleEvent.OnActorPositionChange_TacBattle, self._onPositionChange, self)
	self:addEventCb(self.actor, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Hp), self.onHpChange, self)
	self:addEventCb(self.actor, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.MaxHp), self._onMaxHpChange, self)
	self:addEventCb(self.actor, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Shield), self.onShieldChange, self)
end

function TacBattleHpBar:_unbindActorEvents()
	local actor = self.actor

	if not actor then
		return
	end

	self:removeEventCb(actor, TacBattleEvent.OnActorPositionChange_TacBattle, self._onPositionChange, self)
	self:removeEventCb(actor, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Hp), self.onHpChange, self)
	self:removeEventCb(actor, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.MaxHp), self._onMaxHpChange, self)
	self:removeEventCb(actor, TacBattleEvent.getAttributeChangeEvent(TacGasAssetEnum.Attribute.Shield), self.onShieldChange, self)
end

function TacBattleHpBar:_onPositionChange()
	self._posDirty = true

	self._battleView:markHpBarDirty(self)
end

function TacBattleHpBar:onHpChange()
	self._hpDirty = true
	self._hpAnimate = true

	self._battleView:markHpBarDirty(self)
end

function TacBattleHpBar:_onMaxHpChange()
	self._hpDirty = true
	self._shieldDirty = true

	self._battleView:markHpBarDirty(self)
end

function TacBattleHpBar:onShieldChange(_, oldShield)
	if self._lastShieldValue == nil and self._lastShieldFill ~= nil then
		self._lastShieldValue = oldShield
	end

	self._shieldDirty = true

	self._battleView:markHpBarDirty(self)
end

function TacBattleHpBar:flushDirty()
	if not self.actor then
		return
	end

	if self._hpDirty then
		local animate = self._hpAnimate

		self._hpDirty = false
		self._hpAnimate = false

		self:refreshHp(animate)
	end

	if self._shieldDirty then
		self._shieldDirty = false

		self:refreshShield()
	end

	if self._posDirty then
		self._posDirty = false

		self:updatePosition()
	end
end

function TacBattleHpBar:_refreshColor()
	local isPlayer = self.actor.data.campId == TacBattleAssetEnum.CampId.Player

	gohelper.setActive(self._imageGreen.gameObject, isPlayer)
	gohelper.setActive(self._imageRed.gameObject, not isPlayer)

	self._imageFill = isPlayer and self._imageGreen or self._imageRed

	local color = isPlayer and TacBattleEnum.HpHitColor.Player or TacBattleEnum.HpHitColor.Enemy

	self._imageHit.color = GameUtil.parseColor(color)
end

function TacBattleHpBar:refreshHp(animate)
	local hpPercent = self.actor.health:getHpPercent()

	if self._lastHpPercent == hpPercent then
		return
	end

	self._lastHpPercent = hpPercent
	self._imageFill.fillAmount = hpPercent

	self:_updateHitTween(self._hpHitTween, hpPercent, animate)
end

function TacBattleHpBar:_updateHitTween(tween, value, animate)
	tween:setValue(value, animate)

	if tween:isPlaying() then
		self._battleView:addHpHitTween(tween)
	else
		self._battleView:removeHpHitTween(tween)
	end
end

function TacBattleHpBar:refreshShield()
	local shield = self.actor.attr:getValue(TacGasAssetEnum.Attribute.Shield)
	local maxHp = self.actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp)
	local fillAmount = getShieldFill(shield, maxHp)
	local previousShield = self._lastShieldValue
	local maxHpChanged = self._lastShieldMaxHp ~= maxHp

	self._lastShieldValue = shield
	self._lastShieldMaxHp = maxHp

	local tween = self:_getShieldHitTween()

	if self._lastShieldFill == fillAmount then
		if maxHpChanged and tween:isPlaying() then
			self:_updateHitTween(tween, fillAmount, false)
		end

		return
	end

	self._lastShieldFill = fillAmount
	self._imageShield.fillAmount = fillAmount

	local lostShield = previousShield ~= nil and shield < previousShield

	if maxHpChanged and lostShield then
		tween:setValue(getShieldFill(previousShield, maxHp), false)
	end

	self:_updateHitTween(tween, fillAmount, lostShield)
end

function TacBattleHpBar:refreshLayout()
	self:_refreshSize()

	self._lastWorldX = nil

	self:updatePosition()
end

function TacBattleHpBar:_cacheRootOffset()
	local rootPosition = self.actor.gameObject.transform.position
	local topPosition = self.actor.gameObject:getSpriteTopPosition(self._topOffsetY)

	self._rootOffset = Vector3.New(topPosition.x - rootPosition.x, topPosition.y - rootPosition.y, topPosition.z - rootPosition.z)
end

function TacBattleHpBar:_refreshSize()
	local x, y, z = self:_getAnchorWorldPosition()
	local cameraRight = CameraMgr.instance:getMainCameraTrs().right
	local halfWidth = self._worldWidth * 0.5
	local leftX, leftY = recthelper.worldPosToAnchorPosXYZ(x - cameraRight.x * halfWidth, y - cameraRight.y * halfWidth, z - cameraRight.z * halfWidth, self._hpCanvasTr)
	local rightX, rightY = recthelper.worldPosToAnchorPosXYZ(x + cameraRight.x * halfWidth, y + cameraRight.y * halfWidth, z + cameraRight.z * halfWidth, self._hpCanvasTr)
	local deltaX = rightX - leftX
	local deltaY = rightY - leftY
	local scale = math.sqrt(deltaX * deltaX + deltaY * deltaY) / self._defaultWidth * self._scale
	local widthMultiplier = WidthMultiplierByChessType[self.actor.data.chessType] or 1

	transformhelper.setLocalScale(self.transform, scale * widthMultiplier, scale, 1)
end

function TacBattleHpBar:_getAnchorWorldPosition()
	local data = self.actor.data
	local offset = self._rootOffset
	local offsetX = data.flipX and -offset.x or offset.x

	return data.x + offsetX, data.y + offset.y, data.z + offset.z
end

function TacBattleHpBar:updatePosition()
	local worldX, worldY, worldZ = self:_getAnchorWorldPosition()

	if self._lastWorldX then
		local dx, dy, dz = worldX - self._lastWorldX, worldY - self._lastWorldY, worldZ - self._lastWorldZ

		if dx * dx + dy * dy + dz * dz < 1e-06 then
			return
		end
	end

	self._lastWorldX, self._lastWorldY, self._lastWorldZ = worldX, worldY, worldZ

	local x, y = recthelper.worldPosToAnchorPosXYZ(worldX, worldY, worldZ, self._hpCanvasTr)

	recthelper.setAnchor(self.transform, x, y)
end

return TacBattleHpBar
