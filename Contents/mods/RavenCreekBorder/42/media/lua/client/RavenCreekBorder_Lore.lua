-- RavenCreekBorder - janela da lore (mesmo estilo do Guia de Sobrevivencia do F1), aberta ao entrar.
require "ISUI/ISCollapsableWindowJoypad"
local RCB = require "RavenCreekBorder_Shared"

RCBLoreWindow = ISCollapsableWindowJoypad:derive("RCBLoreWindow")

local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.NewSmall)
local WIDTH = 620
local HEIGHT = 640
local BTN_WIDTH = 100
local BTN_HEIGHT = math.max(25, FONT_HGT_SMALL + 6)
local SPACING = 2
local BOTTOM = BTN_HEIGHT + SPACING * 2
local HIDE_KEY = "RCB_LoreHidden"

function RCBLoreWindow:createChildren()
    ISCollapsableWindowJoypad.createChildren(self)
    local top = self:titleBarHeight()
    local scrollbarWid = 13

    self.richText = ISRichTextPanel:new(0, top, self.width, self.height - top - BOTTOM)
    self.richText:initialise()
    self.richText.autosetheight = false
    self.richText.clip = true
    self.richText.doRepaintStencil = true
    self.richText:setMargins(20, 10, 20 + scrollbarWid, 10)
    self.richText.backgroundColor = { r = 0, g = 0, b = 0, a = 0.5 }
    self:addChild(self.richText)
    self.richText:addScrollBars()
    self.richText.text = getText("IGUI_RCB_LoreText")
    self.richText:paginate()

    local textWid = getTextManager():MeasureStringX(UIFont.NewSmall, getText("IGUI_RCB_LoreDontShow"))
    self.hideTickBox = ISTickBox:new(SPACING + 1, self.height - BTN_HEIGHT - 2, textWid + 30, BTN_HEIGHT, "", self, nil)
    self.hideTickBox:setFont(UIFont.NewSmall)
    self.hideTickBox:initialise()
    self.hideTickBox:addOption(getText("IGUI_RCB_LoreDontShow"), nil)
    self:addChild(self.hideTickBox)

    self.closeButton = ISButton:new(self.width - BTN_WIDTH - SPACING, self.height - BTN_HEIGHT - 2, BTN_WIDTH, BTN_HEIGHT, getText("UI_btn_close"), self, RCBLoreWindow.onClose)
    self.closeButton:initialise()
    self.closeButton:instantiate()
    self.closeButton:setFont(UIFont.NewSmall)
    self.closeButton:enableCancelColor()
    self:addChild(self.closeButton)
end

function RCBLoreWindow:close()
    if self.hideTickBox:isSelected(1) and self.player then
        self.player:getModData()[HIDE_KEY] = true
    end
    self:setVisible(false)
    self:removeFromUIManager()
    RCBLoreWindow.instance = nil
end

function RCBLoreWindow:onClose()
    self:close()
end

function RCBLoreWindow:new(player)
    local x = getCore():getScreenWidth() / 2 - WIDTH / 2
    local y = getCore():getScreenHeight() / 2 - HEIGHT / 2
    local o = ISCollapsableWindowJoypad.new(self, x, y, WIDTH, HEIGHT)
    o.resizable = false
    o.title = getText("IGUI_RCB_LoreTitle")
    o.player = player
    setmetatable(o, self)
    self.__index = self
    return o
end

function RCBLoreWindow.open(player)
    if RCBLoreWindow.instance then return end
    local w = RCBLoreWindow:new(player)
    w:initialise()
    w:addToUIManager()
    w:bringToTop()
    RCBLoreWindow.instance = w
end

local shown = false

local function onCreatePlayer(playerIndex, player)
    if shown or playerIndex ~= 0 or isServer() then return end
    if not RCB.opt("ShowLore", true) then return end
    if player:getModData()[HIDE_KEY] then return end
    shown = true
    RCBLoreWindow.open(player)
end

Events.OnCreatePlayer.Add(onCreatePlayer)
