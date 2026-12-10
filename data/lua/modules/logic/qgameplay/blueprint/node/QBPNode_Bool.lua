-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Bool.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Bool", package.seeall)

local QBPNode_Bool = class("QBPNode_Bool", QBPNode)

function QBPNode_Bool:ctor(trueNodes, falseNodes, conditionObj, conditionFunc)
	QBPNode_Bool.super.ctor(self)

	self.trueNodes = trueNodes or {}
	self.falseNodes = falseNodes or {}
	self.conditionObj = conditionObj
	self.conditionFunc = conditionFunc
end

function QBPNode_Bool:executeSync(handler, eventParams)
	local isTrue

	if self.conditionFunc then
		isTrue = self.conditionFunc(self.conditionObj)
	else
		isTrue = self:isTrue(handler, eventParams)
	end

	return isTrue and self.trueNodes or self.falseNodes
end

function QBPNode_Bool:isTrue(handler, eventParams)
	logError(self.__cname .. " 未实现isTrue")

	return false
end

return QBPNode_Bool
