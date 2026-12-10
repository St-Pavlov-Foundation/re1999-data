-- chunkname: @modules/logic/versionactivity4_2/vertinskin/helper/V4a2_VertinSkinHelper.lua

module("modules.logic.versionactivity4_2.vertinskin.helper.V4a2_VertinSkinHelper", package.seeall)

local V4a2_VertinSkinHelper = _M

local function getOpenDayCount(activityId)
	local actInfoMo = ActivityModel.instance:getActMO(activityId)

	if not actInfoMo then
		return nil
	end

	return nil
end

function V4a2_VertinSkinHelper.isClaimGateOpen(mo, activityId)
	local canFinishDay = mo.config and tonumber(mo.config.canFinishDay) or 0

	if canFinishDay <= 0 then
		return true
	end

	local dayCount = getOpenDayCount(activityId)

	if not dayCount then
		return true
	end

	return canFinishDay < dayCount
end

function V4a2_VertinSkinHelper.isTaskVisible(mo, activityId)
	if not mo then
		return false
	end

	return not mo:isLock() and not mo:isExpired()
end

function V4a2_VertinSkinHelper.isTaskPushRelated(activityId, taskIds)
	if not activityId or activityId == 0 or not taskIds then
		return false
	end

	for _, taskId in ipairs(taskIds) do
		local taskConfig = V4a2_VertinSkinConfig.instance:getTaskConfig(taskId)

		if taskConfig and taskConfig.activityId == activityId then
			return true
		end
	end

	return false
end

function V4a2_VertinSkinHelper.getTaskDisplayState(mo, activityId)
	if mo:isFinished() then
		return V4a2_VertinSkinEnum.TaskState.Received
	end

	if mo:alreadyGotReward() then
		if not V4a2_VertinSkinHelper.isClaimGateOpen(mo, activityId) then
			return V4a2_VertinSkinEnum.TaskState.GateBlocked
		end

		return V4a2_VertinSkinEnum.TaskState.Claimable
	end

	if mo.config and (tonumber(mo.config.jumpId) or 0) > 0 then
		return V4a2_VertinSkinEnum.TaskState.Jump
	end

	return V4a2_VertinSkinEnum.TaskState.NoJump
end

local kListenerType_ReadTask = "ReadTask"

function V4a2_VertinSkinHelper.jumpOrToast(mo)
	local jumpId = mo.config and tonumber(mo.config.jumpId) or 0

	if jumpId > 0 then
		GameFacade.jump(jumpId, V4a2_VertinSkinHelper.onJumpFinish, mo)

		return
	end

	GameFacade.showToast(ToastEnum.TaskNotFinish)
end

function V4a2_VertinSkinHelper.onJumpFinish(mo)
	if not mo or not mo.config then
		return
	end

	if mo.config.listenerType ~= kListenerType_ReadTask then
		return
	end

	if mo:isFinished() or mo:alreadyGotReward() then
		return
	end

	TaskRpc.instance:sendFinishReadTaskRequest(mo.id)
end

function V4a2_VertinSkinHelper.getRewardItemList(mo)
	local itemList = {}
	local bonus = mo.config and mo.config.bonus

	if string.nilorempty(bonus) then
		return itemList
	end

	local rewards = string.split(bonus, "|")

	for i, reward in ipairs(rewards) do
		local infos = string.splitToNumber(reward, "#")

		itemList[i] = {
			isIcon = true,
			materilType = infos[1],
			materilId = infos[2],
			quantity = infos[3]
		}
	end

	return itemList
end

function V4a2_VertinSkinHelper.showRewardTip(rewardParam)
	if not rewardParam then
		return
	end

	MaterialTipController.instance:showMaterialInfo(rewardParam[1], rewardParam[2])
end

local function getPanelPopupDailyKey(activityId)
	local dateStr = ServerTime.formatNowInLocal("%Y-%m-%d")

	return string.format("%s#%s#%s#%s", PlayerPrefsKey.FirstShowPatFace, activityId, dateStr, PlayerModel.instance:getPlayinfo().userId)
end

function V4a2_VertinSkinHelper.isPanelPoppedToday(activityId)
	local data = PlayerPrefsHelper.getString(getPanelPopupDailyKey(activityId), "")

	return not string.nilorempty(data)
end

function V4a2_VertinSkinHelper.markPanelPoppedToday(activityId)
	PlayerPrefsHelper.setString(getPanelPopupDailyKey(activityId), "hasEnter")
end

function V4a2_VertinSkinHelper.checkPanelPopup(activityId)
	if not activityId or activityId == 0 then
		return false
	end

	local mo = V4a2_VertinSkinModel.instance:getTaskMo(activityId, V4a2_VertinSkinEnum.SkinTaskId)

	if not mo or mo:isExpired() then
		return false
	end

	if V4a2_VertinSkinHelper.getTaskDisplayState(mo, activityId) ~= V4a2_VertinSkinEnum.TaskState.Claimable then
		return false
	end

	if V4a2_VertinSkinHelper.isPanelPoppedToday(activityId) then
		return false
	end

	return true
end

return V4a2_VertinSkinHelper
