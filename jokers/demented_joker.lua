-- The mask is sampled in normalized UVs at both texture scales.
SMODS.Atlas({key = 'DementedFrame', path = 'DementedFrame.png', px = 71, py = 95})
SMODS.Shader({key = 'demented_patch', path = 'demented_patch.fs'})

local function draw_piece(sprite, shader, name, pos)
    if type(name) ~= 'string' or type(pos) ~= 'table' then return end
    local atlas = G.ASSET_ATLAS[name] or G.ASSET_ATLAS['hnds_' .. name]
    if not (atlas and atlas.image and pos) then return end
    local w, h = atlas.image:getDimensions()
    local u, v = (atlas.px or 71) / w, (atlas.py or 95) / h
    local x, y = (pos.x or 0) * u, (pos.y or 0) * v
    if x + u > 1.00001 or y + v > 1.00001 then return end
    shader:send('borrowed_art', atlas.image)
    shader:send('borrowed_rect', {x, y, u, v})
    sprite:draw_shader('hnds_demented_patch')
end

-- Visual state stays out of saves and begins on the first visible frame.
local fades = setmetatable({}, {__mode = 'k'})
local function draw_art(sprite, shader, source, alpha)
    if not source or alpha <= 0 then return end
    shader:send('patch_alpha', alpha)
    local atlas = type(source.atlas) == 'string' and source.atlas or 'Joker'
    draw_piece(sprite, shader, atlas, source.pos)
    if type(source.soul_pos) == 'table' then
        draw_piece(sprite, shader, source.soul_atlas or atlas, source.soul_pos)
    end
end

SMODS.DrawStep({
    key = 'demented_patch',
    order = 21,
    conditions = {vortex = false, facing = 'front'},
    func = function(card)
        local center = card.config and card.config.center
        if not center or center.key ~= 'j_hnds_demented_joker' then return end
        local extra = card.ability and card.ability.extra
        local source = type(extra) == 'table' and G.P_CENTERS[extra.rare_key]
        local mask = G.ASSET_ATLAS.hnds_DementedFrame
        local shader = G.SHADERS.hnds_demented_patch
        local sprite = card.children and card.children.center
        if not (source and sprite and mask and shader and HNDS.joker_art_visible(card)) then return end
        shader:send('frame_mask', mask.image)
        local fade = fades[card]
        local alpha = 1
        if fade and fade.target == extra.rare_key then
            local now = G.TIMERS.REAL
            fade.start = fade.start or now
            local t = math.min(1, math.max(0, (now - fade.start) / 0.4))
            alpha = t * t * (3 - 2 * t)
            if t >= 1 then
                fades[card] = nil
            elseif fade.previous then
                draw_art(sprite, shader, G.P_CENTERS[fade.previous], 1 - alpha)
            end
        end
        draw_art(sprite, shader, source, alpha)
    end,
})

-- Only abilities that can run on a temporary card without deck ownership.
local excluded = {
    j_hnds_demented_joker=true, j_hnds_jack_in_the_box=true, j_hnds_miner=true,
    j_hnds_stone_mask=true, j_hnds_excommunicado=true, j_hnds_imposter=true,
    j_hnds_fregoli=true, j_hnds_time_fcked_joker=true, j_hnds_death=true,
    j_hnds_arthur=true, j_hnds_cup_of_joe=true, j_hnds_blueberries=true,
    j_ice_cream=true, j_popcorn=true, j_gros_michel=true, j_cavendish=true,
    j_ramen=true, j_seltzer=true, j_turtle_bean=true, j_diet_cola=true,
    j_ceremonial=true, j_madness=true, j_dagger=true, j_egg=true,
    j_stuntman=true, j_luchador=true, j_mr_bones=true, j_burglar=true,
    j_sixth_sense=true, j_credit_card=true, j_invisible=true,
}
local function eligible(center)
    local key = center.key
    if not key or excluded[key] or center.unlocked == false or center.set ~= 'Joker'
        or (G.GAME.banned_keys or {})[key] or not center.blueprint_compat
        or center.add_to_deck or center.remove_from_deck then return false end
    if center.rarity == 3 then return HNDS.borrowed_joker.supported_rare(key, center) end
    for _, attr in pairs(center.attributes or {}) do
        if attr == 'scaling' or attr == 'passive' then return false end
    end
    return true
end

local function roll(card, extra)
    local pool = {}
    for _, center in ipairs(G.P_CENTER_POOLS.Joker) do
        if center.key ~= extra.rare_key and eligible(center) then pool[#pool+1] = center.key end
    end
    if #pool == 0 then return end
    table.sort(pool)
    HNDS.borrowed_joker.clear(card)
    extra.rare_state = nil
    local previous = extra.rare_key
    extra.rare_key = pseudorandom_element(pool, pseudoseed('hnds_demented_ability'))
    fades[card] = {previous = previous, target = extra.rare_key}
    card_eval_status_text(card, 'extra', nil, nil, nil, {
        message = HNDS.borrowed_joker.name(extra.rare_key), colour = G.C.PURPLE
    })
end

SMODS.Joker {
    key = 'demented_joker',
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
    atlas = 'Jokers',
    pos = { x = 6, y = 3 },
    unlocked = false,
    discovered = false,
    unlock_condition = { type = 'hnds_joker_unlock', key = 'demented_joker' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('demented_joker')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('demented_joker', args)
    end,
    config = {extra = {}},
    loc_vars = function(self, queue, card)
        local key = type(card.ability.extra) == 'table' and card.ability.extra.rare_key or nil
        if key and G.P_CENTERS[key] then queue[#queue+1] = G.P_CENTERS[key] end
        return {vars = {HNDS.borrowed_joker.name(key)}}
    end,
    remove_from_deck = function(self, card)
        HNDS.borrowed_joker.clear(card)
    end,
    calculate = function(self, card, context)
        if context.blueprint or context.retrigger_joker or context.retrigger_joker_check
            or SMODS.no_resolve or card.debuff or context.check then return end
        if type(card.ability.extra) ~= 'table' then card.ability.extra = {} end
        local extra = card.ability.extra
        local center = extra.rare_key and G.P_CENTERS[extra.rare_key]
        local ret, post
        if center and not card.hnds_borrowing then
            card.hnds_borrowing = true
            if center.rarity == 3 then
                ret, post = HNDS.borrowed_joker.rare(card, extra, context)
            else
                ret, post = HNDS.borrowed_joker.dispatch(card, extra, center, context)
            end
            card.hnds_borrowing = nil
        end
        if context.after and context.cardarea == G.jokers and not context.individual
            and not context.repetition and not card.hnds_borrowing then
            roll(card, extra)
        end
        return ret, post
    end,
}
