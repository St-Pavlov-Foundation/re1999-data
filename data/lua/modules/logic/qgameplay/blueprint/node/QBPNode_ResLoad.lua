-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_ResLoad.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_ResLoad", package.seeall)

local QBPNode_ResLoad = class("QBPNode_ResLoad", QBPNode)

QBPNode_ResLoad.isAsync = true

function QBPNode_ResLoad:ctor(paths, callbackObj, callback)
	QBPNode_ResLoad.super.ctor(self)
	assert(type(callback) == "function", "QBPNode_ResLoad 必须设置资源加载完成回调")

	self.paths = paths
	self.callbackObj = callbackObj
	self.callback = callback
end

function QBPNode_ResLoad:onExecute(executor)
	local resLoader = MultiAbLoader.New()

	for _, path in ipairs(self.paths) do
		resLoader:addPath(path)
	end

	local data = executor.data

	data.resLoader = resLoader
	data.isLoaded = false

	local asyncBinding = executor:bindAsync(self._onLoaded)

	resLoader:startLoad(asyncBinding.onAsyncCallback, asyncBinding)
end

function QBPNode_ResLoad:onCleanup(executor)
	local data = executor.data

	if not data.isLoaded and data.resLoader then
		data.resLoader:dispose()
	end

	data.resLoader = nil
	data.isLoaded = nil
end

function QBPNode_ResLoad:_onLoaded(executor)
	local data = executor.data

	self.callback(self.callbackObj, data.resLoader)

	data.resLoader = nil
	data.isLoaded = true

	executor:reqComplete()
end

return QBPNode_ResLoad
