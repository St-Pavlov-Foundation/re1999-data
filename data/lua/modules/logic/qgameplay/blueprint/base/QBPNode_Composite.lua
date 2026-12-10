-- chunkname: @modules/logic/qgameplay/blueprint/base/QBPNode_Composite.lua

module("modules.logic.qgameplay.blueprint.base.QBPNode_Composite", package.seeall)

local QBPNode_Composite = class("QBPNode_Composite", QBPNode)

QBPNode_Composite.isComposite = true

function QBPNode_Composite:ctor()
	QBPNode_Composite.super.ctor(self)

	self.nodes = {}
end

function QBPNode_Composite:addNode(node)
	if node.isStartEntry or node.isEventEntry or node.isStopEntry then
		error(self.__cname .. " 不允许添加入口节点: " .. node.__cname)
	end

	if node.isComposite and node:_containsNode(self, {}) then
		error("不能添加自身或父级复合节点")
	end

	table.insert(self.nodes, node)
end

function QBPNode_Composite:hasChildNode(node)
	for index = 1, #self.nodes do
		if self.nodes[index] == node then
			return true
		end
	end

	return false
end

function QBPNode_Composite:_containsNode(node, visited)
	if self == node then
		return true
	end

	if visited[self] then
		return false
	end

	visited[self] = true

	for _, child in ipairs(self.nodes) do
		if child.isComposite and child:_containsNode(node, visited) then
			return true
		end
	end

	return false
end

function QBPNode_Composite:onStartScope(scope)
	error(self.__cname .. " 未实现onStartScope")
end

function QBPNode_Composite:onScopeBranchComplete(scope)
	error(self.__cname .. " 未实现onScopeBranchComplete")
end

return QBPNode_Composite
