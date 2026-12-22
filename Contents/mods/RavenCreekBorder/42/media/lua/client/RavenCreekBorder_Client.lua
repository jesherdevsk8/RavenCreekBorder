-- RavenCreekBorder - cliente: cerca invisivel em volta de Raven Creek e mapa revelado.
local RCB = require "RavenCreekBorder_Shared"

local state = {} -- por jogador local: ultima posicao valida, posicao anterior do carro, aviso

-- Vigia = quem tem poder de admin. isAdmin() so aceita o papel "admin" exato,
-- entao confere tambem a capacidade (vale para papeis de admin com outro nome).
local function isWatcher(player)
    if not isClient() then return false end
    if isAdmin() then return true end
    local role = player.getRole and player:getRole()
    return role ~= nil and role:hasCapability(Capability.ChangeAndReloadServerOptions)
end

local function ignoresBorder(player)
    if not RCB.opt("Enabled", true) then return true end
    return RCB.opt("AdminBypass", true) and isWatcher(player)
end

local FOOT_LINES = { "IGUI_RCB_Border1", "IGUI_RCB_Border2", "IGUI_RCB_Border3" }

local function warn(player, s, byCar)
    local now = getTimestamp()
    if s.warnAt and now - s.warnAt < RCB.WARN_SECONDS then return end
    s.warnAt = now
    local key = byCar and "IGUI_RCB_BorderCar" or FOOT_LINES[ZombRand(#FOOT_LINES) + 1]
    player:Say(getText(key))
end

local function moveTo(player, x, y)
    player:setX(x)
    player:setY(y)
    player:setLastX(x)
    player:setLastY(y)
    player:setNextX(x)
    player:setNextY(y)
end

local function revealMap(player)
    if not RCB.opt("RevealMap", true) then return end
    if not WorldMapVisited or not WorldMapVisited.getInstance() then return end
    for i = 1, #RCB.REVEAL_AREAS do
        local a = RCB.REVEAL_AREAS[i]
        WorldMapVisited.getInstance():setKnownInSquares(a.x1, a.y1, a.x2, a.y2)
        if isClient() then
            sendClientCommand(player, "map", "setKnownInSquares", { x1 = a.x1, y1 = a.y1, x2 = a.x2, y2 = a.y2 })
        end
    end
end

-- Motorista: freia o carro quando o caminho a frente sai da area (de re para dentro continua livre).
local function checkVehicle(player, vehicle, s)
    local vx, vy = vehicle:getX(), vehicle:getY()
    if RCB.inside(player:getX(), player:getY()) then
        s.x, s.y = player:getX(), player:getY()
    end
    if vehicle:getDriver() ~= player then
        s.vx, s.vy = nil, nil
        return
    end
    local px, py = s.vx or vx, s.vy or vy
    s.vx, s.vy = vx, vy
    local dx, dy = vx - px, vy - py
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 0.001 then return end
    local ax, ay = vx + dx / d * RCB.LOOKAHEAD, vy + dy / d * RCB.LOOKAHEAD
    if not RCB.inside(ax, ay) then
        vehicle:setSpeedKmHour(0)
        warn(player, s, true)
    end
end

local function onPlayerUpdate(player)
    if not player or not player:isLocalPlayer() then return end
    local id = player:getPlayerNum()
    local s = state[id]
    if not s then
        s = {}
        state[id] = s
    end
    if not s.revealed then
        s.revealed = true
        revealMap(player)
    end
    if ignoresBorder(player) then return end

    local vehicle = player:getVehicle()
    if vehicle then return checkVehicle(player, vehicle, s) end
    s.vx, s.vy = nil, nil

    local x, y = player:getX(), player:getY()
    if RCB.inside(x, y) then
        s.x, s.y = x, y
        return
    end
    if s.x then
        moveTo(player, s.x, s.y)
    else
        -- sem posicao valida conhecida (ex.: personagem ja estava fora): leva para o ponto mais perto
        local nx, ny = RCB.nearestInside(x, y)
        player:teleportTo(nx, ny, player:getZ())
        s.x, s.y = nx, ny
    end
    warn(player, s)
end

local function onPlayerDeath(player)
    if player and player:isLocalPlayer() then state[player:getPlayerNum()] = nil end
end

Events.OnPlayerUpdate.Add(onPlayerUpdate)
Events.OnPlayerDeath.Add(onPlayerDeath)
