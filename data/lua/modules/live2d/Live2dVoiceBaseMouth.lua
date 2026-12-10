-- chunkname: @modules/live2d/Live2dVoiceBaseMouth.lua

module("modules.live2d.Live2dVoiceBaseMouth", package.seeall)

local Live2dVoiceBaseMouth = class("Live2dVoiceBaseMouth", SpineVoiceMouth)

Live2dVoiceBaseMouth.DefaultSpecialMouthTime = 5

function Live2dVoiceBaseMouth:init(spineVoice, voiceConfig, spine)
	Live2dVoiceBaseMouth.super.init(self, spineVoice, voiceConfig, spine)
	TaskDispatcher.cancelTask(self._delayShowSpecialMouth, self)
end

function Live2dVoiceBaseMouth:onDestroy()
	Live2dVoiceBaseMouth.super.onDestroy(self)
	TaskDispatcher.cancelTask(self._delayShowSpecialMouth, self)
end

function Live2dVoiceBaseMouth:suspend()
	Live2dVoiceBaseMouth.super.suspend(self)
	TaskDispatcher.cancelTask(self._delayShowSpecialMouth, self)
end

function Live2dVoiceBaseMouth:onVoiceStop()
	return
end

function Live2dVoiceBaseMouth:checkShowSpecialMouth()
	if not self._spine then
		return
	end

	if self._spine.getViewType and self._spine:getViewType() == CharacterVoiceEnum.ViewType.StoryView then
		return
	end

	if not self._spine:hasAnimation(StoryAnimName.T_LuChiBiZui) then
		return
	end

	local time = self:_getSpecialMouthTime(self._voiceConfig) or Live2dVoiceBaseMouth.DefaultSpecialMouthTime

	TaskDispatcher.cancelTask(self._delayShowSpecialMouth, self)
	TaskDispatcher.runDelay(self._delayShowSpecialMouth, self, time)
end

function Live2dVoiceBaseMouth:_delayShowSpecialMouth()
	if not self._spine then
		return
	end

	local bodyName = self._spine:getCurBody()

	if not string.find(bodyName, StoryAnimName.B_IDLE) then
		TaskDispatcher.runRepeat(self._delayShowSpecialMouth, self, 1, 5)

		return
	end

	TaskDispatcher.cancelTask(self._delayShowSpecialMouth, self)
	self._spine:setMouthAnimation(StoryAnimName.T_LuChiBiZui, true, self:_getMixTime())
end

function Live2dVoiceBaseMouth:_getSpecialMouthTime(config)
	if not config then
		return
	end

	if string.nilorempty(config.effects) then
		return
	end

	local voiceEffects = string.splitToNumber(config.effects, "|")
	local effectParams = GameUtil.splitString2(config.effectParams, true, "|", "#")
	local lang

	if AudioConfig.instance:getAudioCOById(config.audio) then
		lang = AudioMgr.instance:getLangByAudioId(config.audio)
	else
		lang = AudioMgr.instance:getCurLang()
	end

	local targetIndex = GameLanguageMgr.instance:getStoryIndexByShortCut(lang)

	for i, effectType in ipairs(voiceEffects) do
		if effectType == CharacterVoiceEnum.EffectsType.SpecialMouth then
			local params = effectParams and effectParams[i]
			local duration = params and params[targetIndex]

			return duration
		end
	end
end

return Live2dVoiceBaseMouth
