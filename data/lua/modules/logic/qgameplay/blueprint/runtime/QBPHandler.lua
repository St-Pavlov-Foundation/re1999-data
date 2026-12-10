-- chunkname: @modules/logic/qgameplay/blueprint/runtime/QBPHandler.lua

module("modules.logic.qgameplay.blueprint.runtime.QBPHandler", package.seeall)

local QBPHandler = class("QBPHandler", QObject)

function QBPHandler:onInitData()
	self.dataMap = {}
	self.executors = {}
	self.scopes = {}
	self.stopNodes = {}

	self:_resetRuntimeFields()
end

function QBPHandler:onSetData(runner, id, entryNodes, context, completeCallback, completeCallbackObj)
	self.id = id
	self.runner = runner
	self.entryNodes = entryNodes
	self.context = context
	self._completeCallback = completeCallback
	self._completeCallbackObj = completeCallbackObj
end

function QBPHandler:onDisable()
	local completeCallback = self._completeCallback
	local completeCallbackObj = self._completeCallbackObj
	local stopParams = self._stopParams

	self:_resetRuntimeFields()

	if completeCallback then
		completeCallback(completeCallbackObj, stopParams)
	end
end

function QBPHandler:onRelease()
	self:_resetRuntimeFields()

	self.dataMap = nil
	self.executors = nil
	self.scopes = nil
	self.stopNodes = nil
end

function QBPHandler:_resetRuntimeFields()
	self.id = nil
	self.runner = nil
	self.entryNodes = nil
	self.context = nil
	self.hasStopEntry = false
	self.isRequestStop = false
	self._stopExecuted = false
	self._stopParams = nil
	self._completeCallback = nil
	self._completeCallbackObj = nil
	self._handlerIndex = nil

	if self.dataMap then
		tabletool.clear(self.dataMap)
		tabletool.clear(self.executors)
		tabletool.clear(self.scopes)
		tabletool.clear(self.stopNodes)
	end
end

function QBPHandler:addExecutor(executor)
	self:_addRuntimeItem(self.executors, executor)
end

function QBPHandler:removeExecutor(executor)
	self:_removeRuntimeItem(self.executors, executor)
end

function QBPHandler:addScope(scope)
	self:_addRuntimeItem(self.scopes, scope)
end

function QBPHandler:removeScope(scope)
	self:_removeRuntimeItem(self.scopes, scope)
end

function QBPHandler:addStopNode(node)
	self.hasStopEntry = true

	table.insert(self.stopNodes, node)
end

function QBPHandler:isFinish()
	return #self.executors == 0 and #self.scopes == 0 and (self.isRequestStop or not self.hasStopEntry)
end

function QBPHandler:requestStop(params)
	if self.isRequestStop or not self.runner then
		return
	end

	self.isRequestStop = true
	self._stopParams = params

	self.runner:onHandlerRequestStop(self, params)
end

function QBPHandler:_addRuntimeItem(list, item)
	local index = #list + 1

	list[index] = item
	item._handlerIndex = index
end

function QBPHandler:_removeRuntimeItem(list, item)
	local index = item._handlerIndex

	if not index then
		return
	end

	item._handlerIndex = nil

	local lastIndex = #list

	if index < lastIndex then
		local last = list[lastIndex]

		list[index] = last
		last._handlerIndex = index
	end

	list[lastIndex] = nil

	if self.runner then
		self.runner._handlersDirty = true
	end
end

return QBPHandler
