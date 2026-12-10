-- chunkname: @modules/logic/character/model/plan/CharacterSwitchPlanHeroListModel.lua

module("modules.logic.character.model.plan.CharacterSwitchPlanHeroListModel", package.seeall)

local CharacterSwitchPlanHeroListModel = class("CharacterSwitchPlanHeroListModel", ListScrollModel)

function CharacterSwitchPlanHeroListModel:_isLegalSkin(skinId)
	if not skinId or not self._mainHeroList then
		return
	end

	for _, mo in ipairs(self._mainHeroList) do
		if mo.skinId == skinId then
			return
		end
	end

	return true
end

function CharacterSwitchPlanHeroListModel:initHeroList()
	self._mainHeroList = {}

	local heroList = HeroModel.instance:getList()

	for i, heroMO in ipairs(heroList) do
		local skinId = heroMO.config.skinId

		if self:_isLegalSkin(skinId) then
			local defaultMainHeroMO = CharacterMainHeroMO.New()

			defaultMainHeroMO:init(heroMO, skinId, false)
			table.insert(self._mainHeroList, defaultMainHeroMO)
		end
	end

	local hadPastSkins = CharacterPastModel.instance:hadPastSkins()

	if hadPastSkins then
		for heroId, list in pairs(hadPastSkins) do
			local heroMo = HeroModel.instance:getByHeroId(heroId)

			if not heroMo then
				local skinId = list[1]

				if self:_isLegalSkin(skinId) then
					local defaultMainHeroMO = CharacterMainHeroMO.New()

					heroMo = HeroMo.New()

					local config = HeroConfig.instance:getHeroCO(heroId)

					heroMo:initFromConfig(config)

					heroMo.skin = skinId

					defaultMainHeroMO:init(heroMo, skinId, false)
					table.insert(self._mainHeroList, defaultMainHeroMO)
				end
			end
		end
	end
end

function CharacterSwitchPlanHeroListModel:setGroupId(groupId)
	self._planGroupId = groupId
end

function CharacterSwitchPlanHeroListModel:getGroupId()
	return self._planGroupId
end

function CharacterSwitchPlanHeroListModel:_isDefaultSkinId(mainHeroMO)
	return mainHeroMO.skinId == mainHeroMO.heroMO.config.skinId
end

function CharacterSwitchPlanHeroListModel:_commonSort(a, b)
	if self._planGroupId then
		local planGrouMo = CharacterModel.instance:getShowHeroPlanMo(self._planGroupId)
		local a_skinCount = planGrouMo:getHeroSkinCount(a.heroMO.heroId)
		local b_skinCount = planGrouMo:getHeroSkinCount(b.heroMO.heroId)

		if a_skinCount ~= b_skinCount then
			return b_skinCount < a_skinCount
		end
	end
end

function CharacterSwitchPlanHeroListModel:sortByTime(asceTime)
	table.sort(self._mainHeroList, function(a, b)
		local result = self:_commonSort(a, b)

		if result ~= nil then
			return result
		end

		if a.heroMO.createTime ~= b.heroMO.createTime then
			if a.heroMO.createTime == 0 then
				return false
			end

			if b.heroMO.createTime == 0 then
				return true
			end

			if asceTime then
				return a.heroMO.createTime < b.heroMO.createTime
			else
				return a.heroMO.createTime > b.heroMO.createTime
			end
		end

		return a.heroMO.heroId < b.heroMO.heroId
	end)
	self:setList(self._mainHeroList)
end

function CharacterSwitchPlanHeroListModel:sortByRare(asceRare)
	table.sort(self._mainHeroList, function(a, b)
		local result = self:_commonSort(a, b)

		if result ~= nil then
			return result
		end

		if a.heroMO.config.rare == b.heroMO.config.rare then
			return a.heroMO.config.id < b.heroMO.config.id
		end

		if a.heroMO.config.rare ~= b.heroMO.config.rare then
			if asceRare then
				return a.heroMO.config.rare < b.heroMO.config.rare
			else
				return a.heroMO.config.rare > b.heroMO.config.rare
			end
		end

		return a.heroMO.heroId < b.heroMO.heroId
	end)
	self:setList(self._mainHeroList)
end

function CharacterSwitchPlanHeroListModel:getHeroList()
	if not self._mainHeroList then
		self:initHeroList()
	end

	if not self._mainHeroList then
		return HeroModel.instance:getList()
	end

	return self._mainHeroList
end

function CharacterSwitchPlanHeroListModel:getShowMainHero()
	if not self._tempHeroId then
		self._tempHeroId, self._tempSkinId, self._tempIsRandom, self._tempSelectGroupId = CharacterSwitchListModel.instance:getMainHero()
	end

	return self._tempHeroId, self._tempSkinId, self._tempIsRandom, self._tempSelectGroupId
end

function CharacterSwitchPlanHeroListModel:onEditorGroupHero(groupId)
	self:setGroupId(groupId)

	local firstMo = self:getByIndex(1)

	if firstMo and groupId ~= nil then
		local heroId = firstMo.heroMO.heroId
		local skin = firstMo.skinId

		self:selectCell(1, true)
		self:setSelectIndex(1)
		CharacterController.instance:dispatchEvent(CharacterEvent.onSwitchPlanHero, heroId, skin)
	else
		local heroId, skin = CharacterSwitchListModel.instance:getMainHero()
		local moList = self:getList()

		for i, mo in ipairs(moList) do
			if mo.heroMO.heroId == heroId then
				self:selectCell(i, true)
				self:setSelectIndex(i)
				CharacterController.instance:dispatchEvent(CharacterEvent.onSwitchPlanHero, heroId, skin)

				break
			end
		end
	end
end

function CharacterSwitchPlanHeroListModel:changeMainHero(heroId, skinId)
	self._tempHeroId, self._tempSkinId = heroId, skinId
end

function CharacterSwitchPlanHeroListModel:setSelectIndex(index)
	self._selectHeroIndex = index
end

function CharacterSwitchPlanHeroListModel:clearSelectHeroItem()
	if self._selectHeroIndex then
		self:selectCell(self._selectHeroIndex, false)
	end
end

CharacterSwitchPlanHeroListModel.instance = CharacterSwitchPlanHeroListModel.New()

return CharacterSwitchPlanHeroListModel
