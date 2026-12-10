-- chunkname: @modules/logic/necrologiststory/view/textanim/NecrologistStoryTextAnimTypewriter.lua

module("modules.logic.necrologiststory.view.textanim.NecrologistStoryTextAnimTypewriter", package.seeall)

local NecrologistStoryTextAnimTypewriter = class("NecrologistStoryTextAnimTypewriter", NecrologistStoryTextAnimBase)

function NecrologistStoryTextAnimTypewriter:_onPlay()
	local data = TextTagParser.parseRegions(self.metaText)

	self._displayText = data.text
	self._regions = data.regions
	self.textComponent.text = self._displayText
	self.charCount = data.charCount
	self.textComponent.maxVisibleCharacters = 0
	self.charIndex = 0
	self._regionIndex = 1

	self:_scheduleNextStep()
end

function NecrologistStoryTextAnimTypewriter:isDone()
	return NecrologistStoryTextAnimTypewriter.super.isDone(self)
end

function NecrologistStoryTextAnimTypewriter:stop()
	TaskDispatcher.cancelTask(self._revealChar, self)
end

function NecrologistStoryTextAnimTypewriter:_scheduleNextStep()
	if self.charIndex >= self.charCount then
		self:onTextFinish()

		return
	end

	local nextChar = self.charIndex + 1
	local region = self._regions[self._regionIndex]

	while region and nextChar > region.endChar do
		self._regionIndex = self._regionIndex + 1
		region = self._regions[self._regionIndex]
	end

	local delay = self:getTickInterval()

	if region and nextChar >= region.startChar and nextChar <= region.endChar then
		local speed = region.speed or 1

		if speed and speed > 0 then
			delay = delay / speed
		end

		if nextChar == region.startChar then
			delay = delay + (region.wait or 0)
		end
	end

	TaskDispatcher.runDelay(self._revealChar, self, delay)
end

function NecrologistStoryTextAnimTypewriter:_revealChar()
	if self.charIndex >= self.charCount then
		self:onTextFinish()

		return
	end

	self.charIndex = self.charIndex + 1
	self.textComponent.maxVisibleCharacters = self.charIndex

	self:_scheduleNextStep()
end

function NecrologistStoryTextAnimTypewriter:onTextFinish()
	self:stop()

	if not self.charCount or self.charCount < 0 then
		self.charCount = 0
	end

	self.charIndex = self.charCount + 1
	self.textComponent.maxVisibleCharacters = self.charIndex

	self:setText(self._displayText or self.metaText)
	self:doFinishCallback()
end

return NecrologistStoryTextAnimTypewriter
