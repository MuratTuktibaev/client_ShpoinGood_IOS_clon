import os
import re

count = 0
for root, dirs, files in os.walk("client"):
    for file in files:
        if not file.endswith(".swift"): continue
        path = os.path.join(root, file)
        with open(path, "r") as f:
            content = f.read()
        
        if "selectionStyle = .none" not in content: continue
        
        lines = content.split('\n')
        changed = False
        
        in_table_view = False
        braces = 0
        
        new_lines = []
        i = 0
        while i < len(lines):
            line = lines[i]
            if "func tableView(_ tableView: UITableView, cellForRowAt" in line:
                in_table_view = True
                braces = 0
            
            if in_table_view:
                braces += line.count('{') - line.count('}')
                if braces == 0 and "}" in line:
                    in_table_view = False
            
            # If we are NOT in table view, we should remove `cell.selectionStyle = .none` if we added it (it's right before `return cell`)
            if not in_table_view:
                stripped = line.strip()
                if stripped == "cell.selectionStyle = .none":
                    # Check next line
                    if i + 1 < len(lines) and lines[i+1].strip() == "return cell":
                        # Skip this line
                        i += 1
                        changed = True
                        continue
            new_lines.append(line)
            i += 1
            
        if changed:
            with open(path, "w") as f:
                f.write('\n'.join(new_lines))
            count += 1

print(f"Reverted {count} files")
