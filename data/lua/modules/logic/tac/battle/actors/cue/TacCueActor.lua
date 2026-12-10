-- chunkname: @modules/logic/tac/battle/actors/cue/TacCueActor.lua

module("modules.logic.tac.battle.actors.cue.TacCueActor", package.seeall)

local TacCueActor = class("TacCueActor", TacActorBase)

function TacCueActor:onInitData()
	TacCueActor.super.onInitData(self)

	self.data = self:addComponentByObject(TacDataComponent.New())
	self.gameObject = self:addComponentByObject(TacGameObjectComponent.New())
	self.cue = self:addComponentByObject(TacCueComponent.New())
end

function TacCueActor:onSetData(uid, x, y, z)
	self.data:setData(uid, x, y, z)
	self.cue:setData(self.destroy, self)
end

return TacCueActor
