-- chunkname: @modules/logic/tac/battle/components/data/TacProjectileDataComponent.lua

module("modules.logic.tac.battle.components.data.TacProjectileDataComponent", package.seeall)

local TacProjectileDataComponent = class("TacProjectileDataComponent", TacDataComponent)

function TacProjectileDataComponent:onInitData(projectileType)
	TacProjectileDataComponent.super.onInitData(self)

	self.projectileType = projectileType
	self.config = TacProjectileAsset[projectileType]
	self.hitActorUids = {}
end

function TacProjectileDataComponent:onSetData(uid, spawnParams)
	local x, y, z = self:_getStartPosition(spawnParams)

	TacProjectileDataComponent.super.onSetData(self, uid, x, y, z)

	self.targetUid = spawnParams.targetUid
	self.hasTargetPosition = spawnParams.targetX ~= nil
	self.mustHitTarget = spawnParams.mustHitTarget
	self.pierceCount = spawnParams.pierceCount
	self.hitCallback = spawnParams.hitCallback
	self.hitCallbackObj = spawnParams.hitCallbackObj
	self.arrived = false
	self.hitCount = 0
end

function TacProjectileDataComponent:onDisable()
	self.targetUid = nil
	self.hasTargetPosition = nil
	self.mustHitTarget = nil
	self.pierceCount = nil
	self.hitCallback = nil
	self.hitCallbackObj = nil
	self.arrived = nil
	self.hitCount = nil

	tabletool.clear(self.hitActorUids)
	TacProjectileDataComponent.super.onDisable(self)
end

function TacProjectileDataComponent:onRelease()
	self.projectileType = nil
	self.config = nil
	self.hitActorUids = nil

	TacProjectileDataComponent.super.onRelease(self)
end

function TacProjectileDataComponent:_getStartPosition(spawnParams)
	local x, y, z = spawnParams.startX, spawnParams.startY, spawnParams.startZ

	if x == nil then
		local source = self.world.actorMgr:getActor(spawnParams.sourceUid)
		local sourceData = source.data
		local config = self.config

		if config.actorStartPointX ~= nil then
			local scale = sourceData.scale

			x, y, z = self.world.projection:unprojectPosition(sourceData.x, sourceData.y, sourceData.z)
			x = x + config.actorStartPointX * scale
			y = y + config.actorStartPointY * scale
		else
			local flip = sourceData.flipX and -1 or 1

			x = sourceData.x + source.shape.centerX * flip
			y = sourceData.y + source.shape.centerY
			z = sourceData.z
		end
	end

	return x, y, z
end

return TacProjectileDataComponent
