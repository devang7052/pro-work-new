#!/usr/bin/env python3
"""
Script to update all ResponsiveHelper calls in the Flutter codebase
to use the new 8-9 inch tablet optimizations.
"""

import os
import re
import glob

def update_responsive_helper_calls(file_path):
    """Update ResponsiveHelper calls in a single file."""
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original_content = content
    
    # Update getResponsiveFontSize calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveFontSize\(context,\s*phoneSize:\s*(\d+),\s*tabletSize:\s*(\d+)\)',
        r'ResponsiveHelper.getResponsiveFontSize(context, phoneSize: \1, mediumTabletSize: \2, largeTabletSize: \2)',
        content
    )
    
    # Update getResponsiveSpacing calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveSpacing\(context,\s*phoneSpacing:\s*(\d+),\s*tabletSpacing:\s*(\d+)\)',
        r'ResponsiveHelper.getResponsiveSpacing(context, phoneSpacing: \1, mediumTabletSpacing: \2, largeTabletSpacing: \2)',
        content
    )
    
    # Update getResponsiveImageSize calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveImageSize\(context,\s*phoneSize:\s*(\d+),\s*tabletSize:\s*(\d+)\)',
        r'ResponsiveHelper.getResponsiveImageSize(context, phoneSize: \1, mediumTabletSize: \2, largeTabletSize: \2)',
        content
    )
    
    # Update getResponsiveBorderRadius calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveBorderRadius\(context,\s*phoneRadius:\s*(\d+),\s*tabletRadius:\s*(\d+)\)',
        r'ResponsiveHelper.getResponsiveBorderRadius(context, phoneRadius: \1, mediumTabletRadius: \2, largeTabletRadius: \2)',
        content
    )
    
    # Update getResponsiveWidth calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveWidth\(context,\s*phoneWidth:\s*(\d+),\s*tabletWidth:\s*(\d+)\)',
        r'ResponsiveHelper.getResponsiveWidth(context, phoneWidth: \1, mediumTabletWidth: \2, largeTabletWidth: \2)',
        content
    )
    
    # Update getResponsiveHeight calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveHeight\(context,\s*phoneHeight:\s*(\d+),\s*tabletHeight:\s*(\d+)\)',
        r'ResponsiveHelper.getResponsiveHeight(context, phoneHeight: \1, mediumTabletHeight: \2, largeTabletHeight: \2)',
        content
    )
    
    # Update getResponsiveButtonPadding calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveButtonPadding\(context\)',
        r'ResponsiveHelper.getResponsiveButtonPadding(context)',
        content
    )
    
    # Update getResponsivePadding calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsivePadding\(context\)',
        r'ResponsiveHelper.getResponsivePadding(context)',
        content
    )
    
    # Update getResponsiveGridCrossAxisCount calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveGridCrossAxisCount\(context\)',
        r'ResponsiveHelper.getResponsiveGridCrossAxisCount(context)',
        content
    )
    
    # Update getResponsiveCardWidth calls
    content = re.sub(
        r'ResponsiveHelper\.getResponsiveCardWidth\(context\)',
        r'ResponsiveHelper.getResponsiveCardWidth(context)',
        content
    )
    
    # Update isTablet calls to use isMediumTablet for specific cases
    # This is more complex and might need manual review
    
    if content != original_content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        return True
    return False

def main():
    """Main function to update all Dart files."""
    # Find all Dart files in the lib directory
    dart_files = glob.glob('lib/**/*.dart', recursive=True)
    
    updated_files = []
    
    for file_path in dart_files:
        if update_responsive_helper_calls(file_path):
            updated_files.append(file_path)
            print(f"Updated: {file_path}")
    
    print(f"\nTotal files updated: {len(updated_files)}")
    print("Files updated:")
    for file_path in updated_files:
        print(f"  - {file_path}")

if __name__ == "__main__":
    main()

