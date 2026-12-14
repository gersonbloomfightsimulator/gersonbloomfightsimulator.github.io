local ArrowRings, super = Class(ShieldWave)

function ArrowRings:init()
    super.init(self)
    self:octagonAt(0)
    self.fixed_directions = true
    local t = 1.35
    local function ring(start, step, count, gap)
        for i = 0, count - 1 do
            self:arrowF(t, (start + step * i) % 8, 0.86)
            t = t + gap
        end
        t = t + 0.32
    end
    ring(0,  1,  5, 0.33)
    ring(2, -1,  5, 0.33)
    ring(0,  1, 11, 0.28)
    ring(2, -1, 30, 0.24)
    self.time = self.lead + t + 0.32
end

return ArrowRings
