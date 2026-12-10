-- chunkname: @modules/logic/qgameplay/timeline/QTimelinePlayer.lua

module("modules.logic.qgameplay.timeline.QTimelinePlayer", package.seeall)

local QTimelinePlayer = class("QTimelinePlayer", QObject)

function QTimelinePlayer:onInitData()
	self._trackStates = {}
	self._tablePool = {}
	self._playId = 0
	self._isPlaying = false
	self._curTimeS = 0
	self._nextEventTimeS = math.huge
end

function QTimelinePlayer:onSetData(timeline, context, completeCallback, completeObj, playSpeed, notifyHandlers, notifyHandlerObj)
	self._timeline = timeline
	self._context = context
	self._completeCallback = completeCallback
	self._completeObj = completeObj
	self._playSpeed = playSpeed or 1
	self._notifyHandlers = notifyHandlers
	self._notifyHandlerObj = notifyHandlerObj
end

function QTimelinePlayer:onEnable()
	self._playId = self._playId + 1

	local playId = self._playId

	self._isPlaying = true
	self._curTimeS = 0

	self:_initTrackStates()

	if not self:_evaluateInitialClips(playId) then
		return
	end

	if not self:_refreshNextEventTime() then
		self:_complete()

		return
	end

	self.world.timelineMgr:registerPlayer(self)
end

function QTimelinePlayer:onUnregister()
	self._isPlaying = false

	if self.world and self.world.timelineMgr then
		self.world.timelineMgr:unregisterPlayer(self)
	end
end

function QTimelinePlayer:onDisable()
	self:_stopTracks()

	self._timeline = nil
	self._context = nil
	self._completeCallback = nil
	self._completeObj = nil
	self._playSpeed = nil
	self._notifyHandlers = nil
	self._notifyHandlerObj = nil
	self._curTimeS = 0
	self._nextEventTimeS = math.huge
end

function QTimelinePlayer:tick(dt)
	if not self._isPlaying then
		return
	end

	local time = self._curTimeS + dt * self._playSpeed

	self._curTimeS = time

	if time < self._nextEventTimeS then
		return
	end

	local playId = self._playId
	local trackStates = self._trackStates

	for index = 1, #trackStates do
		if not self:_advanceTrack(trackStates[index], time, playId) then
			return
		end
	end

	if not self:_refreshNextEventTime() then
		self:_complete()
	end
end

function QTimelinePlayer:dispatchNotify(notifyKey, param)
	local handler = self._notifyHandlers and self._notifyHandlers[notifyKey]

	if handler then
		if param ~= nil then
			handler(self._notifyHandlerObj, self._context, param)
		else
			handler(self._notifyHandlerObj, self._context)
		end
	end
end

function QTimelinePlayer:_initTrackStates()
	local tracks = self._timeline.tracks
	local trackStates = self._trackStates

	for index = 1, #tracks do
		local trackState = self:_getTable()

		trackState.track = tracks[index]
		trackState.nextClipIndex = 1
		trackState.activeClips = self:_getTable()
		trackStates[index] = trackState
	end
end

function QTimelinePlayer:_evaluateInitialClips(playId)
	local trackStates = self._trackStates

	for index = 1, #trackStates do
		local trackState = trackStates[index]
		local clips = trackState.track.clips

		while trackState.nextClipIndex <= #clips do
			local clip = clips[trackState.nextClipIndex]

			if clip.startTime > 0 or not clip.evaluateOnStart then
				break
			end

			trackState.nextClipIndex = trackState.nextClipIndex + 1

			if not self:_startClip(trackState, clip, 0, playId) then
				return false
			end
		end

		if not self:_stopFinishedClips(trackState, 0, playId) then
			return false
		end
	end

	return true
end

function QTimelinePlayer:_advanceTrack(trackState, time, playId)
	local clips = trackState.track.clips

	while trackState.nextClipIndex <= #clips do
		local clip = clips[trackState.nextClipIndex]

		if time < clip.startTime then
			break
		end

		trackState.nextClipIndex = trackState.nextClipIndex + 1

		if not self:_startClip(trackState, clip, time, playId) then
			return false
		end
	end

	return self:_stopFinishedClips(trackState, time, playId)
end

function QTimelinePlayer:_startClip(trackState, clip, time, playId)
	local context = self._context
	local elapsedS = math.max(0, time - clip.startTime)
	local isSuccess, runtimeData = xpcall(clip.onExecute, __G__TRACKBACK__, clip, context, self._playSpeed, elapsedS, self)

	if not self:_isCurrentPlay(playId) then
		if isSuccess and not clip.isInstantEvent then
			self:_stopClip(clip, runtimeData, context)
		end

		return false
	end

	if isSuccess and not clip.isInstantEvent then
		local clipState = self:_getTable()

		clipState.clip = clip
		clipState.runtimeData = runtimeData
		clipState.endTime = clip:getEndTime(context)

		table.insert(trackState.activeClips, clipState)
	end

	return true
end

function QTimelinePlayer:_stopFinishedClips(trackState, time, playId)
	local activeClips = trackState.activeClips
	local index = 1

	while index <= #activeClips do
		local clipState = activeClips[index]

		if time >= clipState.endTime then
			table.remove(activeClips, index)

			local clip, runtimeData = clipState.clip, clipState.runtimeData

			self:_recycleTable(clipState)
			self:_stopClip(clip, runtimeData, self._context)

			if not self:_isCurrentPlay(playId) then
				return false
			end
		else
			index = index + 1
		end
	end

	return true
end

function QTimelinePlayer:_refreshNextEventTime()
	local nextTime = math.huge
	local hasPending = false
	local trackStates = self._trackStates

	for index = 1, #trackStates do
		local trackState = trackStates[index]
		local nextClip = trackState.track.clips[trackState.nextClipIndex]

		if nextClip then
			hasPending = true
			nextTime = math.min(nextTime, nextClip.startTime)
		end

		local activeClips = trackState.activeClips

		for activeIndex = 1, #activeClips do
			hasPending = true
			nextTime = math.min(nextTime, activeClips[activeIndex].endTime)
		end
	end

	self._nextEventTimeS = nextTime

	return hasPending
end

function QTimelinePlayer:_complete()
	self._isPlaying = false

	self.world.timelineMgr:unregisterPlayer(self)

	local callback, callbackObj = self._completeCallback, self._completeObj

	self._completeCallback, self._completeObj = nil

	if callback then
		callback(callbackObj)
	end
end

function QTimelinePlayer:_stopTracks()
	local trackStates = self._trackStates

	for index = 1, #trackStates do
		local trackState = trackStates[index]

		trackStates[index] = nil

		local activeClips = trackState.activeClips

		trackState.nextClipIndex = #trackState.track.clips + 1

		while #activeClips > 0 do
			local clipState = table.remove(activeClips)
			local clip, runtimeData = clipState.clip, clipState.runtimeData

			self:_recycleTable(clipState)
			self:_stopClip(clip, runtimeData, self._context)
		end

		self:_recycleTable(activeClips)
		self:_recycleTable(trackState)
	end
end

function QTimelinePlayer:_stopClip(clip, runtimeData, context)
	xpcall(clip.onStop, __G__TRACKBACK__, clip, runtimeData, context)
end

function QTimelinePlayer:_isCurrentPlay(playId)
	return self.isEnable and self._isPlaying and self._playId == playId
end

function QTimelinePlayer:_getTable()
	return table.remove(self._tablePool) or {}
end

function QTimelinePlayer:_recycleTable(value)
	tabletool.clear(value)

	self._tablePool[#self._tablePool + 1] = value
end

return QTimelinePlayer
