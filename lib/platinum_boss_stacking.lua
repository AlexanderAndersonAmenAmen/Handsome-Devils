HNDS = HNDS or {}

local VANILLA_TO_HOOK = {
    bl_hook = "bl_hook_the_hook",
    bl_ox = "bl_hook_the_ox",
    bl_house = "bl_hook_the_house",
    bl_wall = "bl_hook_the_wall",
    bl_wheel = "bl_hook_the_wheel",
    bl_arm = "bl_hook_the_arm",
    bl_club = "bl_hook_the_club",
    bl_fish = "bl_hook_the_fish",
    bl_psychic = "bl_hook_the_psychic",
    bl_goad = "bl_hook_the_goad",
    bl_window = "bl_hook_the_window",
    bl_manacle = "bl_hook_the_manacle",
    bl_eye = "bl_hook_the_eye",
    bl_mouth = "bl_hook_the_mouth",
    bl_plant = "bl_hook_the_plant",
    bl_serpent = "bl_hook_the_serpent",
    bl_pillar = "bl_hook_the_pillar",
    bl_needle = "bl_hook_the_needle",
    bl_head = "bl_hook_the_head",
    bl_mark = "bl_hook_the_mark",
    bl_flint = "bl_hook_the_flint",
    bl_water = "bl_hook_the_water",
    bl_tooth = "bl_hook_the_tooth",
}

local HOOK_TO_VANILLA = {}
for blind_key, hook_key in pairs(VANILLA_TO_HOOK) do
    HOOK_TO_VANILLA[hook_key] = blind_key
end

HNDS.PLATINUM_STACKABLE_BLINDS = VANILLA_TO_HOOK
HNDS.PLATINUM_HOOK_TO_BLIND = HOOK_TO_VANILLA

local function blind_raiser_active()
    return HNDS.blind_upgrade_active()
end

local function current_ante()
    return G and G.GAME and G.GAME.round_resets
        and tonumber(G.GAME.round_resets.ante) or 0
end

local function current_slot_ante()
    return G and G.GAME and G.GAME.round_resets
        and (tonumber(G.GAME.round_resets.blind_ante)
            or tonumber(G.GAME.round_resets.ante)) or 0
end

local function stack_records()
    if not (G and G.GAME) then return {} end
    G.GAME.hnds_platinum_boss_stacks = G.GAME.hnds_platinum_boss_stacks or {}
    return G.GAME.hnds_platinum_boss_stacks
end

local function stack_record(ante, create)
    local records = stack_records()
    local key = tostring(tonumber(ante) or current_ante())
    if create and type(records[key]) ~= "table" then
        records[key] = { effects = {} }
    end
    local record = records[key]
    if type(record) == "table" then
        record.effects = record.effects or {}
    end
    return record
end

function HNDS.prune_platinum_boss_stack_records(ante)
    if not (G and G.GAME) then return end
    local keep = tostring(tonumber(ante) or current_ante())

    local records = G.GAME.hnds_platinum_boss_stacks
    if type(records) == 'table' then
        for key in pairs(records) do
            if tostring(key) ~= keep then records[key] = nil end
        end
    end

    local reservations = G.GAME.hnds_platinum_upgrade_reservations
    if type(reservations) == 'table' then
        for key in pairs(reservations) do
            if tostring(key) ~= keep then reservations[key] = nil end
        end
    end
end

local function boss_choice()
    return G and G.GAME and G.GAME.round_resets
        and G.GAME.round_resets.blind_choices
        and G.GAME.round_resets.blind_choices.Boss or nil
end

local function is_devil_blind_key(key)
    return key == "bl_hnds_the_devil" or key == "the_devil"
end

local function prepare_devil_components_for_upgrade()
    if not (G and G.GAME and is_devil_blind_key(boss_choice())) then return end
    local rolled = G.GAME.hnds_devil_bosses
    if type(rolled) == "table" and #rolled >= 3 then return end
    if HNDS.prepare_devil_encounter then
        HNDS.prepare_devil_encounter()
    end
end

function HNDS.platinum_boss_effects_for_ante(ante)
    local record = stack_record(ante, false)
    return record and record.effects or {}
end

local function platinum_upgraded_slot_count(ante)
    if not (G and G.GAME) then return 0 end
    ante = tonumber(ante) or current_ante()
    local count = 0
    local upgraded = G.GAME.hnds_upgraded_blinds or {}
    local replacements = G.GAME.hnds_platinum_blind_replacements or {}

    for _, blind_choice in ipairs({ "Small", "Big" }) do
        local key = tostring(ante) .. ":" .. blind_choice
        if upgraded[key] == true or type(replacements[key]) == "table" then
            count = count + 1
        end
    end

    return count
end

function HNDS.platinum_boss_upgrade_count_for_ante(ante)
    ante = tonumber(ante) or current_ante()
    local record = stack_record(ante, false)
    local recorded_count = record and math.max(
        0,
        tonumber(record.upgrade_count) or 0,
        type(record.effects) == "table" and #record.effects or 0
    ) or 0

    return math.max(recorded_count, platinum_upgraded_slot_count(ante))
end

function HNDS.record_platinum_boss_effect(blind_key, ante)
    local hook_key = VANILLA_TO_HOOK[blind_key]
    if not hook_key then return false end

    local record = stack_record(ante, true)
    record.base_boss = record.base_boss or boss_choice()
    for _, existing in ipairs(record.effects) do
        if existing == blind_key then return false end
    end
    record.effects[#record.effects + 1] = blind_key
    record.upgrade_count = math.max(0, tonumber(record.upgrade_count) or (#record.effects - 1)) + 1
    return true
end

local function existing_combo_hooks(ante)
    local hooks = {}
    local seen = {}
    local function add(hook_key)
        if hook_key and not seen[hook_key] then
            seen[hook_key] = true
            hooks[#hooks + 1] = hook_key
        end
    end

    add(VANILLA_TO_HOOK[boss_choice()])
    for _, blind_key in ipairs(HNDS.platinum_boss_effects_for_ante(ante)) do
        add(VANILLA_TO_HOOK[blind_key])
    end

    local base = boss_choice()
    if is_devil_blind_key(base) then
        prepare_devil_components_for_upgrade()
        for _, hook_key in ipairs(G.GAME.hnds_devil_bosses or {}) do add(hook_key) end
    end

    return hooks
end

local function blind_is_in_pool(blind)
    if type(blind.in_pool) ~= "function" then return true end
    local ok, result = pcall(blind.in_pool, blind)
    return ok and result ~= false
end

local function candidate_is_ante_eligible(blind, ante)
    local boss = blind and blind.boss
    if not boss then return false end
    ante = tonumber(ante) or current_ante()
    if boss.min and ante < boss.min then return false end
    if boss.max and ante > boss.max then return false end
    return true
end

local function platinum_upgrade_reservations_for_ante(ante)
    if not (G and G.GAME) then return {} end
    ante = tonumber(ante) or current_ante()
    G.GAME.hnds_platinum_upgrade_reservations =
        G.GAME.hnds_platinum_upgrade_reservations or {}
    local key = tostring(ante)
    if type(G.GAME.hnds_platinum_upgrade_reservations[key]) ~= "table" then
        G.GAME.hnds_platinum_upgrade_reservations[key] = {}
    end
    return G.GAME.hnds_platinum_upgrade_reservations[key]
end

local function upgraded_replacement_bosses_for_ante(ante)
    local used = {}
    if not (G and G.GAME) then return used end
    ante = tonumber(ante) or current_ante()

    for _, blind_key in pairs(platinum_upgrade_reservations_for_ante(ante)) do
        if type(blind_key) == "string" then used[blind_key] = true end
    end

    local replacements = G.GAME.hnds_platinum_blind_replacements or {}
    for _, blind_choice in ipairs({ "Small", "Big" }) do
        local record = replacements[tostring(ante) .. ":" .. blind_choice]
        if type(record) == "table" and record.boss then used[record.boss] = true end
    end

    local choices = G.GAME.round_resets and G.GAME.round_resets.blind_choices or {}
    for _, blind_choice in ipairs({ "Small", "Big" }) do
        local key = choices and choices[blind_choice]
        if key and VANILLA_TO_HOOK[key] then
            local replacement = replacements[tostring(ante) .. ":" .. blind_choice]
            if type(replacement) == "table" or (G.GAME.hnds_upgraded_blinds or {})[tostring(ante) .. ":" .. blind_choice] then
                used[key] = true
            end
        end
    end
    return used
end

function HNDS.platinum_boss_candidate_is_compatible(blind_key, ante, blind_choice, relaxed_pool)
    local hook_key = VANILLA_TO_HOOK[blind_key]
    local blind = blind_key and G.P_BLINDS and G.P_BLINDS[blind_key]
    if not (hook_key and blind and blind.boss) then return false end
    if blind.boss.showdown then return false end

    if blind_key == 'bl_wall' or blind_key == 'bl_needle' then return false end
    if G.GAME.banned_keys and G.GAME.banned_keys[blind_key] then return false end
    if blind_key == boss_choice() then return false end
    if upgraded_replacement_bosses_for_ante(ante)[blind_key] then return false end

    if not candidate_is_ante_eligible(blind, ante) then return false end
    if not relaxed_pool and not blind_is_in_pool(blind) then return false end

    for _, existing in ipairs(HNDS.platinum_boss_effects_for_ante(ante)) do
        if existing == blind_key then return false end
    end

    local existing_hooks = existing_combo_hooks(ante)

    for _, existing_hook in ipairs(existing_hooks) do
        if existing_hook == hook_key then return false end
    end
    if HNDS.devil_combo_invalid and HNDS.devil_combo_invalid(existing_hooks, hook_key) then
        return false
    end
    return true
end

function HNDS.platinum_reroll_boss_candidate_is_compatible(blind_key, ante)
    if not (G and G.GAME and G.P_BLINDS) then return true end
    ante = tonumber(ante) or current_ante()

    local upgraded = upgraded_replacement_bosses_for_ante(ante)
    if not next(upgraded) then return true end
    if upgraded[blind_key] then return false end

    local candidate_hook = VANILLA_TO_HOOK[blind_key]

    if not candidate_hook then return true end

    local existing_hooks = {}
    local seen_hooks = {}
    for upgraded_key in pairs(upgraded) do
        local hook_key = VANILLA_TO_HOOK[upgraded_key]
        if hook_key and not seen_hooks[hook_key] then
            seen_hooks[hook_key] = true
            existing_hooks[#existing_hooks + 1] = hook_key
        end
    end

    if seen_hooks[candidate_hook] then return false end
    if HNDS.devil_combo_invalid and HNDS.devil_combo_invalid(existing_hooks, candidate_hook) then
        return false
    end
    return true
end

function HNDS.call_with_platinum_reroll_bans(selector)
    if type(selector) ~= "function" then return nil end
    if not blind_raiser_active() or not (G and G.GAME and G.P_BLINDS)
        or G.GAME.hnds_bypass_platinum_reroll_bans
    then
        return selector()
    end

    local ante = current_ante()
    local upgraded = upgraded_replacement_bosses_for_ante(ante)
    if not next(upgraded) then return selector() end

    local had_banned_table = type(G.GAME.banned_keys) == "table"
    local banned = had_banned_table and G.GAME.banned_keys or {}
    G.GAME.banned_keys = banned
    local temporarily_banned = {}

    for key, blind in pairs(G.P_BLINDS) do
        if blind and blind.boss
            and VANILLA_TO_HOOK[key]
            and not banned[key]
            and not HNDS.platinum_reroll_boss_candidate_is_compatible(key, ante)
        then
            banned[key] = true
            temporarily_banned[#temporarily_banned + 1] = key
        end
    end

    local ok, result = pcall(selector)
    for _, key in ipairs(temporarily_banned) do banned[key] = nil end
    if not had_banned_table and next(banned) == nil then G.GAME.banned_keys = nil end
    if not ok then error(result) end

    if not (type(result) == "string" and G.P_BLINDS[result]) then
        local previous = G.GAME.hnds_bypass_platinum_reroll_bans
        G.GAME.hnds_bypass_platinum_reroll_bans = true
        local fallback_ok, fallback = pcall(selector)
        G.GAME.hnds_bypass_platinum_reroll_bans = previous
        if not fallback_ok then error(fallback) end
        return fallback
    end

    return result
end

function HNDS.choose_platinum_upgrade_boss(blind_choice)
    if not (G and G.GAME and G.P_BLINDS) then return nil end
    prepare_devil_components_for_upgrade()
    local ante = current_ante()
    local candidates = {}
    local minimum_uses = nil

    for blind_key in pairs(VANILLA_TO_HOOK) do
        if HNDS.platinum_boss_candidate_is_compatible(blind_key, ante, blind_choice, false) then
            local uses = (G.GAME.bosses_used and G.GAME.bosses_used[blind_key]) or 0
            if minimum_uses == nil or uses < minimum_uses then minimum_uses = uses end
            candidates[#candidates + 1] = { key = blind_key, uses = uses }
        end
    end

    if #candidates == 0 then
        for blind_key in pairs(VANILLA_TO_HOOK) do
            if HNDS.platinum_boss_candidate_is_compatible(blind_key, ante, blind_choice, true) then
                local uses = (G.GAME.bosses_used and G.GAME.bosses_used[blind_key]) or 0
                if minimum_uses == nil or uses < minimum_uses then minimum_uses = uses end
                candidates[#candidates + 1] = { key = blind_key, uses = uses }
            end
        end
    end

    local filtered = {}
    for _, candidate in ipairs(candidates) do
        if candidate.uses == minimum_uses then filtered[#filtered + 1] = candidate.key end
    end
    table.sort(filtered)
    if #filtered == 0 then return nil end

    local selected = pseudorandom_element(
        filtered,
        pseudoseed(
            "hnds_platinum_upgrade_" .. tostring(ante)
                .. "_" .. tostring(blind_choice)
                .. "_" .. tostring(HNDS.platinum_boss_upgrade_count_for_ante(ante) + 1)
        )
    )

    if selected then
        platinum_upgrade_reservations_for_ante(ante)[tostring(blind_choice)] = selected
    end
    return selected
end

local function replacement_record(blind_choice, ante)
    if not (G and G.GAME) then return nil end
    local records = G.GAME.hnds_platinum_blind_replacements or {}

    local key = tostring(tonumber(ante) or current_slot_ante())
        .. ":" .. tostring(blind_choice)
    local exact = records[key]
    return type(exact) == "table" and exact or nil
end

local function upgraded_score_base(ante)
    if not (G and G.GAME and type(get_blind_amount) == "function") then return nil end
    local scaling = G.GAME.starting_params and G.GAME.starting_params.ante_scaling or 1
    return get_blind_amount(tonumber(ante) or current_slot_ante()) * scaling
end

local function score_from_replacement_record(blind_choice, record)
    if type(record) ~= "table" then return nil end
    local base = upgraded_score_base(record.ante or current_ante())
    if not base then return nil end
    local multiplier = HNDS.excommunicado_blind_multiplier
        and HNDS.excommunicado_blind_multiplier(blind_choice, record.boss, record.ante) or 2
    record.base_score = base
    record.score_multiplier = multiplier
    record.score_chips = base * multiplier
    return record.score_chips
end

function HNDS.adjust_platinum_blind_preview_amount(blind_choice, vanilla_amount, blind_config)
    if not blind_raiser_active() then return vanilla_amount end

    if blind_choice == "Small" or blind_choice == "Big" then
        local record = replacement_record(blind_choice, current_ante())
        if type(record) == "table" then
            local score = score_from_replacement_record(blind_choice, record)
            if score then return score end
        end
    end

    return vanilla_amount
end

local function append_plus_to_name(loc_name)
    if type(loc_name) == "string" then
        return loc_name:match("%+$") and loc_name or (loc_name .. "+")
    end
    if type(loc_name) == "table" then
        local copy = {}
        for key, value in pairs(loc_name) do copy[key] = value end

        local function append_last_string(node)
            local last_numeric = nil
            for key in pairs(node) do
                if type(key) == "number" and (not last_numeric or key > last_numeric) then
                    last_numeric = key
                end
            end
            if last_numeric then
                local value = node[last_numeric]
                if type(value) == "string" then
                    node[last_numeric] = value:match("%+$") and value or (value .. "+")
                    return true
                elseif type(value) == "table" then
                    local nested = {}
                    for key, nested_value in pairs(value) do nested[key] = nested_value end
                    node[last_numeric] = nested
                    return append_last_string(nested)
                end
            end
            return false
        end

        append_last_string(copy)
        return copy
    end
    return loc_name
end

function HNDS.platinum_blind_display_name(blind_choice, loc_name)
    if blind_raiser_active() and blind_choice == "Boss"
        and HNDS.platinum_boss_upgrade_count_for_ante(current_ante()) > 0
    then
        return append_plus_to_name(loc_name)
    end
    return loc_name
end

local localize_platinum_ref = localize
function localize(args, misc_cat, misc_loc, silent, ...)
    local results = HNDS.pack(localize_platinum_ref(args, misc_cat, misc_loc, silent, ...))
    if type(args) == "table"
        and args.type == "name_text"
        and args.set == "Blind"
        and blind_raiser_active()
        and args.key == boss_choice()
        and HNDS.platinum_boss_upgrade_count_for_ante(current_ante()) > 0
    then
        results[1] = append_plus_to_name(results[1])
    end
    local unpack_values = (table and table.unpack) or unpack
    return unpack_values(results, 1, results.n)
end

local function tooltip_vars(blind_key, blind_config)
    if blind_key == "bl_wheel" and SMODS and SMODS.get_probability_vars then
        local numerator, denominator = SMODS.get_probability_vars(
            blind_config or G.P_BLINDS[blind_key], 1, 7, "hnds_platinum_wheel_tooltip"
        )
        return { numerator, denominator }
    end
    if blind_key == "bl_ox" then
        local hand = G.GAME.current_round and G.GAME.current_round.most_played_poker_hand
        return { hand and localize(hand, "poker_hands") or "?" }
    end
    if blind_config and type(blind_config.loc_vars) == "function" then
        local ok, result = pcall(blind_config.loc_vars, blind_config)
        if ok and type(result) == "table" and type(result.vars) == "table" then
            return result.vars
        end
    end
    return {}
end

local function create_effect_box(blind_key)
    local blind_config = blind_key and G.P_BLINDS and G.P_BLINDS[blind_key]
    if not blind_config then return nil end

    local name_nodes = localize { type = "name", key = blind_key, set = "Blind" }
    local desc_nodes = {}
    localize {
        type = "descriptions",
        key = blind_key,
        set = "Blind",
        nodes = desc_nodes,
        vars = tooltip_vars(blind_key, blind_config),
    }

    local colour = blind_config.boss_colour or G.C.RED
    return {
        n = G.UIT.R,
        config = { align = "cm", padding = 0.025 },
        nodes = {
            {
                n = G.UIT.R,
                config = {
                    align = "cm", minw = 3.45, maxw = 3.45,
                    padding = 0.055, r = 0.1,
                    colour = lighten(G.C.JOKER_GREY, 0.5), emboss = 0.05,
                },
                nodes = {
                    {
                        n = G.UIT.C,
                        config = {
                            align = "cm", minw = 3.3, maxw = 3.3,
                            padding = 0.07, r = 0.08,
                            colour = adjust_alpha(darken(colour, 0.2), 0.96),
                        },
                        nodes = {
                            name_from_rows(name_nodes),
                            desc_from_rows(desc_nodes),
                        },
                    },
                },
            },
        },
    }
end

local function platinum_tooltip_effects_for_ante(ante)

    if not (G and G.GAME) then return {} end
    ante = tonumber(ante) or current_ante()
    if ante ~= current_ante() then return {} end

    local records = G.GAME.hnds_platinum_blind_replacements or {}
    local effects = {}
    local seen = {}
    for _, blind_choice in ipairs({ "Small", "Big" }) do
        local record = records[tostring(ante) .. ":" .. blind_choice]
        local key = type(record) == "table" and record.boss or nil
        if tonumber(type(record) == "table" and record.ante or ante) == ante
            and type(key) == "string"
            and G.P_BLINDS and G.P_BLINDS[key]
            and not seen[key]
        then
            seen[key] = true
            effects[#effects + 1] = key
        end
    end
    return effects
end

function HNDS.create_platinum_upgrade_effect_boxes(ante)
    local nodes = {}
    for _, blind_key in ipairs(platinum_tooltip_effects_for_ante(ante or current_ante())) do
        local box = create_effect_box(blind_key)
        if box then nodes[#nodes + 1] = box end
    end
    return nodes
end

function HNDS.create_blind_stack_tooltip(ante, base)
    local nodes = {}
    local base_box = create_effect_box(base)
    if base_box then nodes[#nodes + 1] = base_box end
    for _, box in ipairs(HNDS.create_platinum_upgrade_effect_boxes(ante)) do
        nodes[#nodes + 1] = box
    end
    if #nodes == 0 then return nil end
    return {
        n = G.UIT.ROOT,
        config = { align = "cm", colour = G.C.CLEAR, padding = 0.04 },
        nodes = nodes,
    }
end

function HNDS.create_platinum_boss_tooltip(ante)
    local base = boss_choice()
    if is_devil_blind_key(base) and HNDS.create_devil_blind_tooltip then
        return HNDS.create_devil_blind_tooltip(ante or current_ante())
    end
    return HNDS.create_blind_stack_tooltip(ante, base)
end

function HNDS.clear_platinum_boss_tooltip(sprite)
    if not sprite then return end

    if sprite.hnds_platinum_boss_tooltip_attached then
        sprite.hover = sprite.hnds_platinum_boss_native_hover
        sprite.stop_hover = sprite.hnds_platinum_boss_native_stop_hover
    end

    sprite.hovering = false
    sprite.hover_tilt = 0
    sprite.hnds_platinum_boss_tooltip_attached = nil
    sprite.hnds_platinum_boss_native_hover = nil
    sprite.hnds_platinum_boss_native_stop_hover = nil
    if sprite.config then
        sprite.config.hnds_platinum_boss_tooltip_ante = nil
        sprite.config.hnds_platinum_boss_tooltip_key = nil
        sprite.config.h_popup = nil
        sprite.config.h_popup_config = nil
    end
end

function HNDS.attach_platinum_boss_tooltip(sprite, blind_config, is_preview)
    if not sprite then return end

    local ante = current_ante()
    local key = blind_config and blind_config.key
    local qualifies = blind_raiser_active() and blind_config
        and (is_preview or not (HNDS.mp_is_pvp and HNDS.mp_is_pvp(blind_config)))
        and G and G.GAME and G.GAME.round_resets
        and key == boss_choice()
        and not is_devil_blind_key(key)
        and HNDS.platinum_boss_upgrade_count_for_ante(ante) > 0

    if not qualifies then
        HNDS.clear_platinum_boss_tooltip(sprite)
        return
    end

    if not sprite.hnds_platinum_boss_tooltip_attached then
        sprite.hnds_platinum_boss_native_hover = sprite.hover
        sprite.hnds_platinum_boss_native_stop_hover = sprite.stop_hover
        sprite.hnds_platinum_boss_tooltip_attached = true
    end

    sprite.states.hover.can = true
    sprite.states.drag.can = false
    sprite.states.collide.can = true
    sprite.config = sprite.config or {}
    sprite.config.force_focus = true
    sprite.config.hnds_platinum_boss_tooltip_ante = ante
    sprite.config.hnds_platinum_boss_tooltip_key = key

    sprite.hover = function(_self)
        local stored_ante = _self.config and tonumber(_self.config.hnds_platinum_boss_tooltip_ante)
        local stored_key = _self.config and _self.config.hnds_platinum_boss_tooltip_key
        local still_current = blind_raiser_active() and stored_ante == current_ante()
            and stored_key == boss_choice()
            and HNDS.platinum_boss_upgrade_count_for_ante(current_ante()) > 0

        if not still_current then
            HNDS.clear_platinum_boss_tooltip(_self)
            return
        end

        if (not G.CONTROLLER.dragging.target or G.CONTROLLER.using_touch)
            and not _self.hovering and _self.states.visible
        then
            local popup = HNDS.create_platinum_boss_tooltip(stored_ante)
            if not popup then return end
            _self.hovering = true
            _self.hover_tilt = 3
            _self:juice_up(0.05, 0.02)
            play_sound("chips1", math.random() * 0.1 + 0.55, 0.12)
            _self.config.h_popup = popup
            _self.config.h_popup_config = {

                align = "cr", offset = { x = 0.1, y = 0 }, parent = _self,
            }
            Node.hover(_self)
        end
    end

    sprite.stop_hover = function(_self)
        _self.hovering = false
        _self.hover_tilt = 0
        Node.stop_hover(_self)
    end
end

function HNDS.rebuild_platinum_boss_option()
    if not (G and G.blind_select and G.blind_select_opts and G.blind_select_opts.boss) then return end
    local current_option = G.blind_select_opts.boss
    local parent = current_option.parent
    local boss = boss_choice()
    if not (parent and boss) then return end

    current_option:remove()
    G.blind_select_opts.boss = UIBox({
        T = { parent.T.x, 0, 0, 0 },
        definition = {
            n = G.UIT.ROOT,
            config = { align = "cm", colour = G.C.CLEAR },
            nodes = {
                UIBox_dyn_container(
                    { create_UIBox_blind_choice("Boss") },
                    false,
                    get_blind_main_colour(boss),
                    mix_colours(G.C.BLACK, get_blind_main_colour(boss), 0.8)
                ),
            },
        },
        config = {
            align = "bmi", offset = { x = 0, y = G.ROOM.T.y + 9 },
            major = parent, xy_bond = "Weak",
        },
    })

    local new_option = G.blind_select_opts.boss
    parent.config.object = new_option
    parent.config.object:recalculate()
    new_option.parent = parent
    new_option.alignment.offset.y = 0
end

local function active_effect_hooks()
    local hooks = {}
    local ante = G and G.GAME and G.GAME.hnds_platinum_boss_stack_ante or current_ante()
    for _, blind_key in ipairs(HNDS.platinum_boss_effects_for_ante(ante)) do
        local hook_key = VANILLA_TO_HOOK[blind_key]
        if hook_key then hooks[#hooks + 1] = hook_key end
    end
    return hooks
end

local STACK_DEBUFF_FIELDS = { "h_size_ge", "h_size_le", "hand" }

local function restore_stacked_hand_debuff_fields(blind)
    if not (blind and blind.hnds_platinum_original_debuff) then return end
    blind.debuff = blind.hnds_platinum_original_debuff
    blind.hnds_platinum_original_debuff = nil
end

local function apply_stacked_hand_debuff_fields(blind)
    if not blind then return end

    restore_stacked_hand_debuff_fields(blind)
    blind.hnds_platinum_original_debuff = blind.debuff or {}
    blind.debuff = {}
    for field, value in pairs(blind.hnds_platinum_original_debuff) do blind.debuff[field] = value end

    for _, hook_key in ipairs(active_effect_hooks()) do
        local component = HNDS.DEVIL_BOSSES and HNDS.DEVIL_BOSSES[hook_key]
        local debuff = component and component.debuff
        if debuff then
            for _, field in ipairs(STACK_DEBUFF_FIELDS) do
                if debuff[field] ~= nil then blind.debuff[field] = debuff[field] end
            end
        end
    end
end

local function live_stack_matches(blind)
    if not (blind_raiser_active() and G and G.GAME and blind) then return false end
    local center = blind.config and blind.config.blind
    local key = center and center.key
    return blind == G.GAME.blind
        and G.GAME.hnds_platinum_boss_stack_active == true
        and blind.hnds_platinum_boss_stack_active == true
        and tonumber(G.GAME.hnds_platinum_boss_stack_ante) == current_ante()
        and (G.GAME.hnds_platinum_boss_stack_slot or "Boss") == G.GAME.blind_on_deck
        and G.GAME.hnds_platinum_boss_stack_key == key
end

local function boss_stack_active(blind)
    local center = blind and blind.config and blind.config.blind
    if not (blind_raiser_active() and center and center.key and not blind.disabled and blind == G.GAME.blind) then
        return false
    end
    local slot = G.GAME.blind_on_deck
    return (slot == "Boss" or (slot and HNDS.mp_is_pvp and HNDS.mp_is_pvp(blind)))
        and HNDS.platinum_boss_upgrade_count_for_ante(current_ante()) > 0
end

function HNDS.start_platinum_boss_stack(blind)
    if not boss_stack_active(blind) then
        if G and G.GAME and G.GAME.hnds_platinum_boss_stack_active
            and HNDS.stop_platinum_boss_stack
        then
            HNDS.stop_platinum_boss_stack({
                blind_defeated = true,
                hnds_scope_cleanup = true,
            })
        end
        return
    end

    if live_stack_matches(blind) then return end

    if G.GAME.hnds_platinum_boss_stack_active and HNDS.stop_platinum_boss_stack then
        HNDS.stop_platinum_boss_stack({
            blind_defeated = true,
            hnds_scope_cleanup = true,
        })
    end

    local base_key = blind.config and blind.config.blind and blind.config.blind.key
    G.GAME.hnds_platinum_boss_stack_active = true
    G.GAME.hnds_platinum_boss_stack_ante = current_ante()
    G.GAME.hnds_platinum_boss_stack_slot = G.GAME.blind_on_deck
    G.GAME.hnds_platinum_boss_stack_key = base_key
    blind.hnds_platinum_boss_stack_active = true
    blind.hnds_platinum_boss_stack_ante = current_ante()

    local needs_draw_context = false
    for _, hook_key in ipairs(active_effect_hooks()) do
        if hook_key == "bl_hook_the_fish" or hook_key == "bl_hook_the_serpent" then
            needs_draw_context = true
            break
        end
    end
    if needs_draw_context and base_key and SMODS and SMODS.Blinds and SMODS.Blinds.modifies_draw then
        G.GAME.hnds_platinum_boss_draw_key = base_key
        G.GAME.hnds_platinum_boss_draw_original = SMODS.Blinds.modifies_draw[base_key]
        SMODS.Blinds.modifies_draw[base_key] = true
    end

    for _, hook_key in ipairs(active_effect_hooks()) do
        local component = HNDS.DEVIL_BOSSES and HNDS.DEVIL_BOSSES[hook_key]
        if component then
            if component.set_blind then component:set_blind() end

            if component.calculate then component:calculate(blind, { setting_blind = true }) end
        end
    end

    apply_stacked_hand_debuff_fields(blind)

    for _, card in ipairs(G.playing_cards or {}) do
        blind:debuff_card(card)
    end

    blind.loc_name = append_plus_to_name(blind.loc_name)

    if HNDS.mp_is_pvp and HNDS.mp_is_pvp(blind) then return end

    local function attach_live_tooltip()
        if not (G and G.GAME and G.GAME.blind == blind) then return end
        local blind_config = blind.config and blind.config.blind
        HNDS.attach_platinum_boss_tooltip(blind, blind_config)
        if blind.children and blind.children.animatedSprite then
            HNDS.attach_platinum_boss_tooltip(blind.children.animatedSprite, blind_config)
        end
    end

    attach_live_tooltip()
    if G.E_MANAGER and Event then
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.2,
            blockable = false,
            blocking = false,
            func = function()
                attach_live_tooltip()
                return true
            end,
        }))
    end
end

function HNDS.calculate_platinum_boss_stack(context)
    if not (G and G.GAME and G.GAME.hnds_platinum_boss_stack_active and context) then return nil end
    local live_blind = G.GAME.blind
    if not live_stack_matches(live_blind) then return nil end

    if context.debuff_card then return nil end
    local blind = live_blind
    if not blind then return nil end

    local cleanup_context = context.blind_disabled or context.blind_defeated
    if blind.disabled and not cleanup_context then return nil end

    local first_result = nil
    for _, hook_key in ipairs(active_effect_hooks()) do
        local component = HNDS.DEVIL_BOSSES and HNDS.DEVIL_BOSSES[hook_key]
        if component and component.calculate then
            local result = component:calculate(blind, context)
            if result and not first_result then first_result = result end
        end
    end
    return first_result
end

local function component_debuffs_card(component, blind, card)
    if not (component and blind and card) then return false end
    if G and G.jokers and card.area == G.jokers then return false end

    local debuff = component.debuff
    if debuff then
        if debuff.suit and card.is_suit and card:is_suit(debuff.suit, true) then return true end
        if debuff.is_face and card.is_face and card:is_face(true) then return true end
        if debuff.value and card.base and card.base.value == debuff.value then return true end
        if debuff.nominal and card.base and card.base.nominal == debuff.nominal then return true end
    end

    if component.calculate then
        local result = component:calculate(blind, {
            debuff_card = card,
            debuff_source = blind,
        })
        return result == true or (type(result) == "table" and result.debuff == true)
    end
    return false
end

local function active_stacked_components_debuff_card(blind, card)
    if not (G and G.GAME and blind and card) or blind.disabled then return false end

    if live_stack_matches(blind) then
        for _, hook_key in ipairs(active_effect_hooks()) do
            local component = HNDS.DEVIL_BOSSES and HNDS.DEVIL_BOSSES[hook_key]
            if component_debuffs_card(component, blind, card) then return true end
        end
    end

    if G.GAME.hnds_devil_active then
        for _, hook_key in ipairs(G.GAME.hnds_devil_bosses or {}) do
            local component = HNDS.DEVIL_BOSSES and HNDS.DEVIL_BOSSES[hook_key]
            if component_debuffs_card(component, blind, card) then return true end
        end
    end

    return false
end

local Blind_debuff_card_ref = Blind.debuff_card
function Blind:debuff_card(card, from_blind, ...)

    local result = Blind_debuff_card_ref(self, card, from_blind, ...)
    if active_stacked_components_debuff_card(self, card) then
        card:set_debuff(true)
    end
    return result
end

function HNDS.stop_platinum_boss_stack(cleanup_context)
    if not (G and G.GAME and G.GAME.hnds_platinum_boss_stack_active) then return end
    if HNDS.capture_pvp_soul_round then HNDS.capture_pvp_soul_round() end

    local blind = G.GAME.blind
    local hooks = active_effect_hooks()
    local context = type(cleanup_context) == "table"
        and cleanup_context
        or { blind_disabled = true }

    G.GAME.hnds_platinum_boss_stack_active = nil
    if blind then
        blind.hnds_platinum_boss_stack_active = nil
        blind.hnds_platinum_boss_stack_ante = nil
        restore_stacked_hand_debuff_fields(blind)
    end

    for _, hook_key in ipairs(hooks) do
        local component = HNDS.DEVIL_BOSSES and HNDS.DEVIL_BOSSES[hook_key]
        if component then
            if component.calculate then component:calculate(blind, context) end
            if component.disable then component:disable() end
        end
    end

    local draw_key = G.GAME.hnds_platinum_boss_draw_key
    if draw_key and SMODS and SMODS.Blinds and SMODS.Blinds.modifies_draw then
        SMODS.Blinds.modifies_draw[draw_key] = G.GAME.hnds_platinum_boss_draw_original
    end
    G.GAME.hnds_platinum_boss_draw_key = nil
    G.GAME.hnds_platinum_boss_draw_original = nil
    G.GAME.hnds_platinum_boss_stack_ante = nil
    G.GAME.hnds_platinum_boss_stack_slot = nil
    G.GAME.hnds_platinum_boss_stack_key = nil
end

local Blind_set_text_ref = Blind.set_text
function Blind:set_text(...)
    local result = Blind_set_text_ref(self, ...)
    if blind_raiser_active()
        and G and G.GAME and G.GAME.blind_on_deck == "Boss"
        and HNDS.platinum_boss_upgrade_count_for_ante(current_ante()) > 0
    then
        self.loc_name = append_plus_to_name(self.loc_name)
    end
    return result
end

function HNDS.sync_live_platinum_blind_score(blind)
    if HNDS.mp_is_pvp and HNDS.mp_is_pvp(blind) then return false end
    if not (blind_raiser_active() and G and G.GAME and blind) then return false end
    local slot = G.GAME.blind_on_deck
    local ante = current_ante()
    local score = nil

    if slot == "Small" or slot == "Big" then
        local record = replacement_record(slot, ante)
        if type(record) == "table" then
            score = score_from_replacement_record(slot, record)
        end
    end

    if score == nil then return false end
    blind.chips = score
    blind.chip_text = number_format(score)
    return true
end

local Blind_set_blind_ref = Blind.set_blind
function Blind:set_blind(blind, reset, silent, ...)
    if not (G and G.GAME and G.GAME.blind == self) then
        return Blind_set_blind_ref(self, blind, reset, silent, ...)
    end

    local slot_before = G.GAME.blind_on_deck
    local ante_before = current_ante()
    local incoming_key = blind and blind.key
    local stack_key = G.GAME.hnds_platinum_boss_stack_key
    local same_boss_refresh = reset and (not incoming_key or incoming_key == stack_key)
        and live_stack_matches(self)

    if G.GAME.hnds_platinum_boss_stack_active then
        local stale_scope = slot_before ~= (G.GAME.hnds_platinum_boss_stack_slot or "Boss")
            or tonumber(G.GAME.hnds_platinum_boss_stack_ante) ~= ante_before
            or not reset or (incoming_key and incoming_key ~= stack_key)
        if stale_scope then
            HNDS.stop_platinum_boss_stack({
                blind_defeated = true,
                hnds_scope_cleanup = true,
            })
            same_boss_refresh = false
        elseif same_boss_refresh then

            restore_stacked_hand_debuff_fields(self)
        end
    end

    local new_physical_blind = blind ~= nil
    if new_physical_blind then

        if HNDS.clear_platinum_boss_tooltip then
            HNDS.clear_platinum_boss_tooltip(self)
            if self.children and self.children.animatedSprite then
                HNDS.clear_platinum_boss_tooltip(self.children.animatedSprite)
            end
        end
        if HNDS.clear_devil_blind_tooltip then
            HNDS.clear_devil_blind_tooltip(self)
            if self.children and self.children.animatedSprite then
                HNDS.clear_devil_blind_tooltip(self.children.animatedSprite)
            end
        end

        self.hnds_platinum_score_base = nil
        self.hnds_platinum_score_ante = nil
        self.hnds_platinum_score_slot = nil
        self.hnds_platinum_score_key = nil
    end

    local result = Blind_set_blind_ref(self, blind, reset, silent, ...)

    self.hnds_platinum_replacement_slot = nil
    self.hnds_platinum_replacement_ante = nil
    if blind_raiser_active() and G and G.GAME then
        local slot = G.GAME.blind_on_deck
        if (slot == "Small" or slot == "Big")
            and type(replacement_record(slot, current_ante())) == "table"
        then
            self.hnds_platinum_replacement_slot = slot
            self.hnds_platinum_replacement_ante = current_ante()
        end

        HNDS.sync_live_platinum_blind_score(self)

        if same_boss_refresh and live_stack_matches(self) then
            apply_stacked_hand_debuff_fields(self)
            for _, card in ipairs(G.playing_cards or {}) do
                self:debuff_card(card)
            end
            self.loc_name = append_plus_to_name(self.loc_name)
        elseif blind or reset then
            HNDS.start_platinum_boss_stack(self)
        end

        if G.HUD_blind and G.HUD_blind.recalculate then
            G.HUD_blind:recalculate(false)
        end
    end
    return result
end

local Blind_disable_ref = Blind.disable
function Blind:disable(...)

    if G and G.GAME and G.GAME.blind == self and G.GAME.hnds_platinum_boss_stack_active then
        HNDS.stop_platinum_boss_stack({ blind_disabled = true })
    end
    return Blind_disable_ref(self, ...)
end

local Blind_defeat_ref = Blind.defeat
function Blind:defeat(...)

    if G and G.GAME and G.GAME.blind == self and G.GAME.hnds_platinum_boss_stack_active then
        HNDS.stop_platinum_boss_stack({ blind_defeated = true })
    end
    return Blind_defeat_ref(self, ...)
end

local delete_run_ref = Game.delete_run
function Game:delete_run(...)
    HNDS.stop_platinum_boss_stack({ blind_defeated = true, hnds_scope_cleanup = true })
    return delete_run_ref(self, ...)
end
