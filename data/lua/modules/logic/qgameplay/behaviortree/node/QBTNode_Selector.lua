-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_Selector.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_Selector", package.seeall)

local QBTNode_Selector = class("QBTNode_Selector", QBTNode_Composite)

function QBTNode_Selector:getNextChild(prevChild, lastResult)
	local count = #self.children

	if not prevChild then
		if count > 0 then
			return 1
		end

		return nil, QBTDefine.NodeResult.Failed
	end

	if lastResult == QBTDefine.NodeResult.Succeeded then
		return nil, QBTDefine.NodeResult.Succeeded
	end

	local nextIndex = prevChild + 1

	if nextIndex <= count then
		return nextIndex
	end

	return nil, QBTDefine.NodeResult.Failed
end

return QBTNode_Selector
