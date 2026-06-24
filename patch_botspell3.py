import re

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botspell.cpp', 'r') as f:
    content = f.read()

replacements = [
    (r'SPELL_ATTR0_CASTABLE_WHILE_MOUNTED', r'SPELL_ATTR0_ALLOW_WHILE_MOUNTED'),
    (r'SPELL_ATTR0_NOT_SHAPESHIFT', r'SPELL_ATTR0_NOT_SHAPESHIFTED'),
    (r'SPELL_ATTR0_HIDE_IN_COMBAT_LOG', r'SPELL_ATTR0_DO_NOT_LOG'),
    (r'SPELL_ATTR0_CANT_USED_IN_COMBAT', r'SPELL_ATTR0_NOT_IN_COMBAT_ONLY_PEACEFUL'),
    (r'SPELL_ATTR1_NOT_BREAK_STEALTH', r'SPELL_ATTR0_CU_DONT_BREAK_STEALTH'),
    (r'SPELL_ATTR0_UNK11', r'SPELL_ATTR9_UNK11'),
    (r'SPELL_ATTR1_DONT_REFRESH_DURATION_ON_RECAST', r'SPELL_ATTR1_AURA_UNIQUE'),
    (r'SPELL_ATTR2_UNK1', r'SPELL_ATTR9_UNK1'),
    (r'SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION', r'SPELL_ATTR0_SCALES_WITH_CREATURE_LEVEL'),
    (r'SPELL_ATTR1_UNAFFECTED_BY_SCHOOL_IMMUNE', r'SPELL_ATTR2_NO_SCHOOL_IMMUNITIES'),
    (r'SPELL_ATTR0_IS_REPLENISHMENT', r'SPELL_ATTR0_CU_DEPRECATED_NEGATIVE_EFF0'), # or just remove it
    (r'sinfo->CategoryEntry = nullptr;', r'sinfo->CategoryId = 0;'),
    (r'sinfo->AuraInterruptFlags = 0;', r'sinfo->AuraInterruptFlags = SpellAuraInterruptFlags::None;'),
    (r'sinfo->AuraInterruptFlags = 0x0;', r'sinfo->AuraInterruptFlags = SpellAuraInterruptFlags::None;'),
    (r'sinfo->AuraInterruptFlags = 0x[0-9A-Fa-f]+;', r'sinfo->AuraInterruptFlags = SpellAuraInterruptFlags::None;'), # catch any remaining
    (r'SPELL_ATTR6_CASTABLE_WHILE_ON_VEHICLE', r'SPELL_ATTR6_ALLOW_WHILE_RIDING_VEHICLE'),
    (r'SPELL_ATTR3_NO_INITIAL_AGGRO', r'SPELL_ATTR2_NO_INITIAL_THREAT'),
    (r'SPELL_ATTR1_DONT_DISPLAY_IN_AURA_BAR', r'SPELL_ATTR1_NO_AURA_ICON'),
    (r'SPELL_ATTR4_FIXED_DAMAGE', r'SPELL_ATTR4_IGNORE_DAMAGE_TAKEN_MODIFIERS'),
]

for old, new in replacements:
    content = re.sub(old, new, content)

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botspell.cpp', 'w') as f:
    f.write(content)

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botwanderful.cpp', 'r') as f:
    content = f.read()
content = re.sub(r'BOT_MAX_LEVEL', r'MAX_LEVEL', content)
with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/botwanderful.cpp', 'w') as f:
    f.write(content)

with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/bpet_warlock.cpp', 'r') as f:
    content = f.read()
content = re.sub(r'GetSpellInfo\(GetSpell\(BLOOD_PACT_1\)\)', r'GetSpellInfo(GetSpell(BLOOD_PACT_1), DIFFICULTY_NONE)', content)
with open('/home/fabi/TrinityCore/src/server/game/AI/NpcBots/bpet_warlock.cpp', 'w') as f:
    f.write(content)

print("Patch 3 applied successfully.")
