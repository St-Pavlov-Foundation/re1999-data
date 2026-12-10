-- chunkname: @modules/logic/tac/battle/components/movement/TacProjectileParabolicMoveComponent.lua

module("modules.logic.tac.battle.components.movement.TacProjectileParabolicMoveComponent", package.seeall)

local TacProjectileParabolicMoveComponent = class("TacProjectileParabolicMoveComponent", TacProjectileMoveBase)

function TacProjectileParabolicMoveComponent:onSetData(spawnParams)
	TacProjectileParabolicMoveComponent.super.onSetData(self)

	local data = self.parent.data
	local config = data.config

	self._horizontalSpeed = config.xSpeed
	self._gravity = config.gravity
	self._elapsedTime = 0
	self._flightTime = nil
	self._initialVelocityY = 0
	self._startY = data.y
	self._previousX = data.x
	self._previousZ = data.z
	self._previousTime = 0
	self._presentationTime = 0
	self._horizontalTime = 0

	self:_initTarget(spawnParams)

	self._landingY = self._targetY

	self:_initTrajectory(config.extraHeight)
end

function TacProjectileParabolicMoveComponent:tickMove(dt)
	if not self._flightTime then
		return true
	end

	local data = self.parent.data

	self._previousX, self._previousZ = data.x, data.z
	self._previousTime = self._elapsedTime

	if self._targetUid then
		self:_updateActorTargetPosition()
	end

	self._horizontalTime = self:_getHorizontalTime(self._targetX - data.x, self._targetZ - data.z)
	self._elapsedTime = self._elapsedTime + dt

	local x, y, z, velocityX, velocityY, velocityZ = self:_sampleTrajectory(self._elapsedTime)

	self:setVelocity(velocityX, velocityY, velocityZ)
	self:_setNormalizedDirection(velocityX, velocityY, velocityZ)
	data:setPosition(x, y, z)

	data.arrived = dt >= self._horizontalTime and self._elapsedTime >= self._flightTime
end

function TacProjectileParabolicMoveComponent:tickPresentation(dt)
	local data = self.parent.data

	if self._elapsedTime == self._previousTime then
		return data.x, data.y, data.z, data.directionX, data.directionY, data.directionZ
	end

	self._presentationTime = math.min(math.max(self._presentationTime + dt, self._previousTime), self._elapsedTime)

	return self:_sampleTrajectory(self._presentationTime)
end

function TacProjectileParabolicMoveComponent:onDisable()
	self._horizontalSpeed = nil
	self._gravity = nil
	self._elapsedTime = nil
	self._flightTime = nil
	self._initialVelocityY = nil
	self._startY = nil
	self._landingY = nil
	self._previousX = nil
	self._previousZ = nil
	self._previousTime = nil
	self._presentationTime = nil
	self._horizontalTime = nil

	TacProjectileParabolicMoveComponent.super.onDisable(self)
end

function TacProjectileParabolicMoveComponent:_initTrajectory(extraHeight)
	local apexY = self._landingY + extraHeight

	if self._horizontalSpeed <= 0 or self._gravity > 0 or self._gravity == 0 and (extraHeight < 0 or apexY < self._startY) then
		logError("TAC 抛物线参数无效：xSpeed 必须大于 0，gravity 不能大于 0，自动弧高不能低于起点或目标")

		return
	end

	local deltaX, deltaZ = self._targetX - self._previousX, self._targetZ - self._previousZ
	local time = self:_getHorizontalTime(deltaX, deltaZ)

	self._flightTime = time

	if time == 0 then
		return
	end

	if self._gravity == 0 then
		local heightRoot = math.sqrt(apexY - self._startY) + math.sqrt(extraHeight)

		self._gravity = -2 * heightRoot * heightRoot / (time * time)
	end

	self._initialVelocityY = (self._landingY - self._startY) / time - 0.5 * self._gravity * time

	self:setVelocity(deltaX / time, self._initialVelocityY, deltaZ / time)
	self:_setNormalizedDirection(self.velocityX, self.velocityY, self.velocityZ)
end

function TacProjectileParabolicMoveComponent:_getHorizontalTime(deltaX, deltaZ)
	return math.sqrt(deltaX * deltaX + deltaZ * deltaZ) / self._horizontalSpeed
end

function TacProjectileParabolicMoveComponent:_sampleTrajectory(time)
	local x, z = self._targetX, self._targetZ
	local velocityX, velocityZ = 0, 0
	local moveTime = time - self._previousTime

	if moveTime < self._horizontalTime then
		velocityX = (self._targetX - self._previousX) / self._horizontalTime
		velocityZ = (self._targetZ - self._previousZ) / self._horizontalTime
		x = self._previousX + velocityX * moveTime
		z = self._previousZ + velocityZ * moveTime
	end

	local y, velocityY = self._landingY, 0

	if time < self._flightTime then
		y = self._startY + (self._initialVelocityY + 0.5 * self._gravity * time) * time
		velocityY = self._initialVelocityY + self._gravity * time
	end

	return x, y, z, velocityX, velocityY, velocityZ
end

return TacProjectileParabolicMoveComponent
