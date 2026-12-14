-- Gerson uses the Chapter 4 duel variant. Progress belongs to this attempt.
local OKHeal, super = Class(Spell, "ok_heal")

function OKHeal:init()
    super.init(self)
    self.name = "OKHeal"
    self.cast_name = "OKHEAL"
    self.effect = "OK\nhealing"
    self.description = "Restores HP. Gets stronger with each use."
    self.cost = 85
    self.target = "ally"
    self.tags = {"heal"}
end

function OKHeal:getTPCost(chara)
    local used = chara:getFlag("healing_used", 0)
    return math.max(80, self.cost - math.ceil(used / 3))
end

function OKHeal:onCast(user, target)
    local chara = user.chara
    local used = math.min(15, chara:getFlag("healing_used", 0))
    local amount = 2 * chara:getStat("magic") + 22 + 2 * used
    chara:setFlag("healing_used", math.min(15, used + 1))
    target:heal(math.ceil(Game.battle:applyHealBonuses(amount, chara, target.chara)))
end

return OKHeal
