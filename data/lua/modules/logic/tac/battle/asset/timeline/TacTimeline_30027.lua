-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30027.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30027", package.seeall)

local TacTimeline_30027 = class("TacTimeline_30027", TacTimelineAsset)

function TacTimeline_30027:onInit()
	self:addAnimation(0, TacBattleAssetEnum.AnimState.Skill2)
	self:addNotify(0, TacBattleAssetEnum.TimelineNotify.PlayCue)
	self:addNotify(0.33, TacBattleAssetEnum.TimelineNotify.Main)
end

return TacTimeline_30027
