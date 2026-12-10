-- chunkname: @modules/logic/tac/pve/TacPveWorld.lua

module("modules.logic.tac.pve.TacPveWorld", package.seeall)

local TacPveWorld = class("TacPveWorld", QWorld)
local TacPveLeaderSkill_20001 = require("modules.logic.tac.pve.system.leader.TacPveLeaderSkill_20001")

function TacPveWorld:onInitData(resMgr, pveHandler)
	TacPveWorld.super.onInitData(self)

	self.resMgr = resMgr
	self.pveHandler = pveHandler
	self.extInfo = pveHandler.extInfo
	self.battleWorld = self:addComponentByObject(QGameplayController.instance:createWorld(QGameplayEnum.WorldType.TacBattle, self.rootGo, self.resMgr))
	self.actorSystem = self:addComponentByObject(TacPveActorSystem.New())
	self.chessCapacity = self:addComponentByObject(TacPveChessCapacity.New(self.pveHandler.battlefieldLevel))
	self.formation = self:addComponentByObject(TacPveFormation.New(self.pveHandler.chessIds, self.pveHandler.freeRecruitCharges))
	self.currency = self:addComponentByObject(TacPveCurrency.New(self.pveHandler.innerToken, self.pveHandler.effects and self.pveHandler.effects.eventToken))
	self.playerMgr = self:addComponentByObject(TacPvePlayerMgr.New(self.pveHandler.leaderId, self.pveHandler.currentHp))
	self.leaderSkill20001 = self:addComponentByObject(TacPveLeaderSkill_20001.New())
	self.leaderSkill20002 = self:addComponentByObject(TacPveLeaderSkill_20002.New())
	self.leaderSkill20004 = self:addComponentByObject(TacPveLeaderSkill_20004.New())
	self.leaderSkill20005 = self:addComponentByObject(TacPveLeaderSkill_20005.New(self.pveHandler.specialtyTroopId))
	self.leaderSkill20006 = self:addComponentByObject(TacPveLeaderSkill_20006.New())
	self.techMgr = self:addComponentByObject(TacPveTechMgr.New(self.pveHandler.tech))
	self.talentSystem = self:addComponentByObject(TacPveTalentSystem.New(self.pveHandler.talentSnapshot))
	self.behaviorMgr = self:addComponentByObject(TacPveBehaviorMgr.New())
	self.encounter = self:addComponentByObject(TacPveEncounter.New(self.pveHandler.effects))
	self.rpc = self:addComponentByObject(TacPveRpc.New())
	self.pveProcess = self:addComponentByObject(TacPveProcessMgr.New())

	self.pveProcess:disableSelf()
end

function TacPveWorld:onInitialize()
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenView, self._onOpenView, self)
	ViewMgr.instance:openView(ViewName.TacPveView)
end

function TacPveWorld:_onBeforeRelease()
	ViewMgr.instance:closeView(ViewName.TacPveView)
	ViewMgr.instance:closeView(ViewName.TacActorCardView)
	TacPveWorld.super._onBeforeRelease(self)
end

function TacPveWorld:onRelease()
	ViewMgr.instance:closeView(ViewName.TacPveEncounterSelectView)
	ViewMgr.instance:closeView(ViewName.TacPveTechSelectView)
	ViewMgr.instance:closeView(ViewName.TacTechView)
	ViewMgr.instance:closeView(ViewName.TacOuterTalentView)
	ViewMgr.instance:closeView(ViewName.TacOuterRecordPreviewView)
	ViewMgr.instance:closeView(ViewName.TacOuterRecordLoadView)
	ViewMgr.instance:closeView(ViewName.TacOuterPveResultView)
	ViewMgr.instance:closeView(ViewName.TacOuterLevelUpgradeView)

	self.resMgr = nil
	self.pveHandler = nil
	self.extInfo = nil
	self.battleWorld = nil
	self.actorSystem = nil
	self.chessCapacity = nil
	self.formation = nil
	self.currency = nil
	self.playerMgr = nil
	self.leaderSkill20001 = nil
	self.leaderSkill20002 = nil
	self.leaderSkill20004 = nil
	self.leaderSkill20005 = nil
	self.leaderSkill20006 = nil
	self.techMgr = nil
	self.talentSystem = nil
	self.encounter = nil
	self.behaviorMgr = nil
	self.rpc = nil
	self.pveProcess = nil

	TacPveWorld.super.onRelease(self)
end

function TacPveWorld:_onOpenView(viewName)
	if viewName ~= ViewName.TacPveView then
		return
	end

	self:removeEventCb(ViewMgr.instance, ViewEvent.OnOpenView, self._onOpenView, self)
	self.pveProcess:enableSelf()
	self:dispatchEvent(TacPveEvent.OnWorldLoaded_TacPve)
end

return TacPveWorld
