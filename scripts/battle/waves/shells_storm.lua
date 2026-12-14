-- Атака 15 по Deltarune Wiki (первое видео 215.07-228.6 с, ход 13 там).
-- Восьмиугольник с начала. 4 панциря, каждый бьёт 3 раза и после каждого блока поворачивает
-- на 90° против часовой (полярная карта и трекер по каждому кадру), потом 9 стрелок:
-- быстрые, три медленные (летят 1.6-1.8 с от края экрана) и в конце очень быстрые.
-- Время = момент удара о топор от появления рамки.
-- Подлёт панциря к первому удару (0.6 с по прямой) по видео точно не виден.
local ShellsStorm, super = Class(ShieldWave)

function ShellsStorm:init()
    super.init(self)
    self.lead = -0.46 -- рамка в Kristal появляется раньше старта волны
    self.time = 13.5
    self:octagonAt(0)
    local R, DR, D, DL, L, UL, U, UR = 0, 1, 2, 3, 4, 5, 6, 7
    self:cyan(0.6, {{1.30, U}, {2.47, L}, {3.50, D}})
    self:cyan(0.6, {{4.57, UR}, {5.57, UL}, {6.63, DL}})
    self:cyan(0.6, {{7.57, L}, {8.57, D}, {9.63, R}})
    self:cyan(0.6, {{7.90, UR}, {8.87, UL}, {9.97, DL}})
    self:arrowF(8.24, U, 0.58)
    self:arrowF(9.25, D, 0.58)
    self:arrowF(10.37, L, 0.5)
    self:arrowF(10.77, R, 1.57)
    self:arrowF(11.07, DR, 0.5)
    self:arrowF(11.37, R, 1.77)
    self:arrowF(11.67, UL, 0.5)
    self:arrowF(11.97, L, 1.77)
    self:arrowF(12.43, UR, 0.5)
    self:arrowF(12.77, DL, 0.4)
    self:arrowF(13.10, U, 0.4)
end

return ShellsStorm
