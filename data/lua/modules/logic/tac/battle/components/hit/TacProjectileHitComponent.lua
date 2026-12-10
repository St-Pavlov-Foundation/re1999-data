-- chunkname: @modules/logic/tac/battle/components/hit/TacProjectileHitComponent.lua

module("modules.logic.tac.battle.components.hit.TacProjectileHitComponent", package.seeall)

local TacProjectileHitComponent = class("TacProjectileHitComponent", QComponent)

function TacProjectileHitComponent:onEnable()
	local data = self.parent.data

	self._lastX, self._lastZ = data.x, data.z
end

function TacProjectileHitComponent:tick()
	local data = self.parent.data

	if data.config.moveType == TacBattleEnum.ProjectileMoveType.Parabolic and not data.arrived then
		self._lastX, self._lastZ = data.x, data.z

		return false
	end

	local query = self.world.targetQuery
	local mustHitTarget = data.mustHitTarget and not data.hasTargetPosition and query:getAliveActor(data.targetUid)
	local reservedHitCount = mustHitTarget and 1 or 0
	local maxHitCount = 1 + data.pierceCount

	if self.parent.collision then
		local hits = self.parent.collision:collectHits(self._lastX, self._lastZ, data.x, data.z, data.hitActorUids)

		self._lastX, self._lastZ = data.x, data.z

		for index = 1, #hits do
			local hit = hits[index]
			local hitTarget = hit.uid == data.targetUid
			local target = query:getAliveActor(hit.uid)

			if target and (hitTarget or reservedHitCount < maxHitCount - data.hitCount) then
				self:_hitTarget(target)

				if hitTarget or maxHitCount <= data.hitCount then
					return true
				end
			end
		end
	end

	if data.arrived and mustHitTarget then
		local target = query:getAliveActor(data.targetUid)

		if target then
			self:_hitTarget(target)
		end
	end

	return data.arrived
end

function TacProjectileHitComponent:onDisable()
	self._lastX = nil
	self._lastZ = nil

	TacProjectileHitComponent.super.onDisable(self)
end

function TacProjectileHitComponent:_hitTarget(target)
	local data = self.parent.data

	data.hitActorUids[target.data.uid] = true
	data.hitCount = data.hitCount + 1

	if data.hitCallback then
		data.hitCallback(data.hitCallbackObj, target, data.hitCount)
	end
end

return TacProjectileHitComponent
