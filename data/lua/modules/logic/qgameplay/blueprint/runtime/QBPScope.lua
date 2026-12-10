-- chunkname: @modules/logic/qgameplay/blueprint/runtime/QBPScope.lua

module("modules.logic.qgameplay.blueprint.runtime.QBPScope", package.seeall)

local QBPScope = class("QBPScope")

function QBPScope:ctor()
	self.childScopes = {}
	self.childExecutors = {}
end

function QBPScope:setData(runner, handler, node, parentScope, eventParams, allowStopping)
	self.runner = runner
	self.handler = handler
	self.node = node
	self.parentScope = parentScope
	self.eventParams = eventParams
	self.allowStopping = allowStopping == true
	self.curIndex = 0
	self.activeCount = 0
	self.isClosed = false
	self._handlerIndex = nil
	self._parentIndex = nil

	handler:addScope(self)

	if parentScope then
		parentScope:addChildScope(self)
	end
end

function QBPScope:clear()
	self.isClosed = true

	if self.parentScope then
		self.parentScope:removeChildScope(self)

		self.parentScope = nil
	end

	if self.handler then
		self.handler:removeScope(self)

		self.handler = nil
	end

	tabletool.clear(self.childScopes)
	tabletool.clear(self.childExecutors)

	self.runner = nil
	self.node = nil
	self.eventParams = nil
	self.allowStopping = nil
	self.curIndex = nil
	self.activeCount = nil
	self._handlerIndex = nil
	self._parentIndex = nil
end

function QBPScope:release()
	self:clear()

	self.childScopes = nil
	self.childExecutors = nil
end

function QBPScope:addChildScope(childScope)
	self:_addChild(self.childScopes, childScope)
end

function QBPScope:removeChildScope(childScope)
	self:_removeChild(self.childScopes, childScope)
end

function QBPScope:addChildExecutor(executor)
	self:_addChild(self.childExecutors, executor)
end

function QBPScope:removeChildExecutor(executor)
	self:_removeChild(self.childExecutors, executor)
end

function QBPScope:isInSubtree(rootScope)
	local scope = self

	while scope do
		if scope == rootScope then
			return true
		end

		scope = scope.parentScope
	end

	return false
end

function QBPScope:_addChild(list, item)
	local index = #list + 1

	list[index] = item
	item._parentIndex = index
end

function QBPScope:_removeChild(list, item)
	local index = item._parentIndex

	if not index then
		return
	end

	item._parentIndex = nil

	local lastIndex = #list

	if index < lastIndex then
		local last = list[lastIndex]

		list[index] = last
		last._parentIndex = index
	end

	list[lastIndex] = nil
end

return QBPScope
