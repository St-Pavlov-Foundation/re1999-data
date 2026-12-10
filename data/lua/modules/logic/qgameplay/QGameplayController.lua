-- chunkname: @modules/logic/qgameplay/QGameplayController.lua

module("modules.logic.qgameplay.QGameplayController", package.seeall)

local QGameplayController = class("QGameplayController", BaseController)

function QGameplayController:ctor()
	QGameplayController.super.ctor(self)

	self._worlds = {}
	self._worldClasses = {
		[QGameplayEnum.WorldType.TacBattle] = TacBattleWorld,
		[QGameplayEnum.WorldType.TacPve] = TacPveWorld,
		[QGameplayEnum.WorldType.TacPvp] = TacPvpWorld
	}
	self._defaultTimer = TaskDispatcherTimerAdapter.New()
	self.blueprintPool = QBPPool.New()
end

function QGameplayController:reInit()
	self:removeAllWorlds()
end

function QGameplayController:createWorld(worldType, rootGo, ...)
	if self._worlds[worldType] then
		logError("QGameplayController:createWorld 当前类型已有运行中的 World")

		return
	end

	local world = self._worldClasses[worldType].New(worldType, rootGo, ...)

	self._worlds[worldType] = world

	return world
end

function QGameplayController:startWorld(worldType, rootGo, ...)
	local world = self:createWorld(worldType, rootGo, ...)

	if world then
		world:enable()
	end

	return world
end

function QGameplayController:getWorld(worldType)
	return self._worlds[worldType]
end

function QGameplayController:removeWorld(worldType)
	local world = self._worlds[worldType]

	if not world then
		return
	end

	if world.parent then
		logError("QGameplayController:removeWorld 子 World 不允许单独移除，应由父 World 释放")

		return
	end

	world:release()
end

function QGameplayController:removeAllWorlds()
	local rootWorldTypes = {}

	for worldType, world in pairs(self._worlds) do
		if not world.parent then
			table.insert(rootWorldTypes, worldType)
		end
	end

	for _, worldType in ipairs(rootWorldTypes) do
		self:removeWorld(worldType)
	end
end

function QGameplayController:unregisterWorld(worldType)
	self._worlds[worldType] = nil
end

function QGameplayController:getDefaultTimer()
	return self._defaultTimer
end

QGameplayController.instance = QGameplayController.New()

return QGameplayController
