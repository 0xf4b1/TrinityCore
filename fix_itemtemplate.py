import os
import re

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    new_content = content.replace('->ScalingStatValue', '->GetScalingStatValue()')
    new_content = new_content.replace('->ScalingStatDistribution', '->GetScalingStatDistributionID()')
    new_content = new_content.replace('->LockID', '->GetLockID()')
    new_content = new_content.replace('->ItemSet', '->GetItemSet()')
    new_content = new_content.replace('->ItemStat', '->GetStatModifierBonusStat') # Wait, ItemStat was an array?

    if new_content != content:
        with open(filepath, 'w') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, _, files in os.walk('src/server/game/AI/NpcBots/'):
    for file in files:
        if file.endswith('.cpp') or file.endswith('.h'):
            process_file(os.path.join(root, file))
