-- chunkname: @modules/logic/versionactivity4_2/library/model/V4a2_LibrarySeaLevelMO.lua

module("modules.logic.versionactivity4_2.library.model.V4a2_LibrarySeaLevelMO", package.seeall)

local V4a2_LibrarySeaLevelMO = pureTable("V4a2_LibrarySeaLevelMO")

function V4a2_LibrarySeaLevelMO:init(co)
	self._co = co
	self._level = co.id
	self._isUnlock = false
	self._isFinish = false
	self._progress = nil
	self._actId = V4a2_LibrarySeaModel.instance:getActId()
	self._eventMos = {}

	local eventCos = V4a2_LibraryConfig.instance:getLeveleventCos(self._level)

	if eventCos then
		for i, v in pairs(eventCos) do
			self._eventMos[i] = {}

			for _, _v in pairs(v) do
				local mo = V4a2_LibrarySeaLevelEventMO.New()

				mo:init(_v)
				table.insert(self._eventMos[i], mo)
			end
		end
	end

	self._dragRange = string.splitToNumber(co.dragLimit, "#")
end

function V4a2_LibrarySeaLevelMO:refreshInfo(info)
	self._isFinish = info and info.isFinished
	self._progress = info and info.progress
	self._isUnlock = info ~= nil
end

function V4a2_LibrarySeaLevelMO:getLevel()
	return self._level
end

function V4a2_LibrarySeaLevelMO:getConfig()
	return self._co
end

function V4a2_LibrarySeaLevelMO:onFinish(isFinish)
	self._isFinish = isFinish
end

function V4a2_LibrarySeaLevelMO:isFinish()
	return self._isFinish
end

function V4a2_LibrarySeaLevelMO:getFormatTime(timeSecond, useEn)
	local result = ""
	local daySuffix = useEn and TimeUtil.DateEnFormat.Day or luaLang("time_day")
	local hourSuffix = useEn and TimeUtil.DateEnFormat.Hour or luaLang("time_hour2")
	local minuteSuffix = useEn and TimeUtil.DateEnFormat.Minute or luaLang("time_minute2")
	local day, hour, min, sec = TimeUtil.secondsToDDHHMMSS(timeSecond)

	if day > 0 then
		result = string.format("%s%s%s%s", day, daySuffix, hour, hourSuffix)
	elseif hour > 0 then
		if min > 0 then
			result = string.format("%s%s%s%s", hour, hourSuffix, min, minuteSuffix)
		else
			result = string.format("%s%s", hour, hourSuffix)
		end
	else
		if min <= 0 then
			min = "<1"
		end

		result = string.format("%s%s", min, minuteSuffix)
	end

	return result
end

function V4a2_LibrarySeaLevelMO:onResetLevel()
	for _, mos in pairs(self._eventMos) do
		for _, mo in pairs(mos) do
			mo:onResetEvent()
		end
	end

	self._gameInfo = nil
end

function V4a2_LibrarySeaLevelMO:getTriggerEvent(time, type)
	local mos = self._eventMos[type]

	if not mos then
		return
	end

	for _, mo in pairs(mos) do
		if not mo:isTrigger() then
			local co = mo:getConfig()

			if time >= co.start and (type == V4a2_LibraryEnum.EventType.Special and co.finish == 0 or time <= co.finish) then
				return mo
			end
		end
	end
end

function V4a2_LibrarySeaLevelMO:refreshGameInfo(info)
	self._gameInfo = info
end

function V4a2_LibrarySeaLevelMO:getGameInfo()
	return self._gameInfo
end

function V4a2_LibrarySeaLevelMO:getStatus()
	if self:isFinish() then
		return V4a2_LibraryEnum.LevelStatus.Finish
	end

	if not self._isUnlock then
		return V4a2_LibraryEnum.LevelStatus.Lock
	end

	return V4a2_LibraryEnum.LevelStatus.Normal
end

function V4a2_LibrarySeaLevelMO:getPreLevelMo()
	local preId = self._co.preId

	if not preId or preId == 0 then
		return
	end

	local preLevelMo = V4a2_LibrarySeaModel.instance:getLevelMo(preId)

	return preLevelMo
end

function V4a2_LibrarySeaLevelMO:getDragRange()
	return self._dragRange
end

return V4a2_LibrarySeaLevelMO
