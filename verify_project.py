#!/usr/bin/env python3
import os
import re
from pathlib import Path

def find_dart_files(directory):
    """Find all Dart files in the directory"""
    dart_files = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                dart_files.append(os.path.join(root, file))
    return dart_files

def extract_imports(file_path):
    """Extract all import statements from a Dart file"""
    imports = []
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
            # Find all import statements
            import_pattern = r"import\s+['\"]([^'\"]+)['\"]"
            imports = re.findall(import_pattern, content)
    except Exception as e:
        print(f"Error reading {file_path}: {e}")
    return imports

def verify_relative_imports(file_path, base_dir):
    """Verify that all relative imports point to existing files"""
    imports = extract_imports(file_path)
    file_dir = os.path.dirname(file_path)
    issues = []
    
    for imp in imports:
        if not imp.startswith('package:') and not imp.startswith('dart:'):
            # It's a relative import
            import_path = os.path.normpath(os.path.join(file_dir, imp))
            if not os.path.exists(import_path):
                issues.append({
                    'file': file_path,
                    'import': imp,
                    'expected_path': import_path,
                    'type': 'missing_file'
                })
    
    return issues

def main():
    base_dir = '/workspace/hp6_project/lib'
    dart_files = find_dart_files(base_dir)
    
    print(f"Found {len(dart_files)} Dart files\n")
    
    all_issues = []
    for dart_file in dart_files:
        issues = verify_relative_imports(dart_file, base_dir)
        all_issues.extend(issues)
    
    if all_issues:
        print("❌ Issues Found:\n")
        for issue in all_issues:
            print(f"File: {issue['file']}")
            print(f"  Missing import: {issue['import']}")
            print(f"  Expected at: {issue['expected_path']}\n")
    else:
        print("✅ All imports verified successfully!")
    
    return len(all_issues)

if __name__ == "__main__":
    exit(main())
