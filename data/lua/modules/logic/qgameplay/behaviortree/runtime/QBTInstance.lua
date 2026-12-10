-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTInstance.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTInstance", package.seeall)

local QBTInstance = class("QBTInstance")

function QBTInstance:ctor(tree, runner)
	self.tree = tree
	self.runner = runner
	self.compositeChildIndex = {}
	self.activeBranchNode = nil
	self.activeTask = nil
	self.taskState = QBTDefine.NodeState.Inactive
	self.taskRunId = 0
	self.taskContext = QBTContext.New()
	self.activeServices = {}
	self.serviceContexts = {}
	self.serviceMemory = {}
end

function QBTInstance:addService(service, context)
	local memory = self.serviceMemory[service]

	if not memory then
		memory = {
			tickId = 0,
			nextTickDelay = 0,
			elapsed = 0,
			initialized = false
		}
		self.serviceMemory[service] = memory
	end

	self.serviceContexts[service] = context

	local services = self.activeServices

	services[#services + 1] = service

	return memory
end

function QBTInstance:removeService(service)
	self.serviceContexts[service] = nil

	local services = self.activeServices

	for index = #services, 1, -1 do
		if services[index] == service then
			table.remove(services, index)

			break
		end
	end
end

function QBTInstance:reset()
	self.taskContext:clear()

	self.activeTask = nil
	self.taskState = QBTDefine.NodeState.Inactive
	self.activeBranchNode = nil

	tabletool.clear(self.compositeChildIndex)

	for _, context in pairs(self.serviceContexts) do
		context:_cancelBindings()
	end

	tabletool.clear(self.activeServices)
	tabletool.clear(self.serviceContexts)
	tabletool.clear(self.serviceMemory)
end

return QBTInstance
