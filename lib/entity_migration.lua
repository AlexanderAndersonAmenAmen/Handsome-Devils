local schema = 1
local aliases = {
    ['art_queue'] = 'art_the_clown_queue',
    ['hnds_jester_negative_rounds'] = 'hnds_stressed_rounds',
    ['hnds_jester_saved_sell_cost'] = 'hnds_stressed_saved_sell_cost',
    ['p_hnds_magic_3'] = 'p_hnds_chaos_pack',
    ['wait_what_tag'] = 'wait_what_replace',
}
local short_aliases = {
    ['abstract'] = 'chaos',
    ['ancestor'] = 'the_ancestor',
    ['art'] = 'art_the_clown',
    ['art_gallery'] = 'baba_yaga',
    ['bananas'] = 'magic_balls',
    ['be_not_afraid'] = 'trinity',
    ['beyond'] = 'go_beyond',
    ['bizzare_joker'] = 'bizarre_joker',
    ['blind_devil'] = 'the_devil',
    ['clown_devil'] = 'the_clown_devil',
    ['coffee_break'] = 'cup_of_joe',
    ['creepy'] = 'creepy_joker',
    ['dark_idol'] = 'false_idol',
    ['dark_ritual'] = 'baba_yaga',
    ['demented'] = 'demented_joker',
    ['dices'] = 'dice',
    ['error'] = 'joker_mld',
    ['extinction_tag'] = 'chaos_tag',
    ['free_parking_spots'] = 'parking_spots',
    ['handsome'] = 'handsome_devil',
    ['humor_clash'] = 'jester_in_yellow',
    ['jester_in_yellow'] = 'grim_jester',
    ['jester_temp_negative'] = 'stressed',
    ['jevil_wild'] = 'jevil',
    ['joker_recycler'] = 'joke_recycler',
    ['krusty'] = 'clown_krusty',
    ['miner_joker'] = 'miner',
    ['petals'] = 'leaves',
    ['premiumdeck'] = 'premium_deck',
    ['sarmenti'] = 'billy',
    ['soaked'] = 'soaked_and_wet',
    ['spectral_ultra'] = 'ultra_spectral_pack',
    ['trump_suit'] = 'supersuit',
}
local tokens = {}
for old, new in pairs(short_aliases) do tokens[#tokens + 1] = {old, new} end
table.sort(tokens, function(a, b)
    if #a[1] == #b[1] then return a[1] < b[1] end
    return #a[1] > #b[1]
end)

local function rename_key(key, short, seed)
    if type(key) ~= 'string' then return key end
    if aliases[key] then return aliases[key] end
    if short and short_aliases[key] then return short_aliases[key] end
    if seed or key:find('hnds_', 1, true) then
        local result, i = {}, 1
        while i <= #key do
            local matched = false
            for _, entry in ipairs(tokens) do
                local ending = i + #entry[1]
                if key:sub(i, ending - 1) == entry[1]
                    and (i == 1 or not key:sub(i - 1, i - 1):match('%w'))
                    and (ending > #key or not key:sub(ending, ending):match('%w'))
                then
                    result[#result + 1], i, matched = entry[2], ending, true
                    break
                end
            end
            if not matched then result[#result + 1], i = key:sub(i, i), i + 1 end
        end
        return table.concat(result)
    end
    return key
end

function HNDS.migrate_entity_names(data)
    if type(data) ~= 'table' or data.hnds_entity_schema == schema
        or (type(data.GAME) == 'table' and data.GAME.hnds_entity_schema == schema)
    then
        return data
    end
    local seen = {}
    local function migrate(value, parent, short)
        if type(value) ~= 'table' then
            return rename_key(value, parent == 'key' or parent == 'id' or parent == 'center_key')
        end
        if seen[value] then return seen[value] end
        local result = {}
        seen[value] = result
        for key, item in pairs(value) do
            local field = rename_key(key, short)
            if key == 'dark_idol' and parent == 'current_round' then field = 'false_idol' end
            if key == 'pseudorandom' and type(item) == 'table' then
                local seeds = {}
                for seed, state in pairs(item) do seeds[rename_key(seed, true, true)] = state end
                result[field] = seeds
            else
                result[field] = migrate(item, key, key == 'hnds_remaining_joker_progress')
            end
        end
        local metatable = getmetatable(value)
        if type(metatable) == 'table' then setmetatable(result, metatable) end
        return result
    end
    local result = migrate(data)
    result.hnds_entity_schema = schema
    if type(result.GAME) == 'table' then result.GAME.hnds_entity_schema = schema end
    return result
end

local function saved_data(data)
    return type(data) == 'table' and (data.GAME or data.cardAreas or data.deck_usage
        or data.joker_usage or data.career_stats or data.unlocked or data.discovered or data.alerted)
end

local unpack_ref = STR_UNPACK
if type(unpack_ref) == 'function' then
    function STR_UNPACK(...)
        local data = unpack_ref(...)
        return saved_data(data) and HNDS.migrate_entity_names(data) or data
    end
end

local migrated_profiles = {}
local function migrate_meta()
    if not (G and G.SETTINGS and G.SETTINGS.profile and get_compressed
        and compress_and_save and type(unpack_ref) == 'function') then return end
    local path = tostring(G.SETTINGS.profile) .. '/meta.jkr'
    if migrated_profiles[path] then return end
    local raw = get_compressed(path)
    if not raw then migrated_profiles[path] = true; return end
    local data = unpack_ref(raw)
    if type(data) == 'table' and data.hnds_entity_schema ~= schema then
        compress_and_save(path, HNDS.migrate_entity_names(data))
    end
    migrated_profiles[path] = true
end

if G and G.PROFILES then
    for key, profile in pairs(G.PROFILES) do
        G.PROFILES[key] = HNDS.migrate_entity_names(profile)
    end
end

if Game and type(Game.save_progress) == 'function' then
    local save_ref = Game.save_progress
    function Game:save_progress(...)
        migrate_meta()
        local profile = G.SETTINGS and G.SETTINGS.profile
        if profile and G.PROFILES and G.PROFILES[profile] then
            G.PROFILES[profile] = HNDS.migrate_entity_names(G.PROFILES[profile])
        end
        return save_ref(self, ...)
    end
end

if Game and type(Game.start_run) == 'function' then
    local start_ref = Game.start_run
    function Game:start_run(args, ...)
        if args and args.savetext then args.savetext = HNDS.migrate_entity_names(args.savetext) end
        local result = HNDS.pack(start_ref(self, args, ...))
        if G and G.GAME then G.GAME.hnds_entity_schema = schema end
        return (table.unpack or unpack)(result, 1, result.n)
    end
end

if type(save_run) == 'function' then
    local save_ref = save_run
    function save_run(...)
        if G and G.GAME then G.GAME.hnds_entity_schema = schema end
        return save_ref(...)
    end
end

if type(STR_PACK) == 'function' then
    local pack_ref = STR_PACK
    function STR_PACK(data, recursive)
        if not recursive and saved_data(data) and type(data) == 'table' then
            data.hnds_entity_schema = schema
        end
        return pack_ref(data, recursive)
    end
end

migrate_meta()
