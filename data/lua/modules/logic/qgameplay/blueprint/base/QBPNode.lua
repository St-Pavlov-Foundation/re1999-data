-- chunkname: @modules/logic/qgameplay/blueprint/base/QBPNode.lua

module("modules.logic.qgameplay.blueprint.base.QBPNode", package.seeall)

local QBPNode = class("QBPNode")

QBPNode.isAsync = false
QBPNode.isComposite = false
QBPNode.isStartEntry = false
QBPNode.isEventEntry = false
QBPNode.isStopEntry = false

function QBPNode:ctor()
	self.nextNodes = {}
end

function QBPNode:next(node)
	if node then
		table.insert(self.nextNodes, node)
	end
end

function QBPNode:executeSync(handler, eventParams)
	error(self.__cname .. " 未实现executeSync")
end

function QBPNode:onExecute(executor)
	error(self.__cname .. " 未实现onExecute")
end

function QBPNode:onCleanup(executor)
	return
end

return QBPNode
