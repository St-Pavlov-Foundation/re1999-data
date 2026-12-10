-- chunkname: @modules/logic/tac/battle/system/TacPoolMgr.lua

module("modules.logic.tac.battle.system.TacPoolMgr", package.seeall)

local TacPoolMgr = class("TacPoolMgr", QComponent)

function TacPoolMgr:onInitData()
	self.abilityContextPool = QSimpleObjectPool.New(TacGameplayAbilityContext)
	self.abilityPool = QObjectPool.New(TacGameplayAbility, self.world)
	self.abilityHitExecutorPool = QSimpleObjectPool.New(TacAbilityHitExecutor)
	self.effectSpecPool = QObjectPool.New(TacGameplayEffectSpec, self.world)
	self.activeEffectPool = QObjectPool.New(TacActiveEffect, self.world)
	self._cuePoolsByPath = {}
	self.activeCuePools = {}

	for cueType, config in pairs(TacCueAsset) do
		local resPath = config.resPath
		local pool = self._cuePoolsByPath[resPath]

		if not pool then
			pool = QObjectPool.New(TacActiveCue, self.world)
			self._cuePoolsByPath[resPath] = pool
		end

		self.activeCuePools[cueType] = pool
	end

	self._chessActorPools = {}
	self.cueActorPool = QObjectPool.New(TacCueActor, self.world)
	self._areaActorPools = {
		[TacBattleEnum.AreaActorType.Barrier] = QObjectPool.New(TacBarrierAreaActor, self.world),
		[TacBattleEnum.AreaActorType.Intimidation] = QObjectPool.New(TacIntimidationAreaActor, self.world),
		[TacBattleEnum.AreaActorType.MultiHit] = QObjectPool.New(TacMultiHitAreaActor, self.world)
	}
	self._projectileActorPools = {}
end

function TacPoolMgr:onInitialize()
	self.poolGo = gohelper.create3d(self.world.rootGo, "TacPool")

	gohelper.setActive(self.poolGo, false)

	self.cuePoolGo = gohelper.create3d(self.poolGo, "Cue")
	self.actorPoolGo = gohelper.create3d(self.poolGo, "Actor")
	self.cueWorldGo = gohelper.create3d(self.world.rootGo, "TacCueWorld")
	self.cueWorldTransform = self.cueWorldGo.transform

	self.abilityContextPool:prewarm(16)
	self.abilityPool:prewarm(16)
	self.effectSpecPool:prewarm(16)
	self.activeEffectPool:prewarm(8)
	self.abilityHitExecutorPool:prewarm(8)

	local hitCueType = TacBattleAssetEnum.CueType.HitEffect
	local hitResPath = TacCueAsset[hitCueType].resPath

	self.activeCuePools[hitCueType]:prewarm(4, {
		hitResPath,
		TacCueComponent.removeCue
	})
end

function TacPoolMgr:onRelease()
	for _, pool in pairs(self._chessActorPools) do
		pool:release()
	end

	self._chessActorPools = nil

	self.cueActorPool:release()

	self.cueActorPool = nil

	for _, pool in pairs(self._areaActorPools) do
		pool:release()
	end

	self._areaActorPools = nil

	for _, pool in pairs(self._projectileActorPools) do
		pool:release()
	end

	self._projectileActorPools = nil

	for _, pool in pairs(self._cuePoolsByPath) do
		pool:release()
	end

	self._cuePoolsByPath = nil
	self.activeCuePools = nil

	self.activeEffectPool:release()

	self.activeEffectPool = nil

	self.abilityHitExecutorPool:release()

	self.abilityHitExecutorPool = nil

	self.effectSpecPool:release()

	self.effectSpecPool = nil

	self.abilityPool:release()

	self.abilityPool = nil

	self.abilityContextPool:release()

	self.abilityContextPool = nil

	gohelper.destroy(self.cueWorldGo)

	self.cueWorldGo = nil
	self.cueWorldTransform = nil

	gohelper.destroy(self.poolGo)

	self.poolGo = nil
	self.cuePoolGo = nil
	self.actorPoolGo = nil
end

function TacPoolMgr:getChessActorPool(chessType)
	local pool = self._chessActorPools[chessType]

	if not pool then
		pool = QObjectPool.New(TacChessActor, self.world)
		self._chessActorPools[chessType] = pool
	end

	return pool
end

function TacPoolMgr:getProjectileActorPool(projectileType)
	local pool = self._projectileActorPools[projectileType]

	if not pool then
		pool = QObjectPool.New(TacProjectileActor, self.world)
		self._projectileActorPools[projectileType] = pool
	end

	return pool
end

function TacPoolMgr:getAreaActorPool(areaType)
	return self._areaActorPools[areaType]
end

function TacPoolMgr:getChessPoolCount(chessType)
	local pool = self._chessActorPools[chessType]

	return pool and pool:getCount() or 0
end

function TacPoolMgr:prewarmChessActor(chessType)
	local pool = self:getChessActorPool(chessType)

	pool:prewarm(pool:getCount() + 1, {
		chessType
	})
end

function TacPoolMgr:getProjectilePoolCount(projectileType)
	local pool = self._projectileActorPools[projectileType]

	return pool and pool:getCount() or 0
end

function TacPoolMgr:prewarmProjectileActor(projectileType)
	local pool = self:getProjectileActorPool(projectileType)

	pool:prewarm(pool:getCount() + 1, {
		projectileType
	})
end

function TacPoolMgr:getAreaPoolCount(areaType)
	local pool = self._areaActorPools[areaType]

	return pool and pool:getCount() or 0
end

function TacPoolMgr:prewarmAreaActor(areaType)
	local pool = self._areaActorPools[areaType]

	if pool then
		pool:prewarm(pool:getCount() + 1)
	end
end

function TacPoolMgr:getCueActorPoolCount()
	return self.cueActorPool:getCount()
end

function TacPoolMgr:prewarmCueActor()
	self.cueActorPool:prewarm(self.cueActorPool:getCount() + 1)
end

function TacPoolMgr:getCuePoolCount(cueType)
	local pool = self.activeCuePools[cueType]

	return pool and pool:getCount() or 0
end

function TacPoolMgr:prewarmCue(cueType)
	local pool = self.activeCuePools[cueType]

	if pool then
		pool:prewarm(pool:getCount() + 1, {
			TacCueAsset[cueType].resPath,
			TacCueComponent.removeCue
		})
	end
end

return TacPoolMgr
