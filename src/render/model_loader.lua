local g3d = require("g3d")

local ModelLoader = {}

local function basename(path)
    return path:match("([^/\\]+)$") or path
end

local function copyVertex(v)
    return { v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8], v[9], v[10], v[11], v[12] }
end

local function parseMtl(mtl_path, texture_dir)
    local materials = {}
    local current = nil

    for line in love.filesystem.lines(mtl_path) do
        local name = line:match("^newmtl%s+(.+)")
        if name then
            current = name
            materials[current] = { texture = nil, alpha = 1 }
        elseif current and line:match("^map_Kd") then
            local tex = line:match("^map_Kd%s+(.+)")
            if tex then
                materials[current].texture = texture_dir .. "/" .. basename(tex)
            end
        elseif current then
            local dissolve = line:match("^d%s+([%d%.]+)")
            if dissolve then
                materials[current].alpha = tonumber(dissolve)
            end
        end
    end

    return materials
end

local function addFace(positions, uvs, normals, result, words, flip_v)
    local vertices = {}
    for i = 2, #words do
        local v, vt, vn = words[i]:match("(%d+)/(%d*)/(%d*)")
        v, vt, vn = tonumber(v), tonumber(vt), tonumber(vn)
        local u, vcoord = 0, 0
        if vt and uvs[vt] then
            u = uvs[vt][1]
            vcoord = flip_v and (1 - uvs[vt][2]) or uvs[vt][2]
        end
        table.insert(vertices, {
            v and positions[v][1] or 0,
            v and positions[v][2] or 0,
            v and positions[v][3] or 0,
            u,
            vcoord,
            vn and normals[vn][1] or 0,
            vn and normals[vn][2] or 0,
            vn and normals[vn][3] or 0,
            1, 1, 1, 1,
        })
    end

    if #vertices > 3 then
        for i = 2, #vertices - 1 do
            table.insert(result, copyVertex(vertices[1]))
            table.insert(result, copyVertex(vertices[i]))
            table.insert(result, copyVertex(vertices[i + 1]))
        end
    else
        for i = 1, #vertices do
            table.insert(result, copyVertex(vertices[i]))
        end
    end
end

function ModelLoader.load(obj_path, texture_dir, fallback_texture, options)
    options = options or {}
    local flip_v = options.flip_v ~= false
    local skip_materials = options.skip_materials or {}

    local positions, uvs, normals = {}, {}, {}
    local chunks = {}
    local current_material = "default"
    local current_group = "default"
    local materials = parseMtl(obj_path:gsub("%.obj$", ".mtl"), texture_dir)

    local function chunkKey()
        return current_group .. "\0" .. current_material
    end

    local function ensureChunk()
        local key = chunkKey()
        if not chunks[key] then
            chunks[key] = {
                group = current_group,
                material = current_material,
                verts = {},
            }
        end
        return chunks[key].verts
    end

    for line in love.filesystem.lines(obj_path) do
        local words = {}
        for word in line:gmatch("%S+") do
            table.insert(words, word)
        end
        local tag = words[1]
        if tag == "v" then
            table.insert(positions, { tonumber(words[2]), tonumber(words[3]), tonumber(words[4]) })
        elseif tag == "vt" then
            table.insert(uvs, { tonumber(words[2]), tonumber(words[3]) })
        elseif tag == "vn" then
            table.insert(normals, { tonumber(words[2]), tonumber(words[3]), tonumber(words[4]) })
        elseif tag == "g" then
            current_group = (words[2] and words[2] ~= "") and words[2] or "default"
        elseif tag == "usemtl" then
            if words[2] and words[2] ~= "" then
                current_material = words[2]
            end
        elseif tag == "f" then
            addFace(positions, uvs, normals, ensureChunk(), words, flip_v)
        end
    end

    local parts = {}
    local max_y = 0
    for _, pos in ipairs(positions) do
        max_y = math.max(max_y, pos[2])
    end

    for _, chunk in pairs(chunks) do
        if #chunk.verts > 0 and not skip_materials[chunk.material] then
            local mat = materials[chunk.material] or {}
            local tex_path = mat.texture or fallback_texture or (texture_dir .. "/black_car.png")
            local texture = love.graphics.newImage(tex_path)
            texture:setFilter("nearest", "nearest")
            parts[#parts + 1] = {
                model = g3d.newModel(chunk.verts, texture),
                material = chunk.material,
                group = chunk.group,
                alpha = mat.alpha or 1,
            }
        end
    end

    table.sort(parts, function(a, b)
        if a.group ~= b.group then
            return a.group < b.group
        end
        return a.material < b.material
    end)

    return {
        parts = parts,
        height = max_y,
    }
end

return ModelLoader
