import re

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botspell.cpp', 'r') as f:
    content = f.read()

replacements = [
    (r'PROC_FLAG_DONE_SPELL_MELEE_DMG_CLASS', r'PROC_FLAG_DEAL_MELEE_ABILITY'),
    (r'PROC_FLAG_DONE_MELEE_AUTO_ATTACK', r'PROC_FLAG_DEAL_MELEE_SWING'),
    (r'SPELL_ATTR1_CANT_BE_REFLECTED', r'SPELL_ATTR1_NO_REFLECTION'),
    (r'SPELL_ATTR1_CANT_BE_REDIRECTED', r'SPELL_ATTR1_NO_REDIRECTION'),
    (r'SPELL_ATTR3_DISABLE_PROC', r'SPELL_ATTR3_NOT_A_PROC'),
    (r'sinfo->InterruptFlags = (0x[0-9A-F]+|[0-9]+);', r'sinfo->InterruptFlags = SpellInterruptFlags(\1);'),
    (r'sinfo->AuraInterruptFlags = AURA_INTERRUPT_FLAG_DIRECT_DAMAGE;', r'sinfo->AuraInterruptFlags = SpellAuraInterruptFlags::Damage;'),
    (r'TARGET_UNIT_CONE_ENEMY_104', r'TARGET_UNIT_CONE_ENEMY_24'),
    (r'sinfo->AuraInterruptFlags = AURA_INTERRUPT_FLAG_CHANGE_MAP;', r'sinfo->AuraInterruptFlags = SpellAuraInterruptFlags::None;'),
    (r'SPELL_ATTR0_IMPOSSIBLE_DODGE_PARRY_BLOCK', r'SPELL_ATTR0_NO_ACTIVE_DEFENSE'),
    (r'SPELL_ATTR0_NEGATIVE_1', r'SPELL_ATTR0_AURA_IS_DEBUFF'),
    (r'SPELL_ATTR2_NOT_RESET_AUTO_ACTIONS', r'SPELL_ATTR2_DO_NOT_RESET_COMBAT_TIMERS'),
    (r'sinfo->AttributesEx4 \|= SPELL_ATTR4_IGNORE_RESISTANCES;', r'// sinfo->AttributesEx4 |= SPELL_ATTR4_IGNORE_RESISTANCES;'),
    (r'sinfo->AuraInterruptFlags = 0x0;', r'sinfo->AuraInterruptFlags = SpellAuraInterruptFlags::None;'),
    (r'sinfo->AttributesEx3 \|= SPELL_ATTR3_NO_INITIAL_AGGRO', r'sinfo->AttributesEx2 |= SPELL_ATTR2_NO_INITIAL_THREAT'),
    (r'SPELL_ATTR5_START_PERIODIC_AT_APPLY', r'SPELL_ATTR5_EXTRA_INITIAL_PERIOD'),
    (r'sinfo->CategoryEntry = nullptr;', r'sinfo->CategoryId = 0;'),
    (r'SPELL_ATTR6_CAN_TARGET_INVISIBLE', r'SPELL_ATTR6_CAN_TARGET_UNTARGETABLE'),
    (r'SPELL_ATTR0_CAST_TRACK_TARGET', r'SPELL_ATTR0_TRACK_TARGET_IN_CAST_PLAYER_ONLY'),
    (r'SPELL_ATTR0_DISABLED_WHILE_ACTIVE', r'SPELL_ATTR0_COOLDOWN_ON_EVENT'),
    (r'SPELL_ATTR4_NOT_STEALABLE', r'SPELL_ATTR4_CANNOT_BE_STOLEN'),
    (r'SPELL_ATTR0_OUTDOORS_ONLY', r'SPELL_ATTR0_ONLY_OUTDOORS'),
    (r'SPELL_ATTR3_ONLY_TARGET_PLAYERS', r'SPELL_ATTR3_ONLY_ON_PLAYER'),
    (r'sinfo->ProcFlags = 0;', r'sinfo->ProcFlags[0] = 0; sinfo->ProcFlags[1] = 0;'),
    (r'SPELL_ATTR1_CHANNEL_TRACK_TARGET', r'SPELL_ATTR1_TRACK_TARGET_IN_CHANNEL'),
    (r'SPELL_ATTR3_UNK15', r'SPELL_ATTR3_NORMAL_RANGED_ATTACK'),
    (r'SPELL_ATTR1_CHANNELED_2', r'SPELL_ATTR1_IS_SELF_CHANNELLED'),
    (r'SPELL_ATTR0_HEARTBEAT_RESIST_CHECK', r'SPELL_ATTR0_HEARTBEAT_RESIST'),
]

for old, new in replacements:
    content = re.sub(old, new, content)

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botspell.cpp', 'w') as f:
    f.write(content)

print("Patch applied successfully.")
