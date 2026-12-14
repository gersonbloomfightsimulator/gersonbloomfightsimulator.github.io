local GersonEncounter, super = Class(Encounter)

function GersonEncounter:init()
    super.init(self)

    self.text = "* Gerson blocks the way!\n* The old hammer gleams."

    -- Музыка: assets/music/gerson.ogg. Если файла нет, играет стандартная "battle".
    self.music = Assets.getMusicPath("gerson") and "gerson" or "battle"

    self.background = true
    self.default_xactions = false  -- Susie's two spells are the whole MAGIC menu here.

    -- Положение как в оригинале: на 20 px левее и на 36 ниже стандартного (550, 200)
    -- (корреляция силуэта Герсона в первом видее, 9.5 с)
    self:addEnemy("gerson", 530, 236)
end

function GersonEncounter:onBattleInit()
    if Mod.run then return end
    local battle = Game.battle
    local susie, gerson = battle.party[1], battle.enemies[1]
    local sx, sy = susie.x, susie.y
    local room = Sprite("backgrounds/gerson/opening")
    room.layer = BATTLE_LAYERS["background"] + 0.1
    battle:addChild(room)
    battle:startCutscene(function(scene)
        gerson:setAnimation("hammer_up")
        susie:setAnimation("battle/idle")
        susie:setPosition(sx + 88, sy + 38)
        scene:wait(0.20)
        local elapsed = 0
        battle.timer:during(0.68, function()
            elapsed = math.min(0.68, elapsed + DT)
            local t = elapsed / 0.68
            susie:setPosition(sx + 88 * (1 - t), sy + 38 * (1 - t) - 66 * 4 * t * (1 - t))
        end, function() susie:setPosition(sx, sy) end)
        scene:wait(0.90)
        battle.timer:tween(0.64, room, {alpha = 0}, "in-out-sine")
        scene:wait(0.64)
        room:remove()
        gerson:setAnimation("idle")
    end):after(function() battle:setState("INTRO") end, true)
    return true
end

-- Сьюзи в оригинале на 29 px правее и на 9 ниже стандартной позиции Kristal
function GersonEncounter:getPartyPosition(index)
    local x, y = super.getPartyPosition(self, index)
    return x + 29, y + 9
end

-- Свой фон: библиотека Герсона, цвет окон меняется по ходам (objects/GersonBackground.lua)
function GersonEncounter:createBackground()
    self.bg = Game.battle:addChild(GersonBackground())
    return self.bg
end

-- Атаки с полем green_soul = true (waves/shield_*.lua) получают зелёную душу со щитом
function GersonEncounter:createSoul(x, y, color)
    for _, wave in ipairs(Game.battle.waves or {}) do
        if wave.green_soul then
            local soul = GreenSoul(x, y)
            -- Вступление обычного боя: сердце красное, пока не пройдёт зелёная волна
            if wave.needsIntro and wave:needsIntro() then soul:setDormant(true) end
            return soul
        end
    end
    return RedSoul(x, y, color)
end

-- После 14-го хода (весь сценарий атак пройден) вместо хода игрока идёт
-- финальная сцена: Сьюзи отвечает своим ударом, и бой заканчивается победой.
function GersonEncounter:onGameOver()
    -- The other modes finalize their counters in the Battle.hurt hook.
    if not Mod.run then Mod:finishRun("NORMAL: DEFEAT") end
    return true
end

function GersonEncounter:onWavesDone()
    if Mod.run then return end
    local gerson = Game.battle.enemies[1]
    local attack = gerson and Mod.ATTACKS[gerson.turn]
    if attack and attack.bonus then GersonStars.add(attack.bonus) end
end

function GersonEncounter:onTurnStart()
    local gerson = Game.battle.enemies[1]

    -- PRACTICE / SINGLE ATTACK / ENDLESS: вместо хода игрока сразу следующая атака
    local run = Mod.run
    if run and run.mode ~= "hitless" then
        Game.battle.timer:after(1 / 30, function()
            if not Game.battle or Game.battle.state ~= "ACTIONSELECT" then return end
            -- SINGLE ATTACK идёт бесконечно: прошёл атаку - HP снова полное, атака с начала
            if run.mode == "single" and run.runs >= 1 then
                run.clears = (run.clears or 0) + 1
                for _, battler in ipairs(Game.battle.party) do
                    battler.chara:setHealth(battler.chara:getStat("health"))
                end
            end
            local wave, turn, difficulty = Mod:nextAttack()
            if gerson then
                gerson.turn = turn
                gerson.difficulty = difficulty
            end
            run.runs = run.runs + 1
            Game.battle:setState("DEFENDINGBEGIN", {wave})
        end)
        return
    end

    if self.bg and gerson then self.bg.next_turn = gerson.turn + 1 end

    if self.finale_started or not gerson or (gerson.turn or 0) < #gerson.wave_order then return end
    self.finale_started = true
    -- Движок после onTurnStart сам ставит ход игрока, поэтому сцену запускаем кадром позже
    Game.battle.timer:after(1 / 30, function() self:startFinale(gerson) end)
end

-- Susie's idle art extends beyond the actor bounds. Put the tail just past her face.
local function susieSpeechPosition(susie)
    -- Привязка к месту Сьюзи (susie.x/y), а не к краю кадра: так хвост всегда справа от
    -- её лица. Оригинал 1080p 154.4 с: кончик хвоста ~ на 50 px правее её x, на уровне плеч.
    return {right = true, x = susie.x + 46, y = susie.y - 50}
end

-- Перед каждым ходом - реплики оригинала (Герсон рассказывает историю, иногда отвечает Сьюзи)
function GersonEncounter:getDialogueCutscene()
    if Mod.run then return end
    local gerson = Game.battle.enemies[1]
    if not gerson or not gerson.getTurnDialogue then return end
    local lines = gerson:getTurnDialogue()
    if not lines then return end
    return function(cutscene)
        local susie = Game.battle.party[1]
        for _, line in ipairs(lines) do
            if line[1] == "S" then
                cutscene:battlerText(susie, line[2], susieSpeechPosition(susie))
            else
                cutscene:battlerText(gerson, line[2])
            end
        end
    end
end

-- After the last dodge Susie charges a small shot. Her axe lands a separate
-- hit on Gerson only after his reply has been advanced.
function GersonEncounter:startFinale(gerson)
    local cutscene = Game.battle:startCutscene(function(cutscene)
        local battle = Game.battle
        battle:setSelectedParty()
        battle.battle_ui:clearEncounterText()
        local susie = cutscene:getCharacter("susie")
        susie:setAnimation("battle/idle")
        gerson:setAnimation("idle")
        local dialogue = modRequire("scripts.data.gerson_dialogue")
        local bubble = susieSpeechPosition(susie)
        local ox, oy = susie.actor:getOffset("battle/idle")

        cutscene:wait(0.30)
        cutscene:battlerText(susie, dialogue.ending[1][2], bubble)
        cutscene:battlerText(susie, dialogue.ending[2][2], bubble)
        susie.sprite:setCustomSprite("effects/gerson/final_focus", ox, oy)
        cutscene:wait(0.28)
        local reading = cutscene:battlerText(susie, dialogue.ending[3][2],
            {right = true, x = bubble.x, y = bubble.y, wait = false})
        cutscene:wait(0.50)
        susie.sprite:setCustomSprite("effects/gerson/final_charge", ox, oy)
        cutscene:wait(reading)
        cutscene:battlerText(susie, dialogue.ending[4][2], bubble)

        susie.sprite:setCustomSprite("effects/gerson/final_cast", ox, oy)
        susie.sprite:play(2 / 30, true)
        Assets.playSound("rudebuster_swing", 0.6)
        cutscene:wait(3 / 30)
        local sx, sy = susie.sprite:getRelativePos(59, 20, battle)
        local bolt = Sprite("effects/gerson/final_bolt", sx, sy)
        bolt:setOrigin(0.5, 0.5)
        bolt:setScale(2)
        bolt.layer = BATTLE_LAYERS["above_battlers"]
        battle:addChild(bolt)
        local elapsed = 0
        battle.timer:during(1.20, function()
            elapsed = elapsed + DT
            local travel = 45 * elapsed + 439 * elapsed * elapsed
            bolt:setPosition(sx + travel, sy - 0.145 * travel)
        end, function() bolt:remove() end)
        cutscene:wait(0.53)
        susie:setAnimation("battle/idle")
        cutscene:wait(0.22)
        cutscene:battlerText(gerson, dialogue.ending_gerson)

        -- The armor flashes where the axe connects, with both fighters still on their marks.
        susie:setAnimation("battle/attack")
        Assets.playSound("heavyswing", 0.8)
        cutscene:wait(2 / 30)
        gerson:setAnimation("finale_hit")
        local mark = Sprite("effects/gerson/final_hit", -2, 17)
        gerson.sprite:addChild(mark)
        mark:play(4 / 30, false, function() mark:fadeOutAndRemove(0.14) end)
        Assets.playSound("scytheburst", 0.85)
        local white = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
        white.alpha = 0
        white.layer = BATTLE_LAYERS["top"]
        battle:addChild(white)
        battle.timer:tween(1.9, white, {alpha = 1}, "in-quad")
        battle.music:fade(0, 1.85)
        cutscene:wait(3.95)
    end)
    cutscene:after(function()
        local hitless = Mod.run and Mod.run.mode == "hitless"
        Mod.last_result = hitless and "HITLESS: CLEAR! NO HITS" or "NORMAL: CLEAR!"
        Mod.return_to_menu = true
        Game.battle:returnToWorld()
    end, true)
end

-- После победы / пощады / выхода из практики возвращаемся в титульное меню
function GersonEncounter:onReturnToWorld(events)
    Mod.return_to_menu = true
end

return GersonEncounter
