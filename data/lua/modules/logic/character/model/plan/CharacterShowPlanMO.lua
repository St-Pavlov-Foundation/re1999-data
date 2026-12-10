-- chunkname: @modules/logic/character/model/plan/CharacterShowPlanMO.lua

module("modules.logic.character.model.plan.CharacterShowPlanMO", package.seeall)

local CharacterShowPlanMO = pureTable("CharacterShowPlanMO")

function CharacterShowPlanMO:initMo(index)
	self._groupId = index
	self._heroInfoDic = {}
	self._heroSkinCount = {}
	self._editorHeroInfo = {}
	self._editorHeroSkinCount = {}
end

function CharacterShowPlanMO:refreshInfo(info)
	self._heroInfoDic = {}
	self._heroSkinList = {}
	self._heroSkinCount = {}

	for _, v in ipairs(info.heroCoverItems) do
		if not string.nilorempty(v) then
			local split = string.splitToNumber(v, "#")
			local heroId = split[1]

			if not self._heroInfoDic[heroId] then
				self._heroInfoDic[heroId] = {}
			end

			self._heroInfoDic[heroId][split[2]] = true

			table.insert(self._heroSkinList, {
				heroId = heroId,
				skin = split[2]
			})
		end
	end

	self:_sortHeroSkinList()

	for heroId, v in pairs(self._heroInfoDic) do
		self._heroSkinCount[heroId] = tabletool.len(v)
	end
end

function CharacterShowPlanMO:_sortHeroSkinList()
	table.sort(self._heroSkinList, function(a, b)
		if a.heroId == b.heroId then
			return a.skin < b.skin
		end

		return a.heroId < b.heroId
	end)
end

function CharacterShowPlanMO:getName()
	return GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("show_hero_plan_title"), GameUtil.getNum2Chinese(self._groupId))
end

function CharacterShowPlanMO:getGroupId()
	return self._groupId
end

function CharacterShowPlanMO:getHeroInfo()
	return self._heroInfoDic
end

function CharacterShowPlanMO:getHeroSkinList()
	return self._heroSkinList
end

function CharacterShowPlanMO:getEditorHeroInfo()
	return self._editorHeroInfo
end

function CharacterShowPlanMO:saveEditorHero()
	self._heroInfoDic = {}
	self._heroSkinList = {}

	for heroId, v in pairs(self._editorHeroInfo) do
		for skin in pairs(v) do
			if not self._heroInfoDic[heroId] then
				self._heroInfoDic[heroId] = {}
			end

			self._heroInfoDic[heroId][skin] = true

			table.insert(self._heroSkinList, {
				heroId = heroId,
				skin = skin
			})
		end
	end

	for heroId, v in pairs(self._heroInfoDic) do
		self._heroSkinCount[heroId] = tabletool.len(v)
	end

	self:_sortHeroSkinList()
end

function CharacterShowPlanMO:getFirstEditorHeroSkin(heroId)
	if not self._heroInfoDic[heroId] then
		return
	end

	local skinId

	for skin, v in pairs(self._heroInfoDic[heroId]) do
		if v and (not skinId or skin < skinId) then
			skinId = skin
		end
	end

	return skinId
end

function CharacterShowPlanMO:hasHeroSkin(heroId, skin)
	return self._editorHeroInfo[heroId] and self._editorHeroInfo[heroId][skin]
end

function CharacterShowPlanMO:getHeroSkinCount(heroId)
	return self._editorHeroSkinCount[heroId] and self._editorHeroSkinCount[heroId] or 0
end

function CharacterShowPlanMO:changeEditorHeroSkin(heroId, skin)
	if not self._editorHeroInfo then
		self._editorHeroInfo = {}
		self._editorHeroSkinCount = {}
	end

	if self:hasHeroSkin(heroId, skin) then
		self._editorHeroInfo[heroId][skin] = nil
		self._editorHeroSkinCount[heroId] = tabletool.len(self._editorHeroInfo[heroId])

		return false
	end

	if not self._editorHeroInfo[heroId] then
		self._editorHeroInfo[heroId] = {}
	end

	self._editorHeroInfo[heroId][skin] = true
	self._editorHeroSkinCount[heroId] = tabletool.len(self._editorHeroInfo[heroId])

	return true
end

function CharacterShowPlanMO:hasEditorHeroSkin(heroId, skin)
	if not self._editorHeroInfo then
		self._editorHeroInfo = {}

		return
	end

	for i, info in ipairs(self._editorHeroInfo) do
		if heroId == info.heroId and skin and skin == info.skinId then
			return i
		end
	end
end

function CharacterShowPlanMO:resetEditorHeroSkin()
	self._editorHeroInfo = {}
	self._editorHeroSkinCount = {}

	for heroId, v in pairs(self._heroInfoDic) do
		for skin in pairs(v) do
			if not self._editorHeroInfo[heroId] then
				self._editorHeroInfo[heroId] = {}
			end

			self._editorHeroInfo[heroId][skin] = true
		end
	end

	for heroId, v in pairs(self._editorHeroInfo) do
		self._editorHeroSkinCount[heroId] = tabletool.len(v)
	end
end

function CharacterShowPlanMO:clearHeroSkin()
	self._editorHeroInfo = {}
	self._editorHeroSkinCount = {}
	self._heroInfoDic = {}
	self._heroSkinList = {}
	self._heroSkinCount = {}
end

function CharacterShowPlanMO:isChangeEditor()
	for heroId, list in pairs(self._heroInfoDic) do
		for skin in pairs(list) do
			if not self._editorHeroInfo[heroId] or not self._editorHeroInfo[heroId][skin] then
				return true
			end
		end
	end

	for heroId, list in pairs(self._editorHeroInfo) do
		for skin in pairs(list) do
			if not self._heroInfoDic[heroId] or not self._heroInfoDic[heroId][skin] then
				return true
			end
		end
	end
end

function CharacterShowPlanMO:clearHero(heroId)
	self._editorHeroInfo[heroId] = nil
	self._editorHeroSkinCount[heroId] = 0
end

return CharacterShowPlanMO
