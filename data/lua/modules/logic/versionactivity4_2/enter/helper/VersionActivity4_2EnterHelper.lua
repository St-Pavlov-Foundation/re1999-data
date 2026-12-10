-- chunkname: @modules/logic/versionactivity4_2/enter/helper/VersionActivity4_2EnterHelper.lua

module("modules.logic.versionactivity4_2.enter.helper.VersionActivity4_2EnterHelper", package.seeall)

local VersionActivity4_2EnterHelper = class("VersionActivity4_2EnterHelper")

function VersionActivity4_2EnterHelper.GetIsShowReplayBtn(actId)
	local result = false

	if actId then
		result = ActivityConfig.instance:getActivityTabButtonState(actId)
	end

	return result
end

function VersionActivity4_2EnterHelper.GetIsShowTabRemainTime(actId)
	if not actId then
		return false
	end

	local _, _, result = ActivityConfig.instance:getActivityTabButtonState(actId)

	return result
end

function VersionActivity4_2EnterHelper.GetIsShowAchievementBtn(actId)
	if not actId then
		return false
	end

	local _, result = ActivityConfig.instance:getActivityTabButtonState(actId)

	return result
end

function VersionActivity4_2EnterHelper.getItemTypeIdQuantity(coStr)
	if not coStr then
		return
	end

	local attribute = string.splitToNumber(coStr, "#")

	return attribute[1], attribute[2], attribute[3]
end

function VersionActivity4_2EnterHelper.GetActivityPrefsKeyWithUser(key)
	local actKey = VersionActivity4_2EnterHelper.GetActivityPrefsKey(key)

	return PlayerModel.instance:getPlayerPrefsKey(actKey)
end

function VersionActivity4_2EnterHelper.GetActivityPrefsKey(key)
	return VersionActivity4_2Enum.ActivityId.EnterView .. key
end

return VersionActivity4_2EnterHelper
