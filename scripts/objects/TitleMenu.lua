-- Титульный экран в духе Black Knife Simulator.
-- Режимы: NORMAL, HITLESS, ENDLESS, SINGLE ATTACK, PRACTICE + CREDITS.
-- Список атак для SINGLE ATTACK / PRACTICE — Mod.ATTACKS в mod.lua.
local TitleMenu, super = Class(Object)

local VISIBLE = 8 -- сколько атак видно в списке сразу

local MAIN = {
    {label = "NORMAL",        mode = "normal"},
    {label = "HITLESS",       mode = "hitless"},
    {label = "ENDLESS",       mode = "endless"},
    {label = "SINGLE ATTACK", mode = "single", list = true},
    {label = "PRACTICE",      mode = "practice", list = true},
    {label = "CREDITS",       credits = true, dim = true},
}

local CREDITS = {
    "GERSON FIGHT",
    "",
    "Unofficial free DELTARUNE fan game.",
    "DELTARUNE, its characters, sprites",
    "and music belong to Toby Fox.",
    "",
    "Engine: Kristal (KristalTeam)",
    "Web: love.js",
    "Fight: Emir",
}

function TitleMenu:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = 10000
    local state = Mod.menu_state or {}
    self.page = state.page or "main"      -- "main", "list", "credits"
    self.selected = state.selected or 1
    self.list_mode = state.list_mode or "practice"
    self.list_selected = state.list_selected or 1
    self.scroll = math.max(0, self.list_selected - VISIBLE)
    self.font = Assets.getFont("main")
    self.heart = Assets.getTexture("player/heart")
    self.t = 0
    self.portrait = ActorSprite("gerson")
    self.portrait:setAnimation("idle")
    self.portrait:setPosition(SCREEN_WIDTH / 2 - 68 * 3, -40)
    self.portrait:setScale(6)
    self.portrait:setColor(0.13, 0.15, 0.2)
    local hair = GersonHair()
    hair.inherit_color = true
    self.portrait:addChild(hair)
end

function TitleMenu:saveState()
    Mod.menu_state = {page = self.page, selected = self.selected,
        list_mode = self.list_mode, list_selected = self.list_selected}
end

function TitleMenu:count()
    if self.page == "main" then return #MAIN end
    if self.page == "list" then return #Mod.ATTACKS end
    return 0
end

function TitleMenu:update()
    self.t = self.t + DT
    self.portrait:update()
    local key = self.page == "main" and "selected" or "list_selected"
    local n = self:count()

    if self.page == "credits" then
        if Input.pressed("cancel") or Input.pressed("confirm") then
            Assets.playSound("ui_cancel")
            self.page = "main"
        end
    elseif Input.pressed("up") and n > 0 then
        self[key] = (self[key] - 2) % n + 1
        Assets.playSound("ui_move")
    elseif Input.pressed("down") and n > 0 then
        self[key] = self[key] % n + 1
        Assets.playSound("ui_move")
    elseif Input.pressed("confirm") then
        Assets.playSound("ui_select")
        if self.page == "main" then
            local item = MAIN[self.selected]
            if item.credits then
                self.page = "credits"
            elseif item.list then
                self.list_mode = item.mode
                self.page = "list"
            else
                self:saveState()
                Mod:startFight(item.mode)
            end
        else
            self:saveState()
            Mod:startFight(self.list_mode, self.list_selected)
        end
    elseif Input.pressed("cancel") and self.page == "list" then
        Assets.playSound("ui_cancel")
        self.page = "main"
    end

    if self.page == "list" then
        if self.list_selected <= self.scroll then self.scroll = self.list_selected - 1 end
        if self.list_selected > self.scroll + VISIBLE then self.scroll = self.list_selected - VISIBLE end
    end
    super.update(self)
end

function TitleMenu:drawItem(text, x, y, selected, dim)
    if selected then
        Draw.setColor(1, 0, 0, 1)
        Draw.draw(self.heart, x - 34, y + 6, 0, 1, 1)
        Draw.setColor(1, 1, 0, 1)
    elseif dim then
        Draw.setColor(0.55, 0.55, 0.6, 1)
    else
        Draw.setColor(1, 1, 1, 1)
    end
    love.graphics.print(text, x, y)
end

function TitleMenu:draw()
    Draw.setColor(0, 0, 0, 1)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)

    self.portrait:fullDraw()

    love.graphics.setFont(self.font)
    Draw.setColor(1, 1, 1, 1)
    local title = "GERSON FIGHT"
    local tw = self.font:getWidth(title) * 1.5
    love.graphics.print(title, (SCREEN_WIDTH - tw) / 2, 40, 0, 1.5, 1.5)

    if self.page == "main" then
        for i, item in ipairs(MAIN) do
            self:drawItem(item.label, 200, 140 + (i - 1) * 40, i == self.selected, item.dim)
        end
        if Mod.last_result then
            Draw.setColor(1, 1, 0.6, 1)
            love.graphics.print(Mod.last_result, 20, SCREEN_HEIGHT - 70, 0, 0.5, 0.5)
        end
    elseif self.page == "list" then
        Draw.setColor(0.7, 0.7, 0.7, 1)
        love.graphics.print(self.list_mode == "practice" and "PRACTICE" or "SINGLE ATTACK", 120, 100, 0, 0.5, 0.5)
        if Mod.last_result then
            Draw.setColor(1, 1, 0.6, 1)
            love.graphics.print(Mod.last_result, 20, SCREEN_HEIGHT - 65, 0, 0.5, 0.5)
        end
        local from, to = self.scroll + 1, math.min(#Mod.ATTACKS, self.scroll + VISIBLE)
        for i = from, to do
            self:drawItem(string.format("%2d  %s", i, Mod.ATTACKS[i].name), 120, 130 + (i - from) * 36, i == self.list_selected)
        end
        Draw.setColor(1, 1, 1, 0.5 + 0.5 * math.sin(self.t * 6))
        if self.scroll > 0 then love.graphics.print("^", SCREEN_WIDTH / 2 - 8, 104) end
        if to < #Mod.ATTACKS then love.graphics.print("v", SCREEN_WIDTH / 2 - 8, 130 + VISIBLE * 36 - 4) end
    else
        for i, line in ipairs(CREDITS) do
            Draw.setColor(1, 1, 1, i == 1 and 1 or 0.85)
            local w = self.font:getWidth(line) * 0.75
            love.graphics.print(line, (SCREEN_WIDTH - w) / 2, 130 + (i - 1) * 26, 0, 0.75, 0.75)
        end
    end

    Draw.setColor(0.6, 0.6, 0.6, 1)
    local hint = self.page == "main" and "Z: SELECT" or (self.page == "list" and "Z: START   X: BACK" or "X: BACK")
    love.graphics.print(hint, 20, SCREEN_HEIGHT - 40, 0, 0.5, 0.5)
    love.graphics.print(Mod.info.version or "", SCREEN_WIDTH - 80, SCREEN_HEIGHT - 40, 0, 0.5, 0.5)
    Draw.setColor(1, 1, 1, 1)
    super.draw(self)
end

return TitleMenu
