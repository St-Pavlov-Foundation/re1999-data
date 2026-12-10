-- chunkname: @modules/logic/qgameplay/base/QObject.lua

module("modules.logic.qgameplay.base.QObject", package.seeall)

local QObject = class("QObject")

function QObject:ctor(...)
	self.isInitData = false
	self.isAwake = false
	self.isEnable = false
	self.isDisable = false
	self.isDispose = false
	self._eventsDic = nil
	self.world = nil
	self._timersDic = nil

	local argCount = select("#", ...)

	if argCount > 0 then
		self._initData = {
			n = argCount,
			...
		}
	else
		self._initData = nil
	end
end

function QObject:_onBeforeInitData()
	return
end

function QObject:onInitData()
	return
end

function QObject:_onBeforeAwake()
	return
end

function QObject:onInitialize()
	return
end

function QObject:_onBeforeEnable()
	return
end

function QObject:onRegister()
	return
end

function QObject:onEnable()
	return
end

function QObject:onSetData(...)
	return
end

function QObject:onUnregister()
	return
end

function QObject:_onBeforeDisable()
	return
end

function QObject:onDisable()
	return
end

function QObject:_onBeforeDispose()
	return
end

function QObject:onDispose()
	return
end

function QObject:_onBeforeRelease()
	return
end

function QObject:onRelease()
	return
end

function QObject:_onBeforeDestroy()
	return
end

function QObject:onDestroy()
	return
end

function QObject:initData(...)
	if self.isInitData then
		return
	end

	self.isInitData = true

	self:_onBeforeInitData()
	self:onInitData(...)
end

function QObject:init(isEnable)
	if self.isDispose then
		logError("已经销毁了")

		return
	end

	if self.isAwake then
		logError("已经调用init了")

		return
	end

	if self._initData then
		self:initData(unpack(self._initData, 1, self._initData.n))
	else
		self:initData()
	end

	self.isAwake = true

	self:_onBeforeAwake()
	self:onInitialize()

	if isEnable then
		self:enable()
	end
end

function QObject:enable(isSetData, ...)
	if self.isDispose then
		logError("已经销毁了")

		return
	end

	if self.isEnable then
		return
	end

	if not self.isAwake then
		self:init(false)
	end

	if isSetData then
		self:setData(...)
	end

	self.isEnable = true
	self.isDisable = false

	self:_onBeforeEnable()
	self:onRegister()
	self:onEnable()
end

function QObject:enableWithData(...)
	self:enable(true, ...)
end

function QObject:setData(...)
	self:onSetData(...)
end

function QObject:disable()
	if self.isDispose then
		logError("已经销毁了")

		return
	end

	if not self.isEnable then
		return
	end

	self:_unregister()
	self:_onBeforeDisable()
	self:onDisable()
end

function QObject:_unregister()
	if not self.isEnable then
		return
	end

	self.isEnable = false
	self.isDisable = true

	self:cleanEventsByPos(1)
	self:cleanTimersByPos(1)
	self:onUnregister()
end

function QObject:dispose()
	if self.isDispose then
		logError("已经销毁")

		return
	end

	if not self.isAwake then
		logError("未初始化")

		return
	end

	if self.isEnable then
		self:disable()
	end

	self:_onBeforeDispose()
	self:onDispose()
end

function QObject:release()
	if self.isDispose then
		logError("已经销毁")

		return
	end

	self.isDispose = true

	xpcall(self._unregister, __G__TRACKBACK__, self)
	xpcall(self.cleanEventsByPos, __G__TRACKBACK__, self, 2)
	xpcall(self.cleanTimersByPos, __G__TRACKBACK__, self, 2)
	xpcall(self._releaseResources, __G__TRACKBACK__, self)

	self.isEnable = false
	self.isAwake = false
	self._initData = nil
	self.world = nil
end

function QObject:_releaseResources()
	if self.isAwake then
		xpcall(self._onBeforeRelease, __G__TRACKBACK__, self)
		xpcall(self.onRelease, __G__TRACKBACK__, self)
	end

	xpcall(self._onBeforeDestroy, __G__TRACKBACK__, self)
	xpcall(self.onDestroy, __G__TRACKBACK__, self)
end

function QObject:addEventCb(ctrlInstance, evtName, callback, cbObj, priority)
	if not ctrlInstance or not evtName or not callback then
		return
	end

	local t = self:getEventTbs()

	self:addEventCb2(t, ctrlInstance, evtName, callback, cbObj, priority)
end

function QObject:removeEventCb(ctrlInstance, evtName, callback, cbObj)
	if not ctrlInstance or not evtName or not callback then
		return
	end

	if not self._eventsDic then
		return
	end

	for k, t in pairs(self._eventsDic) do
		if self:removeEventCb2(t, ctrlInstance, evtName, callback, cbObj) then
			return true
		end
	end
end

function QObject:addEventCb2(eventTbs, ctrlInstance, evtName, callback, cbObj, priority)
	local count = #eventTbs

	for i = 1, count, 4 do
		if eventTbs[i] == ctrlInstance and eventTbs[i + 1] == evtName and eventTbs[i + 2] == callback and eventTbs[i + 3] == cbObj then
			return
		end
	end

	ctrlInstance:registerCallback(evtName, callback, cbObj, priority)

	eventTbs[count + 1] = ctrlInstance
	eventTbs[count + 2] = evtName
	eventTbs[count + 3] = callback
	eventTbs[count + 4] = cbObj
end

function QObject:removeEventCb2(eventTbs, ctrlInstance, evtName, callback, cbObj)
	if eventTbs then
		local count = #eventTbs

		for i = 1, count, 4 do
			if eventTbs[i] == ctrlInstance and eventTbs[i + 1] == evtName and eventTbs[i + 2] == callback and eventTbs[i + 3] == cbObj then
				local lastBase = count - 3

				if i < lastBase then
					eventTbs[i] = eventTbs[lastBase]
					eventTbs[i + 1] = eventTbs[lastBase + 1]
					eventTbs[i + 2] = eventTbs[lastBase + 2]
					eventTbs[i + 3] = eventTbs[lastBase + 3]
				end

				eventTbs[lastBase] = nil
				eventTbs[lastBase + 1] = nil
				eventTbs[lastBase + 2] = nil
				eventTbs[lastBase + 3] = nil

				ctrlInstance:unregisterCallback(evtName, callback, cbObj)

				return true
			end
		end
	end
end

function QObject:cleanEventsByPos(pos)
	local dic = self._eventsDic
	local eventTbs = dic and dic[pos]

	if eventTbs then
		local count = #eventTbs

		for i = 1, count, 4 do
			local ctrlInstance = eventTbs[i]
			local evtName = eventTbs[i + 1]
			local callback = eventTbs[i + 2]
			local cbObj = eventTbs[i + 3]

			eventTbs[i] = nil
			eventTbs[i + 1] = nil
			eventTbs[i + 2] = nil
			eventTbs[i + 3] = nil

			ctrlInstance:unregisterCallback(evtName, callback, cbObj)
		end
	end
end

function QObject:getEventTbs()
	self._eventsDic = self._eventsDic or {}

	return self:getEventsTbsByState()
end

function QObject:getEventsTbsByState()
	local key = self.isEnable and 1 or 2

	self._eventsDic[key] = self._eventsDic[key] or {}

	return self._eventsDic[key]
end

function QObject:setWorld(world)
	self.world = world
end

function QObject:runDelay(callback, cbObj, delay)
	local timerManager = self.world and self.world.timerMgr or QGameplayController.instance:getDefaultTimer()
	local handle = timerManager:scheduleDelay(callback, cbObj, delay, self._onTimerComplete, self)

	self:recordTimer(callback, cbObj, timerManager, handle)

	return handle
end

function QObject:_onTimerComplete(timerManager, handle)
	if not self._timersDic then
		return
	end

	for _, timers in pairs(self._timersDic) do
		local count = #timers

		for i = 1, count, 4 do
			if timers[i + 2] == timerManager and timers[i + 3] == handle then
				local lastBase = count - 3

				if i < lastBase then
					timers[i] = timers[lastBase]
					timers[i + 1] = timers[lastBase + 1]
					timers[i + 2] = timers[lastBase + 2]
					timers[i + 3] = timers[lastBase + 3]
				end

				timers[lastBase] = nil
				timers[lastBase + 1] = nil
				timers[lastBase + 2] = nil
				timers[lastBase + 3] = nil

				return
			end
		end
	end
end

function QObject:runRepeat(callback, cbObj, interval, bMaxOncePerFrame)
	local timerManager = self.world and self.world.timerMgr or QGameplayController.instance:getDefaultTimer()
	local handle = timerManager:scheduleRepeat(callback, cbObj, interval, bMaxOncePerFrame)

	self:recordTimer(callback, cbObj, timerManager, handle)

	return handle
end

function QObject:cancelTask(callback, cbObj)
	if not self._timersDic then
		return
	end

	for k, t in pairs(self._timersDic) do
		if self:cancelTask2(t, callback, cbObj) then
			return true
		end
	end
end

function QObject:recordTimer(callback, cbObj, timerManager, handle)
	local t = self:getTimerTbs()
	local count = #t

	t[count + 1] = callback
	t[count + 2] = cbObj
	t[count + 3] = timerManager
	t[count + 4] = handle
end

function QObject:cancelTask2(t, callback, cbObj)
	if not t then
		return
	end

	local count = #t

	for i = 1, count, 4 do
		if t[i + 1] == cbObj and t[i] == callback then
			local timerManager = t[i + 2]
			local handle = t[i + 3]
			local lastBase = count - 3

			if i < lastBase then
				t[i] = t[lastBase]
				t[i + 1] = t[lastBase + 1]
				t[i + 2] = t[lastBase + 2]
				t[i + 3] = t[lastBase + 3]
			end

			t[lastBase] = nil
			t[lastBase + 1] = nil
			t[lastBase + 2] = nil
			t[lastBase + 3] = nil

			timerManager:cancel(handle)

			return true
		end
	end
end

function QObject:cleanTimersByPos(pos)
	local dic = self._timersDic
	local t = dic and dic[pos]

	if t then
		local count = #t

		if count > 0 then
			for i = 1, count, 4 do
				local timerManager = t[i + 2]
				local handle = t[i + 3]

				t[i] = nil
				t[i + 1] = nil
				t[i + 2] = nil
				t[i + 3] = nil

				timerManager:cancel(handle)
			end
		end
	end
end

function QObject:getTimerTbs()
	self._timersDic = self._timersDic or {}

	return self:getTimersByState()
end

function QObject:getTimersByState()
	local key = self.isEnable and 1 or 2

	self._timersDic[key] = self._timersDic[key] or {}

	return self._timersDic[key]
end

return QObject
