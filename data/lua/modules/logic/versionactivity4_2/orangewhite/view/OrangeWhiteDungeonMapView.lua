-- chunkname: @modules/logic/versionactivity4_2/orangewhite/view/OrangeWhiteDungeonMapView.lua

module("modules.logic.versionactivity4_2.orangewhite.view.OrangeWhiteDungeonMapView", package.seeall)

local OrangeWhiteDungeonMapView = class("OrangeWhiteDungeonMapView", BaseView)
local CutsceneSmokePath = "ui/viewres/versionactivity_4_2/v4a2_chapter15/v4a2_cutscene_smoke.prefab"
local CutsceneSmokeTotalTime = 3
local CutsceneSmokeJumpTime = 1.5

function OrangeWhiteDungeonMapView:onInitView()
	self._btnMainline = gohelper.findChildButtonWithAudio(self.viewGO, "#go_main/#go_rightbtns/#btn_mainline")
	self._btnBranch = gohelper.findChildButtonWithAudio(self.viewGO, "#go_main/#go_rightbtns/#btn_branch")

	gohelper.setActive(self._btnMainline, false)
	gohelper.setActive(self._btnBranch, false)
end

function OrangeWhiteDungeonMapView:addEvents()
	self._btnMainline:AddClickListener(self._onClickMainline, self)
	self._btnBranch:AddClickListener(self._onClickBranch, self)
	self:addEventCb(DungeonController.instance, DungeonEvent.OnUpdateDungeonInfo, self._refreshBtn, self)
	self:addEventCb(DungeonController.instance, DungeonMapElementEvent.OnLoadSceneFinish, self._loadSceneFinish, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenView, self._onOpenView, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnCloseViewFinish, self._onCloseViewFinish, self)
	self:addEventCb(OpenController.instance, OpenEvent.NewFuncUnlock, self._onNewFuncUnlock, self)
end

function OrangeWhiteDungeonMapView:removeEvents()
	self._btnMainline:RemoveClickListener()
	self._btnBranch:RemoveClickListener()
end

function OrangeWhiteDungeonMapView:_onOpenView(viewName)
	if viewName == ViewName.DungeonMapLevelView then
		self:_refreshBtn()

		if self._smokeGo ~= nil then
			gohelper.setAsLastSibling(self._smokeGo)
		end
	end
end

function OrangeWhiteDungeonMapView:_onCloseViewFinish(viewName)
	if viewName == ViewName.DungeonMapLevelView then
		self:_refreshBtn()
	end
end

function OrangeWhiteDungeonMapView:_onNewFuncUnlock(idList)
	if idList and tabletool.indexOf(idList, OpenEnum.UnlockFunc.OrangeWhiteJumpBtn) then
		self:_refreshBtn()
	end
end

function OrangeWhiteDungeonMapView:_loadSceneFinish(param)
	self.mapCfg = param[1]
	self.sceneGo = param[2]
	self.mapScene = param[3]
	self.episodeConfig = param.episodeConfig

	self:_refreshBtn()
end

function OrangeWhiteDungeonMapView:onOpen()
	self:_refreshBtn()
end

function OrangeWhiteDungeonMapView:onUpdateParam()
	self:_refreshBtn()
end

function OrangeWhiteDungeonMapView:_refreshBtn()
	local episodeId = self.episodeConfig and self.episodeConfig.id
	local jumpEpisodeId = DungeonConfig.instance:getJumpEpisode(episodeId)
	local episodeConfig = jumpEpisodeId and DungeonConfig.instance:getEpisodeCO(jumpEpisodeId)
	local chapterId = episodeConfig and episodeConfig.chapterId
	local isShowBtn = chapterId ~= nil and not ViewMgr.instance:isOpen(ViewName.DungeonMapLevelView) and OpenModel.instance:isFunctionUnlock(OpenEnum.UnlockFunc.OrangeWhiteJumpBtn)
	local isSpecialChapter = chapterId ~= nil and DungeonEnum.SpecialMainPlot[chapterId] ~= nil

	gohelper.setActive(self._btnMainline, isShowBtn and not isSpecialChapter)
	gohelper.setActive(self._btnBranch, isShowBtn and isSpecialChapter)

	self._jumpEpisodeId = jumpEpisodeId
	self._jumpChapterId = chapterId
end

function OrangeWhiteDungeonMapView:_jump()
	if self._jumpChapterId ~= nil and DungeonModel.instance:chapterIsLock(self._jumpChapterId) then
		ToastController.instance:showToast(ToastEnum.OrangeWhiteJumpDungeonChapterUnlock)

		return
	end

	UIBlockHelper.instance:startBlock("OrangeWhiteDungeonMapViewJump", CutsceneSmokeJumpTime)
	self:_playCutsceneSmoke()
end

function OrangeWhiteDungeonMapView:_playCutsceneSmoke()
	if self._cutsceneLoader ~= nil then
		return
	end

	local layer = ViewMgr.instance:getUILayer(UILayerName.PopUpTop)
	local go = UnityEngine.GameObject.New("OrangeWhiteDungeonMapViewSmoke")

	gohelper.addChild(layer, go)

	self._cutsceneLoader = PrefabInstantiate.Create(go)

	self._cutsceneLoader:startLoad(CutsceneSmokePath, self._onCutsceneSmokeLoaded, self)

	self._smokeGo = go
end

function OrangeWhiteDungeonMapView:_onCutsceneSmokeLoaded()
	TaskDispatcher.cancelTask(self._onCutsceneSmokeFinish, self)
	TaskDispatcher.runDelay(self._onCutsceneSmokeFinish, self, CutsceneSmokeJumpTime)
	TaskDispatcher.cancelTask(self._clearCutsceneSmoke, self)
	TaskDispatcher.runDelay(self._clearCutsceneSmoke, self, CutsceneSmokeTotalTime)

	local audioId = 420017

	AudioMgr.instance:trigger(audioId)
end

function OrangeWhiteDungeonMapView:_onCutsceneSmokeFinish()
	self:_doJump()
end

function OrangeWhiteDungeonMapView:_clearCutsceneSmoke()
	self:_disposeCutsceneSmoke()
	OrangeWhiteController.instance:dispatchEvent(OrangeWhiteEvent.GuideCutSceneEnd, self.episodeConfig and self.episodeConfig.id)
end

function OrangeWhiteDungeonMapView:_disposeCutsceneSmoke()
	if self._cutsceneLoader then
		self._cutsceneLoader:dispose()

		self._cutsceneLoader = nil
	end

	if self._smokeGo then
		gohelper.destroy(self._smokeGo)

		self._smokeGo = nil
	end
end

function OrangeWhiteDungeonMapView:_doJump()
	if self._jumpEpisodeId ~= nil then
		local episodeCo = DungeonConfig.instance:getEpisodeCO(self._jumpEpisodeId)

		if episodeCo and DungeonModel.instance:isUnlock(episodeCo) then
			JumpController.instance:jumpTo("4#" .. self._jumpEpisodeId)

			return
		end
	end

	if self._jumpChapterId ~= nil and not DungeonModel.instance:chapterIsLock(self._jumpChapterId) then
		JumpController.instance:jumpTo("3#" .. self._jumpChapterId)

		return
	end

	logError(string.format("OrangeWhiteDungeonMapView:_doJump() no unlock episodeId:%s, chapterId:%s", self._jumpEpisodeId, self._jumpChapterId))
end

function OrangeWhiteDungeonMapView:_onClickMainline()
	self:_jump()
end

function OrangeWhiteDungeonMapView:_onClickBranch()
	self:_jump()
end

function OrangeWhiteDungeonMapView:onClose()
	TaskDispatcher.cancelTask(self._onCutsceneSmokeFinish, self)
	TaskDispatcher.cancelTask(self._clearCutsceneSmoke, self)
	self:_disposeCutsceneSmoke()
end

return OrangeWhiteDungeonMapView
