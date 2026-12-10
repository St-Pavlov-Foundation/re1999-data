-- chunkname: @modules/logic/dlc/model/DLCCheckResConfigModel.lua

module("modules.logic.dlc.model.DLCCheckResConfigModel", package.seeall)

local DLCCheckResConfigModel = class("DLCCheckResConfigModel", BaseModel)
local ConfigDir = "configs/dlc/"
local AbName = "configs/dlc"

function DLCCheckResConfigModel:Init()
	self:reInit()
end

function DLCCheckResConfigModel:reInit()
	self._configs = {}
	self._waits = {}
	self._ready = false
	self._emptyData = {
		battles = {},
		stories = {},
		media = {},
		audio = {},
		assets = {}
	}

	self:_loadDlcCheckResConfig()
end

function DLCCheckResConfigModel:_loadDlcCheckResConfig()
	if GameResMgr.IsFromEditorDir then
		self._ready = true
	else
		if self._dlcAbAssetItem then
			self:_setReady()

			return
		end

		loadAbAsset(AbName, false, self._onConfigAbCallback, self)
	end
end

function DLCCheckResConfigModel:_onConfigNoAbCallback(assetItem)
	self._loadedCount = self._loadedCount + 1

	if assetItem and assetItem.IsLoadSuccess then
		local fileName = SLFramework.FileHelper.GetFileName(assetItem.ResPath, false)
		local ok, config = pcall(cjson.decode, assetItem.TextAsset)

		if ok then
			self._configs[ConfigDir .. fileName] = config
		end
	else
		logError("config load fail: " .. (assetItem and assetItem.ResPath or ""))
	end

	if self._loadedCount >= self._totalCount then
		self:_setReady()
	end
end

function DLCCheckResConfigModel:_onConfigAbCallback(assetItem)
	if assetItem and assetItem.IsLoadSuccess then
		if not self._dlcAbAssetItem then
			assetItem:Retain()

			self._dlcAbAssetItem = assetItem
		end
	else
		logError("config load fail: " .. (assetItem and assetItem.ResPath or AbName))
	end

	self:_setReady()
end

function DLCCheckResConfigModel:_getConfig(path)
	if self._configs[path] == nil and self._dlcAbAssetItem then
		local res = self._dlcAbAssetItem:GetResource(path .. ".json")

		if res then
			local ok, config = pcall(cjson.decode, res.text)

			if ok then
				self._configs[path] = config
			end
		end
	end

	return self._configs[path] or self._emptyData
end

function DLCCheckResConfigModel:ensureEpisodeLoaded(episodeId, callback, callbackObj)
	self:_ensureReady(callback, callbackObj)
end

function DLCCheckResConfigModel:ensureBattleLoaded(battleId, callback, callbackObj)
	self:_ensureReady(callback, callbackObj)
end

function DLCCheckResConfigModel:ensureStoryLoaded(storyId, callback, callbackObj)
	self:_ensureReady(callback, callbackObj)
end

function DLCCheckResConfigModel:_ensureReady(callback, callbackObj)
	if self._ready then
		if callback then
			callback(callbackObj)
		end

		return
	end

	if callback then
		table.insert(self._waits, {
			callback = callback,
			callbackObj = callbackObj
		})
	end
end

function DLCCheckResConfigModel:_setReady()
	self._ready = true

	local waits = self._waits

	self._waits = {}

	for _, item in ipairs(waits) do
		item.callback(item.callbackObj)
	end
end

function DLCCheckResConfigModel:getEpisodeRef(episodeId)
	return self:_getConfig(ConfigDir .. "episode_" .. tostring(episodeId))
end

function DLCCheckResConfigModel:getBattleRes(battleId)
	return self:_getConfig(ConfigDir .. "battles_" .. tostring(battleId))
end

function DLCCheckResConfigModel:getStoryRes(storyId)
	return self:_getConfig(ConfigDir .. "story_" .. tostring(storyId))
end

DLCCheckResConfigModel.instance = DLCCheckResConfigModel.New()

return DLCCheckResConfigModel
