-- chunkname: @modules/logic/tac/tac/define/TacOuterEvent.lua

module("modules.logic.tac.tac.define.TacOuterEvent", package.seeall)

local TacOuterEvent = _M
local _get = GameUtil.getUniqueTb()

TacOuterEvent.OnSelectActorCardItem = _get()
TacOuterEvent.OnTaskRewardGetFinish = _get()
TacOuterEvent.OnTacTaskGetAll = _get()
TacOuterEvent.RefreshTalentSlotLockState = _get()
TacOuterEvent.RefreshTalentInfo = _get()
TacOuterEvent.OnLineUpDataShow = _get()
TacOuterEvent.OnPveAbandonReply = _get()
TacOuterEvent.OnPvpSettleDuelReply = _get()
TacOuterEvent.CoverRecordSuccess = _get()
TacOuterEvent.RefreshPvpInfo = _get()
TacOuterEvent.GiveUpPvp = _get()
TacOuterEvent.OnPvePrepareReply = _get()
TacOuterEvent.OnPveFinishBattleReply = _get()
TacOuterEvent.OnPvpFormationReady = _get()
TacOuterEvent.OnPveChessMerged = _get()
TacOuterEvent.OnPveChessDeployed = _get()

return TacOuterEvent
