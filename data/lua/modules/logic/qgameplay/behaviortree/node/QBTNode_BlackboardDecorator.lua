-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_BlackboardDecorator.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_BlackboardDecorator", package.seeall)

local QBTNode_BlackboardDecorator = class("QBTNode_BlackboardDecorator", QBTNode_Decorator)
local CompareFuncs = {
	is_set = function(self, actual)
		return actual ~= nil
	end,
	is_not_set = function(self, actual)
		return actual == nil
	end,
	["=="] = function(self, actual)
		return actual == self.expected
	end,
	["~="] = function(self, actual)
		return actual ~= self.expected
	end,
	[">"] = function(self, actual)
		return actual ~= nil and actual > self.expected
	end,
	[">="] = function(self, actual)
		return actual ~= nil and actual >= self.expected
	end,
	["<"] = function(self, actual)
		return actual ~= nil and actual < self.expected
	end,
	["<="] = function(self, actual)
		return actual ~= nil and actual <= self.expected
	end
}

function QBTNode_BlackboardDecorator:ctor(name, key, operator, expected, abortMode)
	QBTNode_BlackboardDecorator.super.ctor(self, name, abortMode)

	self.key = key
	self.expected = expected
	self.operator = operator
	self._compareFunc = CompareFuncs[operator]
end

function QBTNode_BlackboardDecorator:calculateCondition(blackboard)
	local compare = self._compareFunc

	if not compare then
		error("BlackboardDecorator 不支持的比较操作: " .. tostring(self.operator), 2)
	end

	return compare(self, blackboard:get(self.key))
end

return QBTNode_BlackboardDecorator
