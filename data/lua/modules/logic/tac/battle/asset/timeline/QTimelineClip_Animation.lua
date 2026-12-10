-- chunkname: @modules/logic/tac/battle/asset/timeline/QTimelineClip_Animation.lua

module("modules.logic.tac.battle.asset.timeline.QTimelineClip_Animation", package.seeall)

local QTimelineClip_Animation = class("QTimelineClip_Animation", QTimelineClip)

function QTimelineClip_Animation:ctor(startTime, animState, duration)
	QTimelineClip_Animation.super.ctor(self, startTime, duration)

	self._animState = animState
	self.evaluateOnStart = true
end

function QTimelineClip_Animation:onExecute(context, playSpeed, elapsedS)
	return context.context.caster.animComponent:playAnimation(self._animState, nil, nil, playSpeed, elapsedS)
end

function QTimelineClip_Animation:onStop(animationHandle, context)
	if not animationHandle then
		return
	end

	context.context.caster.animComponent:stopAnimation(animationHandle)
end

function QTimelineClip_Animation:getEndTime(context)
	if self.duration > 0 then
		return self.startTime + self.duration
	end

	return self.startTime + context.context.caster.animComponent.animationDurations[self._animState]
end

return QTimelineClip_Animation
