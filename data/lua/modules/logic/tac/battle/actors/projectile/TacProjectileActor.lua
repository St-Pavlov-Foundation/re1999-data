-- chunkname: @modules/logic/tac/battle/actors/projectile/TacProjectileActor.lua

module("modules.logic.tac.battle.actors.projectile.TacProjectileActor", package.seeall)

local TacProjectileActor = class("TacProjectileActor", TacActorBase)

function TacProjectileActor:onInitData(projectileType)
	TacProjectileActor.super.onInitData(self)

	self.data = self:addComponentByObject(TacProjectileDataComponent.New(projectileType))

	local moveClass = self.data.config.moveType == TacBattleEnum.ProjectileMoveType.Parabolic and TacProjectileParabolicMoveComponent or TacProjectileMoveComponent

	self.move = self:addComponentByObject(moveClass.New())
	self.collision = nil

	if self.data.config.collision then
		self.collision = self:addComponentByObject(TacProjectileCollisionComponent.New())
	end

	self.hit = self:addComponentByObject(TacProjectileHitComponent.New())
	self.gameObject = self:addComponentByObject(TacProjectileGameObjectComponent.New())
end

function TacProjectileActor:onSetData(uid, spawnParams)
	self._hitExecutor = spawnParams.hitExecutor
	self._finishCallback = spawnParams.finishCallback
	self._finishCallbackObj = spawnParams.finishCallbackObj

	self.data:setData(uid, spawnParams)
	self.move:setData(spawnParams)

	if self.collision then
		local source = self.world.actorMgr:getActor(spawnParams.sourceUid)

		self.collision:setData(source.data.campId)
	end
end

function TacProjectileActor:onDisable()
	self:_finishProjectile()
end

function TacProjectileActor:_finishProjectile()
	local callback, obj = self._finishCallback, self._finishCallbackObj

	self._finishCallback, self._finishCallbackObj = nil

	if self._hitExecutor then
		self.world.tacPoolMgr.abilityHitExecutorPool:recycle(self._hitExecutor)

		self._hitExecutor = nil
	end

	if callback then
		callback(obj)
	end
end

function TacProjectileActor:tick(dt)
	if self.move:tickMove(dt) then
		return true
	end

	return self.hit:tick(dt)
end

return TacProjectileActor
