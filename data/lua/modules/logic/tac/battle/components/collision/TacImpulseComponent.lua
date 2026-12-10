-- chunkname: @modules/logic/tac/battle/components/collision/TacImpulseComponent.lua

module("modules.logic.tac.battle.components.collision.TacImpulseComponent", package.seeall)

local TacImpulseComponent = class("TacImpulseComponent", QComponent)

function TacImpulseComponent:onInitData()
	self.maxImpulseSpeed = 12
	self.brakingDeceleration = 120
	self.impulseStopSpeed = 0.05
end

function TacImpulseComponent:onEnable()
	self.velocityX, self.velocityZ = 0, 0
	self._pendingVelocityX, self._pendingVelocityZ = 0, 0
	self._maxSpeed = self.maxImpulseSpeed
	self._brakingDeceleration = self.brakingDeceleration
	self._endVelocityScale = 0
	self._isApplyingImpulse = false
end

function TacImpulseComponent:tickPrePhysics(dt)
	if not self._isApplyingImpulse then
		return
	end

	local velocityX = self.velocityX + self._pendingVelocityX
	local velocityZ = self.velocityZ + self._pendingVelocityZ

	self._pendingVelocityX, self._pendingVelocityZ = 0, 0

	local speed = math.sqrt(velocityX * velocityX + velocityZ * velocityZ)

	if speed <= self.impulseStopSpeed then
		self:stopImpulse()

		return
	end

	local limitedSpeed = self._maxSpeed > 0 and math.min(speed, self._maxSpeed) or speed
	local moveTime = math.min(dt, limitedSpeed / self._brakingDeceleration)
	local endSpeed = math.max(0, limitedSpeed - self._brakingDeceleration * dt)
	local averageSpeed = (limitedSpeed + endSpeed) * 0.5 * moveTime / dt
	local scale = averageSpeed / speed

	self.velocityX, self.velocityZ = velocityX * scale, velocityZ * scale
	self._endVelocityScale = endSpeed / averageSpeed

	self.parent.collision:setVelocity(self.velocityX, self.velocityZ)
end

function TacImpulseComponent:tickPostPhysics()
	if not self._isApplyingImpulse then
		return
	end

	local velocityX, velocityZ = self.parent.collision:getVelocity()

	self.velocityX = velocityX * self._endVelocityScale
	self.velocityZ = velocityZ * self._endVelocityScale

	if self.velocityX * self.velocityX + self.velocityZ * self.velocityZ <= self.impulseStopSpeed * self.impulseStopSpeed then
		self:stopImpulse()
	end
end

function TacImpulseComponent:onDisable()
	self:stopImpulse()

	self.velocityX = nil
	self.velocityZ = nil
	self._pendingVelocityX = nil
	self._pendingVelocityZ = nil
	self._maxSpeed = nil
	self._brakingDeceleration = nil
	self._endVelocityScale = nil
	self._isApplyingImpulse = nil
end

function TacImpulseComponent:onRelease()
	self.maxImpulseSpeed = nil
	self.brakingDeceleration = nil
	self.impulseStopSpeed = nil
end

function TacImpulseComponent:isApplyingImpulse()
	return self._isApplyingImpulse
end

function TacImpulseComponent:applyKnockbackFrom(caster, config)
	local target = self.parent

	if target.tag:hasTag(TacGasAssetEnum.Tag.Invincible) then
		return
	end

	local directionX, directionZ = target.data.x - caster.data.x, target.data.z - caster.data.z

	if directionX * directionX + directionZ * directionZ <= 1e-06 then
		directionX, directionZ = caster:getForwardX(), 0
	end

	local maxSpeed = config.maxSpeed
	local impulse = math.min(config.speed * caster.collision.mass, maxSpeed * target.collision.mass)
	local braking = config.brakingDeceleration

	if self._isApplyingImpulse and maxSpeed < self._maxSpeed then
		maxSpeed, braking = self._maxSpeed, self._brakingDeceleration
	end

	self:applyImpulse(directionX, directionZ, impulse, maxSpeed, braking)
end

function TacImpulseComponent:applyImpulse(directionX, directionZ, impulse, maxSpeed, brakingDeceleration)
	local lengthSqr = directionX * directionX + directionZ * directionZ

	if lengthSqr <= 1e-06 or impulse <= 0 then
		return
	end

	local scale = impulse / (self.parent.collision.mass * math.sqrt(lengthSqr))

	self._pendingVelocityX = self._pendingVelocityX + directionX * scale
	self._pendingVelocityZ = self._pendingVelocityZ + directionZ * scale
	self._maxSpeed = maxSpeed or self.maxImpulseSpeed
	self._brakingDeceleration = brakingDeceleration or self.brakingDeceleration

	if not self._isApplyingImpulse then
		self._isApplyingImpulse = true

		self.parent.tag:addTag(TacGasAssetEnum.Tag.Knockback)
	end
end

function TacImpulseComponent:stopImpulse()
	if not self._isApplyingImpulse then
		return
	end

	self.velocityX, self.velocityZ = 0, 0
	self._pendingVelocityX, self._pendingVelocityZ = 0, 0
	self._isApplyingImpulse = false

	local collision = self.parent.collision

	if collision.rigidbody then
		collision:setVelocity(0, 0)
	end

	self.parent.tag:removeTag(TacGasAssetEnum.Tag.Knockback)
end

return TacImpulseComponent
