-- chunkname: @modules/logic/warmup/v4a2/V4a2_WarmUp_radiotaskitem.lua

module("modules.logic.warmup.v4a2.V4a2_WarmUp_radiotaskitem", package.seeall)

local V4a2_WarmUp_radiotaskitem = class("V4a2_WarmUp_radiotaskitem", RougeSimpleItemBase)

function V4a2_WarmUp_radiotaskitem:onInitView()
	self._goDateUnSelected = gohelper.findChild(self.viewGO, "#go_DateUnSelected")
	self._goDateSelected = gohelper.findChild(self.viewGO, "#go_DateSelected")
	self._txtDateSelected = gohelper.findChildText(self.viewGO, "#go_DateSelected/txt_DateSelected")
	self._goDateLocked = gohelper.findChild(self.viewGO, "#go_Locked")
	self._goRed = gohelper.findChild(self.viewGO, "#go_reddot")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_WarmUp_radiotaskitem:addEvents()
	return
end

function V4a2_WarmUp_radiotaskitem:removeEvents()
	return
end

local csAnimatorPlayer = SLFramework.AnimatorPlayer
local kLockedAnim = "locked"
local kIdleUnSelectedAnim = "idle_unselected"
local kIdleSelectedAnim = "idle_selected"

function V4a2_WarmUp_radiotaskitem:_editableInitView()
	V4a2_WarmUp_radiotaskitem.super._editableInitView(self)

	self._txtDateUnSelected = gohelper.findChildText(self.viewGO, "#go_DateUnSelected")
	self._txtDateLocked = gohelper.findChildText(self._goDateLocked, "txt_lock")
	self._click = gohelper.findChildButton(self.viewGO, "btn_click")
	self._animPlayer = csAnimatorPlayer.Get(self.viewGO)

	gohelper.setActive(self._goDateUnSelected, true)
	gohelper.setActive(self._goDateSelected, true)
	gohelper.setActive(self._goDateLocked, true)
end

function V4a2_WarmUp_radiotaskitem:_editableAddEvents()
	self._click:AddClickListener(self._onClick, self)
end

function V4a2_WarmUp_radiotaskitem:_editableRemoveEvents()
	self._click:RemoveClickListener()
end

function V4a2_WarmUp_radiotaskitem:onSelect(isSelect)
	V4a2_WarmUp_radiotaskitem.super.onSelect(self, isSelect)

	if isSelect then
		self:_playAnim(kIdleSelectedAnim)
	elseif self:_isLocked() then
		self:_playAnim(kLockedAnim)
	else
		self:_playAnim(kIdleUnSelectedAnim)
	end
end

function V4a2_WarmUp_radiotaskitem:_getEpisodeConfig(episodeId)
	return self:_assetGetViewContainer():getEpisodeConfig(episodeId)
end

function V4a2_WarmUp_radiotaskitem:_getRLOC(episodeId)
	return self:_assetGetViewContainer():getRLOC(episodeId)
end

function V4a2_WarmUp_radiotaskitem:_isEpisodeReallyOpen(episodeId)
	return self:_assetGetViewContainer():isEpisodeReallyOpen(episodeId)
end

function V4a2_WarmUp_radiotaskitem:_isLocked(episodeId)
	episodeId = episodeId or self._mo

	if not episodeId then
		return true
	end

	return not self:_isEpisodeReallyOpen(episodeId)
end

function V4a2_WarmUp_radiotaskitem:setData(mo)
	V4a2_WarmUp_radiotaskitem.super.setData(self, mo)

	local episodeCfg = self:_getEpisodeConfig(mo)
	local isLock = self:_isLocked(mo)
	local isRecevied = self:_getRLOC(mo)
	local showReddot = not isLock and not isRecevied
	local openDayDesc = formatLuaLang("warmup_radiotaskitem_day", episodeCfg.openDay)
	local wasLock = self._isLock

	self._isLock = isLock
	self._txtDateUnSelected.text = openDayDesc
	self._txtDateSelected.text = openDayDesc
	self._txtDateLocked.text = openDayDesc

	gohelper.setActive(self._goRed, showReddot)

	if isLock then
		self:_playAnim(kLockedAnim)
	elseif wasLock then
		self:playAnimUnlock()
	elseif self:isSelected() then
		self:_playAnim(kIdleSelectedAnim)
	else
		self:_playAnim(kIdleUnSelectedAnim)
	end
end

function V4a2_WarmUp_radiotaskitem:refreshReddot()
	local showReddot = not self:_isLocked() and not self:_getRLOC(self._mo)

	gohelper.setActive(self._goRed, showReddot)
end

function V4a2_WarmUp_radiotaskitem:playAnimUnlock(cb, cbObj)
	gohelper.setActive(self._goRed, false)

	local episodeId = self._mo
	local viewContainer = self:_assetGetViewContainer()
	local canPlay = self.viewGO.activeInHierarchy

	self._isUnlocking = canPlay

	if canPlay then
		viewContainer:setUnlockAnimPlaying(episodeId, true)
	end

	self:_playAnim(UIAnimationName.Unlock, function()
		self._isUnlocking = false

		if self:isSelected() then
			self:_playAnim(kIdleSelectedAnim)
		end

		self:refreshReddot()

		if canPlay then
			viewContainer:setUnlockAnimPlaying(episodeId, false)
		end

		if cb then
			cb(cbObj)
		end
	end, self)
end

function V4a2_WarmUp_radiotaskitem:_playAnim(name, cb, cbObj)
	if self._isUnlocking and name ~= UIAnimationName.Unlock then
		return
	end

	if not self.viewGO.activeInHierarchy then
		if cb then
			cb(cbObj)
		end

		return
	end

	self._animPlayer:Play(name, cb or function()
		return
	end, cbObj)
end

function V4a2_WarmUp_radiotaskitem:_onClick()
	local p = self:_assetGetParent()

	p:onClickTab(self._mo)
end

return V4a2_WarmUp_radiotaskitem
