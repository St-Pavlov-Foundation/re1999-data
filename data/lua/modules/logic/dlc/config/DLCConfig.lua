-- chunkname: @modules/logic/dlc/config/DLCConfig.lua

module("modules.logic.dlc.config.DLCConfig", package.seeall)

local DLCConfig = class("DLCConfig", BaseConfig)

function DLCConfig:reqConfigNames()
	return {
		"dlc_ressplit",
		"dlc_download",
		"dlc_download_check"
	}
end

function DLCConfig:onConfigLoaded(configName, configTable)
	if configName == "dlc_ressplit" then
		self.dlcResSplit = configTable
		self._chapterDlcTypeDict = nil
	elseif configName == "dlc_download" then
		self.dlcDownload = configTable
	elseif configName == "dlc_download_check" then
		self.dlcDownloadCheck = configTable
	end
end

function DLCConfig:getDLCResSplitInfo(dlcType)
	return self.dlcResSplit.configDict[dlcType]
end

function DLCConfig:getAllDLCType()
	return self.dlcResSplit.configDict
end

function DLCConfig:getDLCTypeByChapterId(chapterId)
	local list = self.dlcResSplit and self.dlcResSplit.configList

	if not list then
		return nil
	end

	if not self._chapterDlcTypeDict then
		self._chapterDlcTypeDict = {}

		for _, co in ipairs(list) do
			if co.chapter then
				for _, id in ipairs(co.chapter) do
					self._chapterDlcTypeDict[id] = co.packName
				end
			end
		end
	end

	return self._chapterDlcTypeDict[chapterId]
end

function DLCConfig:getDLCDownloadGroup(id)
	return self.dlcDownload.configDict[id]
end

function DLCConfig:getDLCDownloadList()
	return self.dlcDownload.configList
end

function DLCConfig:getDLCDownloadCheck(episodeId)
	local list = self.dlcDownloadCheck and self.dlcDownloadCheck.configList

	if not list then
		return nil
	end

	for i, co in ipairs(list) do
		if co.episodeId == episodeId then
			return co
		end
	end

	return nil
end

DLCConfig.instance = DLCConfig.New()

return DLCConfig
