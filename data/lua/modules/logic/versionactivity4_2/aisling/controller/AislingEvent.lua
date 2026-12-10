-- chunkname: @modules/logic/versionactivity4_2/aisling/controller/AislingEvent.lua

module("modules.logic.versionactivity4_2.aisling.controller.AislingEvent", package.seeall)

local AislingEvent = _M
local _get = GameUtil.getUniqueTb()

AislingEvent.OnGameStarted = _get()
AislingEvent.OnPlayerMoved = _get()
AislingEvent.OnGhostMoved = _get()
AislingEvent.OnPlayerCaught = _get()
AislingEvent.OnPlayerHit = _get()
AislingEvent.OnGameWin = _get()
AislingEvent.OnGameFailed = _get()
AislingEvent.OnGameReset = _get()
AislingEvent.OnAislingPowerBeanEaten = _get()
AislingEvent.OnAislingPowerGuideReady = _get()
AislingEvent.OnAislingPowerPause = _get()
AislingEvent.OnAislingPowerContinue = _get()
AislingEvent.OnAislingExitOpened = _get()
AislingEvent.OnAislingExitGuideReady = _get()
AislingEvent.OnAislingExitPause = _get()
AislingEvent.OnAislingExitContinue = _get()
AislingEvent.ClaimAll = _get()

return AislingEvent
