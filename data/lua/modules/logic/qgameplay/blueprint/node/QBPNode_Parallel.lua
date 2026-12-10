-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Parallel.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Parallel", package.seeall)

local QBPNode_Parallel = class("QBPNode_Parallel", QBPNode_Composite)

function QBPNode_Parallel:onStartScope(scope)
	local count = #self.nodes

	if count == 0 then
		return false
	end

	scope.activeCount = count

	scope.runner:pushNodes(scope.handler, scope, self.nodes, scope.eventParams, scope.allowStopping)

	return true
end

function QBPNode_Parallel:onScopeBranchComplete(scope)
	return false
end

return QBPNode_Parallel
