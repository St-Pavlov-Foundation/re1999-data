-- chunkname: @modules/logic/tac/battle/components/movement/TacChessMoveComponent.lua

module("modules.logic.tac.battle.components.movement.TacChessMoveComponent", package.seeall)

local TacChessMoveComponent = class("TacChessMoveComponent", TacMoveComponent)

function TacChessMoveComponent:onSetData()
	TacChessMoveComponent.super.onSetData(self)

	self.avoidanceLockTime = 0
	self.avoidanceVelocityX = 0
	self.avoidanceVelocityZ = 0
	self.avoidanceSide = 0
	self.isDirectMoving = false
	self._targetX = 0
	self._targetZ = 0
	self._acceptanceRadius = 0
	self._moveSpeedOverride = nil
	self._isMoving = false
end

function TacChessMoveComponent:onRegister()
	local eventType = TacBattleEnum.GameplayTagEventType.Added
	local eventName = TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.MovementBlocked, eventType)

	self:addEventCb(self.parent, eventName, self.stopMove, self)

	eventName = TacBattleEvent.getOnGameplayTagEvent(TacGasAssetEnum.Tag.Stun, eventType)

	self:addEventCb(self.parent, eventName, self.stopMove, self)
end

function TacChessMoveComponent:tickPrePhysics(dt)
	local actor = self.parent

	if actor.impulse:isApplyingImpulse() then
		self:stopMovementImmediately()

		return
	end

	self:_updateMoveVelocity(dt)
end

function TacChessMoveComponent:onDisable()
	self:stopMove()

	self.avoidanceLockTime = nil
	self.avoidanceVelocityX = nil
	self.avoidanceVelocityZ = nil
	self.avoidanceSide = nil
	self.isDirectMoving = nil
	self._targetX = nil
	self._targetZ = nil
	self._acceptanceRadius = nil
	self._moveSpeedOverride = nil
	self._isMoving = nil

	TacChessMoveComponent.super.onDisable(self)
end

function TacChessMoveComponent:moveTo(x, z, acceptanceRadius, speed)
	if self:isMovementBlocked() then
		return
	end

	self._targetX = x
	self._targetZ = z
	self._acceptanceRadius = acceptanceRadius or 0
	self._moveSpeedOverride = speed
	self._isMoving = true
end

function TacChessMoveComponent:stopMove()
	self._isMoving = false
	self._acceptanceRadius = 0

	self:stopMovementImmediately()
end

function TacChessMoveComponent:setDirectMovement(enabled)
	self.isDirectMoving = enabled == true
	self.avoidanceLockTime = 0
	self.avoidanceVelocityX, self.avoidanceVelocityZ = 0, 0
	self.avoidanceSide = 0
end

function TacChessMoveComponent:stopMovementImmediately()
	TacChessMoveComponent.super.stopMovementImmediately(self)

	self._moveSpeedOverride = nil
	self.isDirectMoving = false
	self.avoidanceLockTime = 0
	self.avoidanceVelocityX = 0
	self.avoidanceVelocityZ = 0
	self.avoidanceSide = 0

	local collision = self.parent.collision

	if collision.rigidbody and not self.parent.impulse:isApplyingImpulse() then
		collision:setVelocity(0, 0)
	end
end

function TacChessMoveComponent:isMoving()
	if not self._isMoving or self.parent.impulse:isApplyingImpulse() then
		return false
	end

	local velocityX, velocityZ = self.parent.collision:getVelocity()

	return velocityX * velocityX + velocityZ * velocityZ > 0.0001
end

function TacChessMoveComponent:isInRange(x, z, range)
	local data = self.parent.data
	local dx, dz = x - data.x, z - data.z

	return dx * dx + dz * dz <= range * range
end

function TacChessMoveComponent:_updateMoveVelocity(dt)
	if not self._isMoving then
		return
	end

	local data = self.parent.data
	local dx, dz = self._targetX - data.x, self._targetZ - data.z
	local distance = math.sqrt(dx * dx + dz * dz)
	local remainingDistance = distance - self._acceptanceRadius
	local stopDistance = self._acceptanceRadius > 0 and 0 or 0.05

	if remainingDistance <= stopDistance then
		self:stopMove()

		return
	end

	local moveSpeed = self._moveSpeedOverride or self.parent.attr:getValue(TacGasAssetEnum.Attribute.MoveSpeed)

	moveSpeed = math.min(moveSpeed, (remainingDistance + 0.01) / dt)

	local scale = moveSpeed / distance

	self:setVelocity(dx * scale, 0, dz * scale)
end

function TacChessMoveComponent:isMovementBlocked()
	local tag = self.parent.tag

	return tag:hasTag(TacGasAssetEnum.Tag.MovementBlocked) or tag:hasTag(TacGasAssetEnum.Tag.Stun)
end

return TacChessMoveComponent
