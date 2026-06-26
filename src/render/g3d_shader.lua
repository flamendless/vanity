local g3d = require("g3d")

local G3DShader = {
    textured = nil,
    psx = nil,
    load_error = nil,
    snap_w = 320,
    snap_h = 180,
}

function G3DShader:load()
    if self.textured or self.load_error then
        return
    end

    local ok, shader = pcall(love.graphics.newShader,
        "vendor/g3d/g3d/g3d.vert",
        "src/render/shaders/g3d_textured.frag"
    )
    if ok then
        self.textured = shader
    else
        self.load_error = tostring(shader)
        print("G3DShader: " .. self.load_error)
    end

    local psx_ok, psx = pcall(love.graphics.newShader,
        "src/render/shaders/psx.vert",
        "src/render/shaders/g3d_textured.frag"
    )
    if psx_ok then
        self.psx = psx
        self:updateSnapResolution(self.snap_w, self.snap_h)
    else
        print("G3DShader PSX: " .. tostring(psx))
    end
end

function G3DShader:updateSnapResolution(w, h)
    self.snap_w = w
    self.snap_h = h
    if self.psx then
        self.psx:send("snap_resolution_x", w)
        self.psx:send("snap_resolution_y", h)
    end
end

function G3DShader:get()
    return self.psx or self.textured or g3d.shader
end

function G3DShader:getError()
    return self.load_error
end

function G3DShader:prepareModel(model)
    if not model or not model.verts then
        return
    end

    for _, vert in ipairs(model.verts) do
        vert[9] = 1
        vert[10] = 1
        vert[11] = 1
        vert[12] = 1
    end

    model.mesh = love.graphics.newMesh(model.vertexFormat, model.verts, "triangles")
    model.mesh:setTexture(model.texture)
end

return G3DShader
