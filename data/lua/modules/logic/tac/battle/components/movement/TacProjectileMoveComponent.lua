-- chunkname: @modules/logic/tac/battle/components/movement/TacProjectileMoveComponent.lua

module("modules.logic.tac.battle.components.movement.TacProjectileMoveComponent", package.seeall)

local TacProjectileMoveComponent = class("TacProjectileMoveComponent", TacProjectileMoveBase)

function TacProjectileMoveComponent:onSetData(spawnParams)
	TacProjectileMoveComponent.super.onSetData(self)

	self._speed = self.parent.data.config.speed

	self:_initTarget(spawnParams)
	self:_updateDirection()
end

function TacProjectileMoveComponent:tickMove(dt)
	if self._targetType == TacBattleEnum.ProjectileTargetType.Actor then
		self:_updateActorTargetPosition()
		self:_updateDirection()
	end

	local moveDistance = self._speed * dt
	local data = self.parent.data
	local x, y, z = data:getPosition()
	local deltaX = self._targetX - x
	local deltaY = self._targetY - y
	local deltaZ = self._targetZ - z

	data.arrived = deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ <= moveDistance * moveDistance

	if data.arrived then
		data:setPosition(self._targetX, self._targetY, self._targetZ)

		return
	end

	data:setPosition(x + data.directionX * moveDistance, y + data.directionY * moveDistance, z + data.directionZ * moveDistance)
end

function TacProjectileMoveComponent:tickPresentation()
	local data = self.parent.data

	return data.x, data.y, data.z, data.directionX, data.directionY, data.directionZ
end

function TacProjectileMoveComponent:onDisable()
	self._speed = nil

	TacProjectileMoveComponent.super.onDisable(self)
end

function TacProjectileMoveComponent:_updateDirection()
	local x, y, z = self.parent.data:getPosition()

	self:_setNormalizedDirection(self._targetX - x, self._targetY - y, self._targetZ - z)
end

return TacProjectileMoveComponent
