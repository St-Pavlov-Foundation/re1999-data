-- chunkname: @modules/logic/qgameplay/blueprint/runtime/QBPPool.lua

module("modules.logic.qgameplay.blueprint.runtime.QBPPool", package.seeall)

local QBPPool = class("QBPPool")

function QBPPool:ctor(world)
	self._world = world
	self._handlerPool = QObjectPool.New(QBPHandler, self._world)
	self._executorPool = QObjectPool.New(QBPExecutor, self._world)
	self.scopePool = QSimpleObjectPool.New(QBPScope)
	self.asyncBindingPool = QSimpleObjectPool.New(QBPAsyncBinding)
end

function QBPPool:getHandler(runner, id, entryNodes, context, completeCallback, completeCallbackObj)
	return self._handlerPool:get(nil, runner, id, entryNodes, context, completeCallback, completeCallbackObj)
end

function QBPPool:recycleHandler(handler)
	self._handlerPool:recycle(handler)
end

function QBPPool:getExecutor(runner, node, parentScope, handler, eventParams, allowStopping)
	return self._executorPool:get(nil, runner, node, parentScope, handler, eventParams, allowStopping)
end

function QBPPool:recycleExecutor(executor)
	self._executorPool:recycle(executor)
end

function QBPPool:clear()
	self._handlerPool:clear()
	self._executorPool:clear()
	self.scopePool:clear()
	self.asyncBindingPool:clear()
end

function QBPPool:release()
	self._handlerPool:release()
	self._executorPool:release()
	self.scopePool:release()
	self.asyncBindingPool:release()

	self._handlerPool = nil
	self._executorPool = nil
	self.scopePool = nil
	self.asyncBindingPool = nil
	self._world = nil
end

return QBPPool
