-- RavenCreekBorder - janela da lore (estilo do Guia de Sobrevivencia do F1).
-- Abre ao entrar (com o personagem invisivel ate fechar) e pela Carta da Quarentena.
require "ISUI/ISCollapsableWindowJoypad"
local RCB = require "RavenCreekBorder_Shared"

RCBLoreWindow = ISCollapsableWindowJoypad:derive("RCBLoreWindow")

local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.NewSmall)
local WIDTH = 620
local MIN_HEIGHT = 400
local BTN_WIDTH = 100
local BTN_HEIGHT = math.max(25, FONT_HGT_SMALL + 6)
local SPACING = 2
local BOTTOM = BTN_HEIGHT + SPACING * 2
-- folga no fim do texto: a altura calculada pelo jogo fica curta com a imagem
local TEXT_SLACK = 60
local HIDE_KEY = "RCB_LoreHidden"
-- chave nova: a versao anterior marcava a carta como entregue mesmo quando o pedido se perdia
local LETTER_KEY = "RCB_LetterReceived"

local function sendCommand(player, command, args)
    sendClientCommand(player, RCB.MODULE, command, args or {})
end

function RCBLoreWindow:createChildren()
    ISCollapsableWindowJoypad.createChildren(self)
    local top = self:titleBarHeight()
    local scrollbarWid = 13

    self.richText = ISRichTextPanel:new(0, top, self.width, self.height - top - BOTTOM)
    self.richText:initialise()
    self.richText.autosetheight = false
    self.richText.clip = true
    self.richText.doRepaintStencil = true
    self.richText:setMargins(20, 10, 20 + scrollbarWid, TEXT_SLACK)
    self.richText.backgroundColor = { r = 0, g = 0, b = 0, a = 0.5 }
    self:addChild(self.richText)
    self.richText:addScrollBars()
    self.richText.text = getText("IGUI_RCB_LoreText")
    self.richText:paginate()

    -- cresce ate caber o texto (ou ate 90% da tela, com rolagem)
    local want = top + self.richText:getScrollHeight() + BOTTOM
    local maxH = math.floor(getCore():getScreenHeight() * 0.9)
    local h = math.max(MIN_HEIGHT, math.min(want, maxH))
    self:setHeight(h)
    self:setY(getCore():getScreenHeight() / 2 - h / 2)
    self.richText:setHeight(h - top - BOTTOM)
    self.richText:paginate()

    if self.atLogin then
        local textWid = getTextManager():MeasureStringX(UIFont.NewSmall, getText("IGUI_RCB_LoreDontShow"))
        self.hideTickBox = ISTickBox:new(SPACING + 1, h - BTN_HEIGHT - 2, textWid + 30, BTN_HEIGHT, "", self, nil)
        self.hideTickBox:setFont(UIFont.NewSmall)
        self.hideTickBox:initialise()
        self.hideTickBox:addOption(getText("IGUI_RCB_LoreDontShow"), nil)
        self:addChild(self.hideTickBox)
    end

    self.closeButton = ISButton:new(self.width - BTN_WIDTH - SPACING, h - BTN_HEIGHT - 2, BTN_WIDTH, BTN_HEIGHT, getText("UI_btn_close"), self, RCBLoreWindow.onClose)
    self.closeButton:initialise()
    self.closeButton:instantiate()
    self.closeButton:setFont(UIFont.NewSmall)
    self.closeButton:enableCancelColor()
    self:addChild(self.closeButton)
end

-- Protecao da entrada: se o jogador sair andando, a janela fecha e a protecao acaba.
function RCBLoreWindow:update()
    ISCollapsableWindowJoypad.update(self)
    if not self.protecting or not self.player then return end
    local dx = self.player:getX() - self.startX
    local dy = self.player:getY() - self.startY
    if dx * dx + dy * dy > RCB.LORE_PROTECT_MOVE * RCB.LORE_PROTECT_MOVE
        or getTimestamp() - self.startedAt >= RCB.LORE_PROTECT_SECONDS then
        self:close()
    end
end

function RCBLoreWindow:startProtection()
    if not self.player or self.player:isInvisible() then return end
    self.protecting = true
    self.startX, self.startY = self.player:getX(), self.player:getY()
    self.startedAt = getTimestamp()
    -- so o servidor liga/desliga: o cliente mexer na invisibilidade conta como trapaca no MP
    sendCommand(self.player, "loreProtect", { on = true })
end

function RCBLoreWindow:stopProtection()
    if not self.protecting then return end
    self.protecting = false
    sendCommand(self.player, "loreProtect", { on = false })
end

function RCBLoreWindow:close()
    if self.hideTickBox and self.hideTickBox:isSelected(1) and self.player then
        self.player:getModData()[HIDE_KEY] = true
    end
    self:stopProtection()
    self:setVisible(false)
    self:removeFromUIManager()
    RCBLoreWindow.instance = nil
end

function RCBLoreWindow:onClose()
    self:close()
end

function RCBLoreWindow:new(player, atLogin)
    local x = getCore():getScreenWidth() / 2 - WIDTH / 2
    local o = ISCollapsableWindowJoypad.new(self, x, 0, WIDTH, MIN_HEIGHT)
    o.resizable = false
    o.title = getText("IGUI_RCB_LoreTitle")
    o.player = player
    o.atLogin = atLogin
    setmetatable(o, self)
    self.__index = self
    return o
end

function RCBLoreWindow.open(player, atLogin)
    if RCBLoreWindow.instance then
        RCBLoreWindow.instance:bringToTop()
        return
    end
    local w = RCBLoreWindow:new(player, atLogin)
    w:initialise()
    w:addToUIManager()
    w:bringToTop()
    RCBLoreWindow.instance = w
    if atLogin then w:startProtection() end
end

-- Entrada: entrega a carta (uma vez por personagem) e abre a lore.
-- No MP o servidor ignora comandos ate a conexao terminar (pode levar mais de um
-- minuto depois de o personagem aparecer). Por isso o cliente manda "hello" a cada
-- poucos segundos e so age quando o servidor responde "welcome".
local HELLO_EVERY = 3
local pending = nil      -- jogador esperando a resposta do servidor
local lastHello = 0

local function welcome(player, gotLetter)
    pending = nil
    local md = player:getModData()
    if gotLetter then md[LETTER_KEY] = true end
    if RCB.opt("ShowLore", true) and not md[HIDE_KEY] then
        RCBLoreWindow.open(player, isClient())
    end
end

local function onCreatePlayer(playerIndex, player)
    if playerIndex ~= 0 or isServer() then return end
    if not isClient() then
        -- solo: sem servidor, entrega direto
        local md = player:getModData()
        if not md[LETTER_KEY] and not player:getInventory():containsTypeRecurse("RCB_QuarantineLetter") then
            player:getInventory():AddItem(RCB.LETTER)
        end
        return welcome(player, true)
    end
    pending = player
    lastHello = 0
end

local function onTick()
    if not pending then return end
    local now = getTimestamp()
    if now - lastHello < HELLO_EVERY then return end
    lastHello = now
    sendCommand(pending, "hello", { wantLetter = not pending:getModData()[LETTER_KEY] })
end

local function onServerCommand(module, command, args)
    if module ~= RCB.MODULE or command ~= "welcome" or not pending then return end
    welcome(pending, args and args.letter == true)
end

-- Carta da Quarentena: botao direito > Ler a carta.
local function onFillInventoryMenu(playerNum, context, items)
    local actual = ISInventoryPane.getActualItems(items)
    for i = 1, #actual do
        if actual[i]:getFullType() == RCB.LETTER then
            local player = getSpecificPlayer(playerNum)
            context:addOption(getText("IGUI_RCB_ReadLetter"), player, function(p) RCBLoreWindow.open(p, false) end)
            return
        end
    end
end

Events.OnCreatePlayer.Add(onCreatePlayer)
Events.OnTick.Add(onTick)
Events.OnServerCommand.Add(onServerCommand)
Events.OnFillInventoryObjectContextMenu.Add(onFillInventoryMenu)
