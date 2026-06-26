local ModelLoader = require("render.model_loader")
local G3DShader = require("render.g3d_shader")

local CAR_DIR = "src/assets/car"

local CarModel = {
    DEFAULTS = {
        eye = { 1.1658, -0.2990, 0.9888 },
        target = { 1.1296, 0.7453, 0.4527 },
        offset = { 1.5220, 0.1060, 0.0800 },
        rotation = { -1.5388, -3.1462, 0.0000 },
        scale = 0.0200,
        fov = 58.0,
    },
}

function CarModel.load()
    G3DShader:load()
    local interior = ModelLoader.load(
        CAR_DIR .. "/car.obj",
        CAR_DIR,
        CAR_DIR .. "/black_car.png",
        { skip_materials = { carwindows = true } }
    )

    for _, part in ipairs(interior.parts) do
        G3DShader:prepareModel(part.model)
    end

    return interior
end

function CarModel.applyPartTransform(part, translation, rotation, scale, steer_roll)
    local rx, ry, rz = rotation[1], rotation[2], rotation[3]
    if steer_roll and part.group == "Circle" then
        rz = rz + steer_roll
    end

    part.model:setTranslation(translation[1], translation[2], translation[3])
    part.model:setRotation(rx, ry, rz)
    part.model:setScale(scale, scale, scale)
end

function CarModel.draw(interior, shader, apply_transform)
    if not interior or not interior.parts then
        return
    end

    for _, part in ipairs(interior.parts) do
        apply_transform(part)
        part.model:draw(shader)
    end
end

return CarModel
