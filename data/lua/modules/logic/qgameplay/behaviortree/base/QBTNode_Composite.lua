-- chunkname: @modules/logic/qgameplay/behaviortree/base/QBTNode_Composite.lua

module("modules.logic.qgameplay.behaviortree.base.QBTNode_Composite", package.seeall)

local QBTNode_Composite = class("QBTNode_Composite", QBTNode)

function QBTNode_Composite:ctor(name, children, services)
	QBTNode_Composite.super.ctor(self, name, services)

	self.children = {}

	if children then
		for _, child in ipairs(children) do
			self:addChild(child)
		end
	end
end

function QBTNode_Composite:addChild(node, decorators)
	table.insert(self.children, {
		node = node,
		decorators = decorators or {}
	})

	return self
end

function QBTNode_Composite:addDecorator(childIndex, decorator)
	local decorators = self.children[childIndex].decorators

	table.insert(decorators, decorator)

	return self
end

function QBTNode_Composite:getNextChild(prevChild, lastResult)
	error(self.name .. " 未实现 getNextChild", 2)
end

return QBTNode_Composite
