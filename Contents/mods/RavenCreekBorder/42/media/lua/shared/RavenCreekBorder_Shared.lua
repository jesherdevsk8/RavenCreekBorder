-- RavenCreekBorder - area de Raven Creek (celulas do Kardinal Raven Creek B42) e opcoes.
local RCB = {}

-- Retangulos em quadrados (inclusive). Celula = 256 quadrados.
-- Borda do mapa: os jogadores andam por todo o Raven Creek do Kardinal (portoes da
-- muralha abertos, cidade do sul e mata inclusas), mas nao saem do mapa.
-- Os Vigias (admins) nao tem limite.
RCB.AREAS = {
    { x1 = 4096, y1 = 15104, x2 = 7167, y2 = 18175 }, -- celulas x 16-27, y 59-70
    { x1 = 6144, y1 = 14336, x2 = 6655, y2 = 15103 }, -- celulas x 24-25, y 56-58
}

-- Area revelada no mapa: a mesma.
RCB.REVEAL_AREAS = RCB.AREAS

-- Carro: freia quando o ponto a esta distancia (em quadrados) a frente sai da area.
RCB.LOOKAHEAD = 5
-- Segundos entre avisos ao jogador.
RCB.WARN_SECONDS = 3

function RCB.inside(x, y)
    for i = 1, #RCB.AREAS do
        local a = RCB.AREAS[i]
        if x >= a.x1 and x <= a.x2 and y >= a.y1 and y <= a.y2 then return true end
    end
    return false
end

-- Ponto da area mais perto de (x, y), um pouco para dentro da borda.
function RCB.nearestInside(x, y)
    local bestX, bestY, bestD
    for i = 1, #RCB.AREAS do
        local a = RCB.AREAS[i]
        local cx = math.min(math.max(x, a.x1 + 2), a.x2 - 2)
        local cy = math.min(math.max(y, a.y1 + 2), a.y2 - 2)
        local d = (cx - x) * (cx - x) + (cy - y) * (cy - y)
        if not bestD or d < bestD then bestX, bestY, bestD = cx, cy, d end
    end
    return bestX, bestY
end

RCB.MODULE = "RavenCreekBorder"
-- Carta com a lore, entregue uma vez a cada personagem novo.
RCB.LETTER = "Base.RCB_QuarantineLetter"

function RCB.opt(name, default)
    local o = SandboxVars and SandboxVars.RavenCreekBorder
    if o and o[name] ~= nil then return o[name] end
    return default
end

return RCB
