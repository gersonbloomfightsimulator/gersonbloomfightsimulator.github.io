-- Gerson Fight: неофициальный фанатский бой для движка Kristal.
-- DELTARUNE и его персонажи принадлежат Toby Fox.

local keyboard_alternatives = {
    up = {"up", "w"}, down = {"down", "s"},
    left = {"left", "a"}, right = {"right", "d"},
    confirm = {"z"}, cancel = {"x"},
}

-- Атаки для режима PRACTICE, в порядке боя. turn нужен атакам, которые
-- отличаются на позднем ходу (второй фонтан молотов гуще).
Mod.ATTACKS = {
    {name = "ARROWS",            wave = "arrows_1",        turn = 1},
    {name = "FAST ARROWS",       wave = "arrows_2",        turn = 2},
    {name = "OCTAGON ARROWS",    wave = "arrows_3",        turn = 3},
    {name = "HAMMER BELL",       wave = "arrows_timer",    turn = 4},
    {name = "SHELL PING-PONG",   wave = "shell_pingpong",  turn = 5},
    {name = "HAMMER FOUNTAIN",   wave = "hammer_fountain", turn = 6},
    {name = "EIGHT-WAY ARROWS",  wave = "arrows_8dir",     turn = 7},
    {name = "SHELL TRAINS",      wave = "shells_1",        turn = 8},
    {name = "SHELL MIX",         wave = "shells_2",        turn = 9},
    {name = "BELL + COLUMNS",    wave = "shells_timer",    turn = 10},
    {name = "CLONE ROWS",        wave = "clone_rows",      turn = 11},
    {name = "HAMMER FOUNTAIN II", wave = "hammer_fountain", turn = 12},
    {name = "SHELL STORM",       wave = "shells_storm",    turn = 13},
    {name = "SHELL CROSS",       wave = "shells_cross",    turn = 14},
    {name = "ARROW RINGS",       wave = "arrow_rings",     turn = 15, bonus = 30},
    {name = "ACCELERATION",      wave = "arrow_rush",      turn = 16, bonus = 24},
    {name = "DENSE ARROWS",      wave = "arrow_cloud",     turn = 17, bonus = 24},
    {name = "CYAN RELAY",        wave = "cyan_relay",      turn = 18, bonus = 20},
    {name = "FINALE",            wave = "finale",          turn = 19},
}

function Mod:init()
    Mod.logger = Logger("gerson_fight", ConsoleFormats.GREEN)
    Mod.logger:info("Loaded " .. self.info.name .. "!")

    -- Kristal removes project hooks on unload, leaving global bindings intact.
    Utils.hook(Input, "getBoundKeys", function(original, action, gamepad)
        local bindings = original(action, gamepad)
        local alternatives = keyboard_alternatives[action]
        if gamepad or not alternatives then return bindings end

        -- The combined list is already a new table; only keyboard-only calls
        -- can return the original bindings table.
        local result = bindings or {}
        if gamepad == false then result = TableUtils.copy(result) end
        for _, key in ipairs(alternatives) do
            if not TableUtils.contains(result, key) then
                table.insert(result, key)
            end
        end
        return result
    end)

    -- Геометрия сцены как в оригинале (первое видео, обводка рамки x 247-395, y 167-315):
    -- центр арены (320, 240), а не стандартные для Kristal (320, 172.5).
    Utils.hook(Wave, "init", function(original, wave, ...)
        original(wave, ...)
        wave.arena_x, wave.arena_y = 320, 240
    end)

    -- Еда: Герсон отбирает её у Сьюзи. Предмет уже списан при выборе, лечения нет.
    Utils.hook(Battle, "processAction", function(original, battle, action)
        local item = action.data
        local gerson = battle.enemies[1]
        if not gerson or gerson.id ~= "gerson" then return original(battle, action) end
        -- OKHeal: +9 звёзд впечатления (Wiki)
        if action.action == "SPELL" and item and item.id == "ok_heal" then
            GersonStars.add(9)
            -- 1080p 420.68 и 223.5 с: на OKHeal Герсон поднимает молот и смеётся (смех совпал с файлом)
            gerson:playLaugh()
        end
        -- Wiki: Герсон забирает ЛЮБОЙ предмет, который пытается использовать Сьюзи
        if action.action == "ITEM" and item and isClass(item) then
            local susie = battle.party[1]
            local hx, hy = gerson.x, gerson.y
            battle:infoText("* Gerson snatched the " .. item:getName() .. "!")
            gerson:setAnimation("dash")
            Assets.playSound("jump", 0.7)
            battle.timer:script(function(wait)
                battle.timer:tween(0.2, gerson, {x = susie.x + 70, y = susie.y}, "out-quad")
                wait(0.25)
                susie:shake(4)
                Assets.playSound("swallow", 0.9)
                wait(0.15)
                battle.timer:tween(0.25, gerson, {x = hx, y = hy}, "in-quad")
                wait(0.3)
                gerson:setAnimation("idle")
                wait(0.5)
                battle:finishAction(action)
            end)
            return false
        end
        return original(battle, action)
    end)

    -- Урон Герсона (Deltarune Wiki, Hammer of Justice): ceil(78 * max(0, (HP - 30) / 250) + 12)
    -- от ТЕКУЩЕГО HP Сьюзи, затем её защита по обычным правилам, итог не меньше 5.
    -- Сверено со вторым видео: 148->116 (32), 66->50 (16), 52->41 (11) при защите 8.
    Utils.hook(Bullet, "getDamage", function(original, bullet)
        local susie = Game.battle and Game.battle.party[1]
        if not susie then return original(bullet) end
        return Mod.gersonDamage(susie.chara:getHealth())
    end)
    Utils.hook(PartyBattler, "calculateDamage", function(original, battler, amount)
        -- Kristal rounds up after multiplying DEFEND damage by 2/3.
        return math.max(battler.defending and 7 or 5, original(battler, amount))
    end)

    -- FIGHT по Герсону: всегда 24% TP (Wiki) и +4 звезды впечатления
    Utils.hook(EnemyBattler, "getAttackTension", function(original, enemy, points)
        if enemy.id == "gerson" or enemy.actor and enemy.actor.id == "gerson" then
            -- 4 звезды к поднятой руке в стойке на руке (запись 77539dab, 30.70-31.60 с)
            GersonStars.add(4, {spots = GersonStars.DODGE_SPOTS, delay = 0.1})
            return 24
        end
        return original(enemy, points)
    end)

    -- Считаем попадания. PRACTICE: умереть нельзя. HITLESS: первое попадание
    -- заканчивает попытку. ENDLESS / SINGLE: попытка кончается, когда HP на нуле.
    Utils.hook(Battle, "hurt", function(original, battle, ...)
        local result = original(battle, ...)
        local gerson = battle.enemies[1]
        if gerson and gerson.selected_wave == "arrows_intro" then gerson.tutorial_hit = true end
        local run = Mod.run
        if run then
            run.hits = run.hits + 1
            if run.mode == "practice" then
                for _, battler in ipairs(battle.party) do
                    battler.chara:setHealth(battler.chara:getStat("health"))
                end
            elseif run.mode == "hitless" then
                local gerson = battle.enemies[1]
                Mod:finishRun(string.format("HITLESS: HIT ON ATTACK %d", gerson and gerson.turn or 1))
            elseif run.mode == "endless" or run.mode == "single" then
                local alive = false
                for _, battler in ipairs(battle.party) do
                    if battler.chara:getHealth() > 0 then alive = true end
                    battler.chara:setHealth(math.max(1, battler.chara:getHealth()))
                end
                if not alive then
                    Mod:finishRun(run.mode == "endless"
                        and string.format("ENDLESS: ATTACKS CLEARED: %d", math.max(0, run.runs - 1))
                        or string.format("SINGLE: %s - CLEARS: %d", run.name, run.clears or 0))
                end
            end
        end
        return result
    end)
end

-- Сразу после загрузки показываем титульный экран
function Mod:postLoad()
    self:showMenu()
end

function Mod:showMenu()
    self.run, self.practice = nil, nil
    self.menu = TitleMenu()
    Game.stage:addChild(self.menu)
end

-- Начать бой в режиме mode ("normal", "hitless", "endless", "single", "practice").
-- index — номер атаки из Mod.ATTACKS для single/practice.
function Mod.gersonDamage(hp)
    return math.ceil(78 * math.max(0, (hp - 30) / 250) + 12)
end

function Mod:startFight(mode, index)
    self.last_result = nil
    if self.menu then
        self.menu:remove()
        self.menu = nil
    end
    local attack = index and Mod.ATTACKS[index]
    -- In the recording the first OKHeal costs 83 TP and restores 38 HP.
    local susie = Game:getPartyMember("susie")
    susie:setFlag("healing_used", 5)
    susie:setArmor(2, "gingerguard") -- 8 DF with the Chapter 4 loadout
    for i, item in ipairs(Kristal.getModOption("darkInventory").items) do
        Game.dark_inventory:setItem("items", i, item)
    end
    self.run = {
        mode = mode, hits = 0, runs = 0,
        wave = attack and attack.wave, turn = attack and attack.turn, name = attack and attack.name,
        bag = {},
    }
    -- В обычном бою HUD и счётчик не нужны
    if mode == "normal" then self.run = nil end
    -- Совместимость со старым кодом encounter: practice = текущий забег с повтором атаки
    self.practice = self.run
    for _, chara in ipairs(Game.party) do chara:setHealth(chara:getStat("health")) end
    Game:setTension(0)
    Mod.buster_count = 0
    Game:encounter("gerson", false)
end

-- Следующая атака для забега (encounter вызывает в начале каждого хода)
function Mod:nextAttack()
    local run = self.run
    if run.mode == "endless" then
        if #run.bag == 0 then
            for i = 1, #Mod.ATTACKS - 1 do run.bag[i] = i end -- финал не повторяем
            TableUtils.shuffle(run.bag)
        end
        local attack = Mod.ATTACKS[table.remove(run.bag)]
        run.wave, run.turn, run.name = attack.wave, attack.turn, attack.name
        run.difficulty = math.min(1.40, 1 + 0.05 * run.runs)
    end
    return run.wave, run.turn, run.difficulty or 1
end

-- Закончить забег и вернуться в меню (выполняется в postUpdate, не посреди кадра боя)
-- result = строка для меню или nil (выход без результата)
function Mod:finishRun(result)
    if self.finishing ~= nil then return end
    self.finishing = result or false
end

-- C в бою (кроме NORMAL) выходит в меню. Пока открыто меню, клавиши не доходят до пустого мира.
function Mod:onKeyPressed(key, is_repeat)
    if self.menu then return true end
    local parry = Game.battle and Game.battle.buster_parry
    if parry and (Input.is("confirm", key) or key == "return" or key == "kpenter" or Input.is("cancel", key)) then
        if not is_repeat then parry:press() end
        return true
    end
    if self.run and Game.battle and Input.is("menu", key) then
        self:finishRun(nil)
        return true
    end
end

function Mod:postUpdate()
    if self.finishing ~= nil and Game.battle then
        local result = self.finishing
        self.last_result = result ~= false and result or nil
        self.finishing = nil
        self.return_to_menu = true
        Game.battle:returnToWorld()
    end
    if self.return_to_menu and not Game.battle then
        self.return_to_menu = false
        self:showMenu()
    end

    -- Защита от «залипших» клавиш: если окно потеряло событие отпускания,
    -- LÖVE уже не видит клавишу зажатой, а Kristal ещё видит. Отпускаем её.
    for key, down in pairs(Input.key_down) do
        if down and type(key) == "string" and not key:find(":") then
            local ok, really_down = pcall(love.keyboard.isDown, key)
            if ok and not really_down then
                Input.onKeyReleased(key)
            end
        end
    end
end

-- Подсказка поверх боя во всех режимах, кроме NORMAL
function Mod:postDraw()
    local run = self.run
    if not (run and Game.battle) then return end
    love.graphics.setFont(Assets.getFont("main"))
    local text
    if run.mode == "endless" then
        text = string.format("ENDLESS  ATTACK %d: %s   HITS: %d   C: MENU", run.runs, run.name or "", run.hits)
    elseif run.mode == "hitless" then
        local gerson = Game.battle.enemies[1]
        text = string.format("HITLESS  ATTACK %d / %d   C: MENU", gerson and gerson.turn or 0, gerson and #gerson.wave_order or 14)
    else
        if run.mode == "single" then
            text = string.format("SINGLE: %s   CLEARS: %d   HITS: %d   C: MENU", run.name or "", run.clears or 0, run.hits)
        else
            text = string.format("PRACTICE: %s   HITS: %d   C: MENU", run.name or "", run.hits)
        end
    end
    Draw.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", 0, 0, SCREEN_WIDTH, 22)
    Draw.setColor(1, 1, 1, 1)
    love.graphics.print(text, 8, 3, 0, 0.5, 0.5)
end
