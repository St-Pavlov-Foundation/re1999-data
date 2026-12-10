-- chunkname: @modules/logic/versionactivity4_2/ngqz/define/NgqzEvent.lua

module("modules.logic.versionactivity4_2.ngqz.define.NgqzEvent", package.seeall)

local NgqzEvent = _M

NgqzEvent.OnGameInitialized = GameUtil.getEventId()
NgqzEvent.OnPlayerMoved = GameUtil.getEventId()
NgqzEvent.OnCharacterPixelPos = GameUtil.getEventId()
NgqzEvent.OnCharacterMoveState = GameUtil.getEventId()
NgqzEvent.OnBoardChanged = GameUtil.getEventId()
NgqzEvent.OnCellDragged = GameUtil.getEventId()
NgqzEvent.OnMechanismUnlocked = GameUtil.getEventId()
NgqzEvent.OnMonsterDefeated = GameUtil.getEventId()
NgqzEvent.OnKeyPicked = GameUtil.getEventId()
NgqzEvent.OnPlayerReachExit = GameUtil.getEventId()
NgqzEvent.OnMoveUndone = GameUtil.getEventId()
NgqzEvent.OnGameReset = GameUtil.getEventId()
NgqzEvent.RefreshTaskProgress = GameUtil.getEventId()
NgqzEvent.ClaimAll = GameUtil.getEventId()
NgqzEvent.StartGuide = GameUtil.getEventId()

return NgqzEvent
