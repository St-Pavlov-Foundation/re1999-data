-- chunkname: @modules/logic/versionactivity4_2/library/model/V4a2_LibrarySeaModel.lua

module("modules.logic.versionactivity4_2.library.model.V4a2_LibrarySeaModel", package.seeall)

local V4a2_LibrarySeaModel = class("V4a2_LibrarySeaModel", BaseModel)

function V4a2_LibrarySeaModel:onInit()
	self:reInit()
end

function V4a2_LibrarySeaModel:reInit()
	self._levelMos = nil
	self._actId = nil
	self._levelMoList = nil
end

function V4a2_LibrarySeaModel:getActId()
	if not self._actId then
		local defalutCo = lua_activity255_stage.configList[1]

		self._actId = ActivityConfig.instance:getConstAsNum(V4a2_LibraryEnum.ActivityConst, defalutCo and defalutCo.activityId or 14114)
	end

	return self._actId
end

function V4a2_LibrarySeaModel:setActId(actId)
	self._actId = actId
end

function V4a2_LibrarySeaModel:refreshInfo(msg)
	local list = {}

	for _, v in ipairs(msg.episodes) do
		list[v.episodeId] = v
	end

	for _, mo in ipairs(self:getLevelMoList()) do
		local info = list[mo:getLevel()]

		mo:refreshInfo(info)
	end

	self:refreshTodayGameTimes(msg.todayGameCount)
end

function V4a2_LibrarySeaModel:refreshTodayGameTimes(times)
	self._todayGameTimes = times
end

function V4a2_LibrarySeaModel:_initLevelMos()
	self._levelMos = {}
	self._levelMoList = {}

	self:onSelectLevel()

	local actId = self:getActId()
	local cos = V4a2_LibraryConfig.instance:getActLevelCos(actId)

	if cos then
		for _, co in pairs(cos) do
			local mo = V4a2_LibrarySeaLevelMO.New()

			mo:init(co)

			self._levelMos[mo:getLevel()] = mo

			table.insert(self._levelMoList, mo)
		end
	end

	table.sort(self._levelMoList, function(a, b)
		local a_co = a:getConfig()
		local b_co = b:getConfig()

		if a_co.openDay ~= b_co.openDay then
			return a_co.openDay < b_co.openDay
		end

		if a_co.level ~= b_co.level then
			return a_co.level < b_co.level
		end

		return a_co.id < b_co.id
	end)
end

function V4a2_LibrarySeaModel:getLevelMos()
	if not self._levelMos then
		self:_initLevelMos()
	end

	return self._levelMos
end

function V4a2_LibrarySeaModel:getLevelMoList()
	if not self._levelMoList then
		self:_initLevelMos()
	end

	return self._levelMoList
end

function V4a2_LibrarySeaModel:getLevelMo(level)
	return self._levelMos[level]
end

function V4a2_LibrarySeaModel:getSelectLevel()
	return self._selectLevel
end

function V4a2_LibrarySeaModel:onSelectLevel(level)
	self._selectLevel = level
end

function V4a2_LibrarySeaModel:clearAllPlayerPrefs()
	local actId = self:getActId()

	for _, mo in ipairs(self:getLevelMoList()) do
		local level = mo:getLevel()
		local aniStatusKey = "V4a2_Library_SeaLevelItem_LevelAniStatus_" .. actId .. level

		GameUtil.playerPrefsSetNumberByUserId(aniStatusKey, V4a2_LibraryEnum.LevelStatus.Lock)
	end
end

V4a2_LibrarySeaModel.instance = V4a2_LibrarySeaModel.New()

return V4a2_LibrarySeaModel
