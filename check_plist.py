import os

def main():
    print("--- SCANNING FOR INFO.PLIST ---\n")
    found = False
    # Walk through the current directory and subdirectories
    for root, dirs, files in os.walk(os.getcwd()):
        # Ignore build folders to reduce noise
        if "DerivedData" in root or ".build" in root:
            continue
            
        if "Info.plist" in files:
            found = True
            path = os.path.join(root, "Info.plist")
            print(f"FILE: {path}")
            print("-" * 20)
            try:
                with open(path, 'r', encoding='utf-8') as f:
                    print(f.read())
            except Exception as e:
                print(f"[Error reading file: {e}]")
            print("-" * 20 + "\n")
            
    if not found:
        print("No Info.plist files found.")

if __name__ == "__main__":
    main()