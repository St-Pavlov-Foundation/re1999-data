-- chunkname: @modules/logic/tac/battle/asset/base/TacTimelineAsset.lua

module("modules.logic.tac.battle.asset.base.TacTimelineAsset", package.seeall)

local TacTimelineAsset = class("TacTimelineAsset")

function TacTimelineAsset:ctor(actionTimings)
	self.timeline = QTimeline.New()
	self.notifyKeys = {}
	self._actionTimings = actionTimings
	self._notifyCounts = {}
	self._animationTrack = nil
	self._cueTrack = nil
	self._audioTrack = nil
	self._notifyTrack = nil

	self:onInit()
	self:validate()

	self._actionTimings = nil
	self._notifyCounts = nil
	self._animationTrack = nil
	self._cueTrack = nil
	self._audioTrack = nil
	self._notifyTrack = nil
end

function TacTimelineAsset:onInit()
	return
end

function TacTimelineAsset:validate()
	assert(#self.timeline.tracks > 0, "Timeline资产必须至少配置一条轨道")
end

function TacTimelineAsset:addAnimation(startTime, animState, duration)
	assert(startTime >= 0, "动画起始时间不能为负数")

	if not self._animationTrack then
		self._animationTrack = QTimelineTrack.New()

		self.timeline:addTrack(self._animationTrack)
	end

	self._animationTrack:addClip(QTimelineClip_Animation.New(startTime, animState, duration))
end

function TacTimelineAsset:addCue(startTime, duration, cueType, radius)
	assert(startTime >= 0, "Cue起始时间不能为负数")

	if not self._cueTrack then
		self._cueTrack = QTimelineTrack.New()

		self.timeline:addTrack(self._cueTrack)
	end

	self._cueTrack:addClip(QTimelineClip_Cue.New(startTime, duration, cueType, radius))
end

function TacTimelineAsset:addAudio(startTime, audioId)
	assert(startTime >= 0, "音效起始时间不能为负数")
	assert(audioId ~= nil, "音效片段必须指定audioId")

	if not self._audioTrack then
		self._audioTrack = QTimelineTrack.New()

		self.timeline:addTrack(self._audioTrack)
	end

	self._audioTrack:addClip(QTimelineClip_Audio.New(startTime, audioId))
end

function TacTimelineAsset:addAudioInterval(startTime, intervalS, count, audioId)
	for index = 1, count do
		self:addAudio(startTime + (index - 1) * intervalS, audioId)
	end
end

function TacTimelineAsset:addNotify(startTime, notifyKey, param)
	assert(notifyKey ~= nil, "关键帧必须指定TimelineNotify标识")

	local index = (self._notifyCounts[notifyKey] or 0) + 1

	self._notifyCounts[notifyKey] = index

	local overrideTime = self:_getOverrideTime(notifyKey, index)

	if overrideTime ~= nil then
		startTime = overrideTime
	end

	assert(startTime >= 0, "关键帧起始时间不能为负数")

	if not self._notifyTrack then
		self._notifyTrack = QTimelineTrack.New()

		self.timeline:addTrack(self._notifyTrack)
	end

	self.notifyKeys[notifyKey] = true

	self._notifyTrack:addClip(QTimelineClip_Notify.New(startTime, notifyKey, param))
end

function TacTimelineAsset:addNotifyInterval(startTime, intervalS, count, notifyKey)
	for index = 1, count do
		self:addNotify(startTime + (index - 1) * intervalS, notifyKey, index)
	end
end

function TacTimelineAsset:_getOverrideTime(notifyKey, index)
	local groupTimings = self._actionTimings and self._actionTimings[notifyKey]
	local time = groupTimings and groupTimings[index]

	if time and time >= 0 and time < math.huge then
		return time
	end
end

return TacTimelineAsset
