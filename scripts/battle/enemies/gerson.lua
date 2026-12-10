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

    -- Пощады нет, как в оригинале: бой заканчивается по сценарию после 14 атак
    self.spare_points = 0

    -- Бой идёт по сценарию оригинала: 14 ходов подряд, потом финальная сцена
    -- (encounters/gerson.lua). Если повторять круг, сложность растёт.
    self.difficulty = 1
    self.turn = 0

    -- Порядок атак (scripts/battle/waves/). arrows_*, shells_* и finale = зелёная душа
    self.wave_order = {
        "arrows_1",        -- 1  стрелки с 4 сторон
        "arrows_2",        -- 2  быстрее, «поезда»
        "arrows_3",        -- 3  посреди хода восьмиугольник, диагонали
        "arrows_timer",    -- 4  молот-таймер, удар, душа красная
        "shell_pingpong",  -- 5  пинг-понг панцирем, звёздный фонтан
        "hammer_fountain", -- 6  ромб, веер бросков из руки
        "arrows_8dir",     -- 7  стрелки с 8 сторон
        "shells_1",        -- 8  «поезда» и первые панцири
        "shells_2",        -- 9  панцири и стрелки, восьмиугольник
        "shells_timer",    -- 10 таймер, потом колонны, серпы, рывки
        "clone_rows",      -- 11 длинная арена, ряды клонов
        "hammer_fountain", -- 12 фонтан гуще
        "shells_storm",    -- 13 панцири со всех сторон
        "finale",          -- 14 таймер, полосы-рывки, кольцо клонов
    }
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

-- Атаки по порядку; после 14-го хода encounter запускает финальную сцену
function Gerson:selectWave()
    -- Обычный бой начинается с обучающего хода (второе видео, 123-137 с); в бою без урона
    -- (первое видео) его нет, там сразу ход 1. Счётчик ходов он не трогает.
    -- В обычном бою Mod.run == nil (HUD и счётчик не нужны)
    if not Mod.run and not self.tutorial_done then
        self.tutorial_done = true
        self.selected_wave = "arrows_intro"
        return self.selected_wave
    end
    -- Wiki: атака 2 = повтор атаки 1, только если в атаке 1 был урон
    if not Mod.run and self.tutorial_hit and not self.tutorial_repeated then
        self.tutorial_repeated = true
        self.selected_wave = "arrows_intro"
        return self.selected_wave
    end
    local count = #self.wave_order
    -- Wiki: финальная атака (последняя в списке) приходит раньше, как только набрано
    -- 84 звезды впечатления; без них атаки идут строго по порядку.
    if not Mod.run and (self.stars or 0) >= 84 and self.turn < count - 1 then
        self.turn = count - 1
    end
    local index = (self.turn % count) + 1
    self.difficulty = 1 + math.floor(self.turn / count) * 0.25
    self.turn = self.turn + 1

    self.selected_wave = self.wave_order[index]
    return self.selected_wave
end

-- Какая атака будет следующей (та же логика, что в selectWave, но без изменений):
-- "intro" - обучающая, "finale" - последняя, иначе "story"
function Gerson:peekWaveKind()
    if not self.tutorial_done then return "intro" end
    if self.tutorial_hit and not self.tutorial_repeated then return "intro" end
    local count = #self.wave_order
    local turn = self.turn
    if (self.stars or 0) >= 84 and turn < count - 1 then turn = count - 1 end
    if (turn % count) + 1 == count then return "finale" end
    return "story"
end

-- Реплики оригинала перед ходом (scripts/data/gerson_dialogue.lua): список {кто, текст}
function Gerson:getTurnDialogue()
    local D = modRequire("scripts.data.gerson_dialogue")
    local kind = self:peekWaveKind()
    if kind == "intro" then
        if self.intro_said then return nil end -- повтор обучения в оригинале без новой реплики
        self.intro_said = true
        return D.intro
    elseif kind == "finale" then
        if self.finale_said then return nil end
        self.finale_said = true
        return D.finale
    end
    self.story_i = (self.story_i or 0) + 1
    return D.story[self.story_i]
end

function Gerson:getEnemyDialogue()
    if self.dialogue_override then
        local dialogue = self.dialogue_override
        self.dialogue_override = nil
        return dialogue
    end
    return self.dialogue_lines[(self.turn % #self.dialogue_lines) + 1]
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
