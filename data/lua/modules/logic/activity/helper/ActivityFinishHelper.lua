-- chunkname: @modules/logic/activity/helper/ActivityFinishHelper.lua

module("modules.logic.activity.helper.ActivityFinishHelper", package.seeall)

local ActivityFinishHelper = _M

local function _getPackageIdList(activityConfig)
	local packageIdList = string.splitToNumber(activityConfig.patFaceParam, "#")

	if not packageIdList or next(packageIdList) == nil then
		packageIdList = string.splitToNumber(activityConfig.param, "#")
	end

	return packageIdList or {}
end

local function _isAllPackageSoldOut(packageIdList, missingGoodsAsUnfinished, checkGoodsTask)
	for _, packageId in ipairs(packageIdList) do
		local storeGoodsMo = StoreModel.instance:getGoodsMO(packageId)

		if not storeGoodsMo then
			if missingGoodsAsUnfinished then
				return false
			end
		else
			if not storeGoodsMo:isSoldOut() then
				return false
			end

			if checkGoodsTask then
				local goodsConfig = StoreConfig.instance:getChargeGoodsConfig(packageId)

				if goodsConfig and goodsConfig.taskid and goodsConfig.taskid ~= 0 and StoreCharageConditionalHelper.isHasCanFinishGoodsTask(packageId) then
					return false
				end
			end
		end
	end

	return true
end

function ActivityFinishHelper.CheckRandomSkinGiftFinish(actId)
	if not ActivityType101Model.instance:isType101RewardGet(actId, 1) then
		return false
	end

	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	if not activityConfig then
		return false
	end

	local packageIdList = _getPackageIdList(activityConfig)

	if next(packageIdList) == nil then
		return false
	end

	return _isAllPackageSoldOut(packageIdList, true, false)
end

function ActivityFinishHelper.CheckLinkGiftFinish(actId)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	if not activityConfig then
		return true
	end

	if not ActivityType101Model.instance:hasReceiveAllReward(actId) then
		return false
	end

	local packageIdList = _getPackageIdList(activityConfig)

	if next(packageIdList) == nil then
		return true
	end

	return _isAllPackageSoldOut(packageIdList, true, true)
end

function ActivityFinishHelper.CheckType101PackageFinish(actId)
	local activityConfig = ActivityConfig.instance:getActivityCo(actId)

	if not activityConfig then
		return true
	end

	if not ActivityType101Model.instance:hasReceiveAllReward(actId) then
		return false
	end

	local packageIdList = _getPackageIdList(activityConfig)

	if next(packageIdList) == nil then
		return true
	end

	return _isAllPackageSoldOut(packageIdList, false, false)
end

function ActivityFinishHelper.CheckAct208BonusFinish(actId)
	local bonusConfigList = Act208Config.instance:getBonusListById(actId)

	if not bonusConfigList or next(bonusConfigList) == nil then
		return true
	end

	local infoMo = Act208Model.instance:getInfo(actId)

	if not infoMo then
		return true
	end

	for _, bonusConfig in ipairs(bonusConfigList) do
		local bonusMo = infoMo.bonusDic[bonusConfig.id]

		if bonusMo and bonusMo.status ~= Act208Enum.BonusState.HaveGet then
			return false
		end
	end

	return true
end

ActivityFinishHelper.CheckFuncById = {
	[ActivityEnum.Activity.V3a7_SkinGift] = ActivityFinishHelper.CheckRandomSkinGiftFinish,
	[ActivityEnum.Activity.V4a0_SkinGift] = ActivityFinishHelper.CheckRandomSkinGiftFinish,
	[ActivityEnum.Activity.SP02_LinkGift] = ActivityFinishHelper.CheckLinkGiftFinish,
	[ActivityEnum.Activity.V2a9_Act208] = ActivityFinishHelper.CheckAct208BonusFinish,
	[ActivityEnum.Activity.V3a9_BDuckLinkage] = ActivityFinishHelper.CheckType101PackageFinish
}
ActivityFinishHelper.CheckFuncByConstId = {
	[ActivityEnum.ConstId.RandomSkinGift] = ActivityFinishHelper.CheckRandomSkinGiftFinish,
	[ActivityEnum.ConstId.LinkGift] = ActivityFinishHelper.CheckLinkGiftFinish
}
ActivityFinishHelper.CheckFuncByTypeId = {}

function ActivityFinishHelper.getCheckFunc(actId)
	local checkFunc = ActivityFinishHelper.CheckFuncById[actId]

	if checkFunc then
		return checkFunc
	end

	local activityConfig = ActivityConfig.instance:getActivityCo(actId, true)

	if activityConfig then
		checkFunc = ActivityFinishHelper.CheckFuncByTypeId[activityConfig.typeId]

		if checkFunc then
			return checkFunc
		end
	end

	for constId, constCheckFunc in pairs(ActivityFinishHelper.CheckFuncByConstId) do
		if ActivityConfig.instance:getConstAsNum(constId) == actId then
			return constCheckFunc
		end
	end

	return nil
end

local _isSelfChecked = false

function ActivityFinishHelper.checkSelfOnce()
	if _isSelfChecked then
		return
	end

	_isSelfChecked = true

	if not isDebugBuild then
		return
	end

	for actId, checkFunc in pairs(ActivityFinishHelper.CheckFuncById) do
		if type(checkFunc) ~= "function" then
			logWarn(string.format("ActivityFinishHelper 检测函数登记无效 actId:%s", actId))
		end

		if not ActivityConfig.instance:getActivityCo(actId, true) then
			logWarn(string.format("ActivityFinishHelper 登记的活动在配置表不存在 actId:%s", actId))
		end
	end

	for constId, checkFunc in pairs(ActivityFinishHelper.CheckFuncByConstId) do
		if type(checkFunc) ~= "function" then
			logWarn(string.format("ActivityFinishHelper 检测函数登记无效 constId:%s", constId))
		end

		if not ActivityConfig.instance:getConstAsNum(constId) then
			logWarn(string.format("ActivityFinishHelper 复刻活动常量未配置，检测不会生效 constId:%s", constId))
		end
	end
end

return ActivityFinishHelper
