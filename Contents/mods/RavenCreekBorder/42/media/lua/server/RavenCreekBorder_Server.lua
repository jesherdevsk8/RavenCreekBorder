-- RavenCreekBorder - servidor: entrega a carta da lore e protege quem le a lore na entrada.
if isClient() then return end

local RCB = require "RavenCreekBorder_Shared"

-- Quem ficou invisivel pelo mod (e desde quando). So desliga quem o mod ligou.
local protected = {}

local function keyOf(player)
    return player:getUsername() or tostring(player:getOnlineID())
end

local function setProtected(player, on)
    local key = keyOf(player)
    if on then
        if protected[key] or player:isInvisible() then return end
        protected[key] = getTimestamp()
        player:setInvisible(true)
    else
        if not protected[key] then return end
        protected[key] = nil
        player:setInvisible(false)
    end
end

local function giveLetter(player)
    local inv = player:getInventory()
    if inv:containsTypeRecurse("RCB_QuarantineLetter") then return end
    local item = inv:AddItem(RCB.LETTER)
    if item and isServer() then sendAddItemToContainer(inv, item) end
end

local Commands = {}

function Commands.loreProtect(player, args)
    setProtected(player, args and args.on == true)
end

-- Primeiro contato depois de conectar: entrega a carta (se pedida) e confirma.
function Commands.hello(player, args)
    if args and args.wantLetter then giveLetter(player) end
    sendServerCommand(player, RCB.MODULE, "welcome", { letter = true })
end

local function onClientCommand(module, command, player, args)
    if module ~= RCB.MODULE or not player then return end
    local fn = Commands[command]
    if fn then fn(player, args) end
end

-- Limite de tempo: ninguem fica invisivel pela lore mais que LORE_PROTECT_SECONDS.
local function everyOneMinute()
    local now = getTimestamp()
    local online = getOnlinePlayers and getOnlinePlayers()
    for key, since in pairs(protected) do
        if now - since >= RCB.LORE_PROTECT_SECONDS then
            protected[key] = nil
            if online then
                for i = 0, online:size() - 1 do
                    local p = online:get(i)
                    if keyOf(p) == key then p:setInvisible(false) end
                end
            end
        end
    end
end

Events.OnClientCommand.Add(onClientCommand)
Events.EveryOneMinute.Add(everyOneMinute)
