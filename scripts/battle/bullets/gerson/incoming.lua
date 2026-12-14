-- Стрелка для зелёной души. Снято с видео (первое видео 5.8-40 с, второе 123-190 с):
--  * стрелка вылетает из-за края экрана по одной из 8 осей и летит прямо к душе;
--  * у каждой стрелки своё время полёта (0.5 с у быстрых, ~0.65 с у средних, у медленных до 2 с);
--  * красная только та, что ударит следующей, остальные в полёте жёлтые
--    (132.93->132.97, 152.05->152.117, 152.35->152.417 второго видео). Красит волна (ShieldWave).
local Incoming, super = Class(Bullet)

-- Расстояние от души, на котором остриё упирается в топор (31 px видео = 41 игровой)
Incoming.TIP_HIT = 41
-- Остриё на 9 пикселей впереди центра спрайта (спрайт 10x18, остриём вниз)
Incoming.TIP = 9

-- side: угол стороны, откуда летит; flight: секунды до удара; start: расстояние старта от души
function Incoming:init(side, flight, start)
    local soul = Game.battle.soul
    self.cx, self.cy = soul.x, soul.y
    self.angle = side
    self.hit_dist = Incoming.TIP_HIT + Incoming.TIP
    self.dist = start
    self.time_left = flight
    self.speed = (start - self.hit_dist) / math.max(1, flight * 30)
    super.init(self, self.cx + math.cos(side) * self.dist, self.cy + math.sin(side) * self.dist,
        "bullets/gerson/arrow_yellow")
    self:setScale(1)
    self.next = false

    self.is_green = true -- снаряд зелёной фазы (убирается при ударе молота-таймера)
    self.is_arrow = true
    self.collider = CircleCollider(self, self.width / 2, self.height - 3, 3)
    self.can_graze = false
    self.remove_offscreen = false
    self:updatePosition()
end

-- Красная = ударит следующей
function Incoming:setNext(on)
    if on == self.next then return end
    self.next = on
    self:setSprite(on and "bullets/gerson/arrow_red" or "bullets/gerson/arrow_yellow")
end

function Incoming:updatePosition()
    self.x = self.cx + math.cos(self.angle) * self.dist
    self.y = self.cy + math.sin(self.angle) * self.dist
    -- Остриём к душе: спрайт смотрит вниз (pi/2), летит в сторону angle + pi
    self.rotation = self.angle + math.pi / 2
end

function Incoming:update()
    local soul = Game.battle.soul
    if not soul then self:remove() return end

    local previous = self.dist
    self.dist = previous - self.speed * DTMULT
    self.time_left = self.time_left - DT
    if self.is_arrow and self.dist <= self.hit_dist + 0.0001 then
        if soul.blocks and soul:blocks(self.angle) then
            soul:onBlock()
            self:remove()
            return
        end
        -- A miss is final. It must not keep the next arrow yellow or award late TP.
        self.is_arrow = false
        self:setNext(false)
        self.remove_offscreen = true
    end
    -- At high speed the tip collider can cross the entire soul in one frame.
    local tip = Incoming.TIP - 3
    if previous > tip and self.dist < tip and not soul.transitioning then
        local destination = self.dist
        self.dist = tip
        self:updatePosition()
        if self:meetsCollider(soul:getCollider()) then soul:onCollide(self) end
        if self:isRemoved() then return end
        self.dist = destination
    end
    self:updatePosition()
    super.update(self)
end

return Incoming
