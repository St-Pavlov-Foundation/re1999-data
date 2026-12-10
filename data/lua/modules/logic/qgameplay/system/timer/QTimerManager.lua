-- chunkname: @modules/logic/qgameplay/system/timer/QTimerManager.lua

module("modules.logic.qgameplay.system.timer.QTimerManager", package.seeall)

local QTimerManager = class("QTimerManager", QComponent)

function QTimerManager:onInitialize()
	self.INVALID_TIMER_ID = -1
	self._timers = {}
	self._activeHeap = {}
	self._frameTimers = {}
	self._frameTimerHead = 1
	self._frameTimersNeedSort = false
	self._pendingTimers = {}
	self._rescheduledTimers = {}
	self._timerPool = {}
	self._maxTimerPoolSize = 256
	self._nextId = 1
	self.elapsedTime = 0
	self._isTicking = false
	self._lastTickFrame = -1
	self._callbackCountThisTick = 0
	self.deltaTime = 0
	self.maxChaseFrameCount = 10
	self.maxCallbackCountPerTick = 1000
end

function QTimerManager:onRelease()
	self:clearAll()
	tabletool.clear(self._timerPool)
end

function QTimerManager:tick(dt)
	if self._isTicking or self._lastTickFrame == Time.frameCount or not self:_isValidTime(dt) or dt == 0 then
		return
	end

	self.deltaTime = dt
	self.elapsedTime = self.elapsedTime + dt
	self._callbackCountThisTick = 0
	self._isTicking = true

	if self._frameTimersNeedSort then
		table.sort(self._frameTimers, self._compareTimers)

		self._frameTimersNeedSort = false
	end

	local maxCallbackCount = self.maxCallbackCountPerTick

	while maxCallbackCount <= 0 or maxCallbackCount > self._callbackCountThisTick do
		local frameTimer = self:_peekFrameTimer()
		local timer = self._activeHeap[1]
		local fromFrameQueue = frameTimer ~= nil and (timer == nil or frameTimer.expireTime < timer.expireTime or frameTimer.expireTime == timer.expireTime and frameTimer.id < timer.id)

		if fromFrameQueue then
			timer = frameTimer
		end

		if not timer or timer.expireTime > self.elapsedTime then
			break
		end

		if fromFrameQueue then
			self._frameTimerHead = self._frameTimerHead + 1
			timer.inQueue = false
		else
			self:_removeHeapAt(1)
		end

		if timer.isFrameLoop and timer.remainingCount < 0 then
			self:_executeFrameLoopTimer(timer)
		else
			self:_executeExpiredTimer(timer)
		end
	end

	self._isTicking = false
	self._lastTickFrame = Time.frameCount

	self:_compactFrameTimers()
	self:_reinsertRepeatingTimers()
	self:_activatePendingTimers()
end

function QTimerManager:add(interval, callback, cbObj, repeatCount, bMaxOncePerFrame, firstDelay)
	if firstDelay == nil then
		firstDelay = interval
	end

	return self:_add(callback, cbObj, interval, firstDelay, repeatCount, bMaxOncePerFrame)
end

function QTimerManager:addDelay(delayTime, callback, cbObj)
	return self:_add(callback, cbObj, 0, delayTime, 1, true)
end

function QTimerManager:addDelayLoop(delayTime, callback, cbObj, repeatCount, bMaxOncePerFrame)
	return self:_add(callback, cbObj, delayTime, delayTime, repeatCount, bMaxOncePerFrame)
end

function QTimerManager:scheduleDelay(callback, cbObj, delayTime, completeCallback, completeObj)
	return self:_add(callback, cbObj, 0, delayTime, 1, true, completeCallback, completeObj)
end

function QTimerManager:scheduleRepeat(callback, cbObj, interval, bMaxOncePerFrame)
	return self:add(interval, callback, cbObj, -1, bMaxOncePerFrame)
end

function QTimerManager:cancel(handle)
	self:remove(handle)
end

function QTimerManager:remove(id)
	local timer = self._timers[id]

	if not timer then
		return
	end

	if timer.heapIndex > 0 then
		self:_removeHeapAt(timer.heapIndex)
	end

	self._timers[id] = nil

	if not timer.inQueue and not timer.isExecuting then
		self:_recycleTimer(timer)
	end
end

function QTimerManager:clearAll()
	self._timers = {}
	self._activeHeap = {}
	self._frameTimers = {}
	self._frameTimerHead = 1
	self._frameTimersNeedSort = false
	self._pendingTimers = {}
	self._rescheduledTimers = {}
end

function QTimerManager:isActive(id)
	return self._timers[id] ~= nil
end

function QTimerManager:getRemaining(id)
	local timer = self._timers[id]

	if not timer then
		return -1
	end

	return timer.pendingDelay or math.max(timer.expireTime - self.elapsedTime, 0)
end

function QTimerManager:_isEarlier(a, b)
	if a.expireTime == b.expireTime then
		return a.id < b.id
	end

	return a.expireTime < b.expireTime
end

function QTimerManager:_executeFrameLoopTimer(timer)
	self._callbackCountThisTick = self._callbackCountThisTick + 1
	timer.isExecuting = true

	xpcall(timer.callback, __G__TRACKBACK__, timer.cbObj, self.deltaTime)

	timer.isExecuting = false

	if self._timers[timer.id] ~= timer then
		self:_recycleTimer(timer)

		return
	end

	timer.expireTime = self.elapsedTime
	timer.inQueue = true

	local timers = self._rescheduledTimers

	timers[#timers + 1] = timer
end

function QTimerManager:_executeExpiredTimer(timer)
	local dueCount = 1

	if timer.interval > 0 then
		dueCount = math.floor((self.elapsedTime - timer.expireTime) / timer.interval) + 1

		if timer.expireTime + dueCount * timer.interval <= self.elapsedTime then
			dueCount = dueCount + 1
		end
	end

	local chaseCount = timer.bMaxOncePerFrame and 1 or dueCount

	if self.maxChaseFrameCount > 0 then
		chaseCount = math.min(chaseCount, self.maxChaseFrameCount)
	end

	local invokeCount = math.min(chaseCount, self:_getRemainingCallbackBudget())

	if timer.remainingCount > 0 then
		invokeCount = math.min(invokeCount, timer.remainingCount)
	end

	local callbackDt = timer.bMaxOncePerFrame and self.deltaTime or timer.interval

	timer.isExecuting = true

	for _ = 1, invokeCount do
		if timer.remainingCount > 0 then
			timer.remainingCount = timer.remainingCount - 1
		end

		self._callbackCountThisTick = self._callbackCountThisTick + 1

		xpcall(timer.callback, __G__TRACKBACK__, timer.cbObj, callbackDt)

		if self._timers[timer.id] ~= timer then
			timer.isExecuting = false

			self:_recycleTimer(timer)

			return
		end
	end

	if timer.remainingCount == 0 then
		local timerId = timer.id
		local completeCallback = timer.completeCallback
		local completeObj = timer.completeObj

		self:remove(timerId)

		timer.isExecuting = false

		self:_recycleTimer(timer)

		if completeCallback then
			xpcall(completeCallback, __G__TRACKBACK__, completeObj, self, timerId)
		end

		return
	end

	timer.isExecuting = false

	if timer.interval == 0 then
		timer.expireTime = self.elapsedTime
	else
		local advanceCount = timer.bMaxOncePerFrame and dueCount or invokeCount

		timer.expireTime = timer.expireTime + advanceCount * timer.interval
	end

	timer.inQueue = true

	local timers = self._rescheduledTimers

	timers[#timers + 1] = timer
end

function QTimerManager:_add(callback, cbObj, interval, firstDelay, repeatCount, bMaxOncePerFrame, completeCallback, completeObj)
	repeatCount = repeatCount == nil and -1 or repeatCount

	if not self:_isValidTime(interval) or not self:_isValidTime(firstDelay) or repeatCount % 1 ~= 0 or repeatCount < -1 then
		logError(string.format("QTimerManager 注册参数无效: callback=%s, interval=%s, firstDelay=%s, repeatCount=%s", tostring(callback), tostring(interval), tostring(firstDelay), tostring(repeatCount)))

		return self.INVALID_TIMER_ID
	end

	if repeatCount == 0 then
		return self.INVALID_TIMER_ID
	end

	local id = self._nextId

	self._nextId = id + 1

	local timer = self:_acquireTimer()

	timer.id = id
	timer.callback = callback
	timer.cbObj = cbObj
	timer.completeCallback = completeCallback
	timer.completeObj = completeObj
	timer.interval = interval
	timer.remainingCount = repeatCount
	timer.isFrameLoop = interval == 0 and repeatCount ~= 1
	timer.bMaxOncePerFrame = interval == 0 or bMaxOncePerFrame == true
	timer.heapIndex = 0
	timer.inQueue = false
	timer.isExecuting = false
	timer.pendingDelay = nil
	timer.expireTime = nil
	self._timers[id] = timer

	if self._lastTickFrame ~= Time.frameCount then
		timer.pendingDelay = firstDelay
		timer.inQueue = true

		local pending = self._pendingTimers

		pending[#pending + 1] = timer
	else
		timer.expireTime = self.elapsedTime + firstDelay

		self:_insertScheduledTimer(timer)
	end

	return id
end

function QTimerManager:_acquireTimer()
	local pool = self._timerPool
	local count = #pool

	if count > 0 then
		local timer = pool[count]

		pool[count] = nil

		return timer
	end

	return {}
end

function QTimerManager:_recycleTimer(timer)
	local pool = self._timerPool

	if #pool >= self._maxTimerPoolSize then
		return
	end

	timer.id = nil
	timer.callback = nil
	timer.cbObj = nil
	timer.completeCallback = nil
	timer.completeObj = nil
	timer.pendingDelay = nil
	timer.expireTime = nil
	timer.inQueue = false
	timer.isExecuting = false
	timer.heapIndex = 0
	pool[#pool + 1] = timer
end

function QTimerManager:_isValidTime(value)
	return type(value) == "number" and value >= 0 and value < math.huge
end

function QTimerManager:_getRemainingCallbackBudget()
	if self.maxCallbackCountPerTick <= 0 then
		return math.huge
	end

	return math.max(self.maxCallbackCountPerTick - self._callbackCountThisTick, 0)
end

function QTimerManager:_activatePendingTimers()
	local pendingTimers = self._pendingTimers

	for i = 1, #pendingTimers do
		local timer = pendingTimers[i]

		pendingTimers[i] = nil
		timer.inQueue = false

		if self._timers[timer.id] == timer then
			timer.expireTime = self.elapsedTime + timer.pendingDelay
			timer.pendingDelay = nil

			self:_insertScheduledTimer(timer)
		else
			self:_recycleTimer(timer)
		end
	end
end

function QTimerManager:_reinsertRepeatingTimers()
	local timers = self._rescheduledTimers
	local validTimers = self._timers

	for i = 1, #timers do
		local timer = timers[i]

		timers[i] = nil
		timer.inQueue = false

		if validTimers[timer.id] == timer then
			self:_insertScheduledTimer(timer)
		else
			self:_recycleTimer(timer)
		end
	end
end

function QTimerManager:_insertScheduledTimer(timer)
	if not timer.isFrameLoop or timer.expireTime > self.elapsedTime then
		self:_insertHeap(timer)

		return
	end

	local timers = self._frameTimers
	local last = timers[#timers]

	if last and (timer.expireTime < last.expireTime or timer.expireTime == last.expireTime and timer.id < last.id) then
		self._frameTimersNeedSort = true
	end

	timer.inQueue = true
	timers[#timers + 1] = timer
end

function QTimerManager._compareTimers(a, b)
	return a.expireTime < b.expireTime or a.expireTime == b.expireTime and a.id < b.id
end

function QTimerManager:_peekFrameTimer()
	local timers = self._frameTimers

	while self._frameTimerHead <= #timers do
		local timer = timers[self._frameTimerHead]

		if self._timers[timer.id] == timer then
			return timer
		end

		timer.inQueue = false

		self:_recycleTimer(timer)

		self._frameTimerHead = self._frameTimerHead + 1
	end
end

function QTimerManager:_compactFrameTimers()
	local timers, count = self._frameTimers, 0
	local previousCount = #timers

	for index = self._frameTimerHead, previousCount do
		local timer = timers[index]

		if self._timers[timer.id] == timer then
			count = count + 1
			timers[count] = timer
		else
			timer.inQueue = false

			self:_recycleTimer(timer)
		end
	end

	for index = count + 1, previousCount do
		timers[index] = nil
	end

	self._frameTimerHead = 1
end

function QTimerManager:_insertHeap(timer)
	local index = #self._activeHeap + 1

	self._activeHeap[index] = timer
	timer.heapIndex = index

	self:_heapifyUp(index)
end

function QTimerManager:_removeHeapAt(index)
	local heap = self._activeHeap
	local last = heap[#heap]

	heap[index].heapIndex = 0
	heap[#heap] = nil

	if index <= #heap then
		heap[index] = last
		last.heapIndex = index

		local parent = math.floor(index / 2)

		if index > 1 and self:_isEarlier(last, heap[parent]) then
			self:_heapifyUp(index)
		else
			self:_heapifyDown(index)
		end
	end
end

function QTimerManager:_heapifyUp(index)
	local heap = self._activeHeap

	while index > 1 do
		local parent = math.floor(index / 2)

		if not self:_isEarlier(heap[index], heap[parent]) then
			break
		end

		self:_swapHeapNode(index, parent)

		index = parent
	end
end

function QTimerManager:_heapifyDown(index)
	local heap = self._activeHeap
	local count = #heap

	while true do
		local earliest = index
		local left = index * 2
		local right = left + 1

		if left <= count and self:_isEarlier(heap[left], heap[earliest]) then
			earliest = left
		end

		if right <= count and self:_isEarlier(heap[right], heap[earliest]) then
			earliest = right
		end

		if earliest == index then
			return
		end

		self:_swapHeapNode(index, earliest)

		index = earliest
	end
end

function QTimerManager:_swapHeapNode(a, b)
	local heap = self._activeHeap

	heap[a], heap[b] = heap[b], heap[a]
	heap[a].heapIndex = a
	heap[b].heapIndex = b
end

return QTimerManager
