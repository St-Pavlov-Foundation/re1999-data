-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30023.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30023", package.seeall)

local TacTimeline_30023 = class("TacTimeline_30023", TacTimelineAsset)

function TacTimeline_30023:onInit()
	self:addAnimation(0, TacBattleAssetEnum.AnimState.Attack)
	self:addCue(0, 0, TacBattleAssetEnum.CueType.WpyyAttack)
	self:addNotifyInterval(0.3, 0.15, 5, TacBattleAssetEnum.TimelineNotify.Main)
end

return TacTimeline_30023
