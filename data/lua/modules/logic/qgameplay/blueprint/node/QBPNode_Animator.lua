-- chunkname: @modules/logic/qgameplay/blueprint/node/QBPNode_Animator.lua

module("modules.logic.qgameplay.blueprint.node.QBPNode_Animator", package.seeall)

local QBPNode_Animator = class("QBPNode_Animator", QBPNode)

QBPNode_Animator.isAsync = true

function QBPNode_Animator:ctor(gameObject, animName)
	QBPNode_Animator.super.ctor(self)

	self._gameObject = gameObject
	self._animName = animName
end

function QBPNode_Animator:onExecute(executor)
	local animatorPlayer = SLFramework.AnimatorPlayer.Get(self._gameObject)

	executor.data.animatorPlayer = animatorPlayer

	local asyncBinding = executor:bindAsync(self._onComplete)

	animatorPlayer:Play(self._animName, asyncBinding.onAsyncCallback, asyncBinding)
end

function QBPNode_Animator:onCleanup(executor)
	local animatorPlayer = executor.data.animatorPlayer

	if animatorPlayer then
		executor.data.animatorPlayer = nil

		animatorPlayer:Stop()
	end
end

function QBPNode_Animator:_onComplete(executor)
	executor:reqComplete()
end

return QBPNode_Animator
