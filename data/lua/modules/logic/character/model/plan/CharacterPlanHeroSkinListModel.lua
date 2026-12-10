-- chunkname: @modules/logic/character/model/plan/CharacterPlanHeroSkinListModel.lua

module("modules.logic.character.model.plan.CharacterPlanHeroSkinListModel", package.seeall)

local CharacterPlanHeroSkinListModel = class("CharacterPlanHeroSkinListModel", ListScrollModel)

function CharacterPlanHeroSkinListModel:setMoList(groupId)
	local planGroupMo = groupId and CharacterModel.instance:getShowHeroPlanMo(groupId)
	local skinInfoList = {}

	if planGroupMo then
		local heroSkins = planGroupMo:getHeroSkinList()

		if heroSkins and #heroSkins > 0 then
			for _, v in ipairs(heroSkins) do
				table.insert(skinInfoList, v)
			end
		end
	end

	self:setList(skinInfoList)
end

CharacterPlanHeroSkinListModel.instance = CharacterPlanHeroSkinListModel.New()

return CharacterPlanHeroSkinListModel
