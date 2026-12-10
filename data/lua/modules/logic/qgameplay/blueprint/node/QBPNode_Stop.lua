-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Stop.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Stop", package.seeall)

local QBPNode_Stop = class("QBPNode_Stop", QBPNode)

QBPNode_Stop.isStopEntry = true

function QBPNode_Stop:ctor(nextNode)
	QBPNode_Stop.super.ctor(self)
	self:next(nextNode)
end

return QBPNode_Stop
