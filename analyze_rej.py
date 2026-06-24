import os
import glob

def parse_rej(rej_path):
    with open(rej_path, 'r', encoding='utf-8') as f:
        lines = f.read().splitlines()
    hunks = 0
    for line in lines:
        if line.startswith('@@'):
            hunks += 1
    return hunks

rej_files = glob.glob('**/*.rej', recursive=True)
results = []
for f in rej_files:
    results.append((f, parse_rej(f)))

results.sort(key=lambda x: x[1], reverse=True)
for f, hunks in results:
    print(f"{hunks} hunks in {f}")
