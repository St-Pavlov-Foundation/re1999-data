-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30030.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30030", package.seeall)

local TacTimeline_30030 = class("TacTimeline_30030", TacTimelineAsset)

function TacTimeline_30030:onInit()
	self:addAnimation(0, TacBattleAssetEnum.AnimState.Skill2)
	self:addNotifyInterval(0.3333333333333333, 0.43333333333333335, 7, TacBattleAssetEnum.TimelineNotify.Hit)
end

return TacTimeline_30030
