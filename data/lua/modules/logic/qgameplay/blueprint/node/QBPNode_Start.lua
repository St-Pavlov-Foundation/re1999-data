-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Start.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Start", package.seeall)

local QBPNode_Start = class("QBPNode_Start", QBPNode)

QBPNode_Start.isStartEntry = true

function QBPNode_Start:ctor(nextNode)
	QBPNode_Start.super.ctor(self)
	self:next(nextNode)
end

return QBPNode_Start
