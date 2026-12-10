-- Клон Герсона: падает сверху в длинную арену и бьёт молотом в пол.
-- Опасен во время падения и удара, потом гаснет.
local Clone, super = Class(Bullet)

-- start_y: откуда падает (по умолчанию высоко над ареной); half_width: половина ширины удара
function Clone:init(x, floor_y, start_y, half_width)
    super.init(self, x, start_y or (floor_y - 320))
    self:setSprite("bullets/gerson/clone_fall", 1 / 15, true)
    self:setScale(2)
    self:setOrigin(0.5, 1) -- низ спрайта = точка удара

    self.floor_y = floor_y
    self.landed = false
    self.fade = nil
    self.trail_timer = 0
    -- Плавный переход из белой вспышки в обычный спрайт при начале падения
    self.white_fx = self:addFX(ColorMaskFX({1, 1, 1}, 1))
    self.white_timer = 0.06

    -- Бьёт нижняя часть: молот и тело
    local hw = (half_width or 28) / 2 -- в локальных координатах (масштаб 2)
    self.collider = Hitbox(self, self.width / 2 - hw, self.height - 40, hw * 2, 40)
    self.remove_offscreen = false
    self.destroy_on_hit = false
end

function Clone:isActive() return self.fade == nil end
function Clone:canGraze() return self:isActive() and super.canGraze(self) end
function Clone:onCollide(soul) if self:isActive() then super.onCollide(self, soul) end end

function Clone:spawnAfterimage()
    if not self.wave then return end
    local ghost = Sprite("bullets/gerson/clone_fall", self.x, self.y)
    ghost:setOrigin(0.5, 1)
    ghost:setScale(self.scale_x, self.scale_y)
    ghost.alpha = 0.4
    ghost.layer = self.layer - 1
    self.wave:spawnObject(ghost)
    ghost:fadeOutAndRemove(0.14)
end

function Clone:update()
    if self.white_fx then
        self.white_timer = self.white_timer - DT
        if self.white_timer <= 0 then
            self:removeFX(self.white_fx)
            self.white_fx = nil
        end
    end
    if not self.landed then
        self.trail_timer = self.trail_timer + DT
        if self.trail_timer >= 0.025 then
            self.trail_timer = self.trail_timer - 0.025
            self:spawnAfterimage()
        end
        self.y = self.y + 24 * DTMULT
        if self.y >= self.floor_y then
            self.y = self.floor_y
            self.landed = true
            self:setSprite("bullets/gerson/clone_land", 1 / 20, false)
            if not self.white_fx then
                self.white_fx = self:addFX(ColorMaskFX({1, 1, 1}, 1))
            end
            self.white_timer = 0.05
            Assets.playSound("impact", 0.6)
            Game.battle:shakeCamera(3)
            if self.wave then
                local fx = Sprite("effects/gerson/impact", self.x, self.floor_y)
                fx:setOrigin(0.5, 1)
                fx:setScale(2)
                fx:play(1 / 20, false, function() fx:remove() end)
                fx.layer = BATTLE_LAYERS["above_bullets"]
                self.wave:spawnObject(fx)
            end
            self.wave.timer:after(0.25, function() self.fade = 0.25 end)
        end
    elseif self.fade then
        self.fade = self.fade - DT
        self.alpha = math.max(0, self.fade / 0.25)
        if self.fade <= 0 then self:remove() return end
    end
    super.update(self)
end

return Clone
