-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_Skill1.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_Skill1", package.seeall)

local TacTimeline_Skill1 = class("TacTimeline_Skill1", TacTimelineAsset)

function TacTimeline_Skill1:onInit()
	self:addAnimation(0, TacBattleAssetEnum.AnimState.Skill1)
	self:addNotify(0.3333333333333333, TacBattleAssetEnum.TimelineNotify.Main)
end

return TacTimeline_Skill1
