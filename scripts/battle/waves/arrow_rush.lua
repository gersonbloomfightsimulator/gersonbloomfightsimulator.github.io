local ArrowRush, super = Class(ShieldWave)

function ArrowRush:init()
    super.init(self)
    self:octagonAt(0)
    local t = 1.65
    for i = 0, 31 do
        local p = i / 31
        self:arrowF(t, love.math.random(0, 7), 1.55 - 0.95 * p)
        t = t + 0.53 - 0.26 * p
    end
    self.time = self.lead + t + 0.55
end

return ArrowRush
