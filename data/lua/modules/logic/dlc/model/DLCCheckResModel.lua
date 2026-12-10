-- chunkname: @modules/logic/dlc/model/DLCCheckResModel.lua

module("modules.logic.dlc.model.DLCCheckResModel", package.seeall)

local DLCCheckResModel = class("DLCCheckResModel", BaseModel)

function DLCCheckResModel:Init()
	self._audioFormat = "audios/" .. SLFramework.FrameworkSettings.CurPlatformName .. "/%s.bnk"
	self._audioLangFormat = "audios/" .. SLFramework.FrameworkSettings.CurPlatformName .. "/%s/%s.bnk"

	self:reInit()
end

function DLCCheckResModel:reInit()
	self.assetList = {}
	self.mediaList = {}
end

function DLCCheckResModel:getABassetList()
	return self.assetList
end

function DLCCheckResModel:getNoABassetList()
	return self.mediaList
end

function DLCCheckResModel:addAssets(path)
	table.insert(self.assetList, path)
end

function DLCCheckResModel:addAudioLang(path)
	local curLang = GameConfig:GetCurVoiceShortcut()

	table.insert(self.mediaList, string.format(self._audioLangFormat, curLang, path))
end

function DLCCheckResModel:addAudio(path)
	table.insert(self.mediaList, string.format(self._audioFormat, path))
end

function DLCCheckResModel:addVideo(path)
	table.insert(self.mediaList, path)
end

function DLCCheckResModel:getSize()
	if GameResMgr.IsFromEditorDir then
		return 0
	end

	local massHotUpdate = SLFramework.GameUpdate.MassHotUpdate.New()

	massHotUpdate:SetLoadResLua(self.assetList, self.mediaList)

	return tonumber(tostring(massHotUpdate:GetAllSize()))
end

DLCCheckResModel.instance = DLCCheckResModel.New()

return DLCCheckResModel
