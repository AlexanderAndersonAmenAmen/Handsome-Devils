if HNDS.vanilla_tweak_enabled('tag_boss') then
    SMODS.Tag:take_ownership('boss', {
        config = {type='immediate'},
        loc_txt = {name='Boss Tag', text={
            'Gain {C:attention}1{} free',
            '{C:attention}Boss{} {C:green}Reroll{}',
        }},
        loc_vars = function() return {vars={}} end,
        apply = function(self, tag, context)
            -- Also recognize an untriggered vanilla tag restored from a save.
            if tag.triggered or (context.type ~= 'immediate' and context.type ~= 'new_blind_choice') then return end
            tag.triggered = true
            -- Tag:save persists ability, but not triggered. Persist the claim
            -- before animating so saving/reloading during the pop cannot dupe it.
            tag.ability = tag.ability or {}
            if not tag.ability.hnds_boss_reroll_claimed then
                tag.ability.hnds_boss_reroll_claimed = true
                G.GAME.hnds_free_boss_rerolls = HNDS.free_boss_rerolls()+1
            end
            tag:yep('+1', G.C.GREEN, function() return true end)
            save_run()
            return true
        end,
    }, true)
end

if HNDS.vanilla_tweak_enabled('tag_ethereal') then
    SMODS.Tag:take_ownership('ethereal', {
        loc_txt = {name='Ethereal Tag', text={
            'Gives a free',
            '{C:spectral}Jumbo Spectral Pack',
        }},
        loc_vars = function(self, info_queue)
            if info_queue and G.P_CENTERS.p_spectral_jumbo_1 then
                info_queue[#info_queue+1] = G.P_CENTERS.p_spectral_jumbo_1
            end
            return {vars={}}
        end,
    }, true)
end
