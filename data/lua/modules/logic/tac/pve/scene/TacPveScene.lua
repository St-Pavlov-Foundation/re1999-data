-- chunkname: @modules/logic/tac/pve/scene/TacPveScene.lua

module("modules.logic.tac.pve.scene.TacPveScene", package.seeall)

local TacPveScene = class("TacPveScene", BaseScene)

function TacPveScene:ctor(go)
	TacPveScene.super.ctor(self, go)

	self.pveHandler = nil
end

function TacPveScene:onStart(sceneId, levelId)
	TacPveScene.super.onStart(self, sceneId, levelId)

	self.resMgr = TacResMgr.New()

	self.resMgr:enable()

	self._loadRunner = QBPRunner.New(QBPEnum.ExecutionFailurePolicy.StopRunner, self._onLoadFailed, self)

	self._loadRunner:enable()

	if ViewMgr.instance:isOpenFinish(ViewName.TacPveRouteView) then
		self:_onLoadingViewOpen(ViewName.TacPveRouteView)
	else
		ViewMgr.instance:registerCallback(ViewEvent.OnOpenViewFinish, self._onLoadingViewOpen, self)
	end
end

function TacPveScene:onClose()
	ViewMgr.instance:unregisterCallback(ViewEvent.OnOpenViewFinish, self._onLoadingViewOpen, self)

	if self._loadRunner then
		self._loadRunner:release()

		self._loadRunner = nil
	end

	if self._world then
		QGameplayController.instance:removeWorld(self._world.worldType)

		self._world = nil
	end

	ViewMgr.instance:closeView(ViewName.TacPveRouteView)

	if self.resMgr then
		self.resMgr:release()

		self.resMgr = nil
	end

	self.pveHandler = nil

	TacPveScene.super.onClose(self)
end

function TacPveScene:_onLoadingViewOpen(viewName)
	if viewName ~= ViewName.TacPveRouteView then
		return
	end

	ViewMgr.instance:unregisterCallback(ViewEvent.OnOpenViewFinish, self._onLoadingViewOpen, self)

	local resPaths = self.resMgr:getResPaths(true)
	local worldNode = QBPNode_WorldLoad.New(self.createWorld, self)

	worldNode:next(QBPNode_Action.New(self, self.onPrepared))

	local endNode = QBPNode_Action.New(TacController.instance, TacController.instance.showActivityEnd)
	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_ResLoad.New(resPaths, self.resMgr, self.resMgr.setResLoader))
	sequence:addNode(QBPNode_Bool.New({
		worldNode
	}, {
		endNode
	}, TacEnum.ActivityId, ActivityHelper.isOpen))
	self._loadRunner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacPveScene:createWorld()
	self._world = QGameplayController.instance:createWorld(QGameplayEnum.WorldType.TacPve, self:getSceneContainerGO(), self.resMgr, self.pveHandler)

	return self._world
end

function TacPveScene:_onLoadFailed()
	logError("[TAC PVE] 场景加载流程异常，强制退出")
	TacController.instance:exitGame(true)
end

return TacPveScene
