local Gerson, super = Class(EnemyBattler)

function Gerson:init()
    super.init(self)

    -- Так он подписан в меню выбора цели в оригинале
    self.name = "Hammer of Justice"
    self:setActor("gerson")
    self.dance_time = 0
    -- Лента волос играет отдельно от тела (см. objects/GersonHair.lua)
    self.hair = GersonHair()
    self.sprite:addChild(self.hair)

    self.max_health = 2400
    self.health = 2400
    self.attack = 9      -- урон снарядов = attack * 5
    self.defense = 2
    self.money = 0

    self.spare_points = 0
    self.difficulty = 1
    self.turn = 0
    self.wave_order = {}
    -- Hitless retains the original fixed challenge. Normal can take the longer route.
    for _, attack in ipairs(Mod.ATTACKS) do
        if not (Mod.run and Mod.run.mode == "hitless" and attack.turn >= 14 and attack.wave ~= "finale") then
            table.insert(self.wave_order, attack.wave)
        end
    end
    self.waves = self.wave_order

    -- Реплики перед атаками, по порядку ходов
    self.dialogue_lines = {
        "Grab that axe,\nkid! Block\nwhat comes!",
        "Faster now!\nKeep yer eyes\nopen!",
        "Corners count\ntoo, y'know!",
        "Hear that?\nThat's the\nbell tollin'!",
        "Let's play a\nlittle game\nof catch!",
        "Hammers! Lots\nof 'em! Hoho!",
        "Eight ways in.\nOne way out!",
        "Shells spin\nfunny. Watch\nthe curve!",
        "Mixin' it up!",
        "When the bell\ndrops, you\nmove!",
        "How many of me\ncan ya handle?",
        "Once more,\nwith feelin'!",
        "No breaks for\nthe young!",
        "Alright, kid.\nShow me\neverything!",
    }

    self.check = "AT 9 DF 2\n* A legendary old hero.\n* Hits hard. Laughs harder."

    self.text = {
        "* Gerson adjusts his grip on\nthe hammer.",
        "* Smells like old books and\ngunpowder.",
        "* Gerson is chuckling to\nhimself.",
        "* The air rings like a bell.",
        "* Gerson cracks his neck.\n* It sounds like thunder.",
    }
    self.low_health_text = "* Gerson is breathing heavily,\nbut he's still grinning."

    -- В оригинале у Сьюзи нет ACT: только FIGHT, MAGIC (Rude Buster, OKHeal), ITEM, SPARE, DEFEND
end

-- Preview and actual selection must agree even after a retry or an early finale.
function Gerson:nextTurn()
    if not Mod.run then
        if not self.tutorial_done or (self.tutorial_hit and not self.tutorial_repeated) then return 0 end
        if (self.stars or 0) >= 84 then return #self.wave_order end
    end
    return math.min(self.turn + 1, #self.wave_order)
end

function Gerson:selectWave()
    self.turn = self:nextTurn()
    if self.turn == 0 then
        self.tutorial_repeated = self.tutorial_done
        self.tutorial_done = true
        self.selected_wave = "arrows_intro"
    else
        self.selected_wave = self.wave_order[self.turn]
    end
    return self.selected_wave
end

-- Реплики оригинала перед ходом (scripts/data/gerson_dialogue.lua): список {кто, текст}
function Gerson:getTurnDialogue()
    local D = modRequire("scripts.data.gerson_dialogue")
    local turn = self:nextTurn()
    if turn == 0 then
        if self.intro_said then return nil end -- повтор обучения в оригинале без новой реплики
        self.intro_said = true
        return D.intro
    elseif self.wave_order[turn] == "finale" then
        if self.finale_said then return nil end
        self.finale_said = true
        return D.finale
    end
    if turn == 1 then return D.green_rules end
    return D.story[turn - 1]
end

function Gerson:getEnemyDialogue()
    if self.dialogue_override then
        local dialogue = self.dialogue_override
        self.dialogue_override = nil
        return dialogue
    end
    if Mod.run and Mod.run.mode == "hitless" then return self.dialogue_lines[self:nextTurn()] end
end

-- Как в оригинале: Герсон уворачивается от любого удара. Kristal при уроне 0
-- сам пишет MISS и вызывает onDodge.
-- В оригинале вместо HP знаки вопроса
function Gerson:getHealthDisplay()
    return "???"
end

function Gerson:hurt(amount, battler, on_defeat, color, show_status, attacked)
    if show_status ~= false then
        self:statusMessage("msg", "miss", color or (battler and {battler.chara:getDamageColor()}), false, 14)
    end
    return super.hurt(self, 0, battler, on_defeat, color, false, attacked)
end

function Gerson:onDodge()
    if self.sprite.anim == "dodge" then return end
    self.evade_time = 0
    self:setAnimation("dodge")
    Assets.playSound("jump", 0.6)
    -- Звёзды над поднятой рукой рисует GersonStars (FIGHT даёт +4 звезды впечатления)
end

-- The recording has a quiet lead-in and tail around the actual laugh.
local LAUGH_START, LAUGH_END = 0.20, 2.11

function Gerson:playLaugh()
    if self.laugh_sound then return end
    local sound = Assets.playSound("gerson_laugh")
    if sound then
        sound:seek(LAUGH_START)
        self.laugh_sound = sound
        self:setAnimation("laugh")
    end
end

function Gerson:onRemove(parent)
    if self.laugh_sound then self.laugh_sound:stop() end
    super.onRemove(self, parent)
end

function Gerson:update()
    super.update(self)
    -- Track the face even when dialogue begins during the tall dodge pose.
    if self.bubble and self.bubble.parent == Game.battle then
        local x, y = self:getRelativePos(1, 26, Game.battle)
        self.bubble:setPosition(x, y)
    end
    self.dance_time = self.dance_time + DT
    local sprite = self.sprite
    local sound = self.laugh_sound
    if sound and (sprite.anim ~= "laugh" or not sound:isPlaying() or sound:tell() >= LAUGH_END) then
        sound:stop()
        self.laugh_sound = nil
        if sprite.anim == "laugh" then self:setAnimation("idle") end
    end
    local sway = math.floor(5 * math.sin(self.dance_time * 2 * math.pi / 3.05) + 0.5)
    if sprite.anim == "dodge" then
        self.evade_time = self.evade_time + DT
        local t = self.evade_time
        local phase = math.min(1, t / 0.16, math.max(0, (1.20 - t) / 0.18))
        local slide = phase * phase * (3 - 2 * phase)
        sprite:setPosition(sway + (20 - sway) * slide, 3 * slide)
        if t < 1.20 then return end
        self:setAnimation("idle")
    end
    if sprite.anim == "idle" then
        -- В оригинале Герсон только покачивается влево-вправо целыми пикселями спрайта
        -- (x 6..17, период ~3 с); вверх-вниз двигаются лишь ноги и голова внутри кадров.
        sprite:setPosition(sway, 0)
    else
        sprite:setPosition(0, 0)
    end
end

return Gerson
