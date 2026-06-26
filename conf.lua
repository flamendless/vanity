function love.conf(t)
    t.identity = "vanity"
    t.version = "11.5"
    t.window.title = "Vanity"
    t.window.width = 1280
    t.window.height = 720
    t.window.resizable = true
    t.window.vsync = 1
    t.window.depth = 32
    t.modules.joystick = false
    t.modules.physics = false
end
