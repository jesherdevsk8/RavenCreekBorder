-- RavenCreekBorder - area de Raven Creek (celulas do Kardinal Raven Creek B42) e opcoes.
local RCB = {}

-- Retangulos em quadrados (inclusive). Celula = 256 quadrados.
-- Muralha: jogadores ficam dentro deste retangulo (2 quadrados para fora da cerca).
-- Cerca leste x 5989-5991 (portao ~5990,15300); cerca sul y 16992-16994
-- (portoes ~5020,16993 e ~5422,16993); o rio fecha o oeste; o norte vai ate
-- a borda das celulas de Raven Creek (y 15104). Os Vigias nao tem limite.
RCB.AREAS = {
    { x1 = 4096, y1 = 15104, x2 = 5993, y2 = 16996 },
}

-- Area revelada no mapa: todo o Raven Creek do Kardinal, inclusive fora da muralha.
RCB.REVEAL_AREAS = {
    { x1 = 4096, y1 = 15104, x2 = 7167, y2 = 18175 }, -- celulas x 16-27, y 59-70
    { x1 = 6144, y1 = 14336, x2 = 6655, y2 = 15103 }, -- celulas x 24-25, y 56-58
}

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
-- Protecao ao ler a lore na entrada: tempo maximo invisivel e distancia que encerra.
RCB.LORE_PROTECT_SECONDS = 300
RCB.LORE_PROTECT_MOVE = 2

function RCB.opt(name, default)
    local o = SandboxVars and SandboxVars.RavenCreekBorder
    if o and o[name] ~= nil then return o[name] end
    return default
end

return RCB
