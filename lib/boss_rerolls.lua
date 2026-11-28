-- A stored reroll is a run resource, not a synthetic voucher. Free uses never
-- change Director's Cut's paid-use flag. Slot targeting also works without VT.
local unpack_values = table.unpack or unpack

function HNDS.free_boss_rerolls()
    if not (HNDS.vanilla_tweak_enabled('tag_boss') and G and G.GAME) then return 0 end
    local count = tonumber(G.GAME.hnds_free_boss_rerolls) or 0
    if count ~= count or count == math.huge or count < 0 then return 0 end
    return math.floor(count)
end

local function open_slot(slot)
    local state = G.GAME.round_resets.blind_states[slot]
    return state ~= 'Current' and state ~= 'Defeated' and state ~= 'Skipped' and state ~= 'Hide'
end

local function pvp_slot(slot)
    return G.GAME.round_resets.blind_choices[slot] == 'bl_mp_nemesis'
        or (HNDS.mp_slot_is_pvp and HNDS.mp_slot_is_pvp(slot))
end

function HNDS.boss_reroll_target()
    local game = G and G.GAME
    local resets = game and game.round_resets
    if not (resets and resets.blind_choices and resets.blind_states) or game.facing_blind then return end
    local upcoming
    for _, slot in ipairs({'Small', 'Big', 'Boss'}) do
        if resets.blind_states[slot] == 'Select' then upcoming = slot; break end
    end
    upcoming = upcoming or game.blind_on_deck
    if upcoming and pvp_slot(upcoming) then return end
    local key = upcoming and resets.blind_choices[upcoming]
    if upcoming and open_slot(upcoming) and G.P_BLINDS[key] and G.P_BLINDS[key].boss then
        return upcoming
    end
    if open_slot('Boss') and not pvp_slot('Boss') then return 'Boss' end
end

local function paid_available()
    local game = G.GAME
    local vouchers = game.used_vouchers or {}
    return vouchers.v_retcon or (vouchers.v_directors_cut and not game.round_resets.boss_rerolled)
end

function HNDS.can_reroll_upcoming_boss()
    if not (G and G.GAME and G.STATES and G.STATE == G.STATES.BLIND_SELECT)
        or G.OVERLAY_MENU or G.GAME.PACK_INTERRUPT or G.GAME.facing_blind
    then return false end
    -- The engine keeps inactive locks such as wipe=false in this table.
    for _, locked in pairs(G.CONTROLLER and G.CONTROLLER.locks or {}) do
        if locked then return false end
    end
    if not HNDS.boss_reroll_target() then return false end
    if HNDS.free_boss_rerolls() > 0 then return true end
    return paid_available() and (G.GAME.dollars - (G.GAME.bankrupt_at or 0)) >= 10 or false
end

local function current_upgrade(slot)
    local game = G.GAME
    local ante = tonumber(game.round_resets.ante) or 0
    return (game.hnds_platinum_blind_replacements or {})[tostring(ante)..':'..slot]
end

local function upgrade_candidate(key, slot, ante)
    local map = HNDS.PLATINUM_STACKABLE_BLINDS or {}
    if not map[key] or key == 'bl_wall' or key == 'bl_needle' then return false end
    local game = G.GAME
    local old = game.round_resets.blind_choices[slot]
    local hooks, seen = {}, {}
    local function add(hook)
        if hook and not seen[hook] then seen[hook] = true; hooks[#hooks+1] = hook end
    end
    local base = game.round_resets.blind_choices.Boss
    add(map[base])
    if base == 'bl_hnds_blind_devil' or base == 'blind_devil' then
        if HNDS.prepare_devil_encounter then HNDS.prepare_devil_encounter() end
        for _, hook in ipairs(game.hnds_devil_bosses or {}) do add(hook) end
    end
    local stack = (game.hnds_platinum_boss_stacks or {})[tostring(ante)]
    for _, effect in ipairs(stack and stack.effects or {}) do
        -- Replace this slot's contribution; don't accumulate obsolete effects.
        if effect ~= old then add(map[effect]) end
    end
    local reservations = (game.hnds_platinum_upgrade_reservations or {})[tostring(ante)] or {}
    for other_slot, boss in pairs(reservations) do
        if other_slot ~= slot then
            if boss == key then return false end
            add(map[boss])
        end
    end
    if seen[map[key]] then return false end
    return not (HNDS.devil_combo_invalid and HNDS.devil_combo_invalid(hooks, map[key]))
end

local function choose_slot_boss(slot)
    if slot == 'Boss' then return get_new_boss() end
    local game = G.GAME
    local ante = tonumber(game.round_resets.ante) or 1
    local used, pool, lowest = {}, {}, math.huge
    for _, key in pairs(game.round_resets.blind_choices) do used[key] = true end
    local upgraded = current_upgrade(slot)
    for key, blind in pairs(G.P_BLINDS) do
        local boss = blind.boss
        local eligible = type(boss) == 'table' and not boss.showdown and key ~= 'bl_mp_nemesis'
            and not used[key] and not (game.banned_keys or {})[key]
            and ante >= (tonumber(boss.min) or 1) and ante <= (tonumber(boss.max) or math.huge)
            and type(blind.pos) == 'table' and blind.mult
        if eligible and type(blind.in_pool) == 'function' then
            local ok, result = pcall(SMODS.add_to_pool or blind.in_pool, blind)
            eligible = ok and not not result
        end
        if eligible and upgraded then eligible = upgrade_candidate(key, slot, ante) end
        if eligible then
            local uses = tonumber((game.bosses_used or {})[key]) or 0
            if uses < lowest then pool, lowest = {}, uses end
            if uses == lowest then pool[#pool+1] = key end
        end
    end
    if #pool == 0 then return end
    table.sort(pool)
    return pseudorandom_element(pool, pseudoseed('hnds_boss_reroll_'..ante..'_'..slot..'_'
        ..tostring((game.hnds_boss_reroll_serial or 0)+1)))
end

local function update_slot_records(slot, old, key)
    local game = G.GAME
    local ante = tonumber(game.round_resets.ante) or 0
    local replacement = current_upgrade(slot)
    if replacement and replacement.boss == old then
        replacement.boss = key
        local reservations = (game.hnds_platinum_upgrade_reservations or {})[tostring(ante)]
        if reservations then reservations[slot] = key end
        local stack = (game.hnds_platinum_boss_stacks or {})[tostring(ante)]
        if stack then
            for i, effect in ipairs(stack.effects or {}) do
                if effect == old then stack.effects[i] = key end
            end
        end
    end
    local excom = (game.hnds_excommunicado_blinds or {})[slot]
    if not replacement and excom and tonumber(excom.ante) == ante and excom.boss == old then
        excom.boss = key
    end
    -- Keep linked Excommunicado originals intact when rerolling an upgrade.
end

local function rebuild_option(slot, animate)
    local opts = G.blind_select_opts
    local old = opts and opts[slot:lower()]
    local parent = old and old.parent
    if not (G.blind_select and parent and parent.config) then return end
    local key = G.GAME.round_resets.blind_choices[slot]
    local colour = get_blind_main_colour(key)
    local replacement = UIBox({
        T = {parent.T.x, 0, 0, 0},
        definition = {n=G.UIT.ROOT, config={align='cm', colour=G.C.CLEAR}, nodes={
            UIBox_dyn_container({create_UIBox_blind_choice(slot)}, false,
                colour, mix_colours(G.C.BLACK, colour, 0.8)),
        }},
        config = {align='bmi', offset={x=0,y=animate and (G.ROOM.T.y + 9) or 0},
            major=parent, xy_bond='Weak'},
    })
    old:remove()
    opts[slot:lower()] = replacement
    parent.config.object = replacement
    replacement.parent = parent
    replacement:recalculate()
    -- Start below the screen, then let the native weak bond slide it back up.
    if animate then replacement.alignment.offset.y = 0 end
    if HNDS.sync_platinum_blind_tag_ui then
        HNDS.sync_platinum_blind_tag_ui({config={id=slot}, UIBox=replacement})
    end
    return replacement
end

local reroll_ref = G.FUNCS.reroll_boss
G.FUNCS.reroll_boss = function(e, ...)
    -- With the Boss Tag tweak disabled, keep its immediate vanilla behavior.
    if G.from_boss_tag then return reroll_ref(e, ...) end
    if not HNDS.can_reroll_upcoming_boss() then return false end
    local game, slot = G.GAME, HNDS.boss_reroll_target()
    local old = game.round_resets.blind_choices[slot]
    local locks = G.CONTROLLER.locks
    locks.boss_reroll = true
    local ok, key = pcall(choose_slot_boss, slot)
    if not ok then locks.boss_reroll = nil; error(key, 0) end
    if G.GAME ~= game or not (key and G.P_BLINDS[key] and G.P_BLINDS[key].boss)
        or (slot ~= 'Boss' and key == old) then
        locks.boss_reroll = nil
        return false
    end
    -- Commit atomically before UI animation. Repeated clicks cannot spend twice.
    local free = HNDS.free_boss_rerolls()
    if free > 0 then
        game.hnds_free_boss_rerolls = free - 1
    else
        game.round_resets.boss_rerolled = true
        ease_dollars(-10, true)
    end
    game.hnds_boss_reroll_serial = (game.hnds_boss_reroll_serial or 0)+1
    game.round_resets.blind_choices[slot] = key
    if slot ~= 'Boss' then
        game.bosses_used = game.bosses_used or {}
        game.bosses_used[key] = (game.bosses_used[key] or 0)+1
        update_slot_records(slot, old, key)
    end
    stop_use()
    save_run()
    local selection, options = G.blind_select, G.blind_select_opts
    local option = options and options[slot:lower()]
    local released = false
    local function release_lock()
        -- A stale callback must never unlock a later reroll.
        if not released then locks.boss_reroll = nil; released = true end
        return true
    end
    local function same_selection()
        return G.STATE == G.STATES.BLIND_SELECT and not game.facing_blind
            and selection and G.blind_select == selection
            and options and G.blind_select_opts == options
            and option and options[slot:lower()] == option
    end
    local function guarded(action)
        return function()
            if released then return true end
            if G.GAME ~= game then return release_lock() end
            local ok, err = pcall(action)
            if not ok then release_lock(); error(err, 0) end
            return true
        end
    end
    -- Match vanilla: slide the old panel down, replace it after 0.3 seconds,
    -- then keep input locked for the new panel's 0.5-second return.
    G.E_MANAGER:add_event(Event({
        trigger='immediate',
        func=guarded(function()
            if same_selection() then
                play_sound('other1')
                option:set_role({xy_bond='Weak'})
                option.alignment.offset.y = 20
            end
        end),
    }))
    G.E_MANAGER:add_event(Event({
        trigger='after', delay=0.3,
        func=guarded(function()
            local animated
            if same_selection() then
                animated = rebuild_option(slot, true)
                -- Only the rerolled panel slides; refresh the linked boss's
                -- stacked-effect description without pretending it was rerolled.
                if slot ~= 'Boss' and current_upgrade(slot) then rebuild_option('Boss') end
            end
            if animated then
                G.E_MANAGER:add_event(Event({
                    trigger='after', delay=0.5, blocking=false, blockable=false,
                    func=release_lock,
                }))
            else
                release_lock()
            end
            for _, tag in ipairs(game.tags or {}) do
                if tag:apply_to_run({type='new_blind_choice'}) then break end
            end
            save_run()
        end),
    }))
    return true
end

G.FUNCS.reroll_boss_button = function(e)
    local active = HNDS.can_reroll_upcoming_boss()
    e.config.colour = active and G.C.RED or G.C.UI.BACKGROUND_INACTIVE
    e.config.button = active and 'reroll_boss' or nil
    for _, row in pairs(e.children or {}) do
        local text = row.children and row.children[1]
        if text and text.config then text.config.shadow = active end
    end
end

local function button_signature()
    local vouchers = G.GAME.used_vouchers or {}
    return tostring(HNDS.free_boss_rerolls())..':'..tostring(vouchers.v_directors_cut)
        ..':'..tostring(vouchers.v_retcon)
end

local function button_definition()
    local free = HNDS.free_boss_rerolls()
    local vouchers = G.GAME.used_vouchers or {}
    local nodes = {}
    if free > 0 or vouchers.v_directors_cut or vouchers.v_retcon then
        local labels
        if free > 0 then
            labels = {localize('b_reroll_boss')..' 0'..localize('$'),
                localize{type='variable', key=free == 1 and 'hnds_boss_reroll_left' or 'hnds_boss_rerolls_left', vars={free}}}
        else
            labels = {localize('b_reroll_boss')..' 10'..localize('$')}
        end
        nodes[1] = UIBox_button{label=labels, button='reroll_boss', func='reroll_boss_button',
            minw=2.7, minh=0.8, scale=0.4}
    end
    return {n=G.UIT.ROOT, config={align='cm',colour=G.C.CLEAR,padding=0}, nodes=nodes}
end

function HNDS.create_boss_reroll_control()
    -- Prompt children must all be rows. A bare object is laid out horizontally:
    -- its width is added to the text rows, displacing the entire centered prompt.
    return {n=G.UIT.R, config={align='cm',padding=0}, nodes={{
        n=G.UIT.O, config={
            id='hnds_boss_reroll_control', hnds_signature=button_signature(),
            object=UIBox{definition=button_definition(), config={align='cm',offset={x=0,y=0}}},
        },
    }}}
end

-- Refresh just the embedded control, never destroy the blind prompt during a
-- click or a tag animation. Hidden holder permits tags acquired without vouchers.
local update_ref = Game.update
function Game:update(...)
    local result = HNDS.pack(update_ref(self, ...))
    local prompt = G.blind_prompt_box
    local holder = prompt and prompt:get_UIE_by_ID('hnds_boss_reroll_control')
    if holder and G.GAME and not holder.config.hnds_refresh_pending
        and holder.config.hnds_signature ~= button_signature()
    then
        local game = G.GAME
        holder.config.hnds_refresh_pending = true
        G.E_MANAGER:add_event(Event({
            trigger='after', delay=0, blocking=false, blockable=false,
            func=function()
                holder.config.hnds_refresh_pending = nil
                if G.GAME ~= game or G.blind_prompt_box ~= prompt
                    or prompt:get_UIE_by_ID('hnds_boss_reroll_control') ~= holder then return true end
                local object = UIBox{definition=button_definition(),
                    config={align='cm',offset={x=0,y=0},parent=holder}}
                holder.config.object:remove()
                holder.config.object = object
                holder.config.hnds_signature = button_signature()
                prompt:recalculate()
                return true
            end,
        }))
    end
    return unpack_values(result, 1, result.n)
end
