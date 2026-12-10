-- chunkname: @modules/logic/tac/battle/system/TacAudioSystem.lua

module("modules.logic.tac.battle.system.TacAudioSystem", package.seeall)

local TacAudioSystem = class("TacAudioSystem", QComponent)

function TacAudioSystem:onInitData()
	self._isAudioOpen = PlayerPrefsHelper.getNumber(PlayerPrefsKey.TacBattleAudioOpen, 1) == 1
	self._isRunAudioPlaying = false
end

function TacAudioSystem:onDisable()
	self:stopRunAudio()
end

function TacAudioSystem:onRelease()
	self._isAudioOpen = nil
	self._isRunAudioPlaying = nil
end

function TacAudioSystem:setAudioOpen(isOpen)
	self._isAudioOpen = isOpen

	if not self._isAudioOpen then
		self:stopRunAudio()
	end
end

function TacAudioSystem:isAudioOpen()
	return self._isAudioOpen
end

function TacAudioSystem:playAudio(audioId)
	if not self._isAudioOpen or not audioId then
		return
	end

	return AudioMgr.instance:trigger(audioId)
end

function TacAudioSystem:playRunAudio()
	if not self._isAudioOpen or self._isRunAudioPlaying then
		return
	end

	self._isRunAudioPlaying = true

	AudioMgr.instance:trigger(AudioEnum4_2.TacBattle.RunLoop)
end

function TacAudioSystem:stopRunAudio()
	if not self._isRunAudioPlaying then
		return
	end

	self._isRunAudioPlaying = false

	AudioMgr.instance:trigger(AudioEnum4_2.TacBattle.StopRunLoop)
end

return TacAudioSystem
