-- chunkname: @modules/logic/qgameplay/behaviortree/node/QBTNode_Service.lua

module("modules.logic.qgameplay.behaviortree.node.QBTNode_Service", package.seeall)

local QBTNode_Service = class("QBTNode_Service")

function QBTNode_Service:ctor(name, interval, randomDeviation)
	self.name = name
	self.interval = interval or 0
	self.randomDeviation = randomDeviation or 0
	self.tickGroup = nil
	self.callTickOnSearchStart = false
	self.restartTimerOnEachActivation = false
end

function QBTNode_Service:onStart(context)
	return
end

function QBTNode_Service:onFinish(context)
	return
end

function QBTNode_Service:onTick(context, dt)
	return
end

function QBTNode_Service:getNextTickDelay()
	if self.randomDeviation == 0 then
		return self.interval
	end

	local minDelay = math.max(0, self.interval - self.randomDeviation)

	return minDelay + math.random() * (self.interval + self.randomDeviation - minDelay)
end

return QBTNode_Service
