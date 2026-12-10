-- chunkname: @modules/logic/tac/battle/asset/timeline/TacTimeline_30014.lua

module("modules.logic.tac.battle.asset.timeline.TacTimeline_30014", package.seeall)

local TacTimeline_30014 = class("TacTimeline_30014", TacTimelineAsset)

function TacTimeline_30014:onInit()
	self:addAnimation(0, TacBattleAssetEnum.AnimState.Attack)
	self:addNotify(0.2, TacBattleAssetEnum.TimelineNotify.Projectile, 1)
	self:addNotify(0.3, TacBattleAssetEnum.TimelineNotify.Projectile, 2)
	self:addNotify(0.4, TacBattleAssetEnum.TimelineNotify.Projectile, 3)
end

return TacTimeline_30014
