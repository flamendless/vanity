local g3d = require("g3d")
local PostFX = require("render.postfx")
local Camera = require("render.camera")
local G3DShader = require("render.g3d_shader")
local CarModel = require("render.car_model")

local Game = {
    interior = nil,
    load_error = nil,
    debug_overlay = false,
    eye = {},
    target = {},
    offset = {},
    rotation = {},
    scale = 0.02,
    fov = 58,
    dragging = false,
}

local VIEW_PRESETS = {
    FORWARD = {
        eye = { 1.1658, -0.2990, 0.9888 },
        target = { 1.1296, 0.7453, 0.4527 },
    },
    REARVIEW = {
        eye = { 1.1296, 0.7453, -0.8 },
        target = { 1.1296, 0.7453, 0.4527 },
    },
    LEFT_MIRROR = {
        eye = { -0.5, 0.5, 0.7 },
        target = { 1.1296, 0.7453, 0.4527 },
    },
    DASHBOARD = {
        eye = { 1.0, -0.1, 0.55 },
        target = { 1.1296, 0.3, 0.4527 },
    },
}

local function copyVec3(v)
    return { v[1], v[2], v[3] }
end

local function viewDistance()
    local ox = Game.eye[1] - Game.target[1]
    local oy = Game.eye[2] - Game.target[2]
    local oz = Game.eye[3] - Game.target[3]
    return math.sqrt(ox * ox + oy * oy + oz * oz)
end

local function rotateAroundAxis(v, ax, ay, az, angle)
    local x, y, z = v[1], v[2], v[3]
    local c = math.cos(angle)
    local s = math.sin(angle)
    local dot = ax * x + ay * y + az * z
    local cx = ay * z - az * y
    local cy = az * x - ax * z
    local cz = ax * y - ay * x
    return {
        x * c + cx * s + ax * dot * (1 - c),
        y * c + cy * s + ay * dot * (1 - c),
        z * c + cz * s + az * dot * (1 - c),
    }
end

function Game:orbitTurntable(dx, dy, sens)
    local v = {
        self.eye[1] - self.target[1],
        self.eye[2] - self.target[2],
        self.eye[3] - self.target[3],
    }
    if math.sqrt(v[1] * v[1] + v[2] * v[2] + v[3] * v[3]) < 1e-4 then
        return
    end

    if math.abs(dx) > 0 then
        local r = rotateAroundAxis(v, 0, 0, 1, -dx * sens)
        v[1], v[2], v[3] = r[1], r[2], r[3]
    end

    if math.abs(dy) > 0 then
        local rh = math.sqrt(v[1] * v[1] + v[2] * v[2])
        if rh > 1e-4 then
            local rx, ry = v[2] / rh, -v[1] / rh
            local r = rotateAroundAxis(v, rx, ry, 0, -dy * sens)
            v[1], v[2], v[3] = r[1], r[2], r[3]
        end
    end

    self.eye[1] = self.target[1] + v[1]
    self.eye[2] = self.target[2] + v[2]
    self.eye[3] = self.target[3] + v[3]
end

function Game:zoomView(amount)
    local fx = self.target[1] - self.eye[1]
    local fy = self.target[2] - self.eye[2]
    local fz = self.target[3] - self.eye[3]
    local flen = math.sqrt(fx * fx + fy * fy + fz * fz)
    if flen < 1e-4 then
        return
    end
    fx, fy, fz = fx / flen, fy / flen, fz / flen
    local dist = math.max(viewDistance(), 0.2)
    local move = amount * dist * 0.35
    self.eye[1] = self.eye[1] + fx * move
    self.eye[2] = self.eye[2] + fy * move
    self.eye[3] = self.eye[3] + fz * move
end

function Game:applyViewPreset(view)
    local preset = VIEW_PRESETS[view]
    if not preset then
        return
    end
    self.eye = copyVec3(preset.eye)
    self.target = copyVec3(preset.target)
end

function Game:applyModelTransform()
    self.model_translation = copyVec3(self.offset)
    self.model_rotation = copyVec3(self.rotation)
    self.model_scale = self.scale
end

function Game:updateCamera()
    local w, h = PostFX.getSize()
    g3d.camera.lookAt(
        self.eye[1], self.eye[2], self.eye[3],
        self.target[1], self.target[2], self.target[3]
    )
    g3d.camera.fov = math.rad(self.fov)
    g3d.camera.nearClip = 0.01
    g3d.camera.farClip = 80
    g3d.camera.aspectRatio = w / h
    g3d.camera.updateProjectionMatrix()
end

function Game:begin3D()
    love.graphics.setDepthMode("lequal", true)
    love.graphics.setMeshCullMode("none")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setShader(G3DShader:get())
    self:updateCamera()
end

function Game:end3D()
    love.graphics.setShader()
    love.graphics.setDepthMode()
    love.graphics.setMeshCullMode("none")
end

function Game:load()
    local defaults = CarModel.DEFAULTS
    self.eye = copyVec3(defaults.eye)
    self.target = copyVec3(defaults.target)
    self.offset = copyVec3(defaults.offset)
    self.rotation = copyVec3(defaults.rotation)
    self.scale = defaults.scale
    self.fov = defaults.fov

    PostFX:load()
    Camera:load()
    G3DShader:load()

    local iw, ih = PostFX.getSize()
    G3DShader:updateSnapResolution(iw, ih)

    local ok, result = pcall(CarModel.load)
    if ok then
        self.interior = result
        self:applyModelTransform()
    else
        self.load_error = tostring(result)
        print("Game: " .. self.load_error)
    end

    self:resize(love.graphics.getWidth(), love.graphics.getHeight())
end

function Game:update(_dt)
    Camera:update(_dt)
end

function Game:draw()
    PostFX:begin()

    if self.load_error then
        love.graphics.setColor(1, 0.3, 0.3, 1)
        love.graphics.print("Load error: " .. self.load_error, 8, 8)
    elseif self.interior then
        self:begin3D()
        CarModel.draw(self.interior, G3DShader:get(), function(part)
            CarModel.applyPartTransform(
                part,
                self.model_translation,
                self.model_rotation,
                self.model_scale
            )
        end)
        self:end3D()
    end

    if self.debug_overlay then
        love.graphics.setColor(0, 0, 0, 0.6)
        love.graphics.rectangle("fill", 4, 4, 200, 72)
        love.graphics.setColor(0.2, 1, 0.4, 1)
        love.graphics.print(string.format("FPS: %.0f", love.timer.getFPS()), 8, 8)
        love.graphics.print("View: " .. Camera.focus, 8, 22)
        love.graphics.print(string.format("FOV: %.0f", self.fov), 8, 36)
        love.graphics.print("PSX snap: on", 8, 50)
        love.graphics.setColor(1, 1, 1, 1)
    end

    PostFX:finish()
end

function Game:keypressed(key, scancode, isrepeat)
    if key == "f1" then
        self.debug_overlay = not self.debug_overlay
        return
    end

    if Camera:keypressed(key) then
        self:applyViewPreset(Camera.focus)
    end
end

function Game:keyreleased(key, scancode)
end

function Game:mousepressed(x, y, button)
    if button == 1 then
        self.dragging = true
        love.mouse.setRelativeMode(true)
    end
end

function Game:mousereleased(_x, _y, button)
    if button == 1 and self.dragging then
        self.dragging = false
        love.mouse.setRelativeMode(false)
    end
end

function Game:mousemoved(_x, _y, dx, dy)
    if not self.dragging then
        return
    end
    local sens = 0.005
    if love.keyboard.isDown("lshift", "rshift") then
        sens = sens * 0.35
    end
    self:orbitTurntable(dx, dy, sens)
end

function Game:wheelmoved(_x, y)
    self:zoomView(y * 0.08)
end

function Game:gamepadpressed(_joystick, _button)
end

function Game:resize(w, h)
    PostFX:resize(w, h)
end

function Game:quit()
end

return Game
