-- chunkname: @modules/logic/summon/model/SummonLuckyBagModel.lua

module("modules.logic.summon.model.SummonLuckyBagModel", package.seeall)

local SummonLuckyBagModel = class("SummonLuckyBagModel", BaseModel)

function SummonLuckyBagModel:isLuckyBagOpened(poolId, luckyBagId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if summonServerMO and summonServerMO.luckyBagMO then
		return summonServerMO.luckyBagMO:isOpened(luckyBagId)
	end

	return false
end

function SummonLuckyBagModel:getGachaRemainTimes(poolId)
	local poolCo = SummonConfig.instance:getSummonPool(poolId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)
	local times = SummonConfig.getSummonSSRTimes(poolCo)
	local luckyBagList = self:getActiveLuckyBagIds(poolId)

	if luckyBagList and next(luckyBagList) then
		if summonServerMO and summonServerMO.luckyBagMO then
			local totalCount = #luckyBagList
			local remainBagCount = math.max(0, totalCount - summonServerMO.luckyBagMO.getTimes)
			local remainCount = remainBagCount * times - summonServerMO.luckyBagMO.notSSRCount

			return math.max(0, remainCount)
		else
			return 0
		end
	else
		return 0
	end
end

function SummonLuckyBagModel:isPoolDrained(poolId, pendingBagCount)
	local poolCo = SummonConfig.instance:getSummonPool(poolId)

	if not poolCo or not SummonConfig.poolTypeIsLuckyBag(poolCo.type) then
		return nil
	end

	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if not summonServerMO or not summonServerMO.luckyBagMO then
		return nil
	end

	local luckyBagList = self:getActiveLuckyBagIds(poolId)

	if not luckyBagList or #luckyBagList <= 0 then
		return nil
	end

	local gotTimes = summonServerMO.luckyBagMO.getTimes
	local totalCount = #luckyBagList
	local isDrained = totalCount <= gotTimes + (pendingBagCount or 0)

	return isDrained
end

function SummonLuckyBagModel:isLuckyBagGot(poolId, luckyBagId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if summonServerMO and summonServerMO.luckyBagMO then
		return summonServerMO.luckyBagMO:isGot(luckyBagId)
	end

	return false
end

function SummonLuckyBagModel:getLuckyGodCount(poolId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if summonServerMO and summonServerMO.luckyBagMO then
		return summonServerMO.luckyBagMO.getTimes
	end

	return 0
end

function SummonLuckyBagModel:isLuckyBagChosen(poolId, luckyBagId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if summonServerMO and summonServerMO.luckyBagMO then
		return summonServerMO.luckyBagMO:isChosen(luckyBagId)
	end

	return false
end

function SummonLuckyBagModel:getChosenLuckyBagIds(poolId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if summonServerMO and summonServerMO.luckyBagMO then
		return summonServerMO.luckyBagMO.chooseLuckyBagIds
	end

	return {}
end

function SummonLuckyBagModel:getChosenCount(poolId)
	local summonServerMO = SummonMainModel.instance:getPoolServerMO(poolId)

	if summonServerMO and summonServerMO.luckyBagMO then
		return summonServerMO.luckyBagMO:getChosenCount()
	end

	return 0
end

function SummonLuckyBagModel:hasChosenAll(poolId)
	local chooseCount = SummonConfig.instance:getLuckyBagChooseCount(poolId)

	if chooseCount <= 0 then
		return true
	end

	return chooseCount <= self:getChosenCount(poolId)
end

function SummonLuckyBagModel:needChooseLuckyBag(poolId)
	if not SummonConfig.poolNeedChooseLuckyBag(poolId) then
		return false
	end

	return not self:hasChosenAll(poolId)
end

function SummonLuckyBagModel:getActiveLuckyBagIds(poolId)
	if SummonConfig.poolNeedChooseLuckyBag(poolId) then
		local chosenIds = self:getChosenLuckyBagIds(poolId)

		if chosenIds and #chosenIds > 0 then
			return chosenIds
		end
	end

	local configIds = SummonConfig.instance:getSummonLuckyBag(poolId)

	return configIds
end

function SummonLuckyBagModel:needAutoPopup(poolId, luckyBagId)
	local playerInfo = PlayerModel.instance:getPlayinfo()

	if not playerInfo or playerInfo.userId == 0 then
		return nil
	end

	local localKey = string.format("LuckyBagAutoPopup_%s_%s_%s", playerInfo.userId, poolId, luckyBagId)
	local record = PlayerPrefsHelper.getString(localKey, "")
	local need = string.nilorempty(record)

	return need
end

function SummonLuckyBagModel:recordAutoPopup(poolId, luckyBagId)
	local playerInfo = PlayerModel.instance:getPlayinfo()

	if not playerInfo or playerInfo.userId == 0 then
		return nil
	end

	local localKey = string.format("LuckyBagAutoPopup_%s_%s_%s", playerInfo.userId, poolId, luckyBagId)

	PlayerPrefsHelper.setString(localKey, "1")
end

function SummonLuckyBagModel:clearAutoPopupRecords(poolId)
	local playerInfo = PlayerModel.instance:getPlayinfo()

	if not playerInfo or playerInfo.userId == 0 then
		return 0
	end

	local prefix = string.format("LuckyBagAutoPopup_%s_", tostring(playerInfo.userId))

	if poolId then
		prefix = string.format("%s%s_", prefix, tostring(poolId))
	end

	local cleared = 0

	for key, hasKey in pairs(PlayerPrefsHelper._keySet) do
		if hasKey and string.sub(key, 1, #prefix) == prefix then
			PlayerPrefsHelper.deleteKey(key)

			cleared = cleared + 1
		end
	end

	if cleared > 0 then
		UnityEngine.PlayerPrefs.Save()
	end

	return cleared
end

SummonLuckyBagModel.GMResetCommandKeywords = {
	"pool",
	"luckybag",
	"fudai"
}

function SummonLuckyBagModel:tryClearAutoPopupByGMCommand(commandText)
	if string.nilorempty(commandText) then
		return 0
	end

	local lowerText = string.lower(commandText)
	local isResetCommand = false

	for _, keyword in ipairs(SummonLuckyBagModel.GMResetCommandKeywords) do
		if string.find(lowerText, keyword, 1, true) then
			isResetCommand = true

			break
		end
	end

	if not isResetCommand then
		return 0
	end

	local cleared = 0
	local handledPoolIds = {}
	local hasPoolId = false

	for poolIdStr in string.gmatch(commandText, "%d+") do
		local poolId = tonumber(poolIdStr)

		if poolId and not handledPoolIds[poolId] then
			handledPoolIds[poolId] = true
			hasPoolId = true

			local poolCo = SummonConfig.instance:getSummonPool(poolId)

			if poolCo and SummonConfig.poolTypeIsLuckyBag(poolCo.type) then
				cleared = cleared + self:clearAutoPopupRecords(poolId)
			end
		end
	end

	if not hasPoolId then
		cleared = cleared + self:clearAutoPopupRecords(nil)
	end

	return cleared
end

SummonLuckyBagModel.instance = SummonLuckyBagModel.New()

return SummonLuckyBagModel
