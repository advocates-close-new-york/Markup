import os
import json

def check_project_file(root_dir):
    print("--- PROJECT FILE SETTINGS ---")
    report = "--- PROJECT FILE SETTINGS ---\n"
    pbx_path = None
    for r, d, f in os.walk(root_dir):
        if 'project.pbxproj' in f:
            pbx_path = os.path.join(r, 'project.pbxproj')
            break
    
    if not pbx_path:
        msg = "[X] Could not find project.pbxproj"
        print(msg)
        return report + msg + "\n"
    
    print(f"Found Project File: {pbx_path}")
    report += f"Found Project File: {pbx_path}\n"
    
    try:
        with open(pbx_path, 'r', errors='ignore') as pfile:
            content = pfile.read()
            
            # Check for icon build setting
            if "ASSETCATALOG_COMPILER_APPICON_NAME" in content:
                print("[✓] Found ASSETCATALOG_COMPILER_APPICON_NAME")
                report += "[✓] Found ASSETCATALOG_COMPILER_APPICON_NAME\n"
                lines = content.splitlines()
                for line in lines:
                    if "ASSETCATALOG_COMPILER_APPICON_NAME" in line:
                        print(f"  {line.strip()}")
                        report += f"  {line.strip()}\n"
            else:
                msg = "[X] WARNING: No ASSETCATALOG_COMPILER_APPICON_NAME found"
                print(msg)
                report += msg + "\n"
            
            # Check if Assets.xcassets is referenced
            if "Assets.xcassets" in content:
                print("[✓] Assets.xcassets is referenced in project file")
                report += "[✓] Assets.xcassets is referenced in project file\n"
            else:
                msg = "[X] CRITICAL: Assets.xcassets NOT referenced in project file"
                print(msg)
                report += msg + "\n"
            
            # Check if in Resources build phase (heuristic: look for /* Assets.xcassets in Resources */ or similar)
            if "/* Assets.xcassets in Resources */" in content or 'Assets.xcassets' in content and 'PBXResourcesBuildPhase' in content:
                print("[✓] Assets.xcassets appears in Resources build phase")
                report += "[✓] Assets.xcassets appears in Resources build phase\n"
            else:
                msg = "[X] WARNING: Assets.xcassets may not be in Resources build phase"
                print(msg)
                report += msg + "\n"
    
    except Exception as e:
        msg = f"Error reading project file: {e}"
        print(msg)
        report += msg + "\n"
    
    print("-" * 30)
    report += "-" * 30 + "\n"
    return report

def check_asset_catalog(root_dir):
    print("\n--- ASSET CATALOG STRUCTURE ---")
    report = "\n--- ASSET CATALOG STRUCTURE ---\n"
    asset_path = None
    for r, d, f in os.walk(root_dir):
        if "Assets.xcassets" in d:
            asset_path = os.path.join(r, "Assets.xcassets")
            break
    
    if not asset_path:
        msg = "[X] Assets.xcassets folder not found"
        print(msg)
        return report + msg + "\n"
    
    print(f"Found Assets.xcassets at: {asset_path}")
    report += f"Found Assets.xcassets at: {asset_path}\n"
    
    appicon_path = os.path.join(asset_path, "AppIcon.appiconset")
    if os.path.exists(appicon_path):
        print(f"[✓] AppIcon.appiconset exists at: {appicon_path}")
        report += f"[✓] AppIcon.appiconset exists at: {appicon_path}\n"
        
        json_path = os.path.join(appicon_path, "Contents.json")
        if os.path.exists(json_path):
            try:
                with open(json_path, 'r') as jf:
                    data = json.load(jf)
                    print("[✓] Contents.json parsed successfully")
                    report += "[✓] Contents.json parsed successfully\n"
                    images = data.get('images', [])
                    print(f"Found {len(images)} image entries")
                    report += f"Found {len(images)} image entries\n"
                    
                    missing_files = []
                    for img in images:
                        filename = img.get('filename')
                        if filename:
                            img_path = os.path.join(appicon_path, filename)
                            if os.path.exists(img_path):
                                print(f"[✓] File exists: {filename}")
                                report += f"[✓] File exists: {filename}\n"
                            else:
                                msg = f"[X] Missing file: {filename}"
                                print(msg)
                                report += msg + "\n"
                                missing_files.append(filename)
                    
                    if missing_files:
                        msg = f"[X] {len(missing_files)} image files missing"
                        print(msg)
                        report += msg + "\n"
                    else:
                        print("[✓] All referenced image files exist")
                        report += "[✓] All referenced image files exist\n"
            
            except Exception as e:
                msg = f"[X] Error parsing Contents.json: {e}"
                print(msg)
                report += msg + "\n"
        else:
            msg = "[X] Contents.json missing"
            print(msg)
            report += msg + "\n"
    else:
        msg = "[X] AppIcon.appiconset NOT FOUND"
        print(msg)
        report += msg + "\n"
    
    print("-" * 30)
    report += "-" * 30 + "\n"
    return report

def main():
    root_dir = os.getcwd()
    report = f"Icon Diagnostic Report\nGenerated: {os.popen('date').read().strip()}\nProject Root: {root_dir}\n\n"
    print(report.strip())
    
    report += check_project_file(root_dir)
    report += check_asset_catalog(root_dir)
    
    output_file = "icon_debug_report.txt"
    with open(output_file, 'w') as f:
        f.write(report)
    
    print(f"\nReport saved to: {output_file}")

if __name__ == "__main__":
    main()