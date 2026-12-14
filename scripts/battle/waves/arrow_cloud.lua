local ArrowCloud, super = Class(ShieldWave)

function ArrowCloud:init()
    super.init(self)
    self:octagonAt(0)
    local t = 2.15
    -- Every set of eight covers all sides, with several arrows visible at once.
    local dirs = {0, 1, 2, 3, 4, 5, 6, 7}
    for group = 1, 6 do
        TableUtils.shuffle(dirs)
        for _, dir in ipairs(dirs) do
            self:arrowF(t, dir, 2.10)
            t = t + 0.30
        end
    end
    self.time = self.lead + t + 0.55
end

return ArrowCloud
