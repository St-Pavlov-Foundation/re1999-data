-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaLevelView.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaLevelView", package.seeall)

local V4a2_Library_SeaLevelView = class("V4a2_Library_SeaLevelView", BaseView)

function V4a2_Library_SeaLevelView:onInitView()
	self._goRewardItem = gohelper.findChild(self.viewGO, "root/#go_RewardItem")
	self._gomap = gohelper.findChild(self.viewGO, "root/fullbg/#go_map")
	self._golevelpos = gohelper.findChild(self.viewGO, "root/fullbg/#go_map/#go_levelpos")
	self._gosmokepos = gohelper.findChild(self.viewGO, "root/fullbg/#go_map/#go_smokepos")
	self._gosmoke = gohelper.findChild(self.viewGO, "root/fullbg/#go_map/#go_smoke")
	self._godrag = gohelper.findChild(self.viewGO, "root/#go_drag")
	self._goitem = gohelper.findChild(self.viewGO, "root/#go_item")
	self._txttime = gohelper.findChildText(self.viewGO, "root/right/timebg/#txt_time")
	self._txtdesc = gohelper.findChildText(self.viewGO, "root/right/#txt_desc")
	self._btnenter = gohelper.findChildButtonWithAudio(self.viewGO, "root/right/#btn_enter")
	self._golevel = gohelper.findChild(self.viewGO, "root/#go_level")
	self._txttitle = gohelper.findChildText(self.viewGO, "root/#go_level/#txt_title")
	self._txtdifficulty = gohelper.findChildText(self.viewGO, "root/#go_level/#txt_difficulty")
	self._btnstart = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_level/#btn_start")
	self._btnclose = gohelper.findChildButtonWithAudio(self.viewGO, "root/#go_level/#btn_close")
	self._golevelreward = gohelper.findChild(self.viewGO, "root/#go_level/reward")
	self._golevelrewardItem = gohelper.findChild(self.viewGO, "root/#go_level/go_reward")
	self._simglevel = gohelper.findChildSingleImage(self.viewGO, "root/#go_level/#pic")
	self._golefttop = gohelper.findChild(self.viewGO, "root/#go_lefttop")
	self._gomask = gohelper.findChild(self.viewGO, "root/#go_mask")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_Library_SeaLevelView:addEvents()
	self._btnenter:AddClickListener(self._btnenterOnClick, self)
	self._btnstart:AddClickListener(self._btnstartOnClick, self)
	self._btnclose:AddClickListener(self._btncloseOnClick, self)
end

function V4a2_Library_SeaLevelView:removeEvents()
	self._btnenter:RemoveClickListener()
	self._btnstart:RemoveClickListener()
	self._btnclose:RemoveClickListener()
end

function V4a2_Library_SeaLevelView:_btnstartOnClick()
	local selectLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()

	V4a2_LibraryController.instance:openSeaGameView(selectLevel)
end

function V4a2_Library_SeaLevelView:_btnenterOnClick()
	local selectLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()
	local levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(selectLevel)

	if not levelMo then
		return
	end

	local preMo = levelMo:getPreLevelMo()

	if preMo and not preMo:isFinish() then
		return
	end

	self:_jumpSelectLevelMapPos()
	self:_playLevelInfoAnim(true)
end

function V4a2_Library_SeaLevelView:_playLevelInfoAnim(isShow)
	if self._isShowLevel == isShow then
		return
	end

	local aniName = isShow and "open" or "close"

	if aniName ~= self._levelInfoAniName then
		gohelper.setActive(self._golevel, true)
		gohelper.setActive(self._gomask, false)
		self._levelAnimPlayer:Play(aniName, function()
			if not isShow then
				gohelper.setActive(self._golevel, false)
				gohelper.setActive(self._gomask, true)
			end
		end, self)

		self._levelInfoAniName = aniName
	end

	self._levelCG.interactable = isShow
	self._isShowLevel = isShow
end

function V4a2_Library_SeaLevelView:_refreshLevelInfo()
	local selectLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()
	local levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(selectLevel)
	local co = levelMo:getConfig()

	self._txttitle.text = co.levelName
	self._txtdifficulty.text = luaLang("act255_difficult_level_" .. co.level)

	local pic = co.levelPic

	if string.nilorempty(pic) then
		pic = "v4a1_library_level_pic_" .. co.openDay
	end

	self._simglevel:LoadImage(ResUrl.getV4a2LibrarySeaRes(pic))

	local isFinish = levelMo:isFinish()
	local isBonus = not string.nilorempty(co.bonus)

	if isBonus then
		local itemDataList = ItemModel.instance:getItemDataListByConfigStr(co.bonus)

		if itemDataList then
			for i, v in ipairs(itemDataList) do
				local item = self:_getBonusItem(i)

				self:_onRewardItemShow(item.item, v)
				gohelper.setActive(item.goreceive, isFinish)
			end
		end

		local count = itemDataList and #itemDataList or 0

		for i, item in ipairs(self._bonusItems) do
			gohelper.setActive(item.go, i <= count)
		end
	end

	gohelper.setActive(self._golevelreward, true)
end

function V4a2_Library_SeaLevelView:_getBonusItem(index)
	local item = self._bonusItems[index]

	if not item then
		item = self:getUserDataTb_()
		item.go = gohelper.clone(self._golevelrewardItem, self._golevelreward)
		item.goreceive = gohelper.findChild(item.go, "go_receive")
		item.itemRoot = gohelper.findChild(item.go, "go_icon")
		item.item = IconMgr.instance:getCommonPropItemIcon(item.itemRoot)
		self._bonusItems[index] = item
	end

	return item
end

function V4a2_Library_SeaLevelView:_onRewardItemShow(obj, data)
	obj:onUpdateMO(data)
	obj:setConsume(true)
	obj:showStackableNum2()
	obj:isShowEffect(true)
	obj:setAutoPlay(true)
	obj:setCountFontSize(48)
	obj:setScale(0.7)
end

function V4a2_Library_SeaLevelView:_btncloseOnClick()
	self:_playLevelInfoAnim(false)
end

function V4a2_Library_SeaLevelView:_onSelectSeaLevel(level)
	self:_refresh()
	self:_refreshLevelInfo()
	self:_playLevelInfoAnim(true)
end

function V4a2_Library_SeaLevelView:_dragBeginEventCb(data, pointerEventData)
	if not self._isShowLevel then
		return
	end

	self:_clearTween()
	self:_jumpSelectLevelMapPos()
end

local dragSpeed = 0.5

function V4a2_Library_SeaLevelView:_dragEventCb(data, pointerEventData)
	if not self._isShowLevel then
		return
	end

	self:_clearTween()

	local offsetX = pointerEventData.delta.x

	if offsetX == 0 then
		return
	end

	local curPosX = recthelper.getAnchorX(self._gomap.transform)
	local targerPosX = curPosX + offsetX * dragSpeed
	local rightLimit, leftLimit = self:_getRangeLimit()

	if rightLimit < targerPosX and targerPosX < leftLimit then
		recthelper.setAnchorX(self._gomap.transform, targerPosX)
	elseif targerPosX <= rightLimit then
		recthelper.setAnchorX(self._gomap.transform, rightLimit)
	elseif leftLimit <= targerPosX then
		recthelper.setAnchorX(self._gomap.transform, leftLimit)
	end
end

function V4a2_Library_SeaLevelView:_getRangeLimit()
	local levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(self._lastLevel)
	local dragRange = levelMo:getDragRange()

	return dragRange[1], dragRange[2]
end

function V4a2_Library_SeaLevelView:_dragEndEventCb(data, pointerEventData)
	if not self._isShowLevel then
		return
	end
end

function V4a2_Library_SeaLevelView:_onDailyRefresh()
	self:_refreshLevelStatus()
end

function V4a2_Library_SeaLevelView:_editableAddEvents()
	if self._drag then
		self._drag:AddDragBeginListener(self._dragBeginEventCb, self)
		self._drag:AddDragListener(self._dragEventCb, self)
		self._drag:AddDragEndListener(self._dragEndEventCb, self)
	end

	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnSelectSeaLevel, self._onSelectSeaLevel, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
	TimeDispatcher.instance:registerCallback(TimeDispatcher.OnDailyRefresh, self._onDailyRefresh, self)
end

function V4a2_Library_SeaLevelView:_editableRemoveEvents()
	if self._drag then
		self._drag:RemoveDragBeginListener()
		self._drag:RemoveDragListener()
		self._drag:RemoveDragEndListener()
	end

	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnSelectSeaLevel, self._onSelectSeaLevel, self)
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
	TimeDispatcher.instance:unregisterCallback(TimeDispatcher.OnDailyRefresh, self._onDailyRefresh, self)
end

function V4a2_Library_SeaLevelView:_onCloseViewFinish()
	if ViewHelper.instance:checkViewOnTheTop(self.viewName) then
		self:_onRefreshSeaLevel()
	end
end

function V4a2_Library_SeaLevelView:_onRefreshSeaLevel()
	self:_refreshLevelStatus()
	self:_refreshLevelInfo()
end

function V4a2_Library_SeaLevelView:_editableInitView()
	self._levelItems = self:getUserDataTb_()
	self._bonusItems = self:getUserDataTb_()
	self._levelPosRoot = self:getUserDataTb_()

	for i = 1, self._golevelpos.transform.childCount do
		self._levelPosRoot[i] = gohelper.findChild(self._golevelpos, "pos" .. i)

		if self._levelPosRoot[i] then
			self._itemAdjustPosX = recthelper.getAnchorX(self._levelPosRoot[i].transform)
		end
	end

	self._smokePosRoot = self:getUserDataTb_()

	for i = 1, self._gosmokepos.transform.childCount do
		self._smokePosRoot[i] = gohelper.findChild(self._gosmokepos, "pos" .. i)
	end

	gohelper.setActive(self._goRewardItem, false)

	self._drag = SLFramework.UGUI.UIDragListener.Get(self._godrag.gameObject)

	self:_editableAddEvents()

	self._levelAnimPlayer = SLFramework.AnimatorPlayer.Get(self._golevel)
	self._levelCG = self._golevel:GetComponent(typeof(UnityEngine.CanvasGroup))

	gohelper.setActive(self._golevel, false)
	gohelper.setActive(self._gomask, true)
end

function V4a2_Library_SeaLevelView:onUpdateParam()
	return
end

function V4a2_Library_SeaLevelView:onOpen()
	self._actId = V4a2_LibrarySeaModel.instance:getActId()

	self:_initLevel()
	self:_jumpSelectLevelMapPos()
	self:_adjustSmoke()
	self:_refresh()
	self:_refreshTimeTick()
	TaskDispatcher.runRepeat(self._refreshTimeTick, self, 1)

	local actCo = ActivityConfig.instance:getActivityCo(self._actId)

	self._txtdesc.text = actCo.actDesc

	if self.viewParam and self.viewParam.quitGame then
		self:_btnenterOnClick()

		self.viewParam.quitGame = nil
	end
end

function V4a2_Library_SeaLevelView:_adjustSmoke()
	local selectLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()
	local mo = V4a2_LibrarySeaModel.instance:getLevelMo(selectLevel)
	local co = mo:getConfig()
	local smokePosRoot = self._smokePosRoot[co.openDay]

	if smokePosRoot then
		local x, y = recthelper.getAnchor(smokePosRoot.transform)
		local anglex, angley, anglez = transformhelper.getEulerAngles(smokePosRoot.transform)

		recthelper.setAnchor(self._gosmoke.transform, x, y)
		transformhelper.setEulerAngles(self._gosmoke.transform, anglex, angley, anglez)
	end
end

function V4a2_Library_SeaLevelView:_jumpSelectLevelMapPos(cb)
	self:_clearTween()

	local selectLevel = V4a2_LibrarySeaModel.instance:getSelectLevel()
	local levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(selectLevel)
	local co = levelMo:getConfig()
	local posX = co.mapAnchorX

	self._tweenId = ZProj.TweenHelper.DOAnchorPosX(self._gomap.transform, posX, 0.1, cb, self, nil, EaseType.Linear)
end

function V4a2_Library_SeaLevelView:_getReadyUnlockItems()
	return
end

function V4a2_Library_SeaLevelView:_refresh()
	return
end

function V4a2_Library_SeaLevelView:_initLevel()
	local mos = V4a2_LibrarySeaModel.instance:getLevelMoList()

	self._levelCount = mos and #mos or 0

	local selectLevel

	self._lastLevel = nil

	if mos then
		for i, mo in ipairs(mos) do
			local levelItem = self:_getLevelItem(mo:getLevel(), i)

			levelItem:onUpdateMO(mo)

			local status = mo:getStatus()

			if not selectLevel or status ~= V4a2_LibraryEnum.LevelStatus.Lock then
				local preMo = mo:getPreLevelMo()

				if not preMo or preMo:isFinish() then
					selectLevel = mo:getLevel()
				end
			end

			if status ~= V4a2_LibraryEnum.LevelStatus.Lock and (not self._lastLevel or self._lastLevel < mo:getLevel()) then
				self._lastLevel = mo:getLevel()
			end
		end
	end

	V4a2_LibrarySeaModel.instance:onSelectLevel(selectLevel)
	self:_refreshLevelStatus(1)
	self:_refreshLevelInfo()
end

function V4a2_Library_SeaLevelView:_refreshLevelStatus(delayAniTime)
	local mos = V4a2_LibrarySeaModel.instance:getLevelMoList()

	if mos then
		for i, mo in ipairs(mos) do
			local levelItem = self:_getLevelItem(mo:getLevel(), i)

			levelItem:refreshStatus(delayAniTime)

			if mo:getStatus() ~= V4a2_LibraryEnum.LevelStatus.Lock then
				self._unlockLevelIndex = i
			end
		end
	end
end

function V4a2_Library_SeaLevelView:_getLevelItem(level, i)
	local item = self._levelItems[level]

	if not item then
		local root = self._levelPosRoot[i]
		local go = self:getResInst(self.viewContainer:getSetting().otherRes[1], root)

		item = MonoHelper.addNoUpdateLuaComOnceToGo(go, V4a2_Library_SeaLevelItem)
		item.root = root
		self._levelItems[level] = item
	end

	return item
end

function V4a2_Library_SeaLevelView:_refreshTimeTick()
	self._txttime.text = ActivityHelper.getActivityRemainTimeStr(self._actId)

	local mos = V4a2_LibrarySeaModel.instance:getLevelMoList()

	if mos then
		for i, mo in ipairs(mos) do
			local levelItem = self:_getLevelItem(mo:getLevel(), i)

			levelItem:refreshUnlock()
		end
	end
end

function V4a2_Library_SeaLevelView:_clearTween()
	if self._tweenId then
		ZProj.TweenHelper.KillById(self._tweenId)

		self._tweenId = nil
	end
end

function V4a2_Library_SeaLevelView:onClose()
	TaskDispatcher.cancelTask(self._refreshTimeTick, self)
	self._simglevel:UnLoadImage()
	self:_editableRemoveEvents()
	self:_clearTween()
end

function V4a2_Library_SeaLevelView:onDestroyView()
	return
end

return V4a2_Library_SeaLevelView
