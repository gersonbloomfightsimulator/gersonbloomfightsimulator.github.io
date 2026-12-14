local CyanRelay, super = Class(ShieldWave)

function CyanRelay:init()
    super.init(self)
    self:octagonAt(0)
    local R, DR, D, DL, L, UL, U, UR = 0, 1, 2, 3, 4, 5, 6, 7
    -- Each slot is one contact. A missed shell cancels only its own returns.
    local function time(slot) return 1.25 + 0.31 * slot end
    local function shell(dir, first, second, third)
        self:cyan(0.79, {{time(first), dir}, {time(second), (dir + 6) % 8},
            {time(third), (dir + 4) % 8}})
    end
    local function arrows(slot, dirs)
        for i, dir in ipairs(dirs) do self:arrowF(time(slot + i - 1), dir, 0.70) end
    end
    shell(U, 0, 4, 8)
    arrows(1, {R, DR, D})
    arrows(5, {UR, R, UR})
    arrows(9, {UL})
    shell(R, 11, 16, 20)
    arrows(12, {R, UR, U, UR})
    arrows(17, {U, L, DL})
    for i, dir in ipairs({U, L, R, D}) do shell(dir, 21 + i, 26 + i, 30 + i) end
    arrows(26, {UL})
    for i, dir in ipairs({UR, UL, DR}) do shell(dir, 35 + i, 39 + i, 43 + i) end
    arrows(39, {U})
    arrows(43, {R})
    self.time = self.lead + time(46) + 0.85
end

return CyanRelay
