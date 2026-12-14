local ShellsTimer, super = Class(ShieldWave)

function ShellsTimer:init()
    super.init(self)
    self.lead = -0.51 -- рамка в Kristal появляется раньше старта волны
    self.time = -1
    self:octagonAt(0)
    self:shellB(1.30, 6, 0.55, 1.25, 215) -- U, второй удар через 1.25 с, вершина 215
    self:shellB(1.77, 4, 0.75, 1.26, 208) -- L, второй удар через 1.26 с, вершина 208
    self:shellB(2.23, 2, 0.55, 1.24, 207) -- D, второй удар через 1.24 с, вершина 207
    self.timer_time = 3.75
    self.keep_gerson = true -- The doubles dive while Gerson watches from the right.
    self.timer_spec = {from = "right", appear = 0.35}
end

-- Warning times from the arena opening, and the edges of each marked column
-- as recorded in one run. In the original every column is aimed at the soul,
-- so only the time and the width are kept; the strip is centred near the soul.
local COLUMNS = {
    {4.27, 276, 355}, {4.80, 247, 325}, {5.33, 329, 392}, {5.90, 284, 363},
    {6.47, 329, 392}, {6.97, 284, 363}, {7.53, 329, 392},
}

function ShellsTimer:afterSlam()
    local arena = Game.battle.arena
    local cx, cy = arena:getCenter()
    local extra_pause = 0.04
    for i, column in ipairs(COLUMNS) do
        local at, left, right = unpack(column)
        self.timer:after(at - self.timer_time + (i - 1) * extra_pause, function()
            local half = (right - left) / 2
            local soul = Game.battle.soul
            local x = (soul and soul.x or cx) + MathUtils.random(-half / 2, half / 2)
            x = MathUtils.clamp(x, arena:getLeft() + half, arena:getRight() - half)
            self:column(x - half, x + half, 0.28)
        end)
    end

    -- The two overhead decoys precede the sweep across the lower half.
    local reach = arena.width * 0.31
    local feint = 8.13 - self.timer_time + (#COLUMNS - 1) * extra_pause
    self.timer:after(feint - 0.34, function()
        GersonFX.hideGerson(self, self:getAttackers()[1])
        self.gerson_hidden = true
    end)
    self.timer:after(feint, function()
        for _, side in ipairs({-1, 1}) do
            local double = GersonFX.Double("bullets/gerson/clone_fall",
                cx + side * reach, arena:getTop() - 4, 1 / 15)
            self:spawnObject(double)
            self.timer:after(0.28, function() double:setWhite(true) end)
            self.timer:after(0.42, function() double:fadeOutAndRemove(0.10) end)
        end
    end)
    self.timer:after(feint + 0.54, function()
        -- The closing sweep is aimed at the soul's height too.
        local half = arena.height / 4
        local soul = Game.battle.soul
        local y = MathUtils.clamp(soul and soul.y or cy, arena:getTop() + half, arena:getBottom() - half)
        self:warnStrike(cx, y, math.pi, arena.height / 2,
            0.30, arena.width / 2 + 24, arena.width / 2)
    end)
    self.timer:after(feint + 1.33, function() self:reappear() end)
    self.timer:after(feint + 1.65, function() self:setFinished() end)
end

return ShellsTimer
