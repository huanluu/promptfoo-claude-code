#!/usr/bin/env bash
#
# Run A/B tests comparing different CLAUDE.md variants
#
# Usage:
#   ./run-variant-test.sh [variant1] [variant2] ...
#
# If no variants specified, tests all variants in claude-md-variants/
#
# Example:
#   ./run-variant-test.sh baseline detailed minimal

set -e

# Add homebrew bin to PATH
export PATH="/opt/homebrew/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VARIANTS_DIR="$SCRIPT_DIR/claude-md-variants"
WORKING_DIR="${CLAUDE_CODE_WORKING_DIR:-/Volumes/Office/Office2/src}"
BACKUP_FILE="$WORKING_DIR/CLAUDE.md.backup"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Cleanup function
cleanup() {
    if [[ -f "$BACKUP_FILE" ]]; then
        log "Restoring original CLAUDE.md..."
        mv "$BACKUP_FILE" "$WORKING_DIR/CLAUDE.md"
    fi
}
trap cleanup EXIT

# Get list of variants
if [[ $# -gt 0 ]]; then
    VARIANTS=("$@")
else
    if [[ -d "$VARIANTS_DIR" ]]; then
        VARIANTS=($(ls "$VARIANTS_DIR"/*.md 2>/dev/null | xargs -n1 basename | sed 's/\.md$//' || true))
    fi
fi

if [[ ${#VARIANTS[@]} -eq 0 ]]; then
    error "No variants found. Create variants in $VARIANTS_DIR/ or specify variant names."
fi

log "Found ${#VARIANTS[@]} variant(s): ${VARIANTS[*]}"

# Backup original CLAUDE.md
if [[ -f "$WORKING_DIR/CLAUDE.md" ]]; then
    log "Backing up original CLAUDE.md..."
    cp "$WORKING_DIR/CLAUDE.md" "$BACKUP_FILE"
fi

# Create output directory
mkdir -p "$SCRIPT_DIR/output"

# Generate dynamic promptfoo config for comparison
CONFIG_FILE="$SCRIPT_DIR/promptfoo-compare.yaml"

cat > "$CONFIG_FILE" << 'HEADER'
# Auto-generated config for A/B testing CLAUDE.md variants
description: CLAUDE.md Variant Comparison

providers:
HEADER

# Add provider for each variant
for variant in "${VARIANTS[@]}"; do
    cat >> "$CONFIG_FILE" << EOF
  - id: file://claude-code-provider.js
    label: $variant
    config:
      workingDir: $WORKING_DIR
      model: sonnet
      timeout: 180000
      skipPermissions: true

EOF
done

# Add rest of config
cat >> "$CONFIG_FILE" << 'FOOTER'
prompts:
  - "{{prompt}}"

tests:
  - vars:
      prompt: "What is the mdk command to build documentmru_aggregatedmru for iOS device?"
    assert:
      - type: contains
        value: "mdk build"
      - type: icontains
        value: "device"

  - vars:
      prompt: "What preprocessor macro checks if code is running on iOS?"
    assert:
      - type: contains
        value: "MS_TARGET_IOS"

  - vars:
      prompt: "What branch naming convention for personal branches?"
    assert:
      - type: contains
        value: "user/"

  - vars:
      prompt: "How do I handle HRESULT errors?"
    assert:
      - type: contains-any
        value:
          - "IfFailRet"
          - "SetHrRet"

outputPath: ./output/variant-comparison.json
FOOTER

log "Generated comparison config: $CONFIG_FILE"

# Run tests for each variant sequentially
for variant in "${VARIANTS[@]}"; do
    VARIANT_FILE="$VARIANTS_DIR/$variant.md"

    if [[ ! -f "$VARIANT_FILE" ]]; then
        warn "Variant file not found: $VARIANT_FILE (skipping)"
        continue
    fi

    log "Testing variant: $variant"
    cp "$VARIANT_FILE" "$WORKING_DIR/CLAUDE.md"

    # Run promptfoo eval for this variant
    cd "$SCRIPT_DIR"
    CLAUDE_CODE_WORKING_DIR="$WORKING_DIR" promptfoo eval \
        --config promptfooconfig.yaml \
        --output "./output/${variant}-results.json" \
        --no-progress-bar || warn "Some tests failed for $variant"
done

# Restore original
cleanup

log "All variant tests complete!"
log "View results: promptfoo view"
log "Results saved to: $SCRIPT_DIR/output/"
