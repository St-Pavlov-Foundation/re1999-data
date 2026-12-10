-- chunkname: @modules/logic/versionactivity4_2/aisling/view/AislingEntityItem.lua

module("modules.logic.versionactivity4_2.aisling.view.AislingEntityItem", package.seeall)

local AislingEntityItem = class("AislingEntityItem")

function AislingEntityItem:ctor(go, entityType)
	self.go = go
	self.transform = go.transform
	self.entityType = entityType
	self._iconGo = gohelper.findChild(go, AislingEnum.IconNodeName)
	self._imageIcon = gohelper.findChildImage(go, AislingEnum.IconNodeName)
	self._animator = gohelper.findChildComponent(go, "", gohelper.Type_Animator)
	self._step1Go = gohelper.findChild(go, AislingEnum.RoleStepNodeName[AislingEnum.PlayerState.Normal])
	self._step2Go = gohelper.findChild(go, AislingEnum.RoleStepNodeName[AislingEnum.PlayerState.Energized])
	self._dieGo = gohelper.findChild(go, AislingEnum.RoleDieNodeName)
	self._effectGoDict = {}

	for nodeType, nodeName in pairs(AislingEnum.RoleEffectNodeName) do
		self._effectGoDict[nodeType] = gohelper.findChild(go, nodeName)
	end

	self._effectLeftSeconds = {}
	self._switchBackGo = gohelper.findChild(go, AislingEnum.RoleSwitchBackNodeName)
	self._switchBackLeftSeconds = 0
	self._roleState = nil
	self._baseScale = 1
	self._scaleX = AislingEnum.DirectionIconScaleX[AislingEnum.DefaultFacingDirection]
	self._canvasGroup = gohelper.onceAddComponent(go, typeof(UnityEngine.CanvasGroup))
	self._ghostAnimLeftSeconds = 0
	self._ghostAnimOnFinish = nil
	self._bodyAlpha = nil
end

function AislingEntityItem:_applyScale()
	transformhelper.setLocalScale(self.transform, self._baseScale * self._scaleX, self._baseScale, self._baseScale)
end

function AislingEntityItem:getGo()
	return self.go
end

function AislingEntityItem:getTransform()
	return self.transform
end

function AislingEntityItem:getEntityType()
	return self.entityType
end

function AislingEntityItem:setPosition(x, y)
	transformhelper.setLocalPosXY(self.transform, x, y)
end

function AislingEntityItem:setScale(scale)
	self._baseScale = scale or 1

	self:_applyScale()
end

function AislingEntityItem:getPosition()
	local anchoredPosition = self.transform.anchoredPosition

	return anchoredPosition.x, anchoredPosition.y
end

function AislingEntityItem:setActive(isActive)
	gohelper.setActive(self.go, isActive)
end

function AislingEntityItem:setDirection(direction)
	local scaleX = direction and AislingEnum.DirectionIconScaleX[direction]

	if not scaleX or scaleX == self._scaleX then
		return
	end

	self._scaleX = scaleX

	self:_applyScale()
end

function AislingEntityItem:getIcon()
	return self._imageIcon
end

function AislingEntityItem:initRole()
	gohelper.setActive(self._iconGo, false)
	self:setRoleState(AislingEnum.PlayerState.Normal)
end

function AislingEntityItem:setRoleState(playerState)
	local isPower = playerState and playerState ~= AislingEnum.PlayerState.Normal
	local lastState = self._roleState

	self._roleState = playerState

	gohelper.setActive(self._step1Go, not isPower)
	gohelper.setActive(self._step2Go, isPower)
	gohelper.setActive(self._dieGo, false)
	self:_playAnim(isPower and AislingEnum.RoleAnim.Step2 or AislingEnum.RoleAnim.Step1)

	if isPower then
		self:_stopRoleSwitchBack()
	elseif lastState and lastState ~= AislingEnum.PlayerState.Normal then
		self:playRoleSwitchBack()
	end
end

function AislingEntityItem:playRoleEat()
	gohelper.setActive(self._step1Go, false)
	gohelper.setActive(self._step2Go, true)
	self:_playAnim(AislingEnum.RoleAnim.Eat)
end

function AislingEntityItem:playRoleDie()
	if not self:_isAnyStepActive() then
		gohelper.setActive(self._step1Go, true)
	end

	self:_playAnim(AislingEnum.RoleAnim.Die)
end

function AislingEntityItem:playRoleBorn()
	gohelper.setActive(self._step1Go, true)
	gohelper.setActive(self._step2Go, false)
	gohelper.setActive(self._dieGo, false)
	self:_playAnim(AislingEnum.RoleAnim.Born)
	self:_stopRoleSwitchBack()

	self._roleState = AislingEnum.PlayerState.Normal
end

function AislingEntityItem:_isAnyStepActive()
	if self._step1Go and self._step1Go.activeSelf then
		return true
	end

	if self._step2Go and self._step2Go.activeSelf then
		return true
	end

	return false
end

function AislingEntityItem:_playAnim(animName)
	if not self._animator then
		return
	end

	self._animator:Play(animName, 0, 0)
end

function AislingEntityItem:playGhostIdle()
	self:playGhostAnim(AislingEnum.GhostAnim.Idle, 0)
end

function AislingEntityItem:playGhostDie(onFinish)
	self:playGhostAnim(AislingEnum.GhostAnim.Die, AislingEnum.GhostDieDuration, onFinish)
end

function AislingEntityItem:playGhostReset(onFinish)
	self:playGhostAnim(AislingEnum.GhostAnim.Reset, AislingEnum.GhostResetDuration, onFinish)
end

function AislingEntityItem:playGhostAnim(animName, duration, onFinish)
	self:_playAnim(animName)

	self._ghostAnimLeftSeconds = duration or 0
	self._ghostAnimOnFinish = onFinish
end

function AislingEntityItem:updateGhostAnim(dt)
	if self._ghostAnimLeftSeconds <= 0 then
		return
	end

	self._ghostAnimLeftSeconds = self._ghostAnimLeftSeconds - (dt or 0)

	if self._ghostAnimLeftSeconds > 0 then
		return
	end

	self._ghostAnimLeftSeconds = 0

	local onFinish = self._ghostAnimOnFinish

	self._ghostAnimOnFinish = nil

	if onFinish then
		onFinish(self)
	end
end

function AislingEntityItem:playRoleEffect(nodeType)
	local effectGo = self._effectGoDict[nodeType]

	if not effectGo then
		return
	end

	gohelper.setActive(effectGo, false)
	gohelper.setActive(effectGo, true)

	self._effectLeftSeconds[nodeType] = AislingEnum.RoleEffectDuration
end

function AislingEntityItem:updateRoleEffect(dt)
	for nodeType, leftSeconds in pairs(self._effectLeftSeconds) do
		leftSeconds = leftSeconds - dt

		if leftSeconds <= 0 then
			self._effectLeftSeconds[nodeType] = nil

			gohelper.setActive(self._effectGoDict[nodeType], false)
		else
			self._effectLeftSeconds[nodeType] = leftSeconds
		end
	end

	if self._switchBackLeftSeconds > 0 then
		self._switchBackLeftSeconds = self._switchBackLeftSeconds - (dt or 0)

		if self._switchBackLeftSeconds <= 0 then
			self:_stopRoleSwitchBack()
		end
	end
end

function AislingEntityItem:playRoleSwitchBack()
	if not self._switchBackGo then
		return
	end

	gohelper.setActive(self._switchBackGo, false)
	gohelper.setActive(self._switchBackGo, true)

	self._switchBackLeftSeconds = AislingEnum.RoleSwitchBackDuration
end

function AislingEntityItem:_stopRoleSwitchBack()
	self._switchBackLeftSeconds = 0

	gohelper.setActive(self._switchBackGo, false)
end

function AislingEntityItem:dispose()
	self._effectGoDict = {}
	self._effectLeftSeconds = {}
	self._ghostAnimLeftSeconds = 0
	self._ghostAnimOnFinish = nil
	self._switchBackLeftSeconds = 0
end

function AislingEntityItem:setIconSprite(spriteName)
	if not self._imageIcon or string.nilorempty(spriteName) then
		return
	end

	UISpriteSetMgr.instance:setV4a2AislingSprite(self._imageIcon, spriteName)
end

function AislingEntityItem:setBodyAlpha(alpha)
	if not self._canvasGroup or not alpha or self._bodyAlpha == alpha then
		return
	end

	self._bodyAlpha = alpha
	self._canvasGroup.alpha = alpha
end

function AislingEntityItem:changePower(isPower)
	self:setBodyAlpha(isPower and AislingEnum.GhostAlpha.Frightened or AislingEnum.GhostAlpha.Normal)
end

function AislingEntityItem:changeRolePowerAlarm(isBright)
	self:setBodyAlpha(isBright and AislingEnum.RoleAlpha.Normal or AislingEnum.RoleAlpha.PowerAlarm)
end

function AislingEntityItem:changeReborn(isIdlePhase)
	local alpha = AislingEnum.GhostAlpha.Idle

	if isIdlePhase == false and self._ghostAnimLeftSeconds <= 0 then
		alpha = AislingEnum.GhostAlpha.Normal
	end

	self:setBodyAlpha(alpha)
end

return AislingEntityItem
