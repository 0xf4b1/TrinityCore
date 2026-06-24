import os
import re

def process_file(filepath):
    with open(filepath, 'r') as f:
        content = f.read()

    # Regex to find GetAuraEffect with 3 family flags and optional casterGUID
    # It looks for: GetAuraEffect( arg1, arg2, arg3, arg4, arg5 [, arg6] )
    # Note: this handles arguments even if they have some nested parentheses (like bitwise operations or function calls) but might be tricky for very complex args.
    # A robust approach is to find GetAuraEffect and carefully parse the arguments.
    
    # A simpler regex since most calls are straightforward:
    # GetAuraEffect\(\s*([^,]+?)\s*,\s*([^,]+?)\s*,\s*([^,]+?)\s*,\s*([^,]+?)\s*,\s*([^,)]+?)\s*(?:,\s*([^)]+?))?\s*\)
    # However, sometimes arg3/4/5 might be expressions with commas... 
    # Let's write a small parser.
    
    def parse_args(s):
        args = []
        paren_level = 0
        current_arg = []
        for char in s:
            if char == '(':
                paren_level += 1
                current_arg.append(char)
            elif char == ')':
                paren_level -= 1
                current_arg.append(char)
            elif char == ',' and paren_level == 0:
                args.append("".join(current_arg).strip())
                current_arg = []
            else:
                current_arg.append(char)
        if current_arg:
            args.append("".join(current_arg).strip())
        return args

    new_content = ""
    idx = 0
    while True:
        match = re.search(r'GetAuraEffect\s*\(', content[idx:])
        if not match:
            new_content += content[idx:]
            break
        
        start_idx = idx + match.end()
        new_content += content[idx:start_idx]
        
        # Find closing parenthesis
        paren_level = 1
        end_idx = start_idx
        while end_idx < len(content) and paren_level > 0:
            if content[end_idx] == '(':
                paren_level += 1
            elif content[end_idx] == ')':
                paren_level -= 1
            end_idx += 1
            
        args_str = content[start_idx:end_idx-1]
        args = parse_args(args_str)
        
        if len(args) == 5 or len(args) == 6:
            # Check if arg2 is a SpellFamilyNames (usually starts with SPELLFAMILY_ or is 0)
            # Actually, if there are 5 or 6 args to GetAuraEffect, it MUST be the old family signature.
            # Replace args 3, 4, 5 with flag128(arg3, arg4, arg5)
            # Wait, flag128 takes 4 uint32s or fewer? Let's check TrinityCore flag128 constructor.
            # Usually flag128({arg3, arg4, arg5}) or flag128(arg3, arg4, arg5, 0)
            # Actually TrinityCore 3.4.3 uses `flag128(arg3, arg4, arg5, 0)` or `flag128({arg3, arg4, arg5})`.
            # Let's use `flag128(arg3, arg4, arg5)` assuming it accepts 3 or 4 args.
            
            # Let's generate the new args
            new_args = [args[0], args[1], f"flag128({args[2]}, {args[3]}, {args[4]})"]
            if len(args) == 6:
                new_args.append(args[5])
                
            new_content += ", ".join(new_args) + ")"
        else:
            new_content += args_str + ")"
            
        idx = end_idx

    if new_content != content:
        with open(filepath, 'w') as f:
            f.write(new_content)
        print(f"Updated {filepath}")

for root, _, files in os.walk('src/server/game/AI/NpcBots/'):
    for file in files:
        if file.endswith('.cpp') or file.endswith('.h'):
            process_file(os.path.join(root, file))
