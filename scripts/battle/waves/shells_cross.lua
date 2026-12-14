-- Full run, 6:43.7–6:57.7. Times are contacts relative to the arena opening.
local ShellsCross, super = Class(ShieldWave)

function ShellsCross:init()
    super.init(self)
    self.lead, self.time = -0.46, 14.0
    self:octagonAt(0)
    self.fixed_directions = true
    local R, DR, D, DL, L, UL, U, UR = 0, 1, 2, 3, 4, 5, 6, 7
    self:shellB(1.70, L, 0.80, 1.15, 207)
    self:arrowF(2.00, D, 0.62)
    self:arrowF(2.28, DR, 0.62)
    self:shellB(2.57, R, 0.80, 1.13, 207)
    self:arrowF(3.13, U, 0.62)
    self:arrowF(3.42, D, 0.62)
    self:arrowF(3.99, D, 0.62)
    self:arrowF(4.28, U, 0.62)
    self:cyan(0.64, {{4.60, R}, {5.67, U}, {6.53, L}})
    self:cyan(0.64, {{5.10, UR}, {6.07, UL}, {7.04, DL}})
    self:cyan(0.64, {{5.37, U}, {6.30, L}, {7.60, D}})
    self:arrowF(8.17, UL, 0.64)
    self:cyan(0.64, {{8.80, DR}, {9.90, UR}, {10.93, UL}})
    self:cyan(0.64, {{9.25, R}, {10.25, U}, {11.30, L}})
    self:cyan(0.64, {{9.60, UR}, {10.61, UL}, {11.80, DL}})
    for i = 0, 3 do self:arrowF(12.10 + 0.15 * i, U, 0.43) end
    self.timer_time = 12.93
    self.keep_gerson = true
    self.timer_spec = {from = "top", appear = 0.30, hang = 0.19}
end

return ShellsCross
