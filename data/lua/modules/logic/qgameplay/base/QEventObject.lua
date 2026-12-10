-- chunkname: @modules/logic/qgameplay/base/QEventObject.lua

module("modules.logic.qgameplay.base.QEventObject", package.seeall)

local QEventObject = class("QEventObject", QObject)

QEventObject.DefaultPriority = 2
QEventObject.MaxDispatchDepth = 32

function QEventObject:ctor(...)
	QEventObject.super.ctor(self, ...)

	self._eventMap = nil
end

function QEventObject:_releaseResources()
	QEventObject.super._releaseResources(self)

	self._eventMap = nil
end

function QEventObject:registerCallback(eventName, callback, cbObj, priority)
	if not callback then
		logError("QEventObject registerCallback callback should not be nil!")

		return
	end

	local eventMap = self._eventMap

	if not eventMap then
		eventMap = {}
		self._eventMap = eventMap
	end

	local entry = eventMap[eventName]

	if not entry then
		entry = {
			needSort = false,
			dispatchDepth = 0,
			count = 0,
			hasPriority = false,
			dirty = false,
			list = {}
		}
		eventMap[eventName] = entry
	end

	local list = entry.list
	local count = entry.count

	for index = 1, count, 4 do
		if list[index + 3] and list[index] == callback and list[index + 1] == cbObj then
			return
		end
	end

	priority = priority or QEventObject.DefaultPriority

	local isNonDefault = priority ~= QEventObject.DefaultPriority

	if isNonDefault then
		entry.hasPriority = true
	end

	if entry.dispatchDepth > 0 then
		list[count + 1] = callback
		list[count + 2] = cbObj
		list[count + 3] = priority
		list[count + 4] = true
		entry.count = count + 4

		if entry.hasPriority then
			entry.needSort = true
		end

		return
	end

	if not entry.hasPriority then
		list[count + 1] = callback
		list[count + 2] = cbObj
		list[count + 3] = priority
		list[count + 4] = true
		entry.count = count + 4

		return
	end

	local insertPos = count + 1

	while insertPos > 1 and priority < list[insertPos - 2] do
		list[insertPos] = list[insertPos - 4]
		list[insertPos + 1] = list[insertPos - 3]
		list[insertPos + 2] = list[insertPos - 2]
		list[insertPos + 3] = list[insertPos - 1]
		insertPos = insertPos - 4
	end

	list[insertPos] = callback
	list[insertPos + 1] = cbObj
	list[insertPos + 2] = priority
	list[insertPos + 3] = true
	entry.count = count + 4
end

function QEventObject:unregisterCallback(eventName, callback, cbObj, removeAll)
	local eventMap = self._eventMap

	if not eventMap then
		return
	end

	local entry = eventMap[eventName]

	if not entry or entry.count == 0 then
		return
	end

	local list = entry.list
	local count = entry.count

	if entry.dispatchDepth > 0 then
		for index = 1, count, 4 do
			if list[index + 3] and list[index] == callback and (removeAll or list[index + 1] == cbObj) then
				list[index] = nil
				list[index + 1] = nil
				list[index + 2] = nil
				list[index + 3] = false
				entry.dirty = true

				if not removeAll then
					return
				end
			end
		end

		return
	end

	if removeAll then
		local writeIndex = 1

		for readIndex = 1, count, 4 do
			if list[readIndex] ~= callback then
				if writeIndex ~= readIndex then
					list[writeIndex] = list[readIndex]
					list[writeIndex + 1] = list[readIndex + 1]
					list[writeIndex + 2] = list[readIndex + 2]
					list[writeIndex + 3] = list[readIndex + 3]
				end

				writeIndex = writeIndex + 4
			end
		end

		for index = writeIndex, count do
			list[index] = nil
		end

		entry.count = writeIndex - 1

		if entry.count == 0 then
			entry.hasPriority = false
			entry.needSort = false
		end

		return
	end

	for index = 1, count, 4 do
		if list[index] == callback and list[index + 1] == cbObj then
			local shiftEnd = count - 4

			for moveIndex = index, shiftEnd, 4 do
				list[moveIndex] = list[moveIndex + 4]
				list[moveIndex + 1] = list[moveIndex + 5]
				list[moveIndex + 2] = list[moveIndex + 6]
				list[moveIndex + 3] = list[moveIndex + 7]
			end

			list[count - 3] = nil
			list[count - 2] = nil
			list[count - 1] = nil
			list[count] = nil
			entry.count = shiftEnd

			if shiftEnd == 0 then
				entry.hasPriority = false
				entry.needSort = false
			end

			return
		end
	end
end

function QEventObject:unregisterAllCallback(eventName)
	local eventMap = self._eventMap

	if not eventMap then
		return
	end

	local entry = eventMap[eventName]

	if not entry or entry.count == 0 then
		return
	end

	local list = entry.list
	local count = entry.count

	if entry.dispatchDepth > 0 then
		for index = 1, count, 4 do
			if list[index + 3] then
				list[index] = nil
				list[index + 1] = nil
				list[index + 2] = nil
				list[index + 3] = false
			end
		end

		entry.dirty = true

		return
	end

	for index = 1, count do
		list[index] = nil
	end

	entry.count = 0
	entry.dirty = false
	entry.hasPriority = false
	entry.needSort = false
end

function QEventObject:dispatchEvent(eventName, ...)
	local eventMap = self._eventMap

	if not eventMap then
		return
	end

	local entry = eventMap[eventName]

	if not entry or entry.count == 0 then
		return
	end

	if entry.dispatchDepth >= QEventObject.MaxDispatchDepth then
		logError("QEventObject dispatchEvent 嵌套深度超过上限: " .. tostring(eventName))

		return
	end

	local list = entry.list
	local endIndex = entry.count

	entry.dispatchDepth = entry.dispatchDepth + 1

	for index = 1, endIndex, 4 do
		if list[index + 3] then
			local callback = list[index]
			local cbObj = list[index + 1]

			if cbObj ~= nil then
				xpcall(callback, __G__TRACKBACK__, cbObj, ...)
			else
				xpcall(callback, __G__TRACKBACK__, ...)
			end

			if not self._eventMap then
				return
			end
		end
	end

	local depth = entry.dispatchDepth - 1

	entry.dispatchDepth = depth

	if depth == 0 then
		if entry.dirty then
			self:_compactEventEntry(entry)
		end

		if entry.needSort then
			self:_sortEventEntry(entry)
		end
	end
end

function QEventObject:_compactEventEntry(entry)
	local list = entry.list
	local count = entry.count
	local writeIndex = 1

	for readIndex = 1, count, 4 do
		if list[readIndex + 3] then
			if writeIndex ~= readIndex then
				list[writeIndex] = list[readIndex]
				list[writeIndex + 1] = list[readIndex + 1]
				list[writeIndex + 2] = list[readIndex + 2]
				list[writeIndex + 3] = true
			end

			writeIndex = writeIndex + 4
		end
	end

	for index = writeIndex, count do
		list[index] = nil
	end

	entry.count = writeIndex - 1
	entry.dirty = false

	if entry.count == 0 then
		entry.hasPriority = false
		entry.needSort = false
	end
end

function QEventObject:_sortEventEntry(entry)
	local list = entry.list
	local count = entry.count

	for index = 5, count, 4 do
		local cb = list[index]
		local cbObj = list[index + 1]
		local priority = list[index + 2]
		local alive = list[index + 3]
		local pos = index

		while pos > 1 and priority < list[pos - 2] do
			list[pos] = list[pos - 4]
			list[pos + 1] = list[pos - 3]
			list[pos + 2] = list[pos - 2]
			list[pos + 3] = list[pos - 1]
			pos = pos - 4
		end

		if pos ~= index then
			list[pos] = cb
			list[pos + 1] = cbObj
			list[pos + 2] = priority
			list[pos + 3] = alive
		end
	end

	entry.needSort = false
end

return QEventObject
