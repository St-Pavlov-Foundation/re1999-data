-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Timeline.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Timeline", package.seeall)

local QBPNode_Timeline = class("QBPNode_Timeline", QBPNode)

QBPNode_Timeline.isAsync = true

function QBPNode_Timeline:ctor(timeline, playSpeedCallback, playSpeedObj, notifyHandlers, notifyHandlerObj)
	QBPNode_Timeline.super.ctor(self)

	self._timeline = timeline
	self._playSpeedCallback = playSpeedCallback
	self._playSpeedObj = playSpeedObj
	self._notifyHandlers = notifyHandlers
	self._notifyHandlerObj = notifyHandlerObj
end

function QBPNode_Timeline:onExecute(executor)
	local context = executor:getContext()
	local playSpeed = 1

	if self._playSpeedCallback then
		playSpeed = self._playSpeedCallback(self._playSpeedObj, context)
	end

	local asyncBinding = executor:bindAsync(self._onComplete)
	local player = executor.world.poolMgr.timelinePlayerPool:getWithoutEnable(nil, self._timeline, context, asyncBinding.onAsyncCallback, asyncBinding, playSpeed, self._notifyHandlers, self._notifyHandlerObj)

	executor.data.player = player

	player:enable()
end

function QBPNode_Timeline:onCleanup(executor)
	local player = executor.data.player

	if player then
		executor.data.player = nil

		player.world.poolMgr.timelinePlayerPool:recycle(player)
	end
end

function QBPNode_Timeline:_onComplete(executor)
	executor:reqComplete()
end

return QBPNode_Timeline
