import os, datetime 

# --- Configuration ---

# The root folder of your Xcode Project
PROJECT_ROOT = "/Users/javaadali/Desktop/Atlas/AppJavaadica/AppJavaadica"

OUTPUT_FILE = f"/Users/javaadali/Desktop/swift_export_{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}.txt"

# Only process files ending with these extensions
TARGET_EXTENSIONS = {'.swift'}

# Folders to completely ignore (skips entire subtrees)
IGNORE_DIRS = {
    '.git',
    '.build',
    'DerivedData',
    'Build',
    '.swiftpm',
    'Pods',
    'Fastlane',
    '.xcodeproj',
    '.xcworkspace'
}

def main():
    if not os.path.exists(PROJECT_ROOT):
        print(f"Error: Directory not found: {PROJECT_ROOT}")
        return

    print(f"Scanning: {PROJECT_ROOT}...")

    with open(OUTPUT_FILE, 'w', encoding='utf-8') as outfile:
        outfile.write(f"Swift Project Export\nSource: {PROJECT_ROOT}\nDate: {datetime.datetime.now()}\n")
        outfile.write("="*60 + "\n\n")

        file_count = 0

        for dirpath, dirnames, filenames in os.walk(PROJECT_ROOT):
            # 1. Prune ignored directories in-place so we don't even walk them
            #    We also check if the directory NAME is in the list, or if the path contains it.
            dirnames[:] = [d for d in dirnames if d not in IGNORE_DIRS]

            for filename in filenames:
                # 2. Check extension
                _, ext = os.path.splitext(filename)
                
                # If you want to include other text files, add them to TARGET_EXTENSIONS above
                if ext.lower() not in TARGET_EXTENSIONS:
                    continue

                full_path = os.path.join(dirpath, filename)
                rel_path = os.path.relpath(full_path, PROJECT_ROOT)

                print(f"Processing: {rel_path}")

                try:
                    with open(full_path, 'r', encoding='utf-8', errors='replace') as infile:
                        content = infile.read()
                        
                        # Write clear delimiters so I can tell where one file ends and another begins
                        outfile.write(f"// MARK: - FILE: {rel_path}\n")
                        outfile.write("-" * 60 + "\n")
                        outfile.write(content)
                        outfile.write("\n\n")
                        outfile.write("-" * 60 + "\n\n")
                        
                        file_count += 1
                except Exception as e:
                    print(f"Error reading {rel_path}: {e}")

    print(f"\nDone! Exported {file_count} Swift files to:\n{OUTPUT_FILE}")

if __name__ == "__main__":
    main()