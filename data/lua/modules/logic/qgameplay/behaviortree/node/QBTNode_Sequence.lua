-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_Sequence.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_Sequence", package.seeall)

local QBTNode_Sequence = class("QBTNode_Sequence", QBTNode_Composite)

function QBTNode_Sequence:getNextChild(prevChild, lastResult)
	local count = #self.children

	if not prevChild then
		if count > 0 then
			return 1
		end

		return nil, QBTDefine.NodeResult.Succeeded
	end

	if lastResult ~= QBTDefine.NodeResult.Succeeded then
		return nil, QBTDefine.NodeResult.Failed
	end

	local nextIndex = prevChild + 1

	if nextIndex <= count then
		return nextIndex
	end

	return nil, QBTDefine.NodeResult.Succeeded
end

return QBTNode_Sequence
