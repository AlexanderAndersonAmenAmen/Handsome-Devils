HNDS = HNDS or {}

local function blind_raiser_active()
    if not HNDS.blind_upgrade_active() then return false end
    G.GAME.hnds_upgraded_blinds = G.GAME.hnds_upgraded_blinds or {}
    G.GAME.hnds_platinum_blind_replacements =
        G.GAME.hnds_platinum_blind_replacements or {}
    G.GAME.hnds_blind_upgrades = G.GAME.hnds_blind_upgrades or 0
    return true
end

local function nightmare_active()
    return HNDS.blind_upgrade_active() and G.GAME.modifiers
        and G.GAME.modifiers.hnds_nightmare_stake == true
end

local function upgraded_blinds()
    if not (G and G.GAME) then return {} end
    G.GAME.hnds_upgraded_blinds = G.GAME.hnds_upgraded_blinds or {}
    return G.GAME.hnds_upgraded_blinds
end

local function current_ante()
    return G
        and G.GAME
        and G.GAME.round_resets
        and G.GAME.round_resets.ante
        or 0
end

local function upgrade_key(blind_choice)
    return tostring(current_ante()) .. ':' .. tostring(blind_choice)
end

local function blind_state(blind_choice)
    return G
        and G.GAME
        and G.GAME.round_resets
        and G.GAME.round_resets.blind_states
        and G.GAME.round_resets.blind_states[blind_choice]
end

local function blind_is_finished(blind_choice)
    local state = blind_state(blind_choice)
    return state == 'Defeated' or state == 'Skipped'
end

local function blind_is_current(blind_choice)
    if not blind_raiser_active() or blind_is_finished(blind_choice) then
        return false
    end

    local states = G.GAME.round_resets
        and G.GAME.round_resets.blind_states or {}
    local state = states[blind_choice]

    if G.GAME.blind_on_deck == blind_choice
        or state == 'Select'
        or state == 'Current'
    then
        return true
    end

    if blind_choice == 'Big'
        and (states.Small == 'Defeated' or states.Small == 'Skipped')
        and states.Big ~= 'Defeated'
        and states.Big ~= 'Skipped'
    then
        return true
    end

    return false
end

local function blind_was_upgraded(blind_choice)
    return upgraded_blinds()[upgrade_key(blind_choice)] == true
end

local function can_upgrade(blind_choice)
    if HNDS.mp_slot_is_pvp and HNDS.mp_slot_is_pvp(blind_choice) then return false end
    return (blind_choice == 'Small' or blind_choice == 'Big')
        and blind_is_current(blind_choice)
        and not blind_was_upgraded(blind_choice)
end

local function replacement_records()
    if not (G and G.GAME) then return {} end
    G.GAME.hnds_platinum_blind_replacements =
        G.GAME.hnds_platinum_blind_replacements or {}
    return G.GAME.hnds_platinum_blind_replacements
end

local function parse_upgrade_key(key)
    if type(key) ~= 'string' then return nil, nil end
    local ante, blind_choice = key:match('^(-?%d+):([%a_]+)$')
    return tonumber(ante), blind_choice
end

local function excommunicado_active()
    if HNDS and HNDS.excommunicado_effect_active then
        return HNDS.excommunicado_effect_active()
    end
    if not (SMODS and SMODS.find_card) then return false end
    local cards = SMODS.find_card('j_hnds_excommunicado')
    return cards and next(cards) ~= nil
end

HNDS.restore_stale_platinum_blind_slots = function()
    if not (G and G.GAME) then return end
    if not (G.GAME.round_resets and G.GAME.round_resets.blind_choices) then return end

    local ante = current_ante()

    if G.GAME.hnds_platinum_boss_stack_active
        and tonumber(G.GAME.hnds_platinum_boss_stack_ante) ~= ante
        and HNDS.stop_platinum_boss_stack
    then
        HNDS.stop_platinum_boss_stack({
            blind_defeated = true,
            hnds_scope_cleanup = true,
        })
    end

    local choices = G.GAME.round_resets.blind_choices
    local upgrades = upgraded_blinds()
    local records = replacement_records()
    local stale_slots = {}
    local excom_records = G.GAME.hnds_excommunicado_blinds or {}

    local function has_current_choice(slot)
        local key = upgrade_key(slot)
        local excom = excom_records[slot]
        return upgrades[key] or records[key]
            or (type(excom) == 'table' and tonumber(excom.ante) == ante and choices[slot] == excom.boss)
            or choices[slot] == 'bl_mp_nemesis'
            or (HNDS.mp_slot_is_pvp and HNDS.mp_slot_is_pvp(slot))
    end

    for key, was_upgraded in pairs(upgrades) do
        local key_ante, blind_choice = parse_upgrade_key(key)
        if key_ante and key_ante ~= ante then
            if was_upgraded and (blind_choice == 'Small' or blind_choice == 'Big') then
                stale_slots[blind_choice] = true
            end
            upgrades[key] = nil
        end
    end

    for key, record in pairs(records) do
        local key_ante, key_choice = parse_upgrade_key(key)
        local blind_choice = type(record) == 'table' and record.blind_choice or key_choice
        local record_ante = type(record) == 'table' and tonumber(record.ante) or key_ante

        if record_ante and record_ante ~= ante
            and (blind_choice == 'Small' or blind_choice == 'Big')
        then
            if type(record) == 'table' and record.boss then
                stale_slots[blind_choice] = nil
                if not has_current_choice(blind_choice) and choices[blind_choice] == record.boss then
                    choices[blind_choice] = record.original or ('bl_' .. blind_choice:lower())
                end
            end
            records[key] = nil
        end
    end

    if next(stale_slots) and not excommunicado_active() then
        for blind_choice in pairs(stale_slots) do
            local choice = choices[blind_choice]
            local blind = choice and G.P_BLINDS and G.P_BLINDS[choice]
            if blind and blind.boss and not has_current_choice(blind_choice) then
                choices[blind_choice] = 'bl_' .. blind_choice:lower()
            end
        end
    end

    if HNDS.prune_platinum_boss_stack_records then
        HNDS.prune_platinum_boss_stack_records(ante)
    end
end

if type(reset_blinds) == 'function' then
    local reset_blinds_ref = reset_blinds
    function reset_blinds(...)
        local resets = G.GAME and G.GAME.round_resets
        local rollover = resets and resets.blind_states and resets.blind_states.Boss == 'Defeated'
        local results = HNDS.pack(reset_blinds_ref(...))
        if rollover then HNDS.restore_stale_platinum_blind_slots() end
        return (table.unpack or unpack)(results, 1, results.n)
    end
end

if G.UIDEF and type(G.UIDEF.current_blinds) == 'function' then
    local current_blinds_ref = G.UIDEF.current_blinds
    function G.UIDEF.current_blinds(...)
        if G.GAME and not G.GAME.facing_blind then HNDS.restore_stale_platinum_blind_slots() end
        return current_blinds_ref(...)
    end
end

HNDS.platinum_skip_is_locked = function(blind_choice)
    return blind_raiser_active()
        and blind_choice ~= nil
        and blind_was_upgraded(blind_choice)
end

local function set_runtime_button(button, active, callback)
    if not (button and button.config) then return end

    button.config.button = active and callback or nil
    button.config.hover = active
    button.config.colour = active and G.C.RED or G.C.UI.BACKGROUND_INACTIVE
    if active then button.disable_button = nil end

    if button.states then
        if button.states.collide then button.states.collide.can = active end
        if button.states.click then button.states.click.can = active end
        if button.states.hover then button.states.hover.can = active end
    end

    local label = button.children and button.children[1]
    if label and label.config then
        label.config.colour = active and G.C.UI.TEXT_LIGHT or G.C.UI.TEXT_INACTIVE
    end
end

local function set_upgrade_runtime_button(button, active)
    if not (button and button.config) then return end

    button.config.button = 'hnds_upgrade_blind'
    button.config.hnds_upgrade_ready = active == true
    button.config.hover = true
    button.config.colour = active and G.C.RED or G.C.UI.BACKGROUND_INACTIVE
    button.disable_button = nil

    if button.states then
        if button.states.collide then button.states.collide.can = active end
        if button.states.click then button.states.click.can = active end
        if button.states.hover then button.states.hover.can = true end
    end

    local label = button.children and button.children[1]
    if label and label.config then
        label.config.colour = active and G.C.UI.TEXT_LIGHT or G.C.UI.TEXT_INACTIVE
    end
end

local function ui_root_candidates(e, blind_choice)
    local roots = {}

    if e and e.UIBox then
        roots[#roots + 1] = e.UIBox
    end

    local blind_option = G
        and G.blind_select_opts
        and blind_choice
        and G.blind_select_opts[blind_choice:lower()]

    if blind_option then
        roots[#roots + 1] = blind_option
        if blind_option.parent then
            roots[#roots + 1] = blind_option.parent
            if blind_option.parent.config and blind_option.parent.config.object then
                roots[#roots + 1] = blind_option.parent.config.object
            end
        end
    end

    return roots
end

local function get_runtime_element(e, blind_choice, id)
    for _, root in ipairs(ui_root_candidates(e, blind_choice)) do
        if root and root.get_UIE_by_ID then
            local element = root:get_UIE_by_ID(id)
            if element then return element end
        end
    end
    return nil
end

local function slide_blind_tag_out(e, blind_choice)
    local container = get_runtime_element(e, blind_choice, 'tag_container')
    if not container then return end

    local tag = container.config.ref_table
    local sprite = tag and tag.tag_sprite
    if sprite then
        sprite:stop_hover()
        sprite.config.force_focus = nil
        sprite.states.hover.can = false
        sprite.states.collide.can = false
    end

    for _, row in ipairs(container.children) do
        row:set_role({ xy_bond = 'Weak' })
        row:align(0, 10)
    end
end

local function find_ui_object_parent(root, object)
    if not (root and object) then return nil end
    local node = root.UIRoot or root
    if node.config and node.config.object == object then return node end
    for _, child in pairs(node.children or {}) do
        local found = find_ui_object_parent(child, object)
        if found then return found end
    end
    return nil
end

local function blind_option_parent(blind_option)
    if not blind_option then return nil end
    local parent = blind_option.parent
        or (blind_option.config and blind_option.config.major)
    if parent and parent ~= blind_option then return parent end

    return find_ui_object_parent(G and G.blind_select, blind_option)
end

HNDS.sync_platinum_blind_tag_ui = function(e)
    if not (blind_raiser_active() and e and e.config) then return end

    if HNDS.apply_pending_nightmare_shop_upgrade
        and G and G.GAME
        and not G.GAME.hnds_nightmare_shop_upgrade_applying
        and HNDS.apply_pending_nightmare_shop_upgrade()
    then
        return
    end

    local blind_choice = e.config.id
    if not blind_choice then return end

    local upgrade_button = get_runtime_element(
        e,
        blind_choice,
        'hnds_upgrade_blind_button_' .. blind_choice
    )

    local upgraded = blind_was_upgraded(blind_choice)
    local current = blind_is_current(blind_choice)

    set_upgrade_runtime_button(upgrade_button, current and not upgraded)
end

G.FUNCS.hnds_update_skip_blind_button = function(e)
    if not (e and e.config) then return end

    local blind_choice = e.config.hnds_blind_choice
    local active = blind_choice
        and blind_is_current(blind_choice)
        and not blind_was_upgraded(blind_choice)
    set_runtime_button(e, active, 'skip_blind')
end

G.FUNCS.hnds_update_upgrade_blind_button = function(e)
    if not (e and e.config) then return end

    local blind_choice = e.config.hnds_blind_choice
    local active = blind_choice and can_upgrade(blind_choice) or false

    set_upgrade_runtime_button(e, active)

    e.config.hover = true
    if e.states and e.states.hover then e.states.hover.can = true end
    e.config.tooltip = nil
end

local function hnds_valid_blind_choice(key)
    return type(key) == 'string' and G and G.P_BLINDS and G.P_BLINDS[key] ~= nil
end

local function hnds_emergency_boss_choice()
    if not (G and G.P_BLINDS) then return nil end
    local banned = G.GAME and G.GAME.banned_keys or {}
    local normal, showdown = {}, {}
    for key, blind in pairs(G.P_BLINDS) do
        if blind and blind.boss and not banned[key] then
            if blind.boss.showdown then
                showdown[#showdown + 1] = key
            else
                normal[#normal + 1] = key
            end
        end
    end
    table.sort(normal)
    table.sort(showdown)
    return normal[1] or showdown[1]
end

local function hnds_repair_blind_choices_for_ui()
    if not (G and G.GAME and G.GAME.round_resets and G.P_BLINDS) then return end
    local choices = G.GAME.round_resets.blind_choices
    if type(choices) ~= 'table' then return end

    if not hnds_valid_blind_choice(choices.Small) and G.P_BLINDS.bl_small then
        choices.Small = 'bl_small'
    end
    if not hnds_valid_blind_choice(choices.Big) and G.P_BLINDS.bl_big then
        choices.Big = 'bl_big'
    end

    if not hnds_valid_blind_choice(choices.Boss) then
        local previous = G.GAME.hnds_bypass_platinum_reroll_bans
        G.GAME.hnds_bypass_platinum_reroll_bans = true
        local ok, boss = pcall(get_new_boss)
        G.GAME.hnds_bypass_platinum_reroll_bans = previous
        if ok and hnds_valid_blind_choice(boss) then
            choices.Boss = boss
        else
            choices.Boss = hnds_emergency_boss_choice()
        end
    end
end

if type(create_UIBox_blind_select) == 'function' then
    local create_UIBox_blind_select_ref = create_UIBox_blind_select
    function create_UIBox_blind_select(...)
        HNDS.restore_stale_platinum_blind_slots()
        hnds_repair_blind_choices_for_ui()

        if HNDS.apply_pending_nightmare_shop_upgrade then
            HNDS.apply_pending_nightmare_shop_upgrade()
        end

        hnds_repair_blind_choices_for_ui()
        local result = create_UIBox_blind_select_ref(...)

        if HNDS.apply_pending_nightmare_shop_upgrade then
            HNDS.apply_pending_nightmare_shop_upgrade()
        end

        return result
    end
end

if CardArea and CardArea.align_cards and not HNDS._platinum_cardarea_guard then
    HNDS._platinum_cardarea_guard = true
    local hnds_cardarea_align_cards_ref = CardArea.align_cards
    function CardArea:align_cards(...)
        if self.cards == nil then return end
        return hnds_cardarea_align_cards_ref(self, ...)
    end
end

local create_UIBox_blind_tag_ref = create_UIBox_blind_tag

function create_UIBox_blind_tag(blind_choice, run_info, ...)
    if HNDS.mp_slot_is_pvp and HNDS.mp_slot_is_pvp(blind_choice) then
        return create_UIBox_blind_tag_ref(blind_choice, run_info, ...)
    end
    if run_info or (blind_choice ~= 'Small' and blind_choice ~= 'Big') or not blind_raiser_active() then
        return create_UIBox_blind_tag_ref(blind_choice, run_info, ...)
    end
    if blind_was_upgraded(blind_choice) then return end

    G.GAME.round_resets.blind_tags = G.GAME.round_resets.blind_tags or {}
    local tag_key = G.GAME.round_resets.blind_tags[blind_choice]
    if not tag_key then return nil end

    local reward_tag = Tag(tag_key, nil, blind_choice)
    local tag_ui, tag_sprite = reward_tag:generate_UI()

    if tag_sprite and tag_sprite.states then
        if tag_sprite.states.collide then tag_sprite.states.collide.can = true end
        if tag_sprite.states.hover then tag_sprite.states.hover.can = true end
    end

    local upgrade_active = can_upgrade(blind_choice)
    local skip_active = blind_is_current(blind_choice)

    return {
        n = G.UIT.R,
        config = {
            id = 'tag_container',
            ref_table = reward_tag,
            align = 'cm',
        },
        nodes = {
            {
                n = G.UIT.R,
                config = { align = 'tm', minh = 0.65 },
                nodes = {
                    {
                        n = G.UIT.T,
                        config = {
                            text = localize('k_or'),
                            scale = 0.55,
                            colour = G.C.WHITE,
                            shadow = true,
                        },
                    },
                },
            },
            {
                n = G.UIT.R,
                config = {
                    id = 'tag_' .. blind_choice,
                    ref_table = tag_sprite,
                    align = 'cm',
                    r = 0.1,
                    padding = 0.1,
                    minw = 2.2,
                },
                nodes = {
                    {
                        n = G.UIT.R,
                        config = {
                            id = 'tag_desc',
                            align = 'cm',
                            minh = 1,
                        },
                        nodes = { tag_ui },
                    },
                    {
                        n = G.UIT.R,
                        config = {
                            id = 'hnds_skip_blind_button_' .. blind_choice,
                            align = 'cm',
                            colour = skip_active and G.C.RED or G.C.UI.BACKGROUND_INACTIVE,
                            minh = 0.6,
                            minw = 2,
                            maxw = 2,
                            padding = 0.07,
                            r = 0.1,
                            shadow = true,
                            hover = skip_active,
                            one_press = true,
                            button = skip_active and 'skip_blind' or nil,
                            func = 'hnds_update_skip_blind_button',
                            insta_func = true,
                            ref_table = reward_tag,
                            hnds_blind_choice = blind_choice,
                        },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = localize('b_skip_blind'),
                                    scale = 0.4,
                                    colour = skip_active and G.C.UI.TEXT_LIGHT or G.C.UI.TEXT_INACTIVE,
                                },
                            },
                        },
                    },
                    {
                        n = G.UIT.R,
                        config = {
                            id = 'hnds_upgrade_blind_button_' .. blind_choice,
                            align = 'cm',
                            colour = upgrade_active and G.C.RED or G.C.UI.BACKGROUND_INACTIVE,
                            minh = 0.6,
                            minw = 2,
                            maxw = 2,
                            padding = 0.07,
                            r = 0.1,
                            shadow = true,
                            hover = true,

                            one_press = false,
                            button = 'hnds_upgrade_blind',
                            func = 'hnds_update_upgrade_blind_button',
                            insta_func = true,
                            ref_table = reward_tag,
                            hnds_blind_choice = blind_choice,
                        },
                        nodes = {
                            {
                                n = G.UIT.T,
                                config = {
                                    text = localize('hnds_upgrade_blind'),
                                    scale = 0.4,
                                    colour = upgrade_active and G.C.UI.TEXT_LIGHT or G.C.UI.TEXT_INACTIVE,
                                },
                            },
                        },
                    },
                },
            },
        },
    }
end

local function hnds_rebuild_upgraded_blind_option(blind_choice, boss)

    if not (G and G.blind_select) then return end

    local current_option = G.blind_select_opts
        and G.blind_select_opts[blind_choice:lower()]
    local current_parent = blind_option_parent(current_option)
    if not (current_option and current_parent) then return end

    current_option:remove()
    G.blind_select_opts[blind_choice:lower()] = UIBox({
        T = { current_parent.T.x, 0, 0, 0 },
        definition = {
            n = G.UIT.ROOT,
            config = { align = 'cm', colour = G.C.CLEAR },
            nodes = {
                UIBox_dyn_container(
                    { create_UIBox_blind_choice(blind_choice) },
                    false,
                    get_blind_main_colour(boss),
                    mix_colours(G.C.BLACK, get_blind_main_colour(boss), 0.8)
                ),
            },
        },
        config = {
            align = 'bmi',
            offset = { x = 0, y = G.ROOM.T.y + 9 },
            major = current_parent,
            xy_bond = 'Weak',
        },
    })

    local new_option = G.blind_select_opts[blind_choice:lower()]
    current_parent.config.object = new_option
    current_parent.config.object:recalculate()
    new_option.parent = current_parent
    new_option.alignment.offset.y = 0

    HNDS.sync_platinum_blind_tag_ui({
        config = { id = blind_choice },
        UIBox = new_option,
    })
end

HNDS.upgrade_next_blind_from_nightmare = function(requested_blind_choice)
    if not (G and G.GAME and G.GAME.round_resets) then return nil end

    if not blind_raiser_active() then
        return "not_upgradable"
    end

    local states = G.GAME.round_resets.blind_states or {}
    local blind_choice

    if requested_blind_choice == "Small"
        or requested_blind_choice == "Big"
    then
        blind_choice = requested_blind_choice
    else
        for _, choice in ipairs({ 'Small', 'Big' }) do
            if states[choice] == 'Select' then
                blind_choice = choice
                break
            end
        end

        if not blind_choice then
            local on_deck = G.GAME.blind_on_deck
            if on_deck == 'Small' or on_deck == 'Big' then
                blind_choice = on_deck
            elseif on_deck == 'Boss' or states.Boss == 'Select' then
                return "not_upgradable"
            else
                for _, choice in ipairs({ 'Small', 'Big' }) do
                    if states[choice] ~= 'Defeated'
                        and states[choice] ~= 'Skipped'
                    then
                        blind_choice = choice
                        break
                    end
                end
            end
        end
    end

    if HNDS.mp_slot_is_pvp and HNDS.mp_slot_is_pvp(blind_choice) then return "not_upgradable" end
    if not blind_choice then return nil end
    if blind_choice ~= 'Small' and blind_choice ~= 'Big' then
        return "not_upgradable"
    end
    if blind_was_upgraded(blind_choice) or blind_is_finished(blind_choice) then
        return "not_upgradable"
    end

    local choices = G.GAME.round_resets.blind_choices
    if not choices or not choices[blind_choice] then return nil end

    local blind_tags = G.GAME.round_resets.blind_tags or {}
    local reward_tag_key = blind_tags[blind_choice]
    if not reward_tag_key then return nil end

    local reward_tag = Tag(reward_tag_key, nil, blind_choice)
    if not (reward_tag and reward_tag.key) then return nil end

    local boss
    if HNDS.choose_platinum_upgrade_boss then
        boss = HNDS.choose_platinum_upgrade_boss(blind_choice)
    else
        boss = (HNDS.get_new_boss_unforced or get_new_boss)()
    end

    if not (boss and G.P_BLINDS and G.P_BLINDS[boss]) then return nil end

    local preexisting_tags = {}
    for _, tag in ipairs(G.GAME.tags or {}) do
        preexisting_tags[tag] = true
    end
    if reward_tag and reward_tag.key then
        add_tag(reward_tag)
    end

    local granted_tags = {}
    for _, tag in ipairs(G.GAME.tags or {}) do
        if not preexisting_tags[tag] then
            granted_tags[#granted_tags + 1] = tag
        end
    end

    local current_upgrade_key = upgrade_key(blind_choice)
    local actual_upgrade_count = (G.GAME.hnds_blind_upgrades or 0) + 1
    replacement_records()[current_upgrade_key] = {
        ante = current_ante(),
        blind_choice = blind_choice,
        original = choices[blind_choice],
        boss = boss,
        upgrade_index = actual_upgrade_count,
    }

    upgraded_blinds()[current_upgrade_key] = true
    G.GAME.hnds_blind_upgrades = actual_upgrade_count
    choices[blind_choice] = boss
    if HNDS.record_platinum_boss_effect then
        HNDS.record_platinum_boss_effect(boss, current_ante())
    end

    hnds_rebuild_upgraded_blind_option(blind_choice, boss)
    if HNDS.rebuild_platinum_boss_option then HNDS.rebuild_platinum_boss_option() end

    if SMODS and SMODS.calculate_context then
        SMODS.calculate_context({
            hnds_upgrade_blind = true,
            hnds_nightmare_stake_upgrade = true,
            blind_type = blind_choice,
            blind_key = boss,
        })
    end

    for _, tag in ipairs(granted_tags) do
        tag:apply_to_run({ type = 'immediate' })
    end
    for _, tag in ipairs(granted_tags) do
        if tag:apply_to_run({ type = 'new_blind_choice' }) then
            break
        end
    end

    save_run()
    return true
end

HNDS.apply_pending_nightmare_shop_upgrade = function()
    if not (G and G.GAME and G.GAME.hnds_nightmare_shop_upgrade_pending) then
        return false
    end

    if not nightmare_active() then
        G.GAME.hnds_nightmare_shop_upgrade_pending = nil
        G.GAME.hnds_nightmare_shop_upgrade_target = nil
        G.GAME.hnds_nightmare_shop_upgrade_source_ante = nil
        return false
    end

    if G.GAME.hnds_nightmare_shop_upgrade_applying then return false end
    G.GAME.hnds_nightmare_shop_upgrade_applying = true

    local requested_blind_choice = G.GAME.hnds_nightmare_shop_upgrade_target
    local ok, status = pcall(
        HNDS.upgrade_next_blind_from_nightmare,
        requested_blind_choice
    )
    G.GAME.hnds_nightmare_shop_upgrade_applying = nil
    if not ok then error(status) end

    if status == true then
        G.GAME.hnds_nightmare_shop_upgrade_pending = nil
        G.GAME.hnds_nightmare_shop_upgrade_target = nil
        G.GAME.hnds_nightmare_shop_upgrade_source_ante = nil
        play_sound("hnds_curse_used", 1, 0.75)
        return true
    end

    if status == "not_upgradable" then
        G.GAME.hnds_nightmare_shop_upgrade_pending = nil
        G.GAME.hnds_nightmare_shop_upgrade_target = nil
        G.GAME.hnds_nightmare_shop_upgrade_source_ante = nil
    end

    return false
end

G.FUNCS.hnds_upgrade_blind = function(e)
    if not (e and e.config and G and G.GAME) then return end

    local blind_choice = e.config.hnds_blind_choice
    if not blind_choice and type(e.config.id) == 'string' then
        blind_choice = e.config.id:match('hnds_upgrade_blind_button_(Small)')
            or e.config.id:match('hnds_upgrade_blind_button_(Big)')
    end
    if not blind_choice then
        local states = G.GAME.round_resets and G.GAME.round_resets.blind_states or {}
        if states.Small == 'Select' then blind_choice = 'Small'
        elseif states.Big == 'Select' then blind_choice = 'Big'
        elseif G.GAME.blind_on_deck == 'Small' or G.GAME.blind_on_deck == 'Big' then
            blind_choice = G.GAME.blind_on_deck
        end
    end

    if HNDS.mp_slot_is_pvp and HNDS.mp_slot_is_pvp(blind_choice) then return end
    local slot_is_current = blind_is_current(blind_choice)
        or (G.GAME.blind_on_deck == blind_choice)
        or (e.config.hnds_upgrade_ready == true)
    if not blind_raiser_active()
        or not blind_choice
        or (blind_choice ~= 'Small' and blind_choice ~= 'Big')
        or blind_is_finished(blind_choice)
        or blind_was_upgraded(blind_choice)
        or not slot_is_current
    then
        return
    end

    local reward_tag = e.config.ref_table
    if not (reward_tag and reward_tag.key) then
        local tag_key = G.GAME.round_resets
            and G.GAME.round_resets.blind_tags
            and G.GAME.round_resets.blind_tags[blind_choice]
        if tag_key then reward_tag = Tag(tag_key, nil, blind_choice) end
    end
    if not (reward_tag and reward_tag.key) then return end

    local boss
    if HNDS.choose_platinum_upgrade_boss then
        boss = HNDS.choose_platinum_upgrade_boss(blind_choice)
    else
        boss = (HNDS.get_new_boss_unforced or get_new_boss)()
    end

    if not (boss and G.P_BLINDS and G.P_BLINDS[boss]) then return end

    local current_upgrade_key = upgrade_key(blind_choice)
    local actual_upgrade_count = (G.GAME.hnds_blind_upgrades or 0) + 1
    replacement_records()[current_upgrade_key] = {
        ante = current_ante(),
        blind_choice = blind_choice,
        original = G.GAME.round_resets.blind_choices[blind_choice],
        boss = boss,
        upgrade_index = actual_upgrade_count,
    }

    G.GAME.round_resets.blind_choices[blind_choice] = boss

    stop_use()

    upgraded_blinds()[current_upgrade_key] = true
    G.GAME.hnds_blind_upgrades = actual_upgrade_count
    if HNDS.record_platinum_boss_effect then
        HNDS.record_platinum_boss_effect(boss, current_ante())
    end

    set_upgrade_runtime_button(e, false)
    local skip_button = get_runtime_element(e, blind_choice, 'hnds_skip_blind_button_' .. blind_choice)
    set_runtime_button(skip_button, false, 'skip_blind')
    local select_button = get_runtime_element(e, blind_choice, 'select_blind_button')
    if select_button then select_button.disable_button = true end
    slide_blind_tag_out(e, blind_choice)
    local upgrade_sound = G.F_SOUND_THREAD and 'hnds_blind_upgrade_negative' or 'negative'
    play_sound(upgrade_sound, 0.5, 1)

    local preexisting_tags = {}
    for _, tag in ipairs(G.GAME.tags or {}) do
        preexisting_tags[tag] = true
    end

    add_tag(reward_tag)

    local granted_tags = {}
    for _, tag in ipairs(G.GAME.tags or {}) do
        if not preexisting_tags[tag] then
            granted_tags[#granted_tags + 1] = tag
        end
    end

    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.3,
        func = function()
            hnds_rebuild_upgraded_blind_option(blind_choice, boss)
            if HNDS.rebuild_platinum_boss_option then HNDS.rebuild_platinum_boss_option() end

            if SMODS and SMODS.calculate_context then
                SMODS.calculate_context({
                    hnds_upgrade_blind = true,
                    blind_type = blind_choice,
                    blind_key = boss,
                })
            end

            for _, tag in ipairs(granted_tags) do
                tag:apply_to_run({ type = 'immediate' })
            end
            for _, tag in ipairs(granted_tags) do
                if tag:apply_to_run({ type = 'new_blind_choice' }) then
                    break
                end
            end

            save_run()
            return true
        end,
    }))
end
