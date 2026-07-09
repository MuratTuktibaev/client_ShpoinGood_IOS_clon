import os

count = 0
for root, dirs, files in os.walk("client"):
    for file in files:
        if not file.endswith(".swift"): continue
        path = os.path.join(root, file)
        with open(path, "r") as f:
            content = f.read()
        
        if "cell.selectionStyle = .none" not in content: continue
        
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
            
            if not in_table_view:
                stripped = line.strip()
                if stripped == "let cell = UITableViewCell()":
                    if i + 2 < len(lines) and lines[i+1].strip() == "cell.selectionStyle = .none" and lines[i+2].strip() == "return cell":
                        indent = line[:line.find("let cell")]
                        new_lines.append(indent + "return UITableViewCell()")
                        i += 3
                        changed = True
                        continue
            new_lines.append(line)
            i += 1
            
        if changed:
            with open(path, "w") as f:
                f.write('\n'.join(new_lines))
            count += 1

print(f"Reverted extra {count} files")
