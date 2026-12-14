-- A multihit shell returns along a quarter turn to the next marked side.
local CyanShell, super = Class(ShieldShell)

function CyanShell:init(angle, flight, start, hits, options, entry_speed)
    super.init(self, angle, start, entry_speed or (start - 45) / flight)
    self.hits = hits or {}
    self.apex = options and options.apex or 169
    self.next_hit = 1
    self:setShellRank(#self.hits + 1)
end

-- Only the green enamel changes color. The shell's metal rim, underside and
-- outlines keep their native colors throughout the spin.
local RANK_COLORS = {
    [3] = {0, 0.94, 0.82}, [4] = {0.76, 0.19, 0.91}, [5] = {0.98, 0.06, 0.14},
}

function CyanShell:setShellRank(rank)
    self.tint = RANK_COLORS[rank]
    if rank == 1 then self:setSprite("bullets/gerson/shell_yellow", 1 / 30, true) end
end

function CyanShell:draw()
    if not self.tint then return super.draw(self) end
    Draw.pushShader("gerson_shell_rank", {enamel = self.tint})
    super.draw(self)
    Draw.popShader()
end

function CyanShell:onShieldBlock()
    local next_hit = self.hits[self.next_hit]
    if not next_hit then self:remove() return end
    self:setShellRank(#self.hits - self.next_hit + 1)
    self.next_hit = self.next_hit + 1
    self:rebound(next_hit[1], next_hit[2], self.apex, false)
end

return CyanShell
