-- chunkname: @modules/logic/qgameplay/behaviortree/base/QBTNode.lua

module("modules.logic.qgameplay.behaviortree.base.QBTNode", package.seeall)

local QBTNode = class("QBTNode")

function QBTNode:ctor(name, services)
	self.name = name
	self.services = services or {}
	self.startTickGroup = nil
	self.tickGroup = nil
end

function QBTNode:addService(service)
	table.insert(self.services, service)

	return self
end

return QBTNode
