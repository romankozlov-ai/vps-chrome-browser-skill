#!/bin/bash
# Package skill for distribution

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_NAME=$(basename "$SKILL_DIR")
OUTPUT_DIR="${1:-$SKILL_DIR}"

echo "Packaging skill: $SKILL_NAME"
echo "From: $SKILL_DIR"
echo "To: $OUTPUT_DIR/$SKILL_NAME.skill"

# Validate required files
if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
    echo "Error: SKILL.md not found!"
    exit 1
fi

# Create package
cd "$SKILL_DIR"
zip -r "$OUTPUT_DIR/$SKILL_NAME.skill" . -x "*.skill" -x "package.sh" -x ".git/*"

echo ""
echo "✅ Skill packaged: $OUTPUT_DIR/$SKILL_NAME.skill"
echo ""
echo "To install:"
echo "  openclaw skill add $OUTPUT_DIR/$SKILL_NAME.skill"
