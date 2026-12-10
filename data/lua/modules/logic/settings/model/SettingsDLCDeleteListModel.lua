-- chunkname: @modules/logic/settings/model/SettingsDLCDeleteListModel.lua

module("modules.logic.settings.model.SettingsDLCDeleteListModel", package.seeall)

local SettingsDLCDeleteListModel = class("SettingsDLCDeleteListModel", ListScrollModel)

SettingsDLCDeleteListModel.instance = SettingsDLCDeleteListModel.New()

function SettingsDLCDeleteListModel:refreshDLCDeleteList()
	self._selectDelDict = {}

	local allList = DLCTypeInfoModel.instance:getList()
	local canDeleteList = {}

	for i, v in ipairs(allList) do
		if v:getStatus() == DLCEnum.Status.Downloaded then
			table.insert(canDeleteList, v)
		end
	end

	self:setList(canDeleteList)
end

function SettingsDLCDeleteListModel:setSelectDel(dlcType, isAdd)
	self._selectDelDict[dlcType] = isAdd
end

function SettingsDLCDeleteListModel:isSelectDel(dlcType)
	return self._selectDelDict[dlcType] == true
end

function SettingsDLCDeleteListModel:getSelectDelDict()
	return self._selectDelDict
end

return SettingsDLCDeleteListModel
