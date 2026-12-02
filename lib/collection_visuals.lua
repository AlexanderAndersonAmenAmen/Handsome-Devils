-- Reorder only the collection view, leaving tag generation and saved IDs alone.
local tag_collection_keys = {
    'tag_foil', 'tag_holo', 'tag_polychrome', 'tag_hnds_vintage_tag', 'tag_negative', 'tag_hnds_dna_tag',
    'tag_uncommon', 'tag_rare', 'tag_investment', 'tag_voucher', 'tag_boss', 'tag_hnds_mystery_tag',
    'tag_standard', 'tag_charm', 'tag_meteor', 'tag_buffoon', 'tag_hnds_magic_tag', 'tag_hnds_cursed_tag',
    'tag_hnds_extinction_tag',
}
local tag_collection_order = {}
for i, key in ipairs(tag_collection_keys) do tag_collection_order[key] = i end

local collection_pool_ref = SMODS.collection_pool
function SMODS.collection_pool(base, ...)
    local pool = collection_pool_ref(base, ...)
    if not (G and base == G.P_TAGS) then return pool end
    local original_order = {}
    for i, center in ipairs(pool) do original_order[center] = i end
    table.sort(pool, function(a, b)
        local a_order = tag_collection_order[a.key] or (#tag_collection_keys + original_order[a])
        local b_order = tag_collection_order[b.key] or (#tag_collection_keys + original_order[b])
        return a_order < b_order
    end)
    return pool
end

function HNDS.joker_art_visible(card)
    local center = card and card.config and card.config.center
    return card and ((card.params and card.params.bypass_discovery_center)
        or card.bypass_discovery_center or center and center.unlocked and center.discovered) or false
end

local collection_ref = SMODS.card_collection_UIBox
function SMODS.card_collection_UIBox(pool, rows, args, ...)
    if pool and G.P_CENTER_POOLS and pool == G.P_CENTER_POOLS.Planet then
        local options = {}
        for key, value in pairs(args or {}) do options[key] = value end
        options.hide_single_page = true
        return collection_ref(pool, rows, options, ...)
    end
    return collection_ref(pool, rows, args, ...)
end

local function hide_single_page(builder, callback)
    return function(...)
        local cycle_ref = create_option_cycle
        local placeholder = { n = G.UIT.R, config = {}, nodes = {} }
        create_option_cycle = function(args, ...)
            if args and args.opt_callback == callback and type(args.options) == 'table'
                and #args.options <= 1 then return placeholder end
            return cycle_ref(args, ...)
        end
        local result = HNDS.pack(pcall(builder, ...))
        create_option_cycle = cycle_ref
        if not result[1] then error(result[2], 0) end
        local function prune(node)
            if node == placeholder then return true end
            if type(node) ~= 'table' or type(node.nodes) ~= 'table' then return false end
            local removed = false
            for i = #node.nodes, 1, -1 do
                if prune(node.nodes[i]) then table.remove(node.nodes, i); removed = true end
            end
            return removed and #node.nodes == 0
        end
        for i = 2, result.n do prune(result[i]) end
        return ((table and table.unpack) or unpack)(result, 2, result.n)
    end
end

if type(create_UIBox_your_collection_blinds) == 'function' then
    create_UIBox_your_collection_blinds = hide_single_page(
        create_UIBox_your_collection_blinds, 'your_collection_blinds_page')
end
if type(create_UIBox_your_collection_tags_content) == 'function' then
    create_UIBox_your_collection_tags_content = hide_single_page(
        create_UIBox_your_collection_tags_content, 'your_collection_tags_page')
end
