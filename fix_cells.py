import os

count = 0
for root, dirs, files in os.walk("client"):
    for file in files:
        if not file.endswith(".swift"): continue
        path = os.path.join(root, file)
        with open(path, "r") as f:
            content = f.read()
        
        if "cellForRowAt" not in content: continue
        
        lines = content.split('\n')
        changed = False
        for i in range(len(lines)):
            stripped = lines[i].strip()
            if stripped == "return cell":
                # check if we already have it
                has_it = False
                for j in range(max(0, i-5), i):
                    if "selectionStyle = .none" in lines[j] and "cell." in lines[j]:
                        has_it = True
                        break
                if not has_it:
                    indent = lines[i][:lines[i].find("return cell")]
                    lines[i] = indent + "cell.selectionStyle = .none\n" + lines[i]
                    changed = True
            elif stripped == "return UITableViewCell()":
                indent = lines[i][:lines[i].find("return UITableViewCell()")]
                lines[i] = indent + "let cell = UITableViewCell()\n" + indent + "cell.selectionStyle = .none\n" + indent + "return cell"
                changed = True

        if changed:
            with open(path, "w") as f:
                f.write('\n'.join(lines))
            count += 1

print(f"Updated {count} files")
