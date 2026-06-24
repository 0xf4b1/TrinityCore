import os
import glob
import difflib

def parse_rej(rej_path):
    with open(rej_path, 'r', encoding='utf-8') as f:
        lines = f.read().splitlines()
    
    hunks = []
    current_hunk = None
    for line in lines:
        if line.startswith('@@'):
            if current_hunk:
                hunks.append(current_hunk)
            current_hunk = {'minus': [], 'plus': []}
        elif current_hunk is not None:
            if line.startswith('-'):
                current_hunk['minus'].append(line[1:])
            elif line.startswith('+'):
                current_hunk['plus'].append(line[1:])
            elif line.startswith(' '):
                current_hunk['minus'].append(line[1:])
                current_hunk['plus'].append(line[1:])
    if current_hunk:
        hunks.append(current_hunk)
    return hunks

def fuzzy_find(file_lines, minus_lines):
    if not minus_lines: return -1, 0.0
    best_ratio = 0.0
    best_idx = -1
    window_size = len(minus_lines)
    
    # Fast exact match first
    for i in range(len(file_lines) - window_size + 1):
        match = True
        for j in range(window_size):
            if file_lines[i+j] != minus_lines[j]:
                match = False
                break
        if match:
            return i, 1.0

    # Fast fuzzy search
    target_str = '\n'.join(minus_lines)
    for i in range(len(file_lines) - window_size + 1):
        window_str = '\n'.join(file_lines[i:i+window_size])
        ratio = difflib.SequenceMatcher(None, target_str, window_str).quick_ratio()
        if ratio > 0.65:
            real_ratio = difflib.SequenceMatcher(None, target_str, window_str).ratio()
            if real_ratio > best_ratio:
                best_ratio = real_ratio
                best_idx = i
                if best_ratio > 0.95:
                    break
    return best_idx, best_ratio

def apply_rej_files():
    rej_files = glob.glob('**/*.rej', recursive=True)
    for rej_path in rej_files:
        target_path = rej_path[:-4]
        if not os.path.exists(target_path):
            continue
            
        with open(target_path, 'r', encoding='utf-8') as f:
            file_lines = f.read().splitlines()
            
        hunks = parse_rej(rej_path)
        
        placements = []
        for hunk in hunks:
            idx, ratio = fuzzy_find(file_lines, hunk['minus'])
            if ratio > 0.65:
                placements.append((idx, len(hunk['minus']), hunk['plus']))
            else:
                print(f"Failed to match hunk in {target_path} (best ratio: {ratio})")
                
        placements.sort(key=lambda x: x[0], reverse=True)
        for idx, minus_len, plus_lines in placements:
            file_lines = file_lines[:idx] + plus_lines + file_lines[idx+minus_len:]
            
        with open(target_path, 'w', encoding='utf-8') as f:
            f.write('\n'.join(file_lines) + '\n')
            
        print(f"Applied {len(placements)}/{len(hunks)} hunks in {target_path}")

if __name__ == '__main__':
    apply_rej_files()
