import os
import glob
import re

replacements = {
    "SPELL_ATTR0_HIDDEN_CLIENTSIDE": "0",
    "SPELL_ATTR2_CAN_TARGET_NOT_IN_LOS": "SPELL_ATTR2_IGNORE_LINE_OF_SIGHT",
    "SPELL_ATTR2_CAN_TARGET_DEAD": "SPELL_ATTR2_ALLOW_DEAD_TARGET",
    "SPELL_INTERRUPT_FLAG_MOVEMENT": "SpellInterruptFlags::Movement",
    "SPELL_ATTR0_CASTABLE_WHILE_SITTING": "SPELL_ATTR0_ALLOW_WHILE_SITTING",
    "AURA_INTERRUPT_FLAG_NOT_SEATED": "SpellAuraInterruptFlags::Standing",
    "SPELL_ATTR0_REQ_AMMO": "0",
    "SPELL_ATTR0_ABILITY": "SPELL_ATTR0_IS_ABILITY",
    "SPELL_ATTR7_DISPEL_CHARGES": "SPELL_ATTR7_DISPEL_REMOVES_CHARGES",
    "REACTIVE_HUNTER_PARRY": "0",
    "SPELL_INTERRUPT_FLAG_ABORT_ON_DMG": "SpellInterruptFlags::DamageCancels",
    "AURA_INTERRUPT_FLAG_SPELL_ATTACK": "SpellAuraInterruptFlags::Attacking",
    "AURA_INTERRUPT_FLAG_MELEE_ATTACK": "SpellAuraInterruptFlags::Attacking",
    "AURA_INTERRUPT_FLAG_NOT_ABOVEWATER": "SpellAuraInterruptFlags::AboveWater",
    "AURA_INTERRUPT_FLAG_MOUNT": "SpellAuraInterruptFlags::Mount",
    "GetBotMgr()->GetBotMgr()": "GetBotMgr()",
    "GetBotMgr()()": "GetBotMgr()"
}

directory = "/home/fabi/TrinityCore/src/server/game/AI/NpcBots/"
for file_path in glob.glob(directory + "*.cpp") + glob.glob(directory + "*.h"):
    with open(file_path, "r") as f:
        content = f.read()

    original_content = content
    for old, new in replacements.items():
        # Only replace word boundaries except for special cases like ->GetBotMgr()
        if old == "GetBotMgr()->GetBotMgr()":
            content = content.replace(old, new)
        elif old == "GetBotMgr()()":
            content = content.replace(old, new)
        else:
            content = re.sub(r'\b' + old + r'\b', new, content)

    # Some AURA_INTERRUPT_FLAG combinations need fixing
    content = content.replace("SpellAuraInterruptFlags::Attacking | SpellAuraInterruptFlags::Attacking", "SpellAuraInterruptFlags::Attacking")

    if content != original_content:
        print("Updated " + file_path)
        with open(file_path, "w") as f:
            f.write(content)
