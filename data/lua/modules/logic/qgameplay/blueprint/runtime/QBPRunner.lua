-- chunkname: @modules/logic/qgameplay/blueprint/runtime/QBPRunner.lua

module("modules.logic.qgameplay.blueprint.runtime.QBPRunner", package.seeall)

local QBPRunner = class("QBPRunner", QComponent)

QBPRunner._WorkTypeNode = 1
QBPRunner._WorkTypeComplete = 2
QBPRunner._WorkStride = 6

function QBPRunner:onInitData(failurePolicy, stoppedCallback, stoppedCallbackObj)
	QBPRunner.super.onInitData(self)

	self._handlers = {}
	self._handlersDirty = false
	self._handlerId = 0
	self._isReleasingHandlers = false
	self._isStoppingAllHandlers = false
	self._stopAllHandlerParams = nil
	self._state = QBPEnum.RunnerState.Running
	self._failurePolicy = failurePolicy or QBPEnum.ExecutionFailurePolicy.AbortBranch
	self._stoppedCallback = stoppedCallback
	self._stoppedCallbackObj = stoppedCallbackObj
	self._stopParams = nil
	self._workStack = {}
	self._workTop = 0
	self._execDepth = 0
	self._stepCount = 0
	self._currentScope = nil
	self._currentExecutor = nil
	self._pool = self.world and self.world.blueprintPool or QGameplayController.instance.blueprintPool
	self.MaxStepCount = 2000
	self.MaxExecDepth = 50
end

function QBPRunner:onDispose()
	self:_clearWorkRange(0)

	local handlers = self._handlers

	for index = #handlers, 1, -1 do
		local executors = handlers[index].executors

		for execIndex = #executors, 1, -1 do
			executors[execIndex]:dispose()
		end
	end
end

function QBPRunner:onRelease()
	self._state = QBPEnum.RunnerState.Released

	self:_clearWorkRange(0)

	local handlers = self._handlers

	for index = #handlers, 1, -1 do
		local handler = handlers[index]

		self:_cleanupHandlerRuntime(handler)
		handler:release()
	end

	self._handlers = nil
	self._workStack = nil
	self._workTop = 0
	self._isStoppingAllHandlers = false
	self._stopAllHandlerParams = nil
	self._stoppedCallback = nil
	self._stoppedCallbackObj = nil
	self._stopParams = nil
	self._currentScope = nil
	self._currentExecutor = nil
	self._pool = nil
end

function QBPRunner:createHandler(entryNodes, context, completeCallback, completeCallbackObj)
	self._handlerId = self._handlerId + 1

	local handler = self._pool:getHandler(self, self._handlerId, entryNodes, context, completeCallback, completeCallbackObj)
	local list = self._handlers
	local index = #list + 1

	list[index] = handler
	handler._handlerIndex = index
	self._handlersDirty = true

	if self._isStoppingAllHandlers then
		handler:requestStop(self._stopAllHandlerParams)
	end

	return handler
end

function QBPRunner:execute(entryNodes, context, completeCallback, completeCallbackObj)
	local handler = self:createHandler(entryNodes, context, completeCallback, completeCallbackObj)

	self:executeByHandler(handler)
end

function QBPRunner:executeByHandler(handler)
	if self._state ~= QBPEnum.RunnerState.Running or handler.isRequestStop then
		return
	end

	local entryNodes = handler.entryNodes

	if not entryNodes or #entryNodes == 0 then
		self._handlersDirty = true

		self:_flushCompletedHandlers()

		return
	end

	local baseTop = self._workTop

	for index = #entryNodes, 1, -1 do
		local node = entryNodes[index]

		if node.isStopEntry then
			handler:addStopNode(node)
		end

		if node.isEventEntry then
			self:pushNode(handler, nil, node, QBPExecutor.EmptyEventParams, false)
		end
	end

	if baseTop < self._workTop then
		self:_runProtected(baseTop, nil, nil, self._drainWorkLoop, baseTop)
	end

	if self._state == QBPEnum.RunnerState.Running and not handler.isRequestStop then
		baseTop = self._workTop

		for index = #entryNodes, 1, -1 do
			local node = entryNodes[index]

			if node.isStartEntry then
				self:pushNodes(handler, nil, node.nextNodes, QBPExecutor.EmptyEventParams, false)
			end
		end

		if baseTop < self._workTop then
			self:_runProtected(baseTop, nil, nil, self._drainWorkLoop, baseTop)
		end
	end

	if self._state == QBPEnum.RunnerState.Released then
		return
	end

	self._handlersDirty = true

	self:_flushCompletedHandlers()
end

function QBPRunner:requestStopHandler(id, params)
	local handlers = self._handlers

	for index = 1, #handlers do
		local handler = handlers[index]

		if handler.id == id then
			handler:requestStop(params)

			return
		end
	end

	error("蓝图Handler不存在: " .. tostring(id))
end

function QBPRunner:requestStopAllHandlers(params)
	if not self._isReleasingHandlers and #self._handlers == 0 then
		return
	end

	if not self._isStoppingAllHandlers then
		self._isStoppingAllHandlers = true
		self._stopAllHandlerParams = params
	end

	local wasReleasingHandlers = self._isReleasingHandlers

	self._isReleasingHandlers = true

	local handlers = self._handlers

	for index = #handlers, 1, -1 do
		local handler = handlers[index]

		if handler then
			handler:requestStop(self._stopAllHandlerParams)
		end
	end

	self._isReleasingHandlers = wasReleasingHandlers

	self:_flushCompletedHandlers()
end

function QBPRunner:requestStop(params)
	if self._state ~= QBPEnum.RunnerState.Running then
		return
	end

	self._state = QBPEnum.RunnerState.Stopping
	self._stopParams = params

	self:_flushCompletedHandlers()
end

function QBPRunner:onHandlerRequestStop(handler, params)
	self._handlersDirty = true

	if self._state == QBPEnum.RunnerState.Running and not handler._stopExecuted and #handler.stopNodes > 0 then
		handler._stopExecuted = true

		local stopParams = params ~= nil and {
			params
		} or QBPExecutor.EmptyEventParams
		local baseTop = self._workTop
		local stopNodes = handler.stopNodes

		for index = #stopNodes, 1, -1 do
			self:pushNodes(handler, nil, stopNodes[index].nextNodes, stopParams, true)
		end

		if baseTop < self._workTop then
			self:_runProtected(baseTop, nil, nil, self._drainWorkLoop, baseTop)
		end
	end

	if self._state == QBPEnum.RunnerState.Released then
		return
	end

	self:_flushCompletedHandlers()
end

function QBPRunner:executeAsyncCallback(asyncBinding, ...)
	local executor = asyncBinding.executor

	if self._state ~= QBPEnum.RunnerState.Running or not executor then
		return
	end

	if executor.handler.isRequestStop and not executor.allowStopping then
		return
	end

	local baseTop = self._workTop

	self:_runProtected(baseTop, executor.parentScope, executor, self._executeAsyncAndDrain, asyncBinding, baseTop, ...)

	if self._state == QBPEnum.RunnerState.Released then
		return
	end

	self:_flushCompletedHandlers()
end

function QBPRunner:_executeAsyncAndDrain(asyncBinding, baseTop, ...)
	self._stepCount = self._stepCount + 1

	if self._stepCount > self.MaxStepCount then
		logError("蓝图同步执行步数超过上限")
		self:requestStop({
			isCancel = true
		})

		return
	end

	asyncBinding:executeAsyncCallback(...)

	if self._state == QBPEnum.RunnerState.Running then
		self:_drainWorkLoop(baseTop)
	end
end

function QBPRunner:triggerEntryBranch(handler, nextNodes, eventParams)
	if nextNodes and #nextNodes > 0 then
		self:pushNodes(handler, nil, nextNodes, eventParams or QBPExecutor.EmptyEventParams, false)
	end
end

function QBPRunner:scheduleCompleteExecutor(executor, nextNodes)
	self:_pushWork(QBPRunner._WorkTypeComplete, executor.handler, executor.parentScope, executor, nextNodes, executor.allowStopping)
end

function QBPRunner:_runProtected(baseTop, initScope, initExecutor, runnerFunc, ...)
	if self._execDepth >= self.MaxExecDepth then
		logError("蓝图同步嵌套超过上限")
		self:_clearWorkRange(baseTop)
		self:requestStop({
			isCancel = true
		})

		return
	end

	local prevScope = self._currentScope
	local prevExecutor = self._currentExecutor

	if self._execDepth == 0 then
		self._stepCount = 0
	end

	self._execDepth = self._execDepth + 1
	self._currentScope = initScope
	self._currentExecutor = initExecutor

	local isOk, errMsg = xpcall(runnerFunc, __G__TRACKBACK__, self, ...)
	local failedScope = self._currentScope
	local failedExecutor = self._currentExecutor

	self._currentScope = prevScope
	self._currentExecutor = prevExecutor
	self._execDepth = self._execDepth - 1

	if self._state == QBPEnum.RunnerState.Released then
		return
	end

	if not isOk then
		self:_handleSegmentError(errMsg, baseTop, failedScope, failedExecutor)
	end
end

function QBPRunner:_drainWorkLoop(baseTop)
	local stack = self._workStack
	local stride = QBPRunner._WorkStride
	local nodeWorkType = QBPRunner._WorkTypeNode

	while self._state == QBPEnum.RunnerState.Running and baseTop < self._workTop do
		local top = self._workTop
		local base = top - stride

		self._workTop = base

		local wType = stack[base + 1]
		local handler = stack[base + 2]
		local scope = stack[base + 3]
		local target = stack[base + 4]
		local params = stack[base + 5]
		local allowStopping = stack[base + 6]

		stack[base + 1] = nil
		stack[base + 2] = nil
		stack[base + 3] = nil
		stack[base + 4] = nil
		stack[base + 5] = nil
		stack[base + 6] = nil

		if (not handler.isRequestStop or allowStopping) and (not scope or not scope.isClosed) then
			self._stepCount = self._stepCount + 1

			if self._stepCount > self.MaxStepCount then
				logError("蓝图同步执行步数超过上限")
				self:requestStop({
					isCancel = true
				})

				break
			end

			if wType == nodeWorkType then
				self:_executeNodeItem(handler, scope, target, params, allowStopping)
			else
				self:_completeExecutorItem(target, params)
			end
		end
	end

	if self._state ~= QBPEnum.RunnerState.Running and self._state ~= QBPEnum.RunnerState.Released then
		self:_clearWorkRange(baseTop)
	end
end

function QBPRunner:_executeNodeItem(handler, parentScope, node, eventParams, allowStopping)
	if node.isComposite then
		local scope = self._pool.scopePool:get(nil, self, handler, node, parentScope, eventParams, allowStopping)

		self._currentScope = scope
		self._currentExecutor = nil

		if not node:onStartScope(scope) then
			local nextParent = self:_finishScope(scope)

			if nextParent then
				self:_onScopeBranchComplete(nextParent)
			end
		end
	elseif node.isAsync then
		local executor = self._pool:getExecutor(self, node, parentScope, handler, eventParams, allowStopping)

		self._currentScope = parentScope
		self._currentExecutor = executor

		node:onExecute(executor)
	else
		self._currentScope = parentScope
		self._currentExecutor = nil

		local nextNodes = node:executeSync(handler, eventParams)

		if self._state ~= QBPEnum.RunnerState.Running or handler.isRequestStop and not allowStopping then
			return
		end

		if parentScope and parentScope.isClosed then
			return
		end

		self:_advanceFlow(handler, parentScope, nextNodes, eventParams, allowStopping)
	end
end

function QBPRunner:_completeExecutorItem(executor, nextNodes)
	local handler = executor.handler
	local parentScope = executor.parentScope
	local eventParams = executor.eventParams
	local allowStopping = executor.allowStopping

	self._currentScope = parentScope
	self._currentExecutor = nil

	self._pool:recycleExecutor(executor)

	if self._state ~= QBPEnum.RunnerState.Running or handler.isRequestStop and not allowStopping then
		return
	end

	if parentScope and parentScope.isClosed then
		return
	end

	self:_advanceFlow(handler, parentScope, nextNodes, eventParams, allowStopping)
end

function QBPRunner:_advanceFlow(handler, parentScope, nextNodes, eventParams, allowStopping)
	local count = nextNodes and #nextNodes or 0

	if count == 0 then
		if parentScope and not parentScope.isClosed then
			self:_onScopeBranchComplete(parentScope)
		end

		return
	end

	if count > 1 and parentScope and not parentScope.isClosed then
		parentScope.activeCount = parentScope.activeCount + (count - 1)
	end

	self:pushNodes(handler, parentScope, nextNodes, eventParams, allowStopping)
end

function QBPRunner:_onScopeBranchComplete(scope)
	while scope and not scope.isClosed do
		scope.activeCount = scope.activeCount - 1

		if scope.activeCount > 0 then
			return
		end

		self._currentScope = scope
		self._currentExecutor = nil

		if scope.node:onScopeBranchComplete(scope) then
			return
		end

		scope = self:_finishScope(scope)
	end
end

function QBPRunner:_finishScope(scope)
	local handler = scope.handler
	local parentScope = scope.parentScope
	local eventParams = scope.eventParams
	local allowStopping = scope.allowStopping
	local nextNodes = scope.node.nextNodes

	self._pool.scopePool:recycle(scope)

	if #nextNodes > 0 then
		self:_advanceFlow(handler, parentScope, nextNodes, eventParams, allowStopping)

		return nil
	end

	return parentScope
end

function QBPRunner:pushNode(handler, parentScope, node, eventParams, allowStopping)
	self:_pushWork(QBPRunner._WorkTypeNode, handler, parentScope, node, eventParams, allowStopping)
end

function QBPRunner:pushNodes(handler, parentScope, nodes, eventParams, allowStopping)
	if not nodes then
		return
	end

	local nodeWorkType = QBPRunner._WorkTypeNode

	for index = #nodes, 1, -1 do
		self:_pushWork(nodeWorkType, handler, parentScope, nodes[index], eventParams, allowStopping)
	end
end

function QBPRunner:_pushWork(workType, handler, scope, target, params, allowStopping)
	local stack = self._workStack
	local base = self._workTop

	stack[base + 1] = workType
	stack[base + 2] = handler
	stack[base + 3] = scope
	stack[base + 4] = target
	stack[base + 5] = params
	stack[base + 6] = allowStopping
	self._workTop = base + QBPRunner._WorkStride
end

function QBPRunner:_clearWorkRange(baseTop)
	local stack = self._workStack

	for index = self._workTop, baseTop + 1, -1 do
		stack[index] = nil
	end

	self._workTop = baseTop
end

function QBPRunner:_handleSegmentError(errMsg, baseTop, failedScope, failedExecutor)
	logError(errMsg)
	self:_clearWorkRange(baseTop)

	if self._failurePolicy == QBPEnum.ExecutionFailurePolicy.StopRunner then
		self:requestStop({
			isCancel = true
		})

		return
	end

	local rootScope = failedScope

	while rootScope and rootScope.parentScope do
		rootScope = rootScope.parentScope
	end

	if rootScope and not rootScope.isClosed then
		self:_cancelScopeTree(rootScope)
		self:_purgeScopeWork(rootScope)
	elseif failedExecutor and failedExecutor.state ~= QBPEnum.ExecutorState.Closed then
		failedExecutor:stopWaiting(QBPEnum.ExecutorState.Failed)
		self._pool:recycleExecutor(failedExecutor)
	end
end

function QBPRunner:_cancelScopeTree(scope)
	if scope.isClosed then
		return
	end

	scope.isClosed = true

	local childScopes = scope.childScopes

	for index = #childScopes, 1, -1 do
		self:_cancelScopeTree(childScopes[index])
	end

	local childExecutors = scope.childExecutors

	for index = #childExecutors, 1, -1 do
		local executor = childExecutors[index]

		executor:stopWaiting(QBPEnum.ExecutorState.Failed)
		self._pool:recycleExecutor(executor)
	end

	self._pool.scopePool:recycle(scope)
end

function QBPRunner:_purgeScopeWork(rootScope)
	local stack = self._workStack
	local stride = QBPRunner._WorkStride
	local writeBase = 0

	for readBase = 0, self._workTop - stride, stride do
		local scope = stack[readBase + 3]

		if not scope or not scope:isInSubtree(rootScope) then
			if writeBase ~= readBase then
				for offset = 1, stride do
					stack[writeBase + offset] = stack[readBase + offset]
				end
			end

			writeBase = writeBase + stride
		end
	end

	self:_clearWorkRange(writeBase)
end

function QBPRunner:_flushCompletedHandlers()
	if self._isReleasingHandlers or self._execDepth > 0 then
		return
	end

	if not self._handlersDirty and self._state ~= QBPEnum.RunnerState.Stopping then
		return
	end

	self._isReleasingHandlers = true

	local isOk, errorMsg = pcall(self._releaseHandlers, self)

	self._isReleasingHandlers = false

	if not isOk then
		error(errorMsg)
	end

	self._handlersDirty = false
end

function QBPRunner:_releaseHandlers()
	local handlers = self._handlers
	local index = #handlers

	while index > 0 or self._state == QBPEnum.RunnerState.Stopping do
		if self._state == QBPEnum.RunnerState.Stopping then
			self:_finishStop()

			index = #handlers
		else
			local handler = handlers[index]

			if handler.isRequestStop then
				self:_cleanupHandlerRuntime(handler)
			end

			if handler:isFinish() then
				self:_removeHandlerAt(index)
				self._pool:recycleHandler(handler)

				index = #handlers
			else
				index = index - 1
			end
		end
	end

	self._isStoppingAllHandlers = false
	self._stopAllHandlerParams = nil
end

function QBPRunner:_finishStop()
	local handlers = self._handlers

	while #handlers > 0 do
		local handler = handlers[1]

		self:_removeHandlerAt(1)
		self:_cleanupHandlerRuntime(handler)
		self._pool:recycleHandler(handler)
	end

	self._state = QBPEnum.RunnerState.Stopped

	if self._stoppedCallback and self._stoppedCallbackObj then
		self._stoppedCallback(self._stoppedCallbackObj, self._stopParams)
	end

	self._stoppedCallback = nil
	self._stoppedCallbackObj = nil
	self._stopParams = nil
end

function QBPRunner:_cleanupHandlerRuntime(handler)
	local executors = handler.executors

	for index = #executors, 1, -1 do
		self._pool:recycleExecutor(executors[index])
	end

	local scopes = handler.scopes

	for index = #scopes, 1, -1 do
		self._pool.scopePool:recycle(scopes[index])
	end
end

function QBPRunner:_removeHandlerAt(index)
	local handlers = self._handlers
	local handler = handlers[index]

	handler._handlerIndex = nil

	local lastIndex = #handlers

	if index < lastIndex then
		local last = handlers[lastIndex]

		handlers[index] = last
		last._handlerIndex = index
	end

	handlers[lastIndex] = nil
end

return QBPRunner
