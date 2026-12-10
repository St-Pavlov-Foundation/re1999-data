-- chunkname: @modules/logic/tac/pve/define/TacPveEvent.lua

module("modules.logic.tac.pve.define.TacPveEvent", package.seeall)

local TacPveEvent = _M
local _get = GameUtil.getUniqueTb()

TacPveEvent.OnRoundBattleEnd_TacPve = _get()
TacPveEvent.OnWorldLoaded_TacPve = _get()
TacPveEvent.OnShowRoute_TacPve = _get()
TacPveEvent.OnRouteCloseStart_TacPve = _get()
TacPveEvent.OnShowMain_TacPve = _get()
TacPveEvent.OnBorn_TacPve = _get()
TacPveEvent.OnShowBoard_TacPve = _get()
TacPveEvent.OnEncounterSelectFinish_TacPve = _get()
TacPveEvent.OnGoldChange_TacPve = _get()
TacPveEvent.OnLeaderGoldGainEffect_TacPve = _get()
TacPveEvent.OnTechChoicesGenerated_TacPve = _get()
TacPveEvent.OnTechSelect_TacPve = _get()
TacPveEvent.OnTechLevelChange_TacPve = _get()
TacPveEvent.OnPlayerHpChange_TacPve = _get()
TacPveEvent.OnRecruitChange_TacPve = _get()
TacPveEvent.OnFreeRecruitCountChange_TacPve = _get()
TacPveEvent.OnChessMerge_TacPve = _get()
TacPveEvent.OnChessSell_TacPve = _get()
TacPveEvent.OnChessLimitChange_TacPve = _get()
TacPveEvent.OnUpgradeRuleChange_TacPve = _get()
TacPveEvent.OnBonusCapacityChange_TacPve = _get()
TacPveEvent.OnFormationChange_TacPve = _get()
TacPveEvent.OnTechExpChange_TacPve = _get()
TacPveEvent.OnFormationBattleStart_TacPve = _get()
TacPveEvent.OnFreeTrainingChange_TacPve = _get()
TacPveEvent.OnPrepareOperationEnd_TacPve = _get()

return TacPveEvent
