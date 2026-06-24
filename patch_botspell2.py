import re

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botspell.cpp', 'r') as f:
    content = f.read()

replacements = [
    (r'SPELL_ATTR3_IGNORE_HIT_RESULT', r'SPELL_ATTR3_ALWAYS_HIT'),
    (r'SPELL_ATTR0_CASTABLE_WHILE_DEAD', r'SPELL_ATTR0_ALLOW_CAST_WHILE_DEAD'),
    (r'sinfo->AttributesEx \|= SPELL_ATTR1_UNAFFECTED_BY_SCHOOL_IMMUNE;', r'sinfo->AttributesEx2 |= SPELL_ATTR2_NO_SCHOOL_IMMUNITIES;'),
    (r' \| SPELL_ATTR1_UNAFFECTED_BY_SCHOOL_IMMUNE', r''),
    (r'SPELL_ATTR5_USABLE_WHILE_STUNNED', r'SPELL_ATTR5_ALLOW_WHILE_STUNNED'),
    (r'SPELL_ATTR5_USABLE_WHILE_CONFUSED', r'SPELL_ATTR5_ALLOW_WHILE_CONFUSED'),
    (r'SPELL_ATTR5_USABLE_WHILE_FEARED', r'SPELL_ATTR5_ALLOW_WHILE_FLEEING'),
    (r'SPELL_ATTR0_DONT_AFFECT_SHEATH_STATE', r'SPELL_ATTR0_DO_NOT_SHEATH'),
    (r'SPELL_ATTR3_NO_DONE_BONUS', r'SPELL_ATTR3_IGNORE_CASTER_MODIFIERS'),
    (r'sinfo->Attributes \|= SPELL_ATTR0_IS_REPLENISHMENT;', r'// sinfo->Attributes |= SPELL_ATTR0_IS_REPLENISHMENT;'),
    (r'SPELL_ATTR1_DRAIN_ALL_POWER', r'SPELL_ATTR1_USE_ALL_MANA'),
    (r'sinfo->AttributesEx4 \|= SPELL_ATTR4_NOT_CHECK_SELFCAST_POWER;', r'// sinfo->AttributesEx4 |= SPELL_ATTR4_NOT_CHECK_SELFCAST_POWER;'),
    (r'SPELL_ATTR5_DONT_TURN_DURING_CAST', r'SPELL_ATTR5_AI_DOESNT_FACE_TARGET'),
    (r'sinfo->AttributesEx6 \|= SPELL_ATTR6_CAN_TARGET_POSSESSED_FRIENDS;', r'// sinfo->AttributesEx6 |= SPELL_ATTR6_CAN_TARGET_POSSESSED_FRIENDS;'),
    (r'SPELL_ATTR1_CANT_TARGET_SELF', r'SPELL_ATTR1_EXCLUDE_CASTER'),
    (r'SPELL_ATTR4_DONT_REMOVE_IN_ARENA', r'SPELL_ATTR4_IGNORE_DEFAULT_ARENA_RESTRICTIONS'),
    (r'SPELL_ATTR7_CONSOLIDATED_RAID_BUFF', r'SPELL_ATTR7_TREAT_AS_RAID_BUFF'),
    (r' \| SPELL_ATTR2_UNK22', r''),
    (r'sinfo->AttributesEx5 \|= SPELL_ATTR5_HASTE_AFFECT_DURATION;', r'sinfo->AttributesEx8 |= SPELL_ATTR8_HASTE_AFFECTS_DURATION;'),
]

for old, new in replacements:
    content = re.sub(old, new, content)

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botspell.cpp', 'w') as f:
    f.write(content)

print("Patch 2 applied successfully.")
