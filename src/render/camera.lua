local Camera = {
    FORWARD = "FORWARD",
    REARVIEW = "REARVIEW",
    LEFT_MIRROR = "LEFT_MIRROR",
    RIGHT_MIRROR = "RIGHT_MIRROR",
    DASHBOARD = "DASHBOARD",

    focus = "FORWARD",
}

local view_keys = {
    ["1"] = "FORWARD",
    ["2"] = "REARVIEW",
    ["3"] = "LEFT_MIRROR",
    ["5"] = "DASHBOARD",
}

function Camera:load()
    self.focus = self.FORWARD
end

function Camera:update(_dt)
end

function Camera:keypressed(key)
    local view = view_keys[key]
    if not view then
        return false
    end
    self:setFocus(view)
    return true
end

function Camera:setFocus(view)
    if self.focus == view then
        return
    end
    self.focus = view
end

function Camera:isFocused(view)
    return self.focus == view
end

return Camera
