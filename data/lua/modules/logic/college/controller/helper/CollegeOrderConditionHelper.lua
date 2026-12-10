-- chunkname: @modules/logic/college/controller/helper/CollegeOrderConditionHelper.lua

module("modules.logic.college.controller.helper.CollegeOrderConditionHelper", package.seeall)

local CollegeOrderConditionHelper = class("CollegeOrderConditionHelper")

function CollegeOrderConditionHelper.getCondParams(conditionId)
	local co = lua_college_building_order_condition.configDict[conditionId]

	if not co then
		logError(string.format("条件配置不存在 conditionId:%s", conditionId))

		return
	end

	local param = {}

	if not string.nilorempty(co.param) then
		param = string.split(co.param, "#")

		for i = 1, #param do
			param[i] = tonumber(param[i]) or param[i]
		end
	end

	return param, co
end

function CollegeOrderConditionHelper.getCondition(conditionId, isNoStart, heroUids)
	local param, co = CollegeOrderConditionHelper.getCondParams(conditionId)

	if not co then
		return false, ""
	end

	local func = CollegeOrderConditionHelper["getCondition_" .. co.name]

	if func then
		return func(isNoStart, heroUids, co.desc, unpack(param))
	end

	return false, ""
end

function CollegeOrderConditionHelper.isMatchCond(conditionId, heroMo)
	local param, co = CollegeOrderConditionHelper.getCondParams(conditionId)
	local func = CollegeOrderConditionHelper["matchCondition_" .. co.name]

	if func then
		return func(heroMo, unpack(param))
	end

	return false
end

function CollegeOrderConditionHelper.getCondition_orderCharacterCount(isNoStart, heroUids, desc, count)
	if string.nilorempty(desc) then
		desc = luaLang("college_ordercharactercount")
	end

	local len = #heroUids

	if not isNoStart then
		len = count
	end

	len = math.min(len, count)

	return count <= len, GameUtil.getSubPlaceholderLuaLangTwoParam(desc, len, count)
end

function CollegeOrderConditionHelper.matchCondition_orderCharacterCount(heroMo, count)
	return true
end

function CollegeOrderConditionHelper.getCondition_orderCharacterLevel(isNoStart, heroUids, desc, level, count)
	if string.nilorempty(desc) then
		desc = luaLang("college_ordercharacterlevel")
	end

	local haveCount = 0

	if isNoStart then
		for i = 1, #heroUids do
			local heroUid = heroUids[i]
			local heroMo = CollegeModel.instance:getSceneMo().characterBox.charactersMap[heroUid]

			if heroMo and level <= heroMo.level then
				haveCount = haveCount + 1
			end
		end

		haveCount = math.min(haveCount, count)
	else
		haveCount = count
	end

	return count <= haveCount, GameUtil.getSubPlaceholderLuaLangThreeParam(desc, haveCount, count, level)
end

function CollegeOrderConditionHelper.matchCondition_orderCharacterLevel(heroMo, level, count)
	return level <= heroMo.level
end

function CollegeOrderConditionHelper.getCondition_orderCharacterRarity(isNoStart, heroUids, desc, quality, count)
	if string.nilorempty(desc) then
		desc = luaLang("college_ordercharacterrarity")
	end

	local haveCount = 0

	if isNoStart then
		for i = 1, #heroUids do
			local heroUid = heroUids[i]
			local heroMo = CollegeModel.instance:getSceneMo().characterBox.charactersMap[heroUid]

			if heroMo and quality <= heroMo.co.rarity then
				haveCount = haveCount + 1
			end
		end

		haveCount = math.min(haveCount, count)
	else
		haveCount = count
	end

	local colorStr = luaLang("college_color_" .. quality)

	return count <= haveCount, GameUtil.getSubPlaceholderLuaLangThreeParam(desc, haveCount, count, colorStr)
end

function CollegeOrderConditionHelper.matchCondition_orderCharacterRarity(heroMo, quality, count)
	return quality <= heroMo.co.rarity
end

function CollegeOrderConditionHelper.getCondition_orderEntryTags(isNoStart, heroUids, desc, ...)
	if string.nilorempty(desc) then
		desc = luaLang("college_orderentrytags")
	end

	local list = {
		...
	}
	local needCount = #list
	local haveCount = needCount

	if isNoStart then
		local tagDict = GameUtil.listToDict(list)

		for i = 1, #heroUids do
			local heroUid = heroUids[i]
			local heroMo = CollegeModel.instance:getSceneMo().characterBox.charactersMap[heroUid]

			for _, v in ipairs(heroMo.entries) do
				if not string.nilorempty(v.co.orderTags) then
					for _, tag in ipairs(string.split(v.co.orderTags, "#")) do
						tagDict[tag] = nil
					end
				end
			end
		end

		haveCount = needCount - tabletool.len(tagDict)
	end

	return needCount <= haveCount, GameUtil.getSubPlaceholderLuaLangTwoParam(desc, haveCount, needCount)
end

function CollegeOrderConditionHelper.matchCondition_orderEntryTags(heroMo, ...)
	local tagDict = GameUtil.listToDict({
		...
	})

	for _, v in ipairs(heroMo.entries) do
		if not string.nilorempty(v.co.orderTags) then
			for _, tag in ipairs(string.split(v.co.orderTags, "#")) do
				if tagDict[tag] then
					return true
				end
			end
		end
	end

	return false
end

return CollegeOrderConditionHelper
