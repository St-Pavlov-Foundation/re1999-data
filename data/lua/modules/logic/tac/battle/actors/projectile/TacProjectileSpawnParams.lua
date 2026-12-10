-- chunkname: @modules/logic/tac/battle/actors/projectile/TacProjectileSpawnParams.lua

module("modules.logic.tac.battle.actors.projectile.TacProjectileSpawnParams", package.seeall)

local TacProjectileSpawnParams = class("TacProjectileSpawnParams")

function TacProjectileSpawnParams:ctor()
	self.projectileType = nil
	self.startX = nil
	self.startY = nil
	self.startZ = nil
	self.targetX = nil
	self.targetY = nil
	self.targetZ = nil
	self.sourceUid = 0
	self.targetUid = 0
	self.mustHitTarget = true
	self.pierceCount = 0
	self.hitCallback = nil
	self.hitCallbackObj = nil
	self.hitExecutor = nil
	self.finishCallback = nil
	self.finishCallbackObj = nil
end

return TacProjectileSpawnParams
