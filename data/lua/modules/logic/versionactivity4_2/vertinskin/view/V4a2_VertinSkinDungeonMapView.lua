-- chunkname: @modules/logic/versionactivity4_2/vertinskin/view/V4a2_VertinSkinDungeonMapView.lua

module("modules.logic.versionactivity4_2.vertinskin.view.V4a2_VertinSkinDungeonMapView", package.seeall)

local V4a2_VertinSkinDungeonMapView = class("V4a2_VertinSkinDungeonMapView", BaseView)
local BtnResPath = "ui/viewres/versionactivity_4_2/v4a2_vertinskin/v4a2_vertinskinbtn.prefab"

function V4a2_VertinSkinDungeonMapView:onInitView()
	self._goroot = gohelper.findChild(self.viewGO, "#go_v4a2_vertinskinbtn")

	gohelper.setActive(self._goroot, false)
end

function V4a2_VertinSkinDungeonMapView:addEvents()
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenView, self.onOpenView, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self.onCloseViewFinish, self)
	self:addEventCb(DungeonController.instance, DungeonEvent.OnSetEpisodeListVisible, self.setEpisodeListVisible, self)
	self:addEventCb(DungeonController.instance, DungeonEvent.OnUpdateDungeonInfo, self.refreshView, self)
	self:addEventCb(DungeonController.instance, DungeonMapElementEvent.OnLoadSceneFinish, self._loadSceneFinish, self)
	self:addEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self._onRefreshActivityState, self)
end

function V4a2_VertinSkinDungeonMapView:removeEvents()
	return
end

function V4a2_VertinSkinDungeonMapView:_loadSceneFinish(param)
	self.episodeConfig = param.episodeConfig

	self:refreshView()
end

function V4a2_VertinSkinDungeonMapView:onOpen()
	self:refreshView()
end

function V4a2_VertinSkinDungeonMapView:onUpdateParam()
	self:refreshView()
end

function V4a2_VertinSkinDungeonMapView:refreshView()
	if not self.viewParam then
		return
	end

	self.chapterId = self.viewParam.chapterId

	self:_checkShowRoot()
end

function V4a2_VertinSkinDungeonMapView:_isShowRoot()
	local big, small = VersionActivityFixedHelper.getVersion()

	if big < 4 or big == 4 and small < 3 then
		return false
	end

	local status = ActivityHelper.getActivityStatus(V4a2_VertinSkinConfig.instance:getConstActivityId(), true)

	if status ~= ActivityEnum.ActivityStatus.Normal then
		return false
	end

	return self.chapterId == DungeonEnum.ChapterId.Main1_15
end

function V4a2_VertinSkinDungeonMapView:_checkShowRoot()
	self._showRoot = self:_isShowRoot()

	if self._showRoot then
		self:_initBtn()
		gohelper.setActive(self._goroot, true)
	else
		gohelper.setActive(self._goroot, false)
	end

	self:_refreshBtnInteractable()
end

function V4a2_VertinSkinDungeonMapView:_initBtn()
	if self._loader then
		return
	end

	self._loader = PrefabInstantiate.Create(self._goroot)

	self._loader:startLoad(BtnResPath, self._onResLoaded, self)
end

function V4a2_VertinSkinDungeonMapView:_onResLoaded()
	self._btnGo = self._loader:getInstGO()
	self._btnEnter = gohelper.findChildButtonWithAudio(self._btnGo, "#btn_enter")

	self._btnEnter:AddClickListener(self.onClickEnter, self)
	self:_refreshBtnInteractable()
end

function V4a2_VertinSkinDungeonMapView:_refreshBtnInteractable()
	if not gohelper.isNil(self._btnEnter) then
		self._btnEnter.button.interactable = self._showRoot and not ViewMgr.instance:isOpen(ViewName.DungeonMapLevelView)
	end
end

function V4a2_VertinSkinDungeonMapView:onOpenView(viewName)
	if viewName == ViewName.DungeonMapLevelView then
		self:_refreshBtnInteractable()
	end
end

function V4a2_VertinSkinDungeonMapView:onCloseViewFinish(viewName)
	if viewName == ViewName.DungeonMapLevelView then
		self:_refreshBtnInteractable()
	end
end

function V4a2_VertinSkinDungeonMapView:setEpisodeListVisible(value)
	if not gohelper.isNil(self._btnEnter) then
		self._btnEnter.button.interactable = value and self._showRoot
	end
end

function V4a2_VertinSkinDungeonMapView:_onRefreshActivityState(actId)
	if actId and actId ~= V4a2_VertinSkinConfig.instance:getConstActivityId() then
		return
	end

	self:refreshView()
end

function V4a2_VertinSkinDungeonMapView:onClickEnter()
	V4a2_VertinSkinController.instance:openFullView(nil, true)
end

function V4a2_VertinSkinDungeonMapView:onClose()
	if self._loader then
		self._loader:dispose()

		self._loader = nil
	end

	if self._btnEnter then
		self._btnEnter:RemoveClickListener()
	end

	self._btnGo = nil
end

return V4a2_VertinSkinDungeonMapView
