-- Two sizes of spinning hammers fan out over the diamond before the overhead throw.
local HammerFountain, super = Class(Wave)
local GRAVITY = 0.48

-- Coordinates are fractions of the diamond's radius. Each row marks where
-- the hammers cross on the way down, starting with the main throw.
local FANS = {
    {height = 0.00, lanes = {-0.93, -0.43, 0.09, 0.88}},
    {height = 0.26, lanes = {0.68, 0.16, -0.64}},
    {height = -0.10, lanes = {-0.76, -0.23, 0.55, 0.90}},
    {height = 0.00, lanes = {0.94, 0.41, -0.10, -0.87}},
    {height = -0.25, lanes = {-0.69, -0.15, 0.65}},
    {height = 0.12, lanes = {0.85, 0.30, -0.48, -0.86}},
}
-- Landing points relative to the idle position. Gerson throws even in mid-air.
local HOPS = {
    {t = 0.65, time = 0.58, x = -76, y = 0, height = 34},
    {t = 2.55, time = 0.92, x = -18, y = 12, height = 84},
    {t = 3.69, time = 0.96, x = -110, y = -3, height = 94},
    {t = 4.84, time = 0.98, x = -25, y = 0, height = 102},
    {t = 6.02, time = 0.78, x = -112, y = 4, height = 55},
    {t = 10.23, time = 0.93, x = -62, y = 0, height = 96},
}

function HammerFountain:init()
    super.init(self)
    self.time = -1
    -- Оригинал: тот же квадрат 142, повёрнутый ромбом, центр (238, 188) (первое видео 88 с)
    self:setArenaSize(142, 142)
    self:setArenaPosition(238, 188)
end

function HammerFountain:releaseVolley(gerson, beat, large)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local radius = arena.width / math.sqrt(2)
    local fan = FANS[beat % #FANS + 1]
    local target_y = cy + radius * fan.height
    local apex = 27 + 12 * math.sin(beat * 0.72)
    local count = large and 3 or #fan.lanes
    Assets.playSound("heavyswing", 0.24)
    for i = 1, count do
        local lane = fan.lanes[i] * self.mirror
        local target_x = cx + radius * lane + MathUtils.random(-3, 3)
        self.timer:after((i - 1) / 12, function()
            -- Sample the hand on each release, including during a jump.
            local x, y = gerson.sprite:getRelativePos(22, 12, Game.battle)
            local peak = math.min(y - 18, apex + 10 * lane)
            local vy = -math.sqrt(2 * GRAVITY * (y - peak))
            local flight = (-vy + math.sqrt(vy * vy + 2 * GRAVITY * (target_y - y))) / GRAVITY
            local vx = (target_x - x) / flight
            self:spawnBullet("gerson/minihammer", x, y, vx, vy, GRAVITY, large and 2.0 or 1.56)
        end)
    end
end

function HammerFountain:hop(gerson, hop)
    local from_x, from_y = gerson.x, gerson.y
    local x = self.gerson_home[1] + hop.x
    local y = self.gerson_home[2] + hop.y
    self.timer:during(hop.time, function(remaining)
        local p = 1 - remaining / hop.time
        gerson.x = from_x + (x - from_x) * p
        gerson.y = from_y + (y - from_y) * p - 4 * hop.height * p * (1 - p)
    end, function() gerson:setPosition(x, y) end)
end

function HammerFountain:onStart()
    local gerson = self:getAttackers()[1]
    GersonFX.spinArena(self, 0, math.pi / 4, 0.45)
    if not gerson then self:setFinished() return end

    self.gerson_home = {gerson.x, gerson.y}
    gerson:setAnimation("hammer_up")
    self.timer:after(0.30, function() gerson:setAnimation("spin") end)
    self.timer:after(0.65, function() gerson:setAnimation("jump") end)
    self.mirror = love.math.random(2) == 1 and 1 or -1
    self.timer:after(1.23, function() gerson:setAnimation("juggle") end)
    for _, hop in ipairs(HOPS) do
        self.timer:after(hop.t, function() self:hop(gerson, hop) end)
    end
    local at, beat = 1.43, 0
    while at < 9.72 do
        local current = beat
        local large = at >= 7.9
        self.timer:after(at, function()
            self:releaseVolley(gerson, current, large)
        end)
        at = at + (large and 0.56 or 0.46) + MathUtils.random(-0.03, 0.03)
        if beat % 4 == 3 then at = at + 0.18 end
        beat = beat + 1
    end
    for _, t in ipairs({6.95, 8.50, 10.12}) do
        self.timer:after(t, function() gerson:flash(nil, 0, 0, nil, {0.32, 1, 0.25}) end)
    end
    self.timer:after(10.18, function() gerson:setAnimation("throw") end)
    self.timer:after(10.47, function()
        local x, y = gerson.sprite:getRelativePos(22, 12, Game.battle)
        local cx, cy = Game.battle.arena:getCenter()
        self:spawnBullet("gerson/finalhammer", x, y, cx, cy)
        Assets.playSound("heavyswing", 0.9, 0.75)
    end)
    self.timer:after(11.16, function() gerson:setAnimation("buster_twirl") end)
    self.timer:after(12.35, function()
        gerson:setAnimation("spin")
        self.timer:tween(0.35, gerson, {x = self.gerson_home[1], y = self.gerson_home[2]}, "out-quad")
    end)
    self.timer:after(13.65, function() self:setFinished() end)
end

function HammerFountain:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return HammerFountain
