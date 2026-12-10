-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTSearch.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTSearch", package.seeall)

local QBTSearch = class("QBTSearch")

function QBTSearch:ctor(runner)
	self._runner = runner
	self._observedResults = {}
	self._isObserving = false
end

function QBTSearch:startObserving()
	if self._isObserving then
		return
	end

	self._isObserving = true

	local runner = self._runner
	local blackboard = runner.blackboard

	tabletool.clear(self._observedResults)

	for key, decorators in pairs(runner.instance.tree.blackboardDecoratorsByKey) do
		for index = 1, #decorators do
			local decorator = decorators[index]

			self._observedResults[decorator] = decorator:calculateCondition(blackboard)
		end

		blackboard:observe(key, self._onBlackboardChanged, self)
	end
end

function QBTSearch:stopObserving()
	if not self._isObserving then
		return
	end

	self._isObserving = false

	local runner = self._runner
	local blackboard = runner.blackboard

	for key in pairs(runner.instance.tree.blackboardDecoratorsByKey) do
		blackboard:unobserve(key, self._onBlackboardChanged, self)
	end
end

function QBTSearch:_onBlackboardChanged(key)
	local runner = self._runner

	if runner.state ~= QBTDefine.RunnerState.Running then
		return
	end

	local blackboard = runner.blackboard
	local decorators = runner.instance.tree.blackboardDecoratorsByKey[key]
	local observed = self._observedResults

	for index = 1, #decorators do
		local decorator = decorators[index]
		local result = decorator:calculateCondition(blackboard)

		if observed[decorator] ~= result then
			observed[decorator] = result

			if self:canAbortSelf(decorator) or self:canAbortLowerPriority(decorator) then
				runner:requestDecoratorAbort(decorator)
			end
		end
	end
end

function QBTSearch:canActivateChild(composite, childIndex)
	local decorators = composite.children[childIndex].decorators
	local blackboard = self._runner.blackboard

	for index = 1, #decorators do
		if not decorators[index]:calculateCondition(blackboard) then
			return false
		end
	end

	return true
end

function QBTSearch:canAbortSelf(decorator)
	local abortMode = decorator.abortMode

	if abortMode ~= QBTDefine.FlowAbortMode.Self and abortMode ~= QBTDefine.FlowAbortMode.Both then
		return false
	end

	local runner = self._runner
	local info = runner.instance.tree.decoratorCompileInfo[decorator]

	return runner.instance.compositeChildIndex[info.parent] == info.childIndex and not decorator:calculateCondition(runner.blackboard)
end

function QBTSearch:canAbortLowerPriority(decorator)
	local abortMode = decorator.abortMode

	if abortMode ~= QBTDefine.FlowAbortMode.LowerPriority and abortMode ~= QBTDefine.FlowAbortMode.Both then
		return false
	end

	local runner = self._runner
	local info = runner.instance.tree.decoratorCompileInfo[decorator]

	if not isTypeOf(info.parent, QBTNode_Selector) then
		return false
	end

	local activeChildIndex = runner.instance.compositeChildIndex[info.parent]

	return activeChildIndex ~= nil and activeChildIndex > info.childIndex and self:canActivateChild(info.parent, info.childIndex)
end

return QBTSearch
