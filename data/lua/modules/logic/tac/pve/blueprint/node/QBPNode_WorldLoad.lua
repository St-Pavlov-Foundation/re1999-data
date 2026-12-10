-- chunkname: @modules/logic/tac/pve/blueprint/node/QBPNode_WorldLoad.lua

module("modules.logic.tac.pve.blueprint.node.QBPNode_WorldLoad", package.seeall)

local QBPNode_WorldLoad = class("QBPNode_WorldLoad", QBPNode)

QBPNode_WorldLoad.isAsync = true

function QBPNode_WorldLoad:ctor(createWorldFunc, obj)
	QBPNode_WorldLoad.super.ctor(self)

	self.createWorldFunc = createWorldFunc
	self.obj = obj
end

function QBPNode_WorldLoad:onExecute(executor)
	local world = self.createWorldFunc(self.obj)

	executor.data.world = world

	executor:bindAsyncEvent(world, TacPveEvent.OnWorldLoaded_TacPve, self._onWorldLoaded)
	world:enable()
end

function QBPNode_WorldLoad:_onWorldLoaded(executor)
	executor:reqComplete()
end

return QBPNode_WorldLoad
