-- chunkname: @modules/logic/qgameplay/blueprint/runtime/QBPAsyncBinding.lua

module("modules.logic.qgameplay.blueprint.runtime.QBPAsyncBinding", package.seeall)

local QBPAsyncBinding = class("QBPAsyncBinding")

function QBPAsyncBinding:setData(executor, callback)
	self.executor = executor
	self.callback = callback
end

function QBPAsyncBinding:clear()
	self.executor = nil
	self.callback = nil
end

function QBPAsyncBinding:onAsyncCallback(...)
	local executor = self.executor

	if executor then
		executor.runner:executeAsyncCallback(self, ...)
	end
end

function QBPAsyncBinding:executeAsyncCallback(...)
	local executor = self.executor

	self.callback(executor.node, executor, ...)
end

return QBPAsyncBinding
