-- chunkname: @modules/logic/character/model/CharacterVoiceModel.lua

module("modules.logic.character.model.CharacterVoiceModel", package.seeall)

local CharacterVoiceModel = class("CharacterVoiceModel", ListScrollModel)

function CharacterVoiceModel:setVoiceList(infos)
	self._moList = {}

	if infos then
		self._moList = infos

		local lockedDic = {}

		for _, mo in ipairs(self._moList) do
			if lockedDic[mo.id] == nil then
				lockedDic[mo.id] = CharacterDataModel.instance:isCurHeroAudioLocked(mo.id) and 1 or 0
			end
		end

		table.sort(self._moList, function(a, b)
			local alock = lockedDic[a.id] or 0
			local block = lockedDic[b.id] or 0

			if alock ~= block then
				return alock < block
			elseif a.score ~= b.score and alock == 1 and block == 1 then
				return a.score < b.score
			elseif a.sortId ~= b.sortId then
				return a.sortId < b.sortId
			else
				return a.id < b.id
			end
		end)
	end

	self:setList(self._moList)
end

function CharacterVoiceModel:setNeedItemAni(need)
	self._needItemAni = need
end

function CharacterVoiceModel:isNeedItemAni()
	return self._needItemAni
end

CharacterVoiceModel.instance = CharacterVoiceModel.New()

return CharacterVoiceModel
