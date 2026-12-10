-- chunkname: @modules/logic/vertinuiswitch/controller/VertinUISwitchController.lua

module("modules.logic.vertinuiswitch.controller.VertinUISwitchController", package.seeall)

local VertinUISwitchController = class("VertinUISwitchController", BaseController)

function VertinUISwitchController:onInit()
	return
end

function VertinUISwitchController:onInitFinish()
	return
end

function VertinUISwitchController:addConstEvents()
	return
end

function VertinUISwitchController:reInit()
	self:_cleanupJumpMask()
end

VertinUISwitchController.JumpMaskOpenTimeout = 3
VertinUISwitchController.JumpMaskTimeout = 5
VertinUISwitchController.JumpThumbnailDelay = 1

function VertinUISwitchController:openSwitchViewWithLoading(param)
	self:_openJumpMask(param)
end

function VertinUISwitchController:_openJumpMask(param)
	self:_cleanupJumpMask()

	self._jumpParam = param

	TaskDispatcher.runDelay(self._checkJumpMask, self, VertinUISwitchController.JumpMaskTimeout)

	if ViewMgr.instance:isOpen(ViewName.LoadingView) then
		self:_openJumpThumbnail()
	else
		ViewMgr.instance:registerCallback(ViewEvent.OnOpenViewFinish, self._onJumpMaskOpenFinish, self)
		TaskDispatcher.runDelay(self._onJumpMaskOpenTimeout, self, VertinUISwitchController.JumpMaskOpenTimeout)
		ViewMgr.instance:openView(ViewName.LoadingView, GameSceneMgr.instance:getCurSceneType())
	end
end

function VertinUISwitchController:_onJumpMaskOpenFinish(viewName)
	if viewName ~= ViewName.LoadingView then
		return
	end

	self:_openJumpThumbnail()
end

function VertinUISwitchController:_onJumpMaskOpenTimeout()
	self:_openJumpThumbnail()
end

function VertinUISwitchController:_openJumpThumbnail()
	local param = self._jumpParam

	self._jumpParam = nil

	if not param then
		return
	end

	TaskDispatcher.cancelTask(self._onJumpMaskOpenTimeout, self)

	self._jumpThumbnailParam = param

	TaskDispatcher.runDelay(self._doOpenJumpThumbnail, self, VertinUISwitchController.JumpThumbnailDelay)
end

function VertinUISwitchController:_doOpenJumpThumbnail()
	local param = self._jumpThumbnailParam

	self._jumpThumbnailParam = nil

	if not param then
		return
	end

	NavigateButtonsView.homeClick()
	MainController.instance:openMainThumbnailView(param, true)
end

function VertinUISwitchController:_checkJumpMask()
	if not ViewMgr.instance:isOpen(ViewName.LoadingView) then
		self:_cleanupJumpMask()

		return
	end

	local isOpenFinish = ViewMgr.instance:isOpenFinish(ViewName.MainSwitchView)
	local isTab1Block = UIBlockMgr.instance:isKeyBlock(ViewName.MainSwitchView .. UIBlockKey.TabViewOpening .. 1)
	local isTab2Block = UIBlockMgr.instance:isKeyBlock(ViewName.MainSwitchView .. UIBlockKey.TabViewOpening .. 2)

	if not isOpenFinish or isTab1Block or isTab2Block then
		logError(string.format("维尔汀外观切换跳转loading5s强制检查未就绪 isOpenFinish_%s tab1Block_%s tab2Block_%s", tostring(isOpenFinish), tostring(isTab1Block), tostring(isTab2Block)))
	end

	self:_closeJumpMask()
end

function VertinUISwitchController:_closeJumpMask()
	self:_cleanupJumpMask()

	if ViewMgr.instance:isOpen(ViewName.LoadingView) then
		ViewMgr.instance:closeView(ViewName.LoadingView, false)
		AudioMgr.instance:trigger(AudioEnum.UI.stop_ui_loading_scene)
		self:dispatchEvent(VertinUISwitchEvent.PlayJumpOpenAnim)
	end
end

function VertinUISwitchController:_cleanupJumpMask()
	ViewMgr.instance:unregisterCallback(ViewEvent.OnOpenViewFinish, self._onJumpMaskOpenFinish, self)
	TaskDispatcher.cancelTask(self._onJumpMaskOpenTimeout, self)
	TaskDispatcher.cancelTask(self._doOpenJumpThumbnail, self)
	TaskDispatcher.cancelTask(self._checkJumpMask, self)

	self._jumpParam = nil
	self._jumpThumbnailParam = nil
end

VertinUISwitchController.instance = VertinUISwitchController.New()

return VertinUISwitchController
