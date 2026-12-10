-- chunkname: @modules/logic/main/view/MainDownloadView.lua

module("modules.logic.main.view.MainDownloadView", package.seeall)

local MainDownloadView = class("MainDownloadView", BaseView)

function MainDownloadView:onInitView()
	self._go = gohelper.findChild(self.viewGO, "#go_download")
	self._btn = gohelper.findChildButtonWithAudio(self.viewGO, "#go_download")
	self._goPause = gohelper.findChild(self._go, "#go_pause")
	self._goDownloading = gohelper.findChild(self._go, "#go_downloading")
	self._imageProgress = gohelper.findChildImage(self._go, "progress")
	self._click = gohelper.findChildClick(self._go, "progress")
end

function MainDownloadView:addEvents()
	self._click:AddClickListener(self._btnOnClick, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.ProgressRefresh, self._onDownloadProgress, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
end

function MainDownloadView:removeEvents()
	self._click:RemoveClickListener()
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.ProgressRefresh, self._onDownloadProgress, self)
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
end

local kDefaultAnchorY = -50
local kDesignHalfWidth = 960
local kDesignHeight = 1080
local kSnapDuration = 0.2

function MainDownloadView:_btnOnClick()
	local curScreenPos = recthelper.uiPosToScreenPos(self._go.transform)

	ViewMgr.instance:openView(ViewName.SettingsDLCFloatingView, {
		size = 76,
		fromScreenPos = self._goOriginalScreenPos,
		toScreenPos = curScreenPos,
		snapSide = self._snapSide
	})
end

function MainDownloadView:_editableInitView()
	DLCTypeInfoModel.instance:Init()
end

function MainDownloadView:onOpen()
	local nowType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()
	local status
	local fillAmount = 0

	if nowType then
		local mo = DLCTypeInfoModel.instance:getDLCTypeInfoMO(nowType)

		status = mo:getStatus()
		fillAmount = 1 - mo:getNeedDownloadSize() / mo:getTotalSize()
	end

	gohelper.setActive(self._goPause, status ~= DLCEnum.Status.Downloading)
	gohelper.setActive(self._goDownloading, status == DLCEnum.Status.Downloading)

	self._imageProgress.fillAmount = fillAmount

	self:_loadDragPos()
	self:_initDrag()
	DLCDownloadQueueModel.instance:refreshList()
	self:_refreshShow()
	self:_onDragEnd()
end

function MainDownloadView:_refreshShow()
	gohelper.setActive(self._go, DLCDownloadQueueModel.instance:getCount() > 0)
end

function MainDownloadView:_loadDragPos()
	local x = PlayerPrefsHelper.getNumber(PlayerPrefsKey.MainDownloadViewAnchorX, nil)

	if x ~= nil then
		local y = PlayerPrefsHelper.getNumber(PlayerPrefsKey.MainDownloadViewAnchorY, kDefaultAnchorY)

		recthelper.setAnchor(self._go.transform, self:_clampBtnX(x), self:_clampBtnY(y))
	end
end

function MainDownloadView:_clampBtnX(x)
	local halfBtnW = recthelper.getWidth(self._go.transform) / 2
	local minX = -kDesignHalfWidth + halfBtnW
	local maxX = kDesignHalfWidth - halfBtnW

	if x < minX then
		x = minX
	elseif maxX < x then
		x = maxX
	end

	return x
end

function MainDownloadView:_clampBtnY(y)
	local halfBtnH = recthelper.getHeight(self._go.transform) / 2
	local minY = -kDesignHeight + halfBtnH
	local maxY = -halfBtnH

	if y < minY then
		y = minY
	elseif maxY < y then
		y = maxY
	end

	return y
end

function MainDownloadView:_saveDragPos(x, y)
	if not x or not y then
		x, y = recthelper.getAnchor(self._go.transform)
	end

	PlayerPrefsHelper.setNumber(PlayerPrefsKey.MainDownloadViewAnchorX, x)
	PlayerPrefsHelper.setNumber(PlayerPrefsKey.MainDownloadViewAnchorY, y)
end

function MainDownloadView:_initDrag()
	if self._dragInitialized then
		return
	end

	self._dragInitialized = true
	self._goOriginalScreenPos = recthelper.uiPosToScreenPos(self._go.transform)
	self._drag = SLFramework.UGUI.UIDragListener.Get(self._go)

	self._drag:AddDragBeginListener(self._onDragBegin, self)
	self._drag:AddDragListener(self._onDrag, self)
	self._drag:AddDragEndListener(self._onDragEnd, self)
end

function MainDownloadView:_onDragBegin(_, eventData)
	if self._snapTweenId then
		ZProj.TweenHelper.KillById(self._snapTweenId)

		self._snapTweenId = nil
	end

	self._dragStartScreenPos = eventData.position
	self._dragStartAnchorX, self._dragStartAnchorY = recthelper.getAnchor(self._go.transform)
end

function MainDownloadView:_onDrag(_, eventData)
	local parent = self._go.transform.parent
	local startAnchorPos = recthelper.screenPosToAnchorPos(self._dragStartScreenPos, parent)
	local curAnchorPos = recthelper.screenPosToAnchorPos(eventData.position, parent)

	recthelper.setAnchor(self._go.transform, self:_clampBtnX(self._dragStartAnchorX + (curAnchorPos.x - startAnchorPos.x)), self:_clampBtnY(self._dragStartAnchorY + (curAnchorPos.y - startAnchorPos.y)))
end

function MainDownloadView:_onDragEnd()
	local x, y = recthelper.getAnchor(self._go.transform)

	x = self:_clampBtnX(x)
	y = self:_clampBtnY(y)

	local halfBtnW = recthelper.getWidth(self._go.transform) / 2
	local halfBtnH = recthelper.getHeight(self._go.transform) / 2
	local minX = -kDesignHalfWidth + halfBtnW
	local maxX = kDesignHalfWidth - halfBtnW
	local minY = -kDesignHeight + halfBtnH
	local maxY = -halfBtnH
	local snapX, snapY = x, y
	local distLeft = x - minX
	local distRight = maxX - x
	local distBottom = y - minY
	local distTop = maxY - y

	if distBottom < distTop and distBottom <= distRight and distBottom <= distLeft then
		snapY = minY
		self._snapSide = 2
	elseif distTop <= distRight and distTop <= distLeft then
		snapY = maxY
		self._snapSide = 3
	elseif distLeft <= distRight then
		snapX = minX
		self._snapSide = 0
	else
		snapX = maxX
		self._snapSide = 1
	end

	self._snapTweenId = ZProj.TweenHelper.DOAnchorPos(self._go.transform, snapX, snapY, kSnapDuration, self._onSnapFinish, self, nil, EaseType.OutCubic)
	self._dragStartScreenPos = nil

	self:_saveDragPos(snapX, snapY)
end

function MainDownloadView:_onSnapFinish()
	self._snapTweenId = nil
end

function MainDownloadView:onClose()
	return
end

function MainDownloadView:onDestroyView()
	if self._drag then
		self._drag:RemoveDragBeginListener()
		self._drag:RemoveDragListener()
		self._drag:RemoveDragEndListener()

		self._drag = nil
	end

	if self._snapTweenId then
		ZProj.TweenHelper.KillById(self._snapTweenId)

		self._snapTweenId = nil
	end
end

function MainDownloadView:onUpdateSize()
	return
end

function MainDownloadView:_onDownloadProgress(dlcType, curSize, allSize)
	local nowType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if nowType == dlcType then
		local mo = DLCTypeInfoModel.instance:getDLCTypeInfoMO(nowType)

		self._imageProgress.fillAmount = mo:getCurSize() / mo:getTotalSize()
	end
end

function MainDownloadView:_onUpdateStatus(dlcType, status)
	DLCDownloadQueueModel.instance:refreshList()
	self:_refreshShow()

	local nowType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if nowType == dlcType then
		local showDownload = status == DLCEnum.Status.Downloading or status == DLCEnum.Status.Downloaded

		gohelper.setActive(self._goPause, showDownload == false)
		gohelper.setActive(self._goDownloading, showDownload)

		if status == DLCEnum.Status.NotDownload then
			self._imageProgress.fillAmount = 0
		end
	end
end

return MainDownloadView
