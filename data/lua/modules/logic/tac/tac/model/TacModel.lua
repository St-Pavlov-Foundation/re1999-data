-- chunkname: @modules/logic/tac/tac/model/TacModel.lua

module("modules.logic.tac.tac.model.TacModel", package.seeall)

local TacModel = class("TacModel", BaseModel)

TacModel.instance = TacModel.New()

return TacModel
