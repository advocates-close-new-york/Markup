import os
import json

OUTPUT_FILE = "diagnostic_report.txt"

def log(message, file_handle):
    print(message)
    file_handle.write(message + "\n")

def check_project_file(root_dir, f):
    log("--- PROJECT FILE SETTINGS ---", f)
    pbx_path = os.path.join(root_dir, "Markup.xcodeproj", "project.pbxproj")
    
    if not os.path.exists(pbx_path):
        log(f"[X] Could not find project file at: {pbx_path}", f)
        return

    try:
        with open(pbx_path, 'r', errors='ignore') as pfile:
            content = pfile.read()
            
            # 1. Check Build Settings for Icon
            if "ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon" in content:
                log("[✓] Build Setting 'ASSETCATALOG_COMPILER_APPICON_NAME' is set to 'AppIcon'", f)
            else:
                log("[X] WARNING: Build Setting 'ASSETCATALOG_COMPILER_APPICON_NAME' NOT FOUND or incorrect.", f)

            # 2. Check if Assets.xcassets is in the build phase
            # We look for the file reference ID being used in a "PBXBuildFile" section
            if "Assets.xcassets" in content:
                log("[✓] Assets.xcassets is referenced in the project file.", f)
                # Simple heuristic check for inclusion in Copy Bundle Resources
                if "/* Assets.xcassets in Resources */" in content:
                    log("[✓] Assets.xcassets is included in 'Copy Bundle Resources' phase.", f)
                else:
                    log("[X] CRITICAL: Assets.xcassets might NOT be in 'Copy Bundle Resources'. Check Target Membership.", f)
            else:
                log("[X] CRITICAL: Assets.xcassets is NOT referenced in the project file.", f)

    except Exception as e:
        log(f"Error reading project file: {e}", f)

def check_asset_catalog(root_dir, f):
    log("\n--- ASSET CATALOG STRUCTURE ---", f)
    asset_path = os.path.join(root_dir, "Markup", "Assets.xcassets")
    
    if not os.path.exists(asset_path):
        log(f"[X] Assets.xcassets folder not found at: {asset_path}", f)
        # Try finding it recursively
        for r, d, files in os.walk(root_dir):
            if "Assets.xcassets" in d:
                asset_path = os.path.join(r, "Assets.xcassets")
                log(f"    (Found it at: {asset_path})", f)
                break
    
    appicon_path = os.path.join(asset_path, "AppIcon.appiconset")
    if os.path.exists(appicon_path):
        log(f"[✓] AppIcon.appiconset exists at: {appicon_path}", f)
        
        # Check Contents.json
        json_path = os.path.join(appicon_path, "Contents.json")
        if os.path.exists(json_path):
            try:
                with open(json_path, 'r') as jf:
                    data = json.load(jf)
                    images = data.get('images', [])
                    log(f"[✓] Contents.json parsed. Found {len(images)} image entries.", f)
                    
                    # Verify one file exists
                    if images:
                        first_img = images[0].get('filename')
                        if first_img:
                            img_path = os.path.join(appicon_path, first_img)
                            if os.path.exists(img_path):
                                log(f"[✓] Image file verified exists: {first_img}", f)
                            else:
                                log(f"[X] CRITICAL: JSON references {first_img} but file is missing!", f)
            except Exception as e:
                log(f"[X] Error parsing Contents.json: {e}", f)
        else:
            log("[X] Contents.json missing in AppIcon.appiconset", f)
    else:
        log("[X] AppIcon.appiconset NOT FOUND inside Assets.xcassets", f)

def main():
    root_dir = os.getcwd()
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        log(f"Diagnostic Scan started in: {root_dir}", f)
        check_project_file(root_dir, f)
        check_asset_catalog(root_dir, f)
        log("\nScan complete.", f)
    
    print(f"\nReport saved to: {OUTPUT_FILE}")

if __name__ == "__main__":
    main()