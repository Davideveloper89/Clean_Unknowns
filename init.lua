-- Mod: clean_unknowns
-- Autor: Davilinux

local REPLACEMENT_NODE = "air"

local function clean_unknown_nodes(pos1, pos2)
    local manip = minetest.get_voxel_manip()
    local minp, maxp = manip:read_from_map(pos1, pos2)
    local area = VoxelArea:new{MinEdge = minp, MaxEdge = maxp}
    local data = manip:get_data()

    local replacement_cid = minetest.get_content_id(REPLACEMENT_NODE)
    if replacement_cid <= 0 then
        return 0
    end

    local count = 0
    for i in area:iterp(minp, maxp) do
        local cid = data[i]
        local name = minetest.get_name_from_content_id(cid)
        if name and minetest.registered_nodes[name] == nil then
            data[i] = replacement_cid
            count = count + 1
        end
    end

    manip:set_data(data)
    manip:write_to_map()
    manip:update_map()

    return count
end

minetest.register_chatcommand("clean_unknowns_safe", {
    params = "<raio>",
    description = "Remove blocos órfãos com segurança (compatível com versões antigas)",
    privs = {server = true},
    func = function(name, param)
        local radius = tonumber(param)
        if not radius then
            return false, "Uso correto: /clean_unknowns_safe <raio>"
        end
        if radius > 40 then
            return false, "Raio muito grande! Use no máximo 40 para evitar crash."
        end

        local player = minetest.get_player_by_name(name)
        if not player then
            return false, "Jogador não encontrado."
        end

        local pos = vector.round(player:get_pos())
        local pos1 = vector.subtract(pos, radius)
        local pos2 = vector.add(pos, radius)

        local removed = clean_unknown_nodes(pos1, pos2)
        return true, "Blocos órfãos removidos: " .. removed
    end
})
