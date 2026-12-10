-- chunkname: @modules/logic/tac/pvp/scene/TacPvpScene.lua

module("modules.logic.tac.pvp.scene.TacPvpScene", package.seeall)

local TacPvpScene = class("TacPvpScene", BaseScene)

function TacPvpScene:ctor(go)
	TacPvpScene.super.ctor(self, go)

	self.pvpHandler = nil
end

function TacPvpScene:onStart(sceneId, levelId)
	TacPvpScene.super.onStart(self, sceneId, levelId)

	self.resMgr = TacResMgr.New()

	self.resMgr:enable()

	self._loadRunner = QBPRunner.New(QBPEnum.ExecutionFailurePolicy.StopRunner, self._onLoadFailed, self)

	self._loadRunner:enable()

	if ViewMgr.instance:isOpenFinish(ViewName.TacPvpLoadingView) then
		self:_onLoadingViewOpen(ViewName.TacPvpLoadingView)
	else
		ViewMgr.instance:registerCallback(ViewEvent.OnOpenViewFinish, self._onLoadingViewOpen, self)
	end
end

function TacPvpScene:onClose()
	ViewMgr.instance:unregisterCallback(ViewEvent.OnOpenViewFinish, self._onLoadingViewOpen, self)

	if self._loadRunner then
		self._loadRunner:release()

		self._loadRunner = nil
	end

	if self._world then
		QGameplayController.instance:removeWorld(self._world.worldType)

		self._world = nil
	end

	ViewMgr.instance:closeView(ViewName.TacPvpLoadingView)

	if self.resMgr then
		self.resMgr:release()

		self.resMgr = nil
	end

	self.pvpHandler = nil

	TacPvpScene.super.onClose(self)
end

function TacPvpScene:_onLoadingViewOpen(viewName)
	if viewName ~= ViewName.TacPvpLoadingView then
		return
	end

	ViewMgr.instance:unregisterCallback(ViewEvent.OnOpenViewFinish, self._onLoadingViewOpen, self)

	local worldNode = QBPNode_Action.New(self, self._createWorld)

	worldNode:next(QBPNode_Action.New(self, self.onPrepared))

	local endNode = QBPNode_Action.New(TacController.instance, TacController.instance.showActivityEnd)
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_ResLoad.New(self.resMgr:getResPaths(true), self.resMgr, self.resMgr.setResLoader))
	sequence:addNode(QBPNode_Bool.New({
		worldNode
	}, {
		endNode
	}, TacEnum.ActivityId, ActivityHelper.isOpen))
	self._loadRunner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacPvpScene:_createWorld()
	self._world = QGameplayController.instance:createWorld(QGameplayEnum.WorldType.TacPvp, self:getSceneContainerGO(), self.resMgr, self.pvpHandler)

	self._world:enable()
end

function TacPvpScene:_onLoadFailed()
	logError("[TAC PVP] 场景加载流程异常，强制退出")
	TacController.instance:exitGame(true)
end

return TacPvpScene
