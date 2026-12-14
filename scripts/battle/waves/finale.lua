local Finale, super = Class(ShieldWave)

-- Frames after the bell, from the first warning at the upper right to the last overhead cut.
local WARN_FRAMES = {18, 34, 49, 62, 77, 89, 99, 109, 118, 126, 135, 142, 148, 155, 163, 168, 175, 181}
local LANE_OFFSETS = {8, 7, 6, 4, 3, 3, 5, 6}

function Finale:init()
    super.init(self)
    self.time = -1
    self.fixed_directions = true
    self.lead = -0.45
    self:octagonAt(0)
    local R, D, DL, L, UL, U, UR = 0, 2, 3, 4, 5, 6, 7
    -- Times from the appearance of the arena. The overlapping returns belong to the
    -- original five shells, so missing a block also removes that shell's later returns.
    self:cyan(0.82, {{1.37, U}, {4.08, L}, {6.80, D}}, {apex = 226})
    self:cyan(1.25, {{1.90, L}, {5.23, D}}, {apex = 248})
    self:cyan(0.98, {{2.47, UR}, {4.36, UL}, {6.30, DL}}, {apex = 169})
    self:cyan(0.89, {{2.77, R}, {3.87, U}, {4.97, L}, {6.00, D}, {7.07, R}}, {apex = 165})
    self:cyan(0.73, {{6.53, U}, {7.63, L}}, {apex = 168})
    self.timer_time = 8.17
    self.keep_gerson = true
    self.timer_spec = {from = "left", appear = 0.35}
end

function Finale:warnCut(index, pace)
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local side = (index - 1) % 8
    local angle = (3 - side) * math.pi / 4
    local dx, dy = math.cos(angle), math.sin(angle)
    local x, y = cx - dy * LANE_OFFSETS[side + 1], cy + dx * LANE_OFFSETS[side + 1]
    local sx, sy = x - dx * 166, y - dy * 166
    local pose = GersonFX.Double("bullets/gerson/clone_fall", sx, sy)
    pose:setOrigin(0.5, 0.5)
    pose.rotation = angle - math.pi / 2
    self:spawnObject(pose)

    local warning = 14 / (30 * pace)
    local strip = GersonFX.Warn(x, y, arena.width + arena.height, 58, angle, warning, true)
    self:spawnObjectTo(Game.battle.mask, strip)
    self.timer:after(4 / (30 * pace), function() pose:setWhite(true) end)
    self.timer:after(9 / (30 * pace), function() pose:setWhite(false) end)
    self.timer:after(warning, function()
        pose:remove()
        Assets.playSound("rudebuster_swing", 0.7)
        self:spawnBullet("gerson/dash", sx, sy, x, y, angle, 58, 0.10 / pace)
    end)
end

function Finale:ring()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local gerson = self:getAttackers()[1]
    GersonFX.hideGerson(self, gerson)
    self.gerson_hidden = true

    local doubles = {}
    for i = 0, 7 do
        local angle = -i * math.pi / 4
        self.timer:after((5 + 2 * i) / 30, function()
            local d = GersonFX.Double("bullets/gerson/clone_fall", cx + math.cos(angle) * 169, cy + math.sin(angle) * 169)
            d:setOrigin(0.5, 0.5)
            d.rotation = angle + math.pi / 2
            self:spawnObject(d)
            table.insert(doubles, d)
        end)
    end

    self.timer:after(37 / 30, function()
        local flash = Rectangle(cx - arena.width / 2, cy - arena.height / 2, arena.width, arena.height)
        flash.alpha = 0
        self:spawnObjectTo(Game.battle.mask, flash)
        self.timer:tween(6 / 30, flash, {alpha = 1}, "in-quad", function()
            self.timer:tween(6 / 30, flash, {alpha = 0}, "out-quad")
        end)
        for _, d in ipairs(doubles) do
            local white = d:addFX(ColorMaskFX({1, 1, 1}, 0))
            self.timer:tween(6 / 30, white, {amount = 1})
        end
    end)
    for i = 1, 8 do
        -- The rightmost double lingers for two frames as the others dissolve.
        self.timer:after((i == 1 and 45 or 43) / 30, function()
            local d = doubles[i]
            d:removeFX(ColorMaskFX)
            d:setSprite("enemies/gerson/spin")
            d:play(1 / 60, false, function() d:remove() end)
        end)
    end
    self.timer:after(43 / 30, function() Assets.playSound("scytheburst", 0.7) end)
    if gerson then
        self.timer:after(53 / 30, function()
            gerson:setAnimation("spin")
            gerson.alpha = 1
        end)
        self.timer:after(58 / 30, function() gerson:setAnimation("idle") end)
    end
    -- Kristal shrinks and rotates the arena when the wave ends.
    self.timer:after(124 / 30, function() self:setFinished() end)
end

function Finale:afterSlam()
    local pace = self:getDifficulty()
    for i, frame in ipairs(WARN_FRAMES) do
        self.timer:after(frame / (30 * pace), function() self:warnCut(i, pace) end)
    end
    self.timer:after(211 / (30 * pace), function() self:ring() end)
end

return Finale
