import os
import re

replacements = {
    '->ScalingStatValue': '->GetScalingStatValue()',
    '->ScalingStatDistribution': '->GetScalingStatDistributionID()',
    '->LockID': '->GetLockID()',
    '->ItemSet': '->GetItemSet()',
    '->AllowableClass': '->GetAllowableClass()',
    '.ScalingStatValue': '.GetScalingStatValue()',
    '.ScalingStatDistribution': '.GetScalingStatDistributionID()',
    '.LockID': '.GetLockID()',
    '.ItemSet': '.GetItemSet()',
    '.AllowableClass': '.GetAllowableClass()',
}

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    new_content = content
    for old, new in replacements.items():
        new_content = new_content.replace(old, new)

    if new_content != content:
        with open(filepath, 'w') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, _, files in os.walk('src/server/game/AI/NpcBots/'):
    for file in files:
        if file.endswith('.cpp') or file.endswith('.h'):
            process_file(os.path.join(root, file))
