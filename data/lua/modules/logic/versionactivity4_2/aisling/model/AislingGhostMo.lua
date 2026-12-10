-- chunkname: @modules/logic/versionactivity4_2/aisling/model/AislingGhostMo.lua

module("modules.logic.versionactivity4_2.aisling.model.AislingGhostMo", package.seeall)

local AislingGhostMo = class("AislingGhostMo", AislingEntityMo)

function AislingGhostMo:ctor(spawn, ghostCo)
	AislingEntityMo.ctor(self, spawn.x, spawn.y)

	self.spawnX = spawn.x
	self.spawnY = spawn.y
	self.ghostId = spawn.ghostId
	self.ghostCo = ghostCo
	self.behaviorMode = ghostCo and ghostCo.behaviorMode or AislingEnum.GhostBehavior.Wanderer
	self.stepCount = 0
	self.patrolCornerIndex = 1
	self.isFrightened = false
	self.isReborn = false
	self.rebornTimer = 0
	self.blockedTicks = 0
end

function AislingGhostMo:getCo()
	return self.ghostCo
end

function AislingGhostMo:getGhostId()
	return self.ghostId
end

function AislingGhostMo:getBehaviorMode()
	return self.behaviorMode
end

function AislingGhostMo:addStepCount()
	self.stepCount = self.stepCount + 1
end

function AislingGhostMo:resetStepCount()
	self.stepCount = 0
end

function AislingGhostMo:addBlockedTick()
	self.blockedTicks = self.blockedTicks + 1
end

function AislingGhostMo:resetBlockedTicks()
	self.blockedTicks = 0
end

function AislingGhostMo:isBlockWaitTimeout()
	return self.blockedTicks >= AislingEnum.GhostBlockWaitTicks
end

function AislingGhostMo:setFrightened(isFrightened)
	self.isFrightened = isFrightened and true or false
end

function AislingGhostMo:startReborn(rebornSeconds)
	self:resetState()

	self.rebornTimer = rebornSeconds or 0

	if self.rebornTimer <= 0 then
		self.isReborn = false

		return
	end

	self.isReborn = true
end

function AislingGhostMo:updateReborn(dt)
	if not self.isReborn then
		return false
	end

	self.rebornTimer = self.rebornTimer - (dt or 0)

	if self.rebornTimer > 0 then
		return false
	end

	self.rebornTimer = 0
	self.isReborn = false

	self:resetMoveTimer()

	return true
end

function AislingGhostMo:resetState()
	self:setCell(self.spawnX, self.spawnY)

	self.dir = nil
	self.stepCount = 0
	self.patrolCornerIndex = 1
	self.isFrightened = false
	self.isReborn = false
	self.rebornTimer = 0
	self.blockedTicks = 0

	self:resetMoveTimer()
end

return AislingGhostMo
