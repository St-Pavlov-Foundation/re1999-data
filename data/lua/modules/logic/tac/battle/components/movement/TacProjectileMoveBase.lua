-- chunkname: @modules/logic/tac/battle/components/movement/TacProjectileMoveBase.lua

module("modules.logic.tac.battle.components.movement.TacProjectileMoveBase", package.seeall)

local TacProjectileMoveBase = class("TacProjectileMoveBase", TacMoveComponent)

function TacProjectileMoveBase:onDisable()
	self._targetType = nil
	self._targetUid = nil
	self._targetX = nil
	self._targetY = nil
	self._targetZ = nil

	TacProjectileMoveBase.super.onDisable(self)
end

function TacProjectileMoveBase:_initTarget(spawnParams)
	if spawnParams.targetX ~= nil then
		self._targetType = TacBattleEnum.ProjectileTargetType.Position
		self._targetUid = nil
		self._targetX = spawnParams.targetX
		self._targetY = spawnParams.targetY
		self._targetZ = spawnParams.targetZ
	else
		self._targetType = TacBattleEnum.ProjectileTargetType.Actor
		self._targetUid = spawnParams.targetUid

		self:_updateActorTargetPosition()
	end
end

function TacProjectileMoveBase:_updateActorTargetPosition()
	local target = self.world.targetQuery:getAliveActor(self._targetUid)

	if not target then
		return
	end

	local targetData = target.data
	local direction = targetData.flipX and -1 or 1

	self._targetX = targetData.x + target.shape.centerX * direction
	self._targetY = targetData.y + target.shape.centerY + TacBattleEnum.ProjectileTargetHeightOffset
	self._targetZ = targetData.z
end

function TacProjectileMoveBase:_setNormalizedDirection(x, y, z)
	local lengthSqr = x * x + y * y + z * z

	if lengthSqr == 0 then
		return
	end

	local length = math.sqrt(lengthSqr)
	local data = self.parent.data

	data.directionX = x / length
	data.directionY = y / length
	data.directionZ = z / length
end

return TacProjectileMoveBase
