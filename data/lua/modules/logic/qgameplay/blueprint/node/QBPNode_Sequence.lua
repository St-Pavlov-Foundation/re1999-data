-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Sequence.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Sequence", package.seeall)

local QBPNode_Sequence = class("QBPNode_Sequence", QBPNode_Composite)

function QBPNode_Sequence:onStartScope(scope)
	if #self.nodes == 0 then
		return false
	end

	scope.curIndex = 1
	scope.activeCount = 1

	scope.runner:pushNode(scope.handler, scope, self.nodes[1], scope.eventParams, scope.allowStopping)

	return true
end

function QBPNode_Sequence:onScopeBranchComplete(scope)
	if scope.curIndex < #self.nodes then
		scope.curIndex = scope.curIndex + 1
		scope.activeCount = 1

		scope.runner:pushNode(scope.handler, scope, self.nodes[scope.curIndex], scope.eventParams, scope.allowStopping)

		return true
	end

	return false
end

return QBPNode_Sequence
