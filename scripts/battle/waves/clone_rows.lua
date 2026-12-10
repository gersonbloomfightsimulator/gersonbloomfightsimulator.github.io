-- Sweeps and grouped strikes share the same warning geometry as their hitboxes.
local CloneRows, super = Class(Wave)

local RAMP = 0.28
local DIVE = 0.64

-- {время белой вспышки, x0, x1} в пикселях игры (как на записи)
local BANDS = {
    -- развёртка 1, слева направо
    {1.833, 108, 180}, {2.000, 122, 194}, {2.167, 172, 244}, {2.333, 222, 294},
    {2.500, 272, 344}, {2.667, 306, 378}, {2.833, 356, 428}, {3.000, 406, 478},
    -- развёртка 2, справа налево
    {4.333, 465, 537}, {4.600, 456, 528}, {4.867, 406, 478}, {5.133, 356, 428},
    {5.400, 306, 378}, {5.667, 272, 344}, {5.933, 222, 294}, {6.200, 172, 244},
    -- группы с просветами
    {7.400, 110, 194}, {7.467, 272, 378}, {7.533, 456, 535},
    {8.033, 110, 294}, {8.100, 356, 478},
    {9.133, 110, 343}, {9.333, 426, 535},
    {10.500, 110, 174}, {10.600, 272, 527},
    {11.567, 172, 294}, {11.633, 356, 478},
    {12.067, 110, 194}, {12.133, 272, 378}, {12.200, 456, 535},
}

local Band, band_super = Class(Object)

function Band:init(x0, x1, y0, y1)
    band_super.init(self, x0, y0)
    self.w, self.h = x1 - x0, y1 - y0
    self.t = 0
end

function Band:update()
    self.t = self.t + DT
    if self.t > RAMP + DIVE then self:remove() end
    band_super.update(self)
end

function Band:draw()
    local t = self.t
    local l
    if t < RAMP then l = 0.2 + 0.8 * t / RAMP
    elseif t < RAMP + 2 / 30 then l = 1
    else l = 0.36 end
    Draw.setColor(l, l, l, 1)
    love.graphics.rectangle("fill", 0, 0, self.w, self.h)
    Draw.setColor(1, 1, 1, 1)
    band_super.draw(self)
end

function CloneRows:init()
    super.init(self)
    self.time = -1
    self:setArenaSize(441, 66)
    self:setArenaPosition(323, 240)
end

function CloneRows:onStart()
    local gerson = self:getAttackers()[1]
    local pace = math.min(gerson and gerson.difficulty or 1, 1.2)
    self.timer:after(0.6, function() GersonFX.hideGerson(self, gerson) end)

    local arena = Game.battle.arena
    local mirror = love.math.random() < 0.5
    local center = arena:getCenter()
    local previous, white = BANDS[1][1], 1.40
    for _, b in ipairs(BANDS) do
        local gap = b[1] - previous
        -- Preserve sweeps and clusters; allow recovery before each new group.
        white = white + (gap > 0.30 and math.max(1.40, gap) or gap * 1.40) / pace
        previous = b[1]
        local x0, x1 = b[2], b[3]
        if mirror then x0, x1 = 2 * center - x1, 2 * center - x0 end
        self.timer:after(white - RAMP, function()
            self:spawnObjectTo(Game.battle.mask, Band(x0, x1, arena:getTop(), arena:getBottom()))
        end)
        -- Each clone covers its own slice of the warning band.
        local count = math.max(1, math.floor((x1 - x0) / 50 + 0.5))
        local slice = (x1 - x0) / count
        local hover_y = 155 -- ноги висящих клонов (запись 1.6 с: клоны y 0-130)
        for i = 1, count do
            local cx = x0 + slice * (i - 0.5)
            local d = GersonFX.Double("bullets/gerson/clone_fall", cx, hover_y, 1 / 15)
            d.alpha = 0
            self.timer:after(white - RAMP, function()
                self:spawnObject(d)
                self.timer:tween(0.1, d, {alpha = 1})
            end)
            self.timer:after(white, function() d:setWhite(true) end)
            local fall = (arena:getBottom() - hover_y) / (24 * 30)
            self.timer:after(white + DIVE - fall, function()
                d:remove()
                local bottom = arena:getBottom()
                self:spawnBullet("gerson/clone", cx, bottom + 4, hover_y, slice / 2)
                if i == 1 then
                    local cres = Sprite("bullets/gerson/crescent", (x0 + x1) / 2, (hover_y + bottom) / 2)
                    cres:setOrigin(0.5, 0.5)
                    cres:setScale(2.3, 2.7)
                    cres:setColor(1, 1, 1)
                    cres.layer = BATTLE_LAYERS["above_bullets"]
                    self:spawnObject(cres)
                    self.timer:tween(0.18, cres, {scale_x = 2.6, scale_y = 2.0}, "out-quad")
                    cres:fadeOutAndRemove(0.25)
                end
            end)
        end
    end
    self.timer:after(white + DIVE + 0.65, function() self:setFinished() end)
end

function CloneRows:onEnd()
    GersonFX.restoreGerson(self, self:getAttackers()[1])
end

return CloneRows
