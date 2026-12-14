-- Основа атак с зелёной душой. Наследник в init() описывает узор:
--   self:arrow(t, dir, yellow, speed)  стрелка, которая долетит до души в момент t
--   self:shell(t, dir, sweep, speed)   крутящийся панцирь, долетит в момент t
--   self:stream(from, to, opts)        случайный поток стрелок/панцирей
--   self:octagonAt(t)                  с момента t рамка восьмиугольная (8 направлений)
--   self.timer_time = N                молот-таймер: через N секунд удар, душа становится
--                                      красной, дальше вызывается self:afterSlam()
-- dir: 0..7, по часовой от «справа» (0 справа, 2 снизу, 4 слева, 6 сверху, нечётные = диагонали).
-- Время задаётся моментом прилёта, поэтому узор всегда проходим при честных интервалах.
local ShieldWave, super = Class(Wave)

local ARROW_START, SHELL_START = 230, 240
local ARROW_HIT_DIST, SHELL_HIT_DIST = 41, 38

local function dirAngle(dir) return (dir % 8) * math.pi / 4 end

-- Молот-таймер: спускается сверху к арене и мигает красным/белым
local HammerTimer, timer_super = Class(Sprite)

-- Движение снято с первого видео (ход 4, 48.9-55.4 с; ход 10, 159.0-159.4 с), время от удара:
--  сверху: появляется за краем экрана, спускается ~1 px/кадр, низ зависает в 17 px над рамкой,
--          за 0.40 с до удара за 0.14 с поднимается на 30 px (замах), за 0.03 с падает на рамку;
--  сбоку:  влетает от края экрана на высоте сердца за 0.35 с.
-- spec = {from = "top"|"left"|"right", appear = секунды до удара, hang = когда повиснет}
function HammerTimer:init(spec, slam_in, pace)
    timer_super.init(self, "bullets/gerson/timer", 0, 0)
    self:setOrigin(0.5, 0.5)
    self:setScale(2)
    self:play(1 / 10, true)
    self.spec, self.slam_in, self.t, self.pace = spec, slam_in, 0, pace
    self.rotation = (spec.from == "top") and math.pi / 2 or (spec.from == "left" and 0 or math.pi)
    self.pulse = 0
    self.layer = BATTLE_LAYERS["above_bullets"]
    self:place()
end

function HammerTimer:place()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local left = self.slam_in - self.t           -- секунд до удара
    local half = self.width                      -- половина длины при масштабе 2 (спрайт повёрнут)
    if self.spec.from == "top" then
        local hang_y = arena:getTop() - 17 - half
        local t_hang = self.spec.hang or (self.slam_in - 1.45)
        if self.t < t_hang then
            local p = self.t / t_hang
            self.y = (-half) + (hang_y + half) * p
        elseif left > 0.40 then
            self.y = hang_y
        elseif left > 0.26 then
            self.y = hang_y - 30 * (0.40 - left) / 0.14
        elseif left > 0.03 then
            self.y = hang_y - 30
        else
            self.y = hang_y - 30 + (47 + half) * (1 - left / 0.03)
        end
        self.x = cx
    else
        local dir = self.spec.from == "left" and 1 or -1
        local x0 = dir == 1 and -half or (SCREEN_WIDTH + half)
        local x1 = cx - dir * half
        local p = MathUtils.clamp(1 - left / 0.35, 0, 1)
        self.x = x0 + (x1 - x0) * p
        self.y = cy
    end
end

function HammerTimer:update()
    self.t = math.min(self.slam_in, self.t + DT * self.pace)
    self:place()
    local p = math.min(1, self.t / self.slam_in)
    self.pulse = (self.pulse + DT * (2 + 3 * p)) % 1
    local light = 0.5 - 0.5 * math.cos(self.pulse * 2 * math.pi)
    self:setColor(1, 0.25 + 0.75 * light, 0.30 + 0.70 * light)
    timer_super.update(self)
end

-- Зелёная волна из шевронов «<<<<<», которая в начале боя делает душу зелёной.
-- Второе видео, 124.2-124.7 с: вылетает от Герсона и за ~0.5 с проходит через арену влево.
local Chevrons, chev_super = Class(Object)

function Chevrons:init(x, y, speed)
    chev_super.init(self, x, y)
    self.speed = speed
    self.layer = BATTLE_LAYERS["above_bullets"]
end

function Chevrons:update()
    self.x = self.x - self.speed * DTMULT
    local soul = Game.battle.soul
    if soul and soul.awaken and self.x <= soul.x then soul:awaken() end
    if self.x < -140 then self:remove() end
    chev_super.update(self)
end

function Chevrons:draw()
    -- 5 шевронов: передний ярко-зелёный, задние темнее
    local h, w, step = 70, 40, 20 -- высотой с рамку, как в 124.3 с
    for i = 4, 0, -1 do
        local k = 1 - i * 0.18
        Draw.setColor(0.1 * k, 1 * k, 0.1 * k, 1)
        local x = i * step
        love.graphics.polygon("fill", x, 0, x + w, -h, x + w + 16, -h, x + 16, 0, x + w + 16, h, x + w, h)
    end
    Draw.setColor(1, 1, 1, 1)
    chev_super.draw(self)
end

function ShieldWave:init()
    super.init(self)
    self.green_soul = true -- encounter создаст GreenSoul (см. encounters/gerson.lua)
    self:setArenaSize(142, 142)
    self.time = 8
    self.events = {}
    self.octagon_from = nil
    self.timer_time = nil
    -- Сдвиг событий от начала атаки. Переснятые с видео атаки считают время от появления рамки (0).
    self.lead = 0.6
end

-- Красная только стрелка, которая ударит следующей (см. bullets/gerson/incoming.lua)
function ShieldWave:update()
    super.update(self)
    local best
    for _, b in ipairs(self.bullets) do
        if b.is_arrow and b.parent and (not best or b.time_left < best.time_left) then best = b end
    end
    for _, b in ipairs(self.bullets) do
        if b.is_arrow then b:setNext(b == best) end
    end
end

function ShieldWave:getDifficulty()
    local attacker = self:getAttackers()[1]
    return attacker and attacker.difficulty or 1
end

-- Старая форма (для ещё не переснятых атак): скорость в px/кадр, жёлтый флаг больше не нужен
function ShieldWave:arrow(t, dir, yellow, speed)
    table.insert(self.events, {t = t, kind = "arrow", dir = dir, speed = speed or 5})
end

-- Как в оригинале: стрелка приходит в момент t, летит flight секунд от края экрана
function ShieldWave:arrowF(t, dir, flight)
    table.insert(self.events, {t = t, kind = "arrow", dir = dir, flight = flight})
end

-- Отскакивающий панцирь (ходы 8-10): первый удар в t, второй через back секунд, вершина дуги apex
function ShieldWave:shellB(t, dir, flight, back, apex)
    table.insert(self.events, {t = t, kind = "shellB", dir = dir, flight = flight, back = back, apex = apex})
end

-- Расстояние от души до края экрана по оси (с видео: по горизонтали 240 px видео = 320
-- игровых, по вертикали 180 = 240, по диагонали ~300)
function ShieldWave:spawnDistance(dir)
    if dir % 2 == 1 then return 300 end
    return (dir % 4 == 0) and 320 or 240
end

-- Панцирь с поворотом на 90° против часовой после каждого блока (атака 15).
-- hits: { {t, dir}, ... } — все удары по порядку (время от начала атаки, сторона).
function ShieldWave:cyan(flight, hits, options)
    table.insert(self.events, {t = hits[1][1], kind = "cyan", dir = hits[1][2], flight = flight, hits = hits, options = options})
end

function ShieldWave:shell(t, dir, sweep, speed)
    table.insert(self.events, {t = t, kind = "shell", dir = dir, sweep = sweep or 0, speed = speed or 3.2})
end

-- Несколько стрелок подряд с одной стороны («поезд»)
function ShieldWave:train(t, dir, count, gap, yellow, speed)
    for i = 0, count - 1 do self:arrow(t + i * gap, dir, yellow, speed) end
    return t + (count - 1) * gap
end

function ShieldWave:octagonAt(t)
    self.octagon_from = t
end

-- Случайный поток. opts:
--   gap       базовый интервал между прилётами
--   dirs      разрешённые направления (по умолчанию 4 стороны)
--   yellow    доля жёлтых стрелок
--   shells    доля панцирей
--   trains    доля «поездов» из 3 стрелок
--   speed     скорость стрелок
function ShieldWave:stream(from, to, opts)
    opts = opts or {}
    local dirs = opts.dirs or {0, 2, 4, 6}
    local t, last = from, nil
    while t <= to do
        local dir
        repeat dir = TableUtils.pick(dirs) until dir ~= last or #dirs == 1 or love.math.random() < 0.25
        local r = love.math.random()
        if r < (opts.shells or 0) then
            self:shell(t, dir, (love.math.random() < 0.5 and -1 or 1) * MathUtils.random(0.8, 1.8))
            t = t + (opts.gap or 0.45) * 1.2
        elseif r < (opts.shells or 0) + (opts.trains or 0) then
            t = self:train(t, dir, 3, 0.16, love.math.random() < (opts.yellow or 0), opts.speed)
            t = t + (opts.gap or 0.45) * 1.3
        else
            self:arrow(t, dir, love.math.random() < (opts.yellow or 0), opts.speed)
            -- Разворот на 180° требует чуть больше времени
            local opposite = last and (math.abs(dir - last) == 4)
            t = t + (opts.gap or 0.45) * (opposite and 1.25 or 1)
        end
        last = dir
    end
end

function ShieldWave:fire(event)
    if not Game.battle.soul or self.slammed then return end
    local angle = dirAngle(event.dir)
    if event.kind == "arrow" then
        self:spawnBullet("gerson/incoming", angle, event.flight_left, event.start)
    elseif event.kind == "cyan" then
        local diff = self:getDifficulty()
        local rest = {}
        for i = 2, #event.hits do
            table.insert(rest, {(event.hits[i][1] - event.hits[i - 1][1]) / diff, dirAngle(event.hits[i][2])})
        end
        self:spawnBullet("gerson/cyanshell", angle, event.flight_left, event.start, rest, event.options, event.entry_speed)
    elseif event.kind == "shellB" then
        self:spawnBullet("gerson/greenshell", angle, nil, 0,
            {flight = event.flight_left, start = event.start, back = event.back / self:getDifficulty(), apex = event.apex, entry_speed = event.entry_speed})
    else
        self:spawnBullet("gerson/greenshell", angle, event.speed, event.sweep)
    end
end

-- Первая зелёная атака обычного боя (второе видео, 123.4-124.7 с): сердце ещё красное,
-- Герсон белеет и подпрыгивает, взмахивает молотом (белый полумесяц), от него
-- через арену проходит зелёная волна, и душа становится зелёной. В бою без урона
-- (первое видео) этого вступления уже нет, поэтому только для NORMAL и только один раз.
function ShieldWave:needsIntro()
    -- Обычный бой: Mod.run == nil. Флаг живёт в encounter, то есть один раз за бой.
    local enc = Game.battle and Game.battle.encounter
    return not Mod.run and enc and not enc.green_intro_done
end

function ShieldWave:playIntro(soul, on_done)
    Game.battle.encounter.green_intro_done = true
    soul:setDormant(true)
    local gerson = self:getAttackers()[1]
    if not gerson then soul:setDormant(false); on_done(); return end
    local gx, gy = gerson.x, gerson.y
    self.timer:script(function(wait)
        wait(0.25)
        local white = gerson:addFX(ColorMaskFX({1, 1, 1}, 1))
        Assets.playSound("jump", 0.6)
        gerson:setAnimation("jump")
        local elapsed = 0
        self.timer:during(0.38, function()
            elapsed = math.min(0.38, elapsed + DT)
            local t = elapsed / 0.38
            gerson:setPosition(gx - 18 * t, gy - 28 * 4 * t * (1 - t))
        end)
        wait(0.40)
        gerson:setPosition(gx - 18, gy)
        gerson:removeFX(white)
        gerson:setAnimation("swing")
        Assets.playSound("swing", 0.8)
        local cres = Sprite("bullets/gerson/crescent", gx - 30, gy - 40)
        cres:setOrigin(0.5, 0.5)
        cres:setScale(2)
        cres.layer = BATTLE_LAYERS["above_bullets"]
        self:spawnObject(cres)
        cres:fadeOutAndRemove(0.3)
        wait(0.1)
        local _, cy = Game.battle.arena:getCenter()
        self:spawnObject(Chevrons(gx - 40, cy, 16))
        wait(0.42)
        self.timer:tween(0.22, gerson, {x = gx}, "out-sine")
        wait(0.24)
        gerson:setAnimation("idle")
        on_done()
    end)
end

function ShieldWave:onStart()
    local diff = self:getDifficulty()
    -- Scale the complete green phase together, keeping the red dodge window intact.
    self.lead = self.lead / diff
    if self.time > 0 then
        local green = self.timer_time or self.time
        self.time = self.time - green + green / diff
    end
    local soul = Game.battle.soul
    if soul and soul.setOctagon then soul:setOctagon(self.octagon_from == 0) end

    GersonFX.spinArena(self, -math.pi / 2, 0, 0.3)

    if soul and soul.setDormant and self:needsIntro() then
        local duration = self.time
        self.time = -1
        self:playIntro(soul, function()
            self:afterIntro(function()
                self:scheduleEvents(diff)
                if duration >= 0 then self.timer:after(duration, function() self:setFinished() end) end
            end)
        end)
    else
        self:scheduleEvents(diff)
    end
end

function ShieldWave:afterIntro(resume)
    resume()
end

function ShieldWave:scheduleEvents(diff)
    -- Rotate a whole phrase together so chained blocks keep their rhythm.
    local rotation = self.fixed_directions and 0 or 2 * love.math.random(0, 3)
    for _, event in ipairs(self.events) do
        event.dir = (event.dir + rotation) % 8
        for _, hit in ipairs(event.hits or {}) do
            hit[2] = (hit[2] + rotation) % 8
        end
        local speed = (event.speed or 0) * diff
        event.speed = speed
        local travel
        local arrive = self.lead + event.t / diff
        if event.kind == "arrow" or event.kind == "shellB" or event.kind == "cyan" then
            local full = self:spawnDistance(event.dir)
            local hit = event.kind == "arrow" and 50 or 45
            travel = event.flight and (event.flight / diff) or ((full - hit) / (speed * 30))
            -- Если стрелка должна вылететь раньше начала атаки, она стартует ближе
            event.entry_speed = (full - hit) / travel
            local spawn_at = arrive - travel
            if spawn_at < 0 then
                event.start = hit + (full - hit) * (arrive / travel)
                event.flight_left = arrive
                spawn_at = 0
            else
                event.start = full
                event.flight_left = travel
            end
            self.timer:after(spawn_at, function() self:fire(event) end)
        else
            travel = (SHELL_START - SHELL_HIT_DIST) / (speed * 30)
            self.timer:after(math.max(0, arrive - travel), function() self:fire(event) end)
        end
    end

    if self.octagon_from and self.octagon_from > 0 then
        self.timer:after(self.lead + self.octagon_from / diff, function()
            local s = Game.battle.soul
            if s and s.setOctagon then
                s:setOctagon(true)
                Assets.playSound("bell", 0.5)
            end
        end)
    end

    if self.timer_time then
        local arena = Game.battle.arena
        local cx = arena:getCenter()
        local spec = self.timer_spec or {from = "top"}
        local slam_at = self.lead + self.timer_time / diff
        local appear = math.max(0, slam_at - (spec.appear or (self.timer_time - 0.6)) / diff)
        local gerson = self:getAttackers()[1]
        if gerson and spec.from == "top" and not self.keep_gerson then
            self.timer:after(math.max(0, self.lead + 1.17 / diff), function()
                gerson:playLaugh()
            end)
        end
        self.timer:after(appear, function()
            self.hammer_timer = HammerTimer(spec, (slam_at - appear) * diff, diff)
            self:spawnObject(self.hammer_timer)
        end)
        self.timer:after(slam_at, function() self:slam() end)
        if self.hide_at then
            self.timer:after(self.time - 0.32, function() self:reappear() end)
            self.timer:after(self.lead + self.hide_at / diff, function()
                if not self.gerson_hidden then
                    Assets.playSound("jump", 0.5)
                    GersonFX.hideGerson(self, self:getAttackers()[1])
                    self.gerson_hidden = true
                end
            end)
        end
    end
end

-- Удар молота-таймера: вспышка, кольцо, белый Герсон падает в арену, душа становится красной
function ShieldWave:slam()
    self.slammed = true
    local soul = Game.battle.soul
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()

    for _, bullet in ipairs(Game.stage:getObjects(Bullet)) do
        if bullet.is_green then bullet:remove() end
    end
    if self.hammer_timer then self.hammer_timer:remove() end

    Assets.playSound("impact", 1)
    Game.battle:shakeCamera(6)
    self:spawnObject(GersonFX.Ring(soul and soul.x or cx, soul and soul.y or cy, 100, 0.33, nil, 12))

    if soul then
        local red = RedSoul(soul.x, soul.y)
        Game.battle:swapSoul(red)
        local side = self.timer_spec and self.timer_spec.from
        if side == "left" or side == "right" then
            local distance = side == "left" and 46 or -46
            local previous = 0
            self.timer:during(0.16, function(remaining)
                local offset = distance * (1 - (remaining / 0.16) ^ 2)
                red:move(offset - previous, 0)
                previous = offset
            end)
        end
    end

    if not self.keep_gerson and not self.gerson_hidden then
        GersonFX.hideGerson(self, self:getAttackers()[1])
        self.gerson_hidden = true
    end
    self:afterSlam()
end

-- Наследник переопределяет, чтобы продолжить атаку красной душой
function ShieldWave:afterSlam() end

-- Coordinates are the center of the marked strip. The warning figure
-- stands just outside the arena; its strike ends inside that same strip.
function ShieldWave:warnStrike(x, y, angle, width, warn, entry, finish)
    local arena = Game.battle.arena
    local dx, dy = math.cos(angle), math.sin(angle)
    local start_x, start_y = x - dx * entry, y - dy * entry
    local pose = GersonFX.Double("bullets/gerson/clone_fall", start_x, start_y, 1 / 15)
    pose:setOrigin(0.5, 0.5)
    pose.rotation = angle - math.pi / 2
    self:spawnObject(pose)
    self:spawnObjectTo(Game.battle.mask, GersonFX.Warn(x, y, arena.width + arena.height, width, angle, warn))
    self.timer:after(warn * 0.35, function() pose:setWhite(true) end)
    self.timer:after(warn, function() pose:setWhite(false) end)
    self.timer:after(warn + 0.06, function()
        pose:remove()
        Assets.playSound("rudebuster_swing", 0.7)
        self:spawnBullet("gerson/dash", start_x, start_y, x + dx * finish, y + dy * finish, angle, width)
    end)
end

function ShieldWave:column(x0, x1, warn)
    local arena = Game.battle.arena
    local _, cy = arena:getCenter()
    self:warnStrike((x0 + x1) / 2, cy, math.pi / 2, x1 - x0, warn or 0.25, arena.height / 2 + 76, 6)
end

function ShieldWave:reappear()
    local gerson = self:getAttackers()[1]
    if self.gerson_hidden and gerson then
        gerson:setAnimation("spin")
        self.timer:tween(0.22, gerson, {alpha = 1}, "out-quad")
    end
end

function ShieldWave:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return ShieldWave
