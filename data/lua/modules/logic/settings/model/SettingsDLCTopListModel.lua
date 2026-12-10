-- chunkname: @modules/logic/settings/model/SettingsDLCTopListModel.lua

module("modules.logic.settings.model.SettingsDLCTopListModel", package.seeall)

local SettingsDLCTopListModel = class("SettingsDLCTopListModel", ListScrollModel)

function SettingsDLCTopListModel:InitList()
	local list = {}
	local co = DLCConfig.instance:getDLCDownloadList()

	for _, v in ipairs(co) do
		table.insert(list, {
			id = v.id,
			name = v.name
		})
	end

	self:setList(list)
end

SettingsDLCTopListModel.instance = SettingsDLCTopListModel.New()

return SettingsDLCTopListModel
