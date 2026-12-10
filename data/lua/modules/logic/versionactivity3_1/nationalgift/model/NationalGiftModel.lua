-- chunkname: @modules/logic/versionactivity3_1/nationalgift/model/NationalGiftModel.lua

module("modules.logic.versionactivity3_1.nationalgift.model.NationalGiftModel", package.seeall)

local NationalGiftModel = class("NationalGiftModel", BaseModel)

function NationalGiftModel:onInit()
	self:reInit()
end

function NationalGiftModel:reInit()
	self._actInfoDict = {}
end

function NationalGiftModel:setActInfo(info)
	local actId = info and info.activityId or self:getCurVersionActId()

	if not self._actInfoDict[actId] then
		self._actInfoDict[actId] = NationalGiftMO.New()
	end

	if not info then
		return
	end

	self._actInfoDict[actId]:init(info)
end

function NationalGiftModel:setActActive(active, actId)
	actId = actId or self:getCurVersionActId()

	if self._actInfoDict[actId] then
		self._actInfoDict[actId]:updateActActive(active)
	end
end

function NationalGiftModel:updateBonusStatus(bonusId, status, actId)
	actId = actId or self:getCurVersionActId()

	if self._actInfoDict[actId] then
		self._actInfoDict[actId]:updateBonusStatus(bonusId, status)
	end
end

function NationalGiftModel:updateBonuses(bonuses, actId)
	actId = actId or self:getCurVersionActId()

	if self._actInfoDict[actId] then
		self._actInfoDict[actId]:updateBonuses(bonuses)
	end
end

function NationalGiftModel:isBonusActive(actId)
	actId = actId or self:getCurVersionActId()

	return self._actInfoDict[actId] and self._actInfoDict[actId].isActive
end

function NationalGiftModel:getBonusList(actId)
	actId = actId or self:getCurVersionActId()

	return self._actInfoDict[actId] and self._actInfoDict[actId].bonuses
end

function NationalGiftModel:getBonusEndTime(actId)
	actId = actId or self:getCurVersionActId()

	if not self._actInfoDict[actId] then
		return 0
	end

	local time = tonumber(self._actInfoDict[actId].endTime) / 1000

	return time
end

function NationalGiftModel:getBuyEndTime()
	local packageStoreId = self:getNationalGiftStoreId()
	local chargeCo = StoreConfig.instance:getChargeGoodsConfig(packageStoreId)

	if not chargeCo then
		return 0
	end

	if type(chargeCo.offlineTime) == "number" then
		return chargeCo.offlineTime / 1000
	else
		if string.nilorempty(chargeCo.offlineTime) then
			return 0
		end

		local endTime = TimeUtil.stringToTimestamp(chargeCo.offlineTime)

		return endTime
	end

	return 0
end

function NationalGiftModel:isBonusGet(bonusId, actId)
	actId = actId or self:getCurVersionActId()

	return self._actInfoDict[actId] and self._actInfoDict[actId]:isBonusGet(bonusId)
end

function NationalGiftModel:isBonusCouldGet(bonusId, actId)
	actId = actId or self:getCurVersionActId()

	return self._actInfoDict[actId] and self._actInfoDict[actId]:isBonusCouldGet(bonusId)
end

function NationalGiftModel:isGiftHasBuy(actId)
	actId = actId or self:getCurVersionActId()

	return self._actInfoDict[actId] and self._actInfoDict[actId].isActive
end

function NationalGiftModel:getCurRewardDay()
	local day = 1
	local bonusList = self:getBonusList()

	for index, bonus in ipairs(bonusList) do
		if bonus.status ~= NationalGiftEnum.Status.NoGet then
			day = index
		end
	end

	return day
end

function NationalGiftModel:isNeedShowReddot()
	local lv = GameUtil.playerPrefsGetNumberByUserId(PlayerPrefsKey.BpOperActLvUpReddotShow, 0)

	return lv > 0
end

function NationalGiftModel:getNationalGiftStoreId(actId)
	actId = actId or self:getCurVersionActId()

	local bonusCo = NationalGiftConfig.instance:getBonusCo(1, actId)

	return bonusCo.packsId
end

function NationalGiftModel:getCurVersionActId()
	return ActivityConfig.instance:getConstAsNum(9, VersionActivity3_3Enum.ActivityId.NationalGift)
end

local sOldPrefabBonusCount = 5
local ActId2ViewName = {
	[ActivityEnum.Activity.V4a2_NationalGift] = {
		full = "V4a2_NationalGiftFullView",
		buyTip = "V4a2_NationalGiftBuyTipView"
	}
}
local ViewKey2BranchKey = {
	full = "NationalGiftFullView",
	buyTip = "NationalGiftBuyTipView"
}

function NationalGiftModel:getViewNameByActId(viewKey, defaultViewName)
	local actId = self:getCurVersionActId()
	local viewCfg = ActId2ViewName[actId]

	if viewCfg and viewCfg[viewKey] then
		local viewName = ViewName[viewCfg[viewKey]]

		if viewName then
			return viewName
		end

		logError(string.format("NationalGiftModel:getViewNameByActId ActId2ViewName 声明的 %s 未在 module_views 注册，回落到分支版本路由", viewCfg[viewKey]))
	else
		local bonusCos = NationalGiftConfig.instance:getBonusCos(actId)

		if bonusCos and #bonusCos > sOldPrefabBonusCount then
			logError(string.format("NationalGiftModel:getViewNameByActId actId=%s 奖励已超过 %s 档，但 ActId2ViewName 未声明 %s 视图，回落到分支版本路由", tostring(actId), sOldPrefabBonusCount, viewKey))
		end
	end

	local branchKey = ViewKey2BranchKey[viewKey]

	if not branchKey then
		return defaultViewName
	end

	return GameBranchMgr.instance:Vxax_ViewName(branchKey, defaultViewName)
end

NationalGiftModel.instance = NationalGiftModel.New()

return NationalGiftModel
