-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTTree.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTTree", package.seeall)

local QBTTree = class("QBTTree")

function QBTTree:ctor(root)
	self.root = root
	self.nodeCompileInfo = {}
	self.decoratorCompileInfo = {}
	self.blackboardDecoratorsByKey = {}
	self.hasSimpleParallel = false
	self._executionIndex = 0
	self._services = {}

	self:_compileNode(root)
end

function QBTTree:isRoot(node)
	return node == self.root
end

function QBTTree:isInBranch(node, root)
	local index = self.nodeCompileInfo[node].executionIndex
	local branch = self.nodeCompileInfo[root]

	return index >= branch.executionIndex and index <= branch.subtreeEndIndex
end

function QBTTree:_compileNode(node, parent, childIndex)
	assert(not self.nodeCompileInfo[node], "行为树不能重复引用节点（包括循环）: " .. node.name)

	local isComposite = isTypeOf(node, QBTNode_Composite)
	local isSimpleParallel = isComposite and isTypeOf(node, QBTNode_SimpleParallel)
	local isTask = not isComposite and isTypeOf(node, QBTNode_Task)

	self._executionIndex = self._executionIndex + 1

	local compileInfo = {
		parent = parent,
		childIndex = childIndex,
		executionIndex = self._executionIndex,
		isComposite = isComposite,
		isSimpleParallel = isSimpleParallel,
		isTask = isTask
	}

	self.nodeCompileInfo[node] = compileInfo

	for _, service in ipairs(node.services) do
		assert(not self._services[service], "行为树不能重复引用 Service: " .. service.name)

		self._services[service] = true
	end

	if isSimpleParallel then
		self.hasSimpleParallel = true

		self:_compileChild(node, 1, node.children[1])
	elseif isComposite then
		for index, child in ipairs(node.children) do
			self:_compileChild(node, index, child)
		end
	end

	compileInfo.subtreeEndIndex = self._executionIndex
end

function QBTTree:_compileChild(parent, index, child)
	for _, decorator in ipairs(child.decorators) do
		assert(not self.decoratorCompileInfo[decorator], "行为树不能重复引用 Decorator: " .. decorator.name)

		self._executionIndex = self._executionIndex + 1
		self.decoratorCompileInfo[decorator] = {
			parent = parent,
			childIndex = index,
			branchRoot = child.node,
			executionIndex = self._executionIndex
		}

		if decorator.key and decorator.abortMode ~= QBTDefine.FlowAbortMode.None then
			local decorators = self.blackboardDecoratorsByKey[decorator.key]

			if not decorators then
				decorators = {}
				self.blackboardDecoratorsByKey[decorator.key] = decorators
			end

			decorators[#decorators + 1] = decorator
		end
	end

	self:_compileNode(child.node, parent, index)
end

return QBTTree
