import os
import re

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    # Replace GetEffect(digit) with GetEffect(EFFECT_digit)
    def replace_digit(match):
        digit = match.group(1)
        if digit.isdigit() and 0 <= int(digit) <= 31:
            return f"GetEffect(EFFECT_{digit})"
        return f"GetEffect(SpellEffIndex({digit}))"
        
    new_content = re.sub(r'GetEffect\(\s*([a-zA-Z0-9_]+)\s*\)', replace_digit, content)

    # Replace GetAuraEffect(..., 0) wait, earlier we saw GetAuraEffect with 3 params
    # We already converted GetAuraEffect(A, B, C, D) but wait!
    # Does GetAuraEffect take SpellEffIndex?
    # Unit.h: AuraEffect* GetAuraEffect(uint32 spellId, uint8 effIndex, ObjectGuid casterGUID = ObjectGuid::Empty) const;
    # It takes uint8! So GetAuraEffect is fine.
    
    # What about other functions? 
    # Unit::GetAuraEffect(AuraType, SpellFamilyNames, flag128, ObjectGuid) -> no effIndex
    # What caused invalid conversion from unsigned char to SpellEffIndex?
    # Probably SpellInfo->Effects[index] or similar. Let's look for ->Effects[
    # wait, SpellInfo->Effects is private in 3.4.3! It's replaced by GetEffect().
    
    if new_content != content:
        with open(filepath, 'w') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, _, files in os.walk('src/server/game/AI/NpcBots/'):
    for file in files:
        if file.endswith('.cpp') or file.endswith('.h'):
            process_file(os.path.join(root, file))
