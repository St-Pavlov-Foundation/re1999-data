-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaLevelItem.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaLevelItem", package.seeall)

local V4a2_Library_SeaLevelItem = class("V4a2_Library_SeaLevelItem", ListScrollCellExtend)

function V4a2_Library_SeaLevelItem:onInitView()
	self._goitem = gohelper.findChild(self.viewGO, "#go_item")
	self._gonormal = gohelper.findChild(self.viewGO, "#go_item/#go_normal")
	self._gofinish = gohelper.findChild(self.viewGO, "#go_item/#go_finish")
	self._goselect = gohelper.findChild(self.viewGO, "#go_item/#go_select")
	self._golock = gohelper.findChild(self.viewGO, "#go_item/#go_lock")
	self._txttime = gohelper.findChildText(self.viewGO, "#go_item/#go_lock/lock/#txt_time")
	self._btnclick = gohelper.findChildButtonWithAudio(self.viewGO, "#go_item/#btn_click")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_Library_SeaLevelItem:addEvents()
	self._btnclick:AddClickListener(self._btnclickOnClick, self)
end

function V4a2_Library_SeaLevelItem:removeEvents()
	self._btnclick:RemoveClickListener()
end

function V4a2_Library_SeaLevelItem:_btnclickOnClick()
	local selecetLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()

	if selecetLevel == self._level then
		return
	end

	local status = self._mo:getStatus()
	local isUnlock = status ~= V4a2_LibraryEnum.LevelStatus.Lock

	if not isUnlock then
		ToastController.instance:showToast(ToastEnum.V4a2_Library_SeaLevel_lockTip2)

		return
	end

	local preMo = self._mo:getPreLevelMo()

	if preMo and not preMo:isFinish() then
		ToastController.instance:showToast(ToastEnum.V4a2_Library_SeaLevel_lockTip)

		return
	end

	V4a2_LibrarySeaModel.instance:onSelectLevel(self._level)
	V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnSelectSeaLevel, self._level)
end

function V4a2_Library_SeaLevelItem:_editableInitView()
	self._anim = self.viewGO:GetComponent(typeof(UnityEngine.Animator))
	self._golocktimebg = gohelper.findChild(self.viewGO, "#go_item/#go_lock/lock")
	self._curAniName = "lock_idel"

	self:_playAni()

	self._actId = V4a2_LibrarySeaModel.instance:getActId()

	gohelper.setActive(self._goselect, true)
	gohelper.setActive(self._gofinish, true)
	gohelper.setActive(self._golock, true)
	gohelper.setActive(self._gonormal, true)
end

function V4a2_Library_SeaLevelItem:_editableAddEvents()
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnSelectSeaLevel, self._onSelectSeaLevel, self)
end

function V4a2_Library_SeaLevelItem:_editableRemoveEvents()
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnSelectSeaLevel, self._onSelectSeaLevel, self)
end

function V4a2_Library_SeaLevelItem:_onSelectSeaLevel()
	self:refreshStatus()
end

function V4a2_Library_SeaLevelItem:onUpdateMO(mo)
	self._mo = mo
	self._level = mo:getLevel()
end

function V4a2_Library_SeaLevelItem:_isShow()
	local preLevelMo = self._mo:getPreLevelMo()

	if not preLevelMo then
		return true
	end

	local preStatus = preLevelMo:getStatus()

	return preStatus ~= V4a2_LibraryEnum.LevelStatus.Lock
end

function V4a2_Library_SeaLevelItem:refreshStatus(delayAniTime)
	TaskDispatcher.cancelTask(self._playAni, self)

	delayAniTime = delayAniTime or 0

	local isShow = self:_isShow()

	gohelper.setActive(self.viewGO, isShow)

	if not isShow then
		return
	end

	local selecetLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()
	local aniStatusKey = "V4a2_Library_SeaLevelItem_LevelAniStatus_" .. self._actId .. self._level
	local saveValue = GameUtil.playerPrefsGetNumberByUserId(aniStatusKey, V4a2_LibraryEnum.LevelStatus.Lock)
	local status = self._mo:getStatus()
	local aniName

	if status == V4a2_LibraryEnum.LevelStatus.Lock then
		aniName = "lock_idel"
	elseif selecetLevel == self._level then
		aniName = "select"
		delayAniTime = 0
	elseif status == V4a2_LibraryEnum.LevelStatus.Finish then
		aniName = status == saveValue and "finish_idel" or "finish"
	else
		aniName = status == saveValue and "unlock_idel" or "unlock"
	end

	if status ~= saveValue then
		GameUtil.playerPrefsSetNumberByUserId(aniStatusKey, status)
	else
		delayAniTime = 0
	end

	if self._curAniName ~= aniName then
		self._curAniName = aniName

		if delayAniTime > 0 then
			TaskDispatcher.runDelay(self._playAni, self, delayAniTime)
		else
			self:_playAni()
		end
	end

	self:refreshUnlock()
end

function V4a2_Library_SeaLevelItem:_playAni()
	self._anim:Play(self._curAniName, 0, 0)
end

function V4a2_Library_SeaLevelItem:refreshUnlock()
	local isShow = self:_isShow()
	local isShowTime = isShow and self:_isShowTime()

	if isShowTime then
		local offsetSecond = ServerTime.getToadyEndTimeStamp(true) - ServerTime.now()
		local hourSecond = offsetSecond % TimeUtil.OneDaySecond
		local timeStr = self._mo:getFormatTime(hourSecond)

		self._txttime.text = timeStr
	end

	gohelper.setActive(self._golocktimebg, isShowTime)
	gohelper.setActive(self._txttime.gameObject, isShowTime)
end

function V4a2_Library_SeaLevelItem:_isShowTime()
	local status = self._mo:getStatus()
	local seconds = ActivityModel.instance:getRemainTimeSec(self._actId)

	if seconds > 0 then
		local day, hour, min, sec = TimeUtil.secondsToDDHHMMSS(seconds)

		if day <= 0 then
			return false
		end
	end

	if status == V4a2_LibraryEnum.LevelStatus.Lock then
		return true
	end
end

function V4a2_Library_SeaLevelItem:onDestroyView()
	TaskDispatcher.cancelTask(self._playAni, self)
end

return V4a2_Library_SeaLevelItem
