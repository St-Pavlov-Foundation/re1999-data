-- chunkname: @modules/logic/tac/pvp/TacPvpWorld.lua

module("modules.logic.tac.pvp.TacPvpWorld", package.seeall)

local TacPvpWorld = class("TacPvpWorld", QWorld)

function TacPvpWorld:onInitData(resMgr, pvpHandler)
	TacPvpWorld.super.onInitData(self)

	self.resMgr = resMgr
	self.pvpHandler = pvpHandler
	self.battleWorld = self:addComponentByObject(QGameplayController.instance:createWorld(QGameplayEnum.WorldType.TacBattle, self.rootGo, self.resMgr))
	self.pvpProcess = self:addComponentByObject(TacPvpProcessMgr.New())
	self.formation = self:addComponentByObject(TacPvpFormation.New())
end

function TacPvpWorld:onRelease()
	ViewMgr.instance:closeView(ViewName.TacPvpView)
	ViewMgr.instance:closeView(ViewName.TacActorCardView)
	ViewMgr.instance:closeView(ViewName.TacOuterPvpResultView)
	ViewMgr.instance:closeView(ViewName.TacOuterLevelUpgradeView)

	self.resMgr = nil
	self.pvpHandler = nil
	self.battleWorld = nil
	self.pvpProcess = nil
	self.formation = nil

	TacPvpWorld.super.onRelease(self)
end

return TacPvpWorld
