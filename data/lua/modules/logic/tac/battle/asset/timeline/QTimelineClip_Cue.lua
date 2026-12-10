-- chunkname: @modules/logic/tac/battle/asset/timeline/QTimelineClip_Cue.lua

module("modules.logic.tac.battle.asset.timeline.QTimelineClip_Cue", package.seeall)

local QTimelineClip_Cue = class("QTimelineClip_Cue", QTimelineClip)

function QTimelineClip_Cue:ctor(startTime, duration, cueType, radius)
	QTimelineClip_Cue.super.ctor(self, startTime, duration)

	self._cueType = cueType
	self._radius = radius
	self.evaluateOnStart = self.duration > 0
end

function QTimelineClip_Cue:onExecute(context, playSpeed)
	return context.context.caster.cue:playCue(self._cueType, self._radius, nil, nil, playSpeed)
end

function QTimelineClip_Cue:onStop(cueId, context)
	if cueId and TacCueAsset[self._cueType].durationPolicy == TacBattleAssetEnum.CueDurationPolicy.Infinite then
		context.context.caster.cue:removeCue(cueId)
	end
end

return QTimelineClip_Cue
