-- Обучающий ход обычного боя (второе видео, 123.4-137 с): зелёная волна делает душу
-- зелёной (см. ShieldWave:playIntro), потом 6 медленных стрелок: сверху три, слева, снизу, справа.
-- Интервалы между прилётами и время полёта сняты по кадрам (132.87, 133.33, 133.80, 134.77, 135.63, 136.63 с).
local ArrowsIntro, super = Class(ShieldWave)

function ArrowsIntro:init()
    super.init(self)
    self.fixed_directions = true
    self.lead = -0.45 -- рамка в Kristal появляется на 0.45 с раньше старта волны
    self.time = 7
    local U, L, D, R = 6, 4, 2, 0
    self:arrowF(2.00, U, 1.04)
    self:arrowF(2.46, U, 1.04)
    self:arrowF(2.93, U, 1.04)
    self:arrowF(3.90, L, 1.17)
    self:arrowF(4.76, D, 1.10)
    self:arrowF(5.76, R, 1.17)
end

function ArrowsIntro:afterIntro(resume)
    local lines = modRequire("scripts.data.gerson_dialogue").shield_lesson
    local battle = Game.battle
    local susie, gerson = battle.party[1], self:getAttackers()[1]
    self.timer:script(function(wait)
        for _, line in ipairs(lines) do
            local left = line[1] == "S"
            local speaker = left and susie or gerson
            local bubble = SpeechBubble(line[2], speaker.x + (left and 40 or -30),
                speaker.y - 74, {right = left}, speaker)
            battle:addChild(bubble)
            bubble:setAdvance(true)
            local done = false
            bubble:setCallback(function() done = true end)
            while not done do wait(1 / 60) end
            bubble:remove()
        end
        resume()
    end)
end

return ArrowsIntro
