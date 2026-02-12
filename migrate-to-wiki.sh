#!/bin/bash

###############################################################################
# Philosophy of Color Bibliography - Wiki Migration Script
# This script migrates markdown files from the main repository to the wiki
###############################################################################

set -e

# Configuration
REPO_DIR="."
WIKI_DIR="wiki"
REPO_NAME="philosophy-of-color-bibliography"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Step 1: Check prerequisites
print_header "Step 1: Checking Prerequisites"

if ! command -v git &> /dev/null; then
    print_error "Git is not installed"
    exit 1
fi
print_success "Git is installed"

if [ ! -d ".git" ]; then
    print_error "Not in a git repository"
    exit 1
fi
print_success "Inside a git repository"

# Step 2: Clone or update wiki repository
print_header "Step 2: Setting Up Wiki Repository"

if [ ! -d "$WIKI_DIR" ]; then
    print_warning "Wiki directory doesn't exist, creating..."
    mkdir -p "$WIKI_DIR"
    cd "$WIKI_DIR"
    git init
    cd ..
else
    print_success "Wiki directory exists"
fi

# Step 3: Process markdown files
print_header "Step 3: Processing Markdown Files"

# Create file counters
TOTAL_FILES=0
COPIED_FILES=0

# Copy all markdown files except README
for file in *.md; do
    if [[ "$file" != "README.md" && "$file" != "LICENSE.md" ]]; then
        TOTAL_FILES=$((TOTAL_FILES + 1))
        
        # Read file content
        CONTENT=$(<"$file")
        
        # Convert .md links to wiki format [[filename]]
        CONTENT=$(echo "$CONTENT" | sed 's/\[\([^]]*\)\](\([^)]*\)\.md)/[[\2]]/g')
        
        # Write to wiki directory
        echo "$CONTENT" > "$WIKI_DIR/$file"
        
        COPIED_FILES=$((COPIED_FILES + 1))
        print_success "Migrated: $file"
    fi
done

print_header "Step 4: Creating Home Page"

# Create Home page with enhanced content
cat > "$WIKI_DIR/Home.md" << 'EOF'
# Philosophy of Color Bibliography

Welcome to the Philosophy of Color Bibliography Wiki. This comprehensive resource documents philosophical approaches to the nature of color across multiple traditions and time periods.

## Quick Navigation

- **[Topical Bibliographies](Topical-Bibliographies)** - Browse by topic
- **[Art and Color](Art)** - Color in artistic contexts
- **[Color Blindness](Color-Blindness)** - Vision and perception issues
- **[Dispositionalism](Dispositionalism)** - Dispositional theories of color

## Historical Perspectives

### Ancient Philosophy
- **[Aristotle](Aristotle)** - Classical approach to color theory
- **[Democritus](Democritus)** - Atomistic perspectives

### Early Modern Philosophy
- **[Descartes](Descartes)** - Cartesian color theory and optics

### Contemporary Philosophers
- **[Akins](Akins)** - Modern phenomenological approaches
- **[Broackes](Broackes)** - Contemporary color metaphysics
- **[Chirimuuta](Chirimuuta)** - Current research and perspectives

## How to Use This Wiki

1. Start with the **[Topical Bibliographies](Topical-Bibliographies)** for organized subject matter
2. Browse **author pages** for comprehensive works by individual philosophers
3. Use the **sidebar navigation** for quick access to major topics
4. Check individual bibliography entries for publication details and summaries

## Contributing

To add or update entries, please:
1. Follow the existing file naming conventions (e.g., `Author-Year.md`)
2. Maintain consistent formatting across bibliography pages
3. Include full citations and relevant metadata
4. Create cross-references using wiki links

---

*Last Updated: $(date '+%Y-%m-%d')*
EOF

print_success "Created Home page"

# Create Sidebar
print_header "Step 5: Creating Sidebar Navigation"

cat > "$WIKI_DIR/_Sidebar.md" << 'EOF'
# Navigation

## Main Categories
- [Home](Home)
- [Topical Bibliographies](Topical-Bibliographies)

## Topics
- [Art and Color](Art)
- [Color Blindness](Color-Blindness)
- [Dispositionalism](Dispositionalism)

## Historical Figures
- [Aristotle](Aristotle)
- [Democritus](Democritus)
- [Descartes](Descartes)

## Contemporary Authors
- [Akins](Akins)
- [Broackes](Broackes)
- [Chirimuuta](Chirimuuta)

## Author Index
- [Complete Author Index](Complete-Author-Index)
EOF

print_success "Created Sidebar navigation"

# Step 6: Generate index of all files
print_header "Step 6: Generating Author Index"

cat > "$WIKI_DIR/Complete-Author-Index.md" << 'EOF'
# Complete Author Index

This page lists all bibliographic entries organized alphabetically by author.

## Bibliography Entries

EOF

# Extract and sort all files
for file in "$WIKI_DIR"/*.md; do
    filename=$(basename "$file" .md)
    if [[ "$filename" != "Home" && "$filename" != "_Sidebar" && "$filename" != "Complete-Author-Index" ]]; then
        echo "- [[$filename]]" >> "$WIKI_DIR/Complete-Author-Index.md"
    fi
done

print_success "Generated Complete Author Index"

# Step 7: Initialize git in wiki directory
print_header "Step 7: Initializing Git Repository"

cd "$WIKI_DIR"

# Check if git repo already initialized
if [ ! -d ".git" ]; then
    git init
    print_success "Initialized git repository"
else
    print_success "Git repository already exists"
fi

# Configure git
git config user.email "wiki-migration@example.com" 2>/dev/null || true
git config user.name "Wiki Migration Script" 2>/dev/null || true

# Add all files
git add .
print_success "Added all files to git"

# Create commit
if git diff-index --quiet HEAD -- 2>/dev/null; then
    print_warning "No changes to commit"
else
    git commit -m "Wiki migration: $(date '+%Y-%m-%d %H:%M:%S')" 2>/dev/null || print_warning "Could not create commit"
    print_success "Created initial commit"
fi

cd ..

# Step 8: Summary
print_header "Migration Complete!"

print_success "Total files processed: $TOTAL_FILES"
print_success "Files migrated: $COPIED_FILES"
print_success "Wiki directory: $WIKI_DIR"

echo ""
echo -e "${BLUE}Next Steps:${NC}"
echo "1. Review the migrated files in the '$WIKI_DIR' directory"
echo "2. Push the wiki repository to GitHub:"
echo "   cd $WIKI_DIR"
echo "   git remote add origin https://github.com/donib074-arch/philosophy-of-color-bibliography.wiki.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "3. Enable Wikis in repository settings if not already enabled"
echo "4. Visit your wiki at: https://github.com/donib074-arch/philosophy-of-color-bibliography/wiki"
echo ""
echo -e "${YELLOW}Important:${NC}"
echo "- Verify all links are working correctly"
echo "- Check that special characters in filenames are handled properly"
echo "- Update Home.md and _Sidebar.md as needed for your specific structure"
echo ""
