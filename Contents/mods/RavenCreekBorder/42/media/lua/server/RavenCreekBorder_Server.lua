-- RavenCreekBorder - servidor: entrega a Carta da Quarentena.
if isClient() then return end

local RCB = require "RavenCreekBorder_Shared"

local function giveLetter(player)
    local inv = player:getInventory()
    if inv:containsTypeRecurse("RCB_QuarantineLetter") then return end
    local item = inv:AddItem(RCB.LETTER)
    if item and isServer() then sendAddItemToContainer(inv, item) end
end

local Commands = {}

-- Quem marcou "Nao mostrar de novo", por conta. Global ModData e salvo com o mundo.
local HIDDEN = "RavenCreekBorder_LoreHidden"

local function hiddenFor(player)
    return ModData.getOrCreate(HIDDEN)[player:getUsername() or ""] == true
end

-- Primeiro contato depois de conectar: entrega a carta (se pedida) e confirma.
function Commands.hello(player, args)
    if args and args.wantLetter then giveLetter(player) end
    sendServerCommand(player, RCB.MODULE, "welcome", { letter = true, hidden = hiddenFor(player) })
end

function Commands.hideLore(player)
    local name = player:getUsername()
    if name then ModData.getOrCreate(HIDDEN)[name] = true end
end

local function onClientCommand(module, command, player, args)
    if module ~= RCB.MODULE or not player then return end
    local fn = Commands[command]
    if fn then fn(player, args) end
end

Events.OnClientCommand.Add(onClientCommand)
