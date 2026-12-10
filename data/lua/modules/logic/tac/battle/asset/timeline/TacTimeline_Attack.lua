-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_Attack.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_Attack", package.seeall)

local TacTimeline_Attack = class("TacTimeline_Attack", TacTimelineAsset)

function TacTimeline_Attack:onInit()
	self:addAnimation(0, TacBattleAssetEnum.AnimState.Attack)
	self:addNotify(0.3333333333333333, TacBattleAssetEnum.TimelineNotify.Main)
end

return TacTimeline_Attack
