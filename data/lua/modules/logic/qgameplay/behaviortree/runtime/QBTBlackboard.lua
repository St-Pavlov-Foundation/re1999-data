-- chunkname: @modules/logic/qgameplay/behaviortree/runtime/QBTBlackboard.lua

module("modules.logic.qgameplay.behaviortree.runtime.QBTBlackboard", package.seeall)

local QBTBlackboard = class("QBTBlackboard")

function QBTBlackboard:ctor(blackboardValues)
	self._values = {}
	self._observers = {}

	if blackboardValues then
		for key, value in pairs(blackboardValues) do
			self._values[key] = value
		end
	end
end

function QBTBlackboard:get(key, defaultValue)
	local value = self._values[key]

	if value == nil then
		return defaultValue
	end

	return value
end

function QBTBlackboard:set(key, value)
	local oldValue = self._values[key]

	if oldValue == value then
		return
	end

	self._values[key] = value

	local list = self._observers[key]

	if list then
		for index = 1, #list, 2 do
			local callback = list[index]
			local callbackObj = list[index + 1]

			if callback then
				callback(callbackObj, key, value, oldValue)
			end
		end
	end
end

function QBTBlackboard:observe(key, callback, callbackObj)
	local list = self._observers[key]

	if not list then
		list = {}
		self._observers[key] = list
	end

	local count = #list

	for index = 1, count, 2 do
		if list[index] == callback and list[index + 1] == callbackObj then
			return
		end
	end

	list[count + 1] = callback
	list[count + 2] = callbackObj
end

function QBTBlackboard:unobserve(key, callback, callbackObj)
	local list = self._observers[key]

	if not list then
		return
	end

	local count = #list

	for index = 1, count, 2 do
		if list[index] == callback and list[index + 1] == callbackObj then
			local lastBase = count - 1

			if index < lastBase then
				list[index] = list[lastBase]
				list[index + 1] = list[lastBase + 1]
			end

			list[lastBase] = nil
			list[lastBase + 1] = nil

			return
		end
	end
end

return QBTBlackboard
