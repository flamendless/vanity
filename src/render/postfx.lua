local PostFX = {
    internal_w = 320,
    internal_h = 180,
    canvas = nil,
    font = nil,
}

function PostFX.getSize()
    return PostFX.internal_w, PostFX.internal_h
end

function PostFX:load()
    self.canvas = love.graphics.newCanvas(self.internal_w, self.internal_h)
    self.canvas:setFilter("nearest", "nearest")
    self.font = love.graphics.newFont(8)
    self.font:setFilter("nearest", "nearest")
end

function PostFX:update(_dt)
end

function PostFX:resize(screen_w, screen_h)
    self.screen_w = screen_w
    self.screen_h = screen_h
end

function PostFX:begin()
    love.graphics.setCanvas({ self.canvas, depth = true })
    love.graphics.clear(0.02, 0.02, 0.03, 1, 1, 1)
    if self.font then
        love.graphics.setFont(self.font)
    end
end

function PostFX:finish()
    love.graphics.setCanvas()

    local sw = self.screen_w or love.graphics.getWidth()
    local sh = self.screen_h or love.graphics.getHeight()
    local scale = math.min(sw / self.internal_w, sh / self.internal_h)
    local draw_w = self.internal_w * scale
    local draw_h = self.internal_h * scale
    local ox = (sw - draw_w) * 0.5
    local oy = (sh - draw_h) * 0.5

    love.graphics.setColor(1, 1, 1, 1)
    self.canvas:setFilter("linear", "linear")
    love.graphics.draw(self.canvas, ox, oy, 0, scale, scale)
    self.canvas:setFilter("nearest", "nearest")
    love.graphics.setColor(1, 1, 1, 1)
end

return PostFX
