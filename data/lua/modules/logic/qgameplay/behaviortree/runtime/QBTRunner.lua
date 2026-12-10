-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTRunner.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTRunner", package.seeall)

local QBTRunner = class("QBTRunner", QComponent)
local TICK_TOLERANCE = 1e-09

function QBTRunner:onInitData(treeOrRoot, options)
	options = options or {}
	self.owner = options.owner
	self.blackboard = options.blackboard or QBTBlackboard.New(options.blackboardValues)

	local tree = isTypeOf(treeOrRoot, QBTTree) and treeOrRoot or QBTTree.New(treeOrRoot)

	self.instance = QBTInstance.New(tree, self)
	self.search = QBTSearch.New(self)
	self.executionMode = options.executionMode or QBTDefine.ExecutionMode.SingleRun
	self.state = QBTDefine.RunnerState.Inactive
	self._onCompletedCallback = options.onCompletedCallback
	self._onCompletedObj = options.onCompletedObj
	self._pendingStartRoot = false
	self._deferLoopToNextTick = false
	self._pendingEnterNode = nil
	self._abortReqDecorator = nil
	self._abortReqPriority = math.huge
	self._finishedTask = nil
	self._finishedResult = nil
	self._pendingStopMode = nil
	self._pendingRemoveMap = {}
	self._pendingRemoveList = {}
	self._parallelRunners = nil
	self._activeParallelNode = nil
	self._activeParallelRunner = nil
	self._waitingParallelNode = nil
	self._waitingParallelResult = nil
	self._startingTask = nil
	self._syncTaskResult = nil
	self._callbackDepth = 0
	self._tickId = 0
	self._serviceRevision = 0
	self._sleepStates = {}
	self._isSleeping = false
end

function QBTRunner:onEnable()
	self:_wake()

	self.state = QBTDefine.RunnerState.Running
	self._pendingStartRoot = true

	self:executeCallback(self._onEnableFlow, self)
end

function QBTRunner:_onEnableFlow()
	self.search:startObserving()

	if not self.instance.tree.root.startTickGroup then
		self:_processExecution(nil)
	end
end

function QBTRunner:tick(tickGroup, dt)
	if self._deferLoopToNextTick then
		self._deferLoopToNextTick = false
		self._pendingStartRoot = true

		self:_wake()
	end

	local sleep = self._sleepStates[tickGroup]

	if sleep and sleep.sleeping then
		local elapsed = sleep.elapsed + dt

		if sleep.remaining - elapsed > TICK_TOLERANCE then
			sleep.elapsed = elapsed

			return
		end

		self:_wake()
	end

	if self:isTreeActive() and self:executeCallback(self._tickNodes, self, tickGroup, dt) then
		self:_trySleep(tickGroup)
	end
end

function QBTRunner:onDisable()
	self:stopTree(QBTDefine.StopMode.Forced)
end

function QBTRunner:onRelease()
	self.state = QBTDefine.RunnerState.Stopped

	self.search:stopObserving()
	self:_releaseParallelRunners()
	self.instance:reset()

	self.owner = nil
	self.blackboard = nil
	self.instance = nil
	self.search = nil
	self._onCompletedCallback = nil
	self._onCompletedObj = nil
	self._pendingEnterNode = nil
	self._abortReqDecorator = nil
	self._finishedTask = nil
	self._finishedResult = nil
	self._pendingStopMode = nil
	self._pendingRemoveMap = nil
	self._pendingRemoveList = nil
	self._sleepStates = nil
end

function QBTRunner:isTreeActive()
	return self.state == QBTDefine.RunnerState.Running or self.state == QBTDefine.RunnerState.Stopping
end

function QBTRunner:_trySleep(tickGroup)
	if self.state ~= QBTDefine.RunnerState.Running or self._pendingStopMode or self._abortReqDecorator or self._finishedTask or self._pendingStartRoot or self._pendingEnterNode or self._deferLoopToNextTick or self._activeParallelRunner then
		return
	end

	local instance = self.instance
	local activeTask = instance.activeTask

	if activeTask and activeTask.tickGroup == tickGroup then
		return
	end

	local remaining = math.huge
	local activeServices = instance.activeServices
	local serviceMemory = instance.serviceMemory

	for index = 1, #activeServices do
		local service = activeServices[index]

		if service.tickGroup == tickGroup then
			local memory = serviceMemory[service]
			local left = memory.nextTickDelay - memory.elapsed

			if left < remaining then
				remaining = left
			end
		end
	end

	local sleep = self._sleepStates[tickGroup]

	if not sleep then
		sleep = {}
		self._sleepStates[tickGroup] = sleep
	end

	sleep.sleeping = true
	sleep.remaining = remaining
	sleep.elapsed = 0
	self._isSleeping = true
end

function QBTRunner:_wake()
	if not self._isSleeping then
		return
	end

	self._isSleeping = false

	local instance = self.instance
	local activeServices = instance.activeServices
	local serviceMemory = instance.serviceMemory

	for tickGroup, sleep in pairs(self._sleepStates) do
		if sleep.sleeping then
			sleep.sleeping = false

			local elapsed = sleep.elapsed

			if elapsed > 0 then
				for index = 1, #activeServices do
					local service = activeServices[index]

					if service.tickGroup == tickGroup then
						local memory = serviceMemory[service]

						memory.elapsed = memory.elapsed + elapsed
					end
				end
			end
		end
	end
end

function QBTRunner:_tickNodes(tickGroup, dt)
	self._tickId = self._tickId + 1

	local serviceRevision = self._serviceRevision

	self:_tickServices(tickGroup, dt)
	self:_processExecution(tickGroup)

	if self._serviceRevision ~= serviceRevision and self:isTreeActive() then
		self:_tickServices(tickGroup, dt)
		self:_processExecution(tickGroup)
	end

	if self._activeParallelRunner and self:isTreeActive() then
		self._activeParallelRunner:tick(tickGroup, dt)
		self:_processExecution(tickGroup)
	end

	local instance = self.instance
	local activeTask = instance.activeTask

	if not activeTask or activeTask.tickGroup ~= tickGroup or self._pendingStopMode then
		return
	end

	if instance.taskState == QBTDefine.NodeState.Executing then
		local result = activeTask:onTick(instance.taskContext, dt)

		if result ~= QBTDefine.NodeResult.InProgress then
			instance.taskContext:finish(result)
			self:_processExecution(tickGroup)
		end
	elseif instance.taskState == QBTDefine.NodeState.Aborting then
		activeTask:onAbortTick(instance.taskContext, dt)
		self:_processExecution(tickGroup)
	end
end

function QBTRunner:requestDecoratorAbort(decorator)
	if self.state ~= QBTDefine.RunnerState.Running or self._pendingStopMode then
		return
	end

	local priority = self.instance.tree.decoratorCompileInfo[decorator].executionIndex

	if not self._abortReqDecorator or priority < self._abortReqPriority then
		self._abortReqDecorator = decorator
		self._abortReqPriority = priority
	end

	self:_wake()
end

function QBTRunner:_completeActiveTask(status)
	local instance = self.instance
	local task = instance.activeTask
	local ctx = instance.taskContext

	instance.taskState = QBTDefine.NodeState.Inactive
	instance.activeTask = nil

	ctx:_cancelBindings()
	task:onFinish(ctx, status)
	ctx:clear()

	if self._startingTask == task then
		self._syncTaskResult = status

		return
	end

	if not self:_handleSimpleParallelMainFinished(task, status) then
		self._finishedTask = task
		self._finishedResult = status
	end

	self:_wake()
end

function QBTRunner:_completeAbortingTask()
	local instance = self.instance
	local task = instance.activeTask
	local ctx = instance.taskContext

	instance.taskState = QBTDefine.NodeState.Inactive
	instance.activeTask = nil

	ctx:_cancelBindings()
	task:onFinish(ctx, QBTDefine.NodeResult.Aborted)
	ctx:clear()
	self:_wake()
end

function QBTRunner:_processExecution(tickGroup)
	local hasLooped = false

	while self:isTreeActive() do
		if self._pendingStopMode then
			local stopMode = self._pendingStopMode

			self._pendingStopMode = nil

			self:_beginStopTree(stopMode)

			if self.state ~= QBTDefine.RunnerState.Stopping then
				return
			end
		end

		if self.instance.taskState == QBTDefine.NodeState.Aborting then
			return
		end

		if self.state == QBTDefine.RunnerState.Stopping then
			self:_finishStopTree()

			return
		end

		if self._abortReqDecorator then
			local decorator = self._abortReqDecorator

			self._abortReqDecorator = nil
			self._abortReqPriority = math.huge

			if self:_handleDecoratorAbort(decorator, tickGroup, hasLooped) then
				hasLooped = true
			end
		elseif self._finishedTask then
			local task = self._finishedTask
			local result = self._finishedResult

			self._finishedTask = nil
			self._finishedResult = nil

			local info = self.instance.tree.nodeCompileInfo[task]

			if not info.parent then
				self:_onRootFinished(result, tickGroup, hasLooped)

				hasLooped = true
			elseif self:_searchFrom(info.parent, info.childIndex, result, tickGroup, hasLooped) then
				hasLooped = true
			end
		elseif self._pendingEnterNode then
			local enterNode = self._pendingEnterNode

			if enterNode.startTickGroup and enterNode.startTickGroup ~= tickGroup then
				return
			end

			self._pendingEnterNode = nil

			if self:_resumeEnterNode(enterNode, tickGroup, hasLooped) then
				hasLooped = true
			end
		elseif self._pendingStartRoot then
			local root = self.instance.tree.root

			if root.startTickGroup and root.startTickGroup ~= tickGroup then
				return
			end

			self._pendingStartRoot = false
			hasLooped = true

			self:_startFromRoot(tickGroup, true)
		else
			return
		end
	end
end

function QBTRunner:_handleDecoratorAbort(decorator, tickGroup, hasLooped)
	local isSelf = self.search:canAbortSelf(decorator)
	local isLower = not isSelf and self.search:canAbortLowerPriority(decorator)

	if not isSelf and not isLower then
		return false
	end

	local info = self.instance.tree.decoratorCompileInfo[decorator]

	if not self:_abortActiveTask(false) then
		self._abortReqDecorator = decorator
		self._abortReqPriority = info.executionIndex

		return false
	end

	if self._finishedTask and self.instance.tree:isInBranch(self._finishedTask, info.parent) then
		self._finishedTask = nil
		self._finishedResult = nil
	end

	self._pendingEnterNode = nil

	self:_deactivateUpTo(info.parent, false)

	local prevChild = info.childIndex > 1 and info.childIndex - 1 or nil
	local lastResult

	if prevChild then
		lastResult = isTypeOf(info.parent, QBTNode_Sequence) and QBTDefine.NodeResult.Succeeded or QBTDefine.NodeResult.Failed
	end

	return self:_searchFrom(info.parent, prevChild, lastResult, tickGroup, hasLooped)
end

function QBTRunner:_startFromRoot(tickGroup, hasLooped)
	local root = self.instance.tree.root
	local info = self.instance.tree.nodeCompileInfo[root]

	if info.isComposite then
		self:_enterComposite(root)

		if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
			return hasLooped
		end

		return self:_searchFrom(root, nil, nil, tickGroup, hasLooped)
	end

	self:_flushPendingRemoveServices()

	local isRunning = self:_startTask(root, nil)

	if isRunning or self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
		return hasLooped
	end

	self:_onRootFinished(self._syncTaskResult, tickGroup, hasLooped)

	return true
end

function QBTRunner:_resumeEnterNode(node, tickGroup, hasLooped)
	local info = self.instance.tree.nodeCompileInfo[node]

	if info.parent and not self.search:canActivateChild(info.parent, info.childIndex) then
		return self:_searchFrom(info.parent, info.childIndex, QBTDefine.NodeResult.Failed, tickGroup, hasLooped)
	end

	if info.isComposite then
		self:_enterComposite(node)

		if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
			return hasLooped
		end

		return self:_searchFrom(node, nil, nil, tickGroup, hasLooped)
	end

	self:_flushPendingRemoveServices()

	local isRunning = self:_startTask(node, info.parent)

	if isRunning or self._waitingParallelNode or self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
		return hasLooped
	end

	if not info.parent then
		self:_onRootFinished(self._syncTaskResult, tickGroup, hasLooped)

		return true
	end

	return self:_searchFrom(info.parent, info.childIndex, self._syncTaskResult, tickGroup, hasLooped)
end

function QBTRunner:_searchFrom(composite, prevChild, lastResult, tickGroup, hasLooped)
	local instance = self.instance
	local tree = instance.tree
	local childIndexMap = instance.compositeChildIndex
	local compileInfos = tree.nodeCompileInfo

	while composite do
		if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
			return hasLooped
		end

		local childIndex, compResult = composite:getNextChild(prevChild, lastResult)

		while childIndex do
			if self.search:canActivateChild(composite, childIndex) then
				break
			end

			prevChild = childIndex
			lastResult = QBTDefine.NodeResult.Failed
			childIndex, compResult = composite:getNextChild(prevChild, lastResult)
		end

		if childIndex then
			childIndexMap[composite] = childIndex
			instance.activeBranchNode = composite

			local childNode = composite.children[childIndex].node

			if childNode.startTickGroup and childNode.startTickGroup ~= tickGroup then
				self:_flushPendingRemoveServices()

				self._pendingEnterNode = childNode

				return hasLooped
			end

			local childInfo = compileInfos[childNode]

			if childInfo.isComposite then
				self:_enterComposite(childNode)

				if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
					return hasLooped
				end

				composite = childNode
				prevChild = nil
				lastResult = nil
			else
				self:_flushPendingRemoveServices()

				local isRunning = self:_startTask(childNode, composite)

				if isRunning or self._waitingParallelNode or self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
					return hasLooped
				end

				prevChild = childIndex
				lastResult = self._syncTaskResult
			end
		else
			childIndexMap[composite] = nil

			if composite == tree.root then
				instance.activeBranchNode = nil

				if self.executionMode == QBTDefine.ExecutionMode.Looped then
					if hasLooped then
						self:_flushPendingRemoveServices()

						self._deferLoopToNextTick = true

						return true
					end

					if composite.startTickGroup and composite.startTickGroup ~= tickGroup then
						self:_flushPendingRemoveServices()

						self._pendingStartRoot = true

						return hasLooped
					end

					hasLooped = true

					self:_enterComposite(composite)

					if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
						return hasLooped
					end

					prevChild = nil
					lastResult = nil
				else
					self:_markServicesPendingRemove(composite)
					self:_flushPendingRemoveServices()
					self:_finishSingleRun()

					return hasLooped
				end
			else
				self:_markServicesPendingRemove(composite)

				if compileInfos[composite].isSimpleParallel and self._activeParallelNode == composite then
					self:_stopParallelRunner(true)
				end

				local info = compileInfos[composite]

				composite = info.parent
				prevChild = info.childIndex
				lastResult = compResult
				instance.activeBranchNode = composite
			end
		end
	end

	return hasLooped
end

function QBTRunner:_onRootFinished(result, tickGroup, hasLooped)
	if self.executionMode == QBTDefine.ExecutionMode.Looped then
		if hasLooped then
			self:_flushPendingRemoveServices()

			self._deferLoopToNextTick = true
		else
			self._pendingStartRoot = true
		end
	else
		self:_flushPendingRemoveServices()
		self:_finishSingleRun()
	end
end

function QBTRunner:_finishSingleRun()
	self.search:stopObserving()
	tabletool.clear(self.instance.serviceMemory)

	self.state = QBTDefine.RunnerState.Completed

	if self._onCompletedCallback then
		self._onCompletedCallback(self._onCompletedObj, self)
	end
end

function QBTRunner:_deactivateUpTo(stopComposite, includeStop)
	local instance = self.instance
	local compileInfos = instance.tree.nodeCompileInfo
	local childIndexMap = instance.compositeChildIndex
	local node = instance.activeBranchNode

	while node do
		if node == stopComposite and not includeStop then
			childIndexMap[node] = nil

			return
		end

		childIndexMap[node] = nil

		if node ~= instance.tree.root or self.executionMode ~= QBTDefine.ExecutionMode.Looped or includeStop then
			self:_markServicesPendingRemove(node)
		end

		if compileInfos[node].isSimpleParallel and self._activeParallelNode == node then
			self:_stopParallelRunner(true)
		end

		local parent = compileInfos[node].parent

		if node == stopComposite then
			instance.activeBranchNode = parent

			return
		end

		node = parent
		instance.activeBranchNode = node
	end
end

function QBTRunner:_startTask(task, parentComposite)
	local instance = self.instance
	local runId = instance.taskRunId + 1

	instance.taskRunId = runId
	instance.activeTask = task
	instance.taskState = QBTDefine.NodeState.Executing

	local ctx = instance.taskContext

	ctx:setData(self, task, runId)

	self._startingTask = task
	self._syncTaskResult = nil

	local status = task:onStart(ctx)

	self._startingTask = nil

	if instance.taskRunId ~= runId or instance.taskState ~= QBTDefine.NodeState.Executing then
		local syncResult = self._syncTaskResult

		if syncResult ~= nil and parentComposite and self.instance.tree.nodeCompileInfo[parentComposite].isSimpleParallel and self:_handleSimpleParallelSyncMain(parentComposite, syncResult) then
			return false
		end

		return false
	end

	if status ~= QBTDefine.NodeResult.InProgress then
		self._startingTask = task

		ctx:finish(status)

		self._startingTask = nil

		if parentComposite and self.instance.tree.nodeCompileInfo[parentComposite].isSimpleParallel and self:_handleSimpleParallelSyncMain(parentComposite, self._syncTaskResult) then
			return false
		end

		return false
	end

	if parentComposite and self.instance.tree.nodeCompileInfo[parentComposite].isSimpleParallel then
		self:_startParallelRunner(parentComposite, QBTDefine.ExecutionMode.Looped)
	end

	return true
end

function QBTRunner:_abortActiveTask(forced)
	local instance = self.instance
	local task = instance.activeTask

	if not task then
		return true
	end

	local ctx = instance.taskContext

	if forced then
		instance.taskState = QBTDefine.NodeState.Inactive
		instance.activeTask = nil

		ctx:_cancelBindings()
		task:onFinish(ctx, QBTDefine.NodeResult.Aborted)
		ctx:clear()

		return true
	end

	if instance.taskState == QBTDefine.NodeState.Aborting then
		return false
	end

	instance.taskState = QBTDefine.NodeState.Aborting

	ctx:_cancelBindings()

	local result = task:onAbort(ctx)

	assert(result == QBTDefine.NodeResult.Aborted or result == QBTDefine.NodeResult.InProgress, "onAbort 必须返回 Aborted 或 InProgress")

	if instance.activeTask ~= task then
		return true
	end

	if result == QBTDefine.NodeResult.Aborted then
		instance.taskState = QBTDefine.NodeState.Inactive
		instance.activeTask = nil

		ctx:_cancelBindings()
		task:onFinish(ctx, QBTDefine.NodeResult.Aborted)
		ctx:clear()

		return true
	end

	return false
end

function QBTRunner:_startParallelRunner(spNode, mode)
	if not self._parallelRunners then
		self._parallelRunners = {}
	end

	local subRunner = self._parallelRunners[spNode]

	if not subRunner then
		subRunner = QBTRunner.New(spNode.children[2].node, {
			owner = self.owner,
			blackboard = self.blackboard,
			executionMode = mode,
			onCompletedCallback = self._onParallelBackgroundCompleted,
			onCompletedObj = self
		})

		subRunner:setWorld(self.world)

		self._parallelRunners[spNode] = subRunner
	end

	subRunner.executionMode = mode
	self._activeParallelNode = spNode
	self._activeParallelRunner = subRunner

	if subRunner.isEnable then
		subRunner:disable()
	end

	subRunner:enable()
end

function QBTRunner:_stopParallelRunner(forced)
	local subRunner = self._activeParallelRunner

	self._activeParallelNode = nil
	self._activeParallelRunner = nil
	self._waitingParallelNode = nil
	self._waitingParallelResult = nil

	if subRunner and subRunner.isEnable then
		subRunner:stopTree(forced and QBTDefine.StopMode.Forced or QBTDefine.StopMode.Safe)
		subRunner:disable()
	end
end

function QBTRunner:_handleSimpleParallelSyncMain(spNode, status)
	if status == QBTDefine.NodeResult.Succeeded and spNode.finishMode == QBTDefine.SimpleParallelMode.Delayed then
		self._waitingParallelNode = spNode
		self._waitingParallelResult = status

		self:_startParallelRunner(spNode, QBTDefine.ExecutionMode.SingleRun)

		return self._waitingParallelNode ~= nil
	end

	return false
end

function QBTRunner:_handleSimpleParallelMainFinished(task, status)
	local info = self.instance.tree.nodeCompileInfo[task]
	local parent = info.parent

	if not parent or not self.instance.tree.nodeCompileInfo[parent].isSimpleParallel then
		return false
	end

	if parent.finishMode == QBTDefine.SimpleParallelMode.Delayed and self._activeParallelRunner and self._activeParallelRunner:isTreeActive() then
		self._waitingParallelNode = parent
		self._waitingParallelResult = status
		self._activeParallelRunner.executionMode = QBTDefine.ExecutionMode.SingleRun

		return true
	end

	self:_stopParallelRunner(true)

	return false
end

function QBTRunner:_onParallelBackgroundCompleted()
	if not self._waitingParallelNode then
		return
	end

	local spNode = self._waitingParallelNode
	local result = self._waitingParallelResult

	self._waitingParallelNode = nil
	self._waitingParallelResult = nil
	self._activeParallelNode = nil
	self._activeParallelRunner = nil
	self._finishedTask = spNode.children[1].node
	self._finishedResult = result

	self:_wake()
end

function QBTRunner:_releaseParallelRunners()
	self._activeParallelNode = nil
	self._activeParallelRunner = nil
	self._waitingParallelNode = nil
	self._waitingParallelResult = nil

	if self._parallelRunners then
		for _, subRunner in pairs(self._parallelRunners) do
			subRunner:release()
		end

		self._parallelRunners = nil
	end
end

function QBTRunner:_enterComposite(node)
	local services = node.services
	local count = #services

	if count == 0 then
		return
	end

	local instance = self.instance
	local serviceContexts = instance.serviceContexts
	local serviceMemory = instance.serviceMemory
	local pendingRemoveMap = self._pendingRemoveMap

	for index = 1, count do
		local service = services[index]
		local memory

		if serviceContexts[service] then
			if pendingRemoveMap[service] then
				pendingRemoveMap[service] = nil
			end

			memory = serviceMemory[service]
		else
			local context = self.world.poolMgr.btContextPool:get(nil, self, service)

			memory = instance:addService(service, context)
			self._serviceRevision = self._serviceRevision + 1

			service:onStart(context)

			if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
				return
			end
		end

		if not memory.initialized then
			memory.initialized = true
			memory.elapsed = 0
			memory.nextTickDelay = service:getNextTickDelay()
		elseif service.restartTimerOnEachActivation or memory.elapsed >= memory.nextTickDelay then
			memory.elapsed = 0
			memory.nextTickDelay = service:getNextTickDelay()
		end

		if service.callTickOnSearchStart and not self._pendingStopMode then
			self:_tickService(service, 0)

			if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
				return
			end
		end
	end
end

function QBTRunner:_markServicesPendingRemove(node)
	local services = node.services
	local count = #services

	if count == 0 then
		return
	end

	local pendingMap = self._pendingRemoveMap
	local pendingList = self._pendingRemoveList
	local serviceContexts = self.instance.serviceContexts

	for index = count, 1, -1 do
		local service = services[index]

		if serviceContexts[service] and not pendingMap[service] then
			pendingMap[service] = true
			pendingList[#pendingList + 1] = service
		end
	end
end

function QBTRunner:_flushPendingRemoveServices()
	local pendingList = self._pendingRemoveList
	local count = #pendingList

	if count == 0 then
		return
	end

	local pendingMap = self._pendingRemoveMap
	local instance = self.instance
	local serviceContexts = instance.serviceContexts
	local contextPool = self.world.poolMgr.btContextPool

	for index = 1, count do
		local service = pendingList[index]

		pendingList[index] = nil

		if pendingMap[service] then
			pendingMap[service] = nil

			local context = serviceContexts[service]

			if context then
				service:onFinish(context)
				context:_cancelBindings()
				instance:removeService(service)
				contextPool:recycle(context)
			end
		end
	end
end

function QBTRunner:_deactivateAllServices()
	tabletool.clear(self._pendingRemoveMap)
	tabletool.clear(self._pendingRemoveList)

	local instance = self.instance
	local activeServices = instance.activeServices
	local serviceContexts = instance.serviceContexts
	local contextPool = self.world.poolMgr.btContextPool

	for index = #activeServices, 1, -1 do
		local service = activeServices[index]
		local context = serviceContexts[service]

		if context then
			service:onFinish(context)
			context:_cancelBindings()
			instance:removeService(service)
			contextPool:recycle(context)
		end
	end
end

function QBTRunner:_tickServices(tickGroup, dt)
	local activeServices = self.instance.activeServices
	local serviceMemory = self.instance.serviceMemory
	local tickId = self._tickId

	for index = 1, #activeServices do
		if self._pendingStopMode or self.state ~= QBTDefine.RunnerState.Running then
			return
		end

		local service = activeServices[index]
		local memory = serviceMemory[service]

		if service.tickGroup == tickGroup and memory.tickId ~= tickId then
			memory.tickId = tickId
			memory.elapsed = memory.elapsed + dt

			if memory.nextTickDelay - memory.elapsed <= TICK_TOLERANCE then
				self:_tickService(service, memory.elapsed)
			end
		end
	end
end

function QBTRunner:_tickService(service, dt)
	local memory = self.instance.serviceMemory[service]

	memory.elapsed = 0
	memory.tickId = self._tickId
	memory.nextTickDelay = service:getNextTickDelay()

	service:onTick(self.instance.serviceContexts[service], dt)
end

function QBTRunner:stopTree(mode)
	mode = mode or QBTDefine.StopMode.Safe

	if not self:isTreeActive() or self.state == QBTDefine.RunnerState.Stopping and mode == QBTDefine.StopMode.Safe then
		return
	end

	if self._pendingStopMode ~= QBTDefine.StopMode.Forced then
		self._pendingStopMode = mode
	end

	self:_wake()

	if self._callbackDepth == 0 then
		self:executeCallback(self._processExecution, self)
	end
end

function QBTRunner:_beginStopTree(stopMode)
	self.state = QBTDefine.RunnerState.Stopping

	self.search:stopObserving()

	self._pendingStartRoot = false
	self._deferLoopToNextTick = false
	self._pendingEnterNode = nil
	self._abortReqDecorator = nil
	self._abortReqPriority = math.huge
	self._finishedTask = nil
	self._finishedResult = nil

	self:_stopParallelRunner(stopMode == QBTDefine.StopMode.Forced)

	if self:_abortActiveTask(stopMode == QBTDefine.StopMode.Forced) then
		self:_finishStopTree()
	end
end

function QBTRunner:_finishStopTree()
	self:_deactivateAllServices()

	self.instance.activeBranchNode = nil

	tabletool.clear(self.instance.compositeChildIndex)
	tabletool.clear(self.instance.serviceMemory)

	self.state = QBTDefine.RunnerState.Stopped
end

function QBTRunner:executeCallback(callback, callbackObj, ...)
	if self.state == QBTDefine.RunnerState.Error then
		return false
	end

	self._callbackDepth = self._callbackDepth + 1

	local succeeded

	if self._callbackDepth == 1 then
		succeeded = xpcall(callback, __G__TRACKBACK__, callbackObj, ...)

		if succeeded and self._pendingStopMode then
			succeeded = xpcall(self._processExecution, __G__TRACKBACK__, self)
		end
	else
		callback(callbackObj, ...)

		succeeded = true
	end

	self._callbackDepth = self._callbackDepth - 1

	if not succeeded then
		self._callbackDepth = 0
		self.state = QBTDefine.RunnerState.Error

		self.search:stopObserving()
		self:_stopParallelRunner(true)

		self._pendingStartRoot = false
		self._deferLoopToNextTick = false
		self._pendingEnterNode = nil
		self._abortReqDecorator = nil
		self._abortReqPriority = math.huge
		self._finishedTask = nil
		self._finishedResult = nil
		self._pendingStopMode = nil

		tabletool.clear(self._pendingRemoveMap)
		tabletool.clear(self._pendingRemoveList)
		self.instance:reset()
	end

	return succeeded
end

function QBTRunner:emit(eventName, ...)
	self:dispatchEvent(eventName, ...)
end

return QBTRunner
