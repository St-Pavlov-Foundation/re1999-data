-- chunkname: @modules/logic/tac/battle/view/TacFillAmountTween.lua

module("modules.logic.tac.battle.view.TacFillAmountTween", package.seeall)

local TacFillAmountTween = class("TacFillAmountTween")

function TacFillAmountTween:ctor(image, duration)
	self._image = image
	self._duration = duration
	self._value = 0
	self._target = 0
	self._from = 0
	self._elapsed = 0
	self._playing = false
	self.activeIndex = nil
end

function TacFillAmountTween:setValue(value, animate)
	value = math.max(0, math.min(value, 1))
	self._playing = animate and value < self._target and self._duration > 0 or false
	self._from = self._value
	self._target = value
	self._elapsed = 0

	if not self._playing then
		self._value = value
		self._image.fillAmount = value
	end
end

function TacFillAmountTween:isPlaying()
	return self._playing
end

function TacFillAmountTween:update(deltaTime)
	if not self._playing then
		return
	end

	self._elapsed = math.min(self._elapsed + math.max(deltaTime, 0), self._duration)

	if self._elapsed >= self._duration then
		self._value = self._target
		self._playing = false
	else
		self._value = self._from + (self._target - self._from) * self._elapsed / self._duration
	end

	self._image.fillAmount = self._value
end

function TacFillAmountTween:stop()
	self._playing = false
end

return TacFillAmountTween
