local function setupRequirePath()
    local root = love.filesystem.getSource()
    local src = root .. "/src"
    local vendor = root .. "/vendor/g3d"
    package.path = vendor .. "/?.lua;"
        .. vendor .. "/?/init.lua;"
        .. src .. "/?.lua;"
        .. src .. "/?/init.lua;"
        .. package.path
end

setupRequirePath()

local Game = require("core.game")

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    Game:load()
end

function love.update(dt)
    Game:update(dt)
end

function love.draw()
    Game:draw()
end

function love.keypressed(key, scancode, isrepeat)
    Game:keypressed(key, scancode, isrepeat)
end

function love.keyreleased(key, scancode)
    Game:keyreleased(key, scancode)
end

function love.mousepressed(x, y, button)
    Game:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
    Game:mousereleased(x, y, button)
end

function love.mousemoved(x, y, dx, dy)
    Game:mousemoved(x, y, dx, dy)
end

function love.wheelmoved(x, y)
    Game:wheelmoved(x, y)
end

function love.gamepadpressed(joystick, button)
    Game:gamepadpressed(joystick, button)
end

function love.resize(w, h)
    Game:resize(w, h)
end

function love.quit()
    Game:quit()
end
