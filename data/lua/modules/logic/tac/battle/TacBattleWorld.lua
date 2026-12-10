-- chunkname: @modules/logic/tac/battle/TacBattleWorld.lua

module("modules.logic.tac.battle.TacBattleWorld", package.seeall)

local TacBattleWorld = class("TacBattleWorld", QWorld)

function TacBattleWorld:onInitData(resMgr)
	TacBattleWorld.super.onInitData(self)

	self.rootGo = gohelper.create3d(CameraMgr.instance:getSceneRoot(), "TacBattleWorld")
	self.resMgr = resMgr
	self.campIds = {
		TacBattleAssetEnum.CampId.Player,
		TacBattleAssetEnum.CampId.Enemy
	}
	self.tacPoolMgr = self:addComponentByObject(TacPoolMgr.New())
	self.mapMgr = self:addComponentByObject(TacMapMgr.New())
	self.projection = self:addComponentByObject(TacMapProjection.New())
	self.camera = self:addComponentByObject(TacBattleCamera.New())
	self.formationBoard = self:addComponentByObject(TacFormationBoard.New())
	self.battleData = self:addComponentByObject(TacBattleData.New())
	self.spatialGrid = self:addComponentByObject(TacSpatialGrid.New())
	self.timerMgr = self:addComponentByObject(QTimerManager.New())
	self.audioSystem = self:addComponentByObject(TacAudioSystem.New())
	self.cueSystem = self:addComponentByObject(TacCueSystem.New())
	self.gameplayAbilitySystem = self:addComponentByObject(TacGameplayAbilitySystem.New())
	self.bridgeSystem = self:addComponentByObject(TacBattleBridgeSystem.New())
	self.bridgeTarget = self:addComponentByObject(TacBattleBridgeTarget.New())
	self._camps = {
		[TacBattleAssetEnum.CampId.Player] = self:addComponentByObject(TacBattleCamp.New(TacBattleAssetEnum.CampId.Player)),
		[TacBattleAssetEnum.CampId.Enemy] = self:addComponentByObject(TacBattleCamp.New(TacBattleAssetEnum.CampId.Enemy))
	}
	self.targetQuery = self:addComponentByObject(TacTargetQuery.New())
	self.physicsSolver = self:addComponentByObject(TacPhysicsSolver.New())
	self.rvoSystem = self:addComponentByObject(TacRvoSystem.New())
	self.actorMgr = self:addComponentByObject(TacActorMgr.New())
	self.battleEntry = self:addComponentByObject(TacBattleEntry.New())
	self.projectileMgr = self:addComponentByObject(TacProjectileMgr.New())
	self.prewarmSystem = self:addComponentByObject(TacPrewarmSystem.New())
	self.statistics = self:addComponentByObject(TacBattleStatistics.New())
	self.processMgr = self:addComponentByObject(TacBattleProcessMgr.New())
	self.simulation = self:addComponentByObject(TacBattleSimulation.New())
end

function TacBattleWorld:onRelease()
	self.tacPoolMgr = nil
	self.mapMgr = nil
	self.projection = nil
	self.camera = nil
	self.formationBoard = nil
	self.timerMgr = nil
	self.resMgr = nil
	self.campIds = nil
	self.battleData = nil
	self.actorMgr = nil
	self.battleEntry = nil
	self.audioSystem = nil
	self.cueSystem = nil
	self.gameplayAbilitySystem = nil
	self.bridgeSystem = nil
	self.bridgeTarget = nil
	self._camps = nil
	self.targetQuery = nil
	self.spatialGrid = nil
	self.physicsSolver = nil
	self.rvoSystem = nil
	self.projectileMgr = nil
	self.prewarmSystem = nil
	self.statistics = nil
	self.processMgr = nil
	self.simulation = nil

	gohelper.destroy(self.rootGo)
	TacBattleWorld.super.onRelease(self)
end

function TacBattleWorld:getCamp(campId)
	return self._camps[campId]
end

function TacBattleWorld:startBattle(options, onBattleEndCb, cbObj)
	self:clearBattle()
	self.processMgr:start(options, onBattleEndCb, cbObj)
end

function TacBattleWorld:clearBattle()
	self.simulation:clearBattle()
end

return TacBattleWorld
