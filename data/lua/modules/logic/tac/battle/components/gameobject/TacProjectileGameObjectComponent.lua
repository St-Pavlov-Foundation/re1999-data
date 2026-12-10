-- chunkname: @modules/logic/tac/battle/components/gameobject/TacProjectileGameObjectComponent.lua

module("modules.logic.tac.battle.components.gameobject.TacProjectileGameObjectComponent", package.seeall)

local TacProjectileGameObjectComponent = class("TacProjectileGameObjectComponent", TacGameObjectComponent)
local VisualScaleMultiplier = 0.8

function TacProjectileGameObjectComponent:onInitData()
	self._prefab = self.world.resMgr:getProjectilePrefab(self.parent.data.projectileType)

	TacProjectileGameObjectComponent.super.onInitData(self)
end

function TacProjectileGameObjectComponent:onEnable()
	local data = self.parent.data
	local scaleY = data.config.isFlipYWhenLeft and data.directionX < 0 and -self._scaleY or self._scaleY

	transformhelper.setLocalScale(self.transform, self._scaleX, scaleY, self._scaleZ)

	local tiltAngle, _, directionAngle = self:_getRotation(data.directionX, data.directionY, data.directionZ)

	transformhelper.setLocalRotation(self.transform, tiltAngle, 0, directionAngle)

	self._presentedTiltAngle = tiltAngle
	self._presentedDirectionAngle = directionAngle

	self:setPosition(data:getPosition())
	self:tickPresentation(0)
end

function TacProjectileGameObjectComponent:tickPresentation(dt)
	self:_refreshVisible()

	if not self.parent.data.visible then
		return
	end

	local x, y, z, directionX, directionY, directionZ = self.parent.move:tickPresentation(dt)

	self:setPosition(x, y, z)
	self:_setDirection(directionX, directionY, directionZ)
end

function TacProjectileGameObjectComponent:onDisable()
	self._presentedX, self._presentedY, self._presentedZ = nil
	self._presentedTiltAngle = nil
	self._presentedDirectionAngle = nil

	TacProjectileGameObjectComponent.super.onDisable(self)
end

function TacProjectileGameObjectComponent:onRelease()
	self._prefab = nil
	self._scaleX, self._scaleY, self._scaleZ = nil

	TacProjectileGameObjectComponent.super.onRelease(self)
end

function TacProjectileGameObjectComponent:setPosition(x, y, z)
	local transform = self.transform

	if not transform then
		return
	end

	x, y, z = self:_getPosition(x, y, z)

	if self._presentedX == x and self._presentedY == y and self._presentedZ == z then
		return
	end

	transformhelper.setPos(transform, x, y, z)

	self._presentedX, self._presentedY, self._presentedZ = x, y, z
end

function TacProjectileGameObjectComponent:_getPosition(x, y, z)
	return self.world.projection:projectProjectilePosition(x, y, z)
end

function TacProjectileGameObjectComponent:_getRotation(x, y, z)
	local projection = self.world.projection

	return projection.sceneTiltAngle, 0, projection:getProjectedDirectionAngle(x, y, z)
end

function TacProjectileGameObjectComponent:_onGameObjectCreated()
	TacProjectileGameObjectComponent.super._onGameObjectCreated(self)

	local scale = self.parent.data.config.scale

	if scale then
		self._scaleX, self._scaleY, self._scaleZ = scale, scale, scale
	else
		self._scaleX, self._scaleY, self._scaleZ = transformhelper.getLocalScale(self.transform)
	end

	self._scaleX = self._scaleX * VisualScaleMultiplier
	self._scaleY = self._scaleY * VisualScaleMultiplier
	self._scaleZ = self._scaleZ * VisualScaleMultiplier

	local effectOrderContainer = self.go:GetComponent(typeof(ZProj.EffectOrderContainer))

	effectOrderContainer:SetBaseOrder(TacBattleEnum.SpriteSortingOrder.Default)
end

function TacProjectileGameObjectComponent:_setDirection(x, y, z)
	if x == 0 and y == 0 and z == 0 then
		return
	end

	local tiltAngle, _, directionAngle = self:_getRotation(x, y, z)

	if self._presentedTiltAngle == tiltAngle and self._presentedDirectionAngle == directionAngle then
		return
	end

	transformhelper.setLocalRotation(self.transform, tiltAngle, 0, directionAngle)

	self._presentedTiltAngle = tiltAngle
	self._presentedDirectionAngle = directionAngle
end

return TacProjectileGameObjectComponent
