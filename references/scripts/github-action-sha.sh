#!/usr/bin/env bash

# ==========================================================================================
# Script Name: github-action-sha.sh
# Description: This script will give github-action sha with version for latest 5 releases
#              Example:
#              $ ./github-action-sha.sh actions/setup-python
#              Recent 5 release versions
#              --------------------------------------------------------------
#              actions/setup-python@a309ff8b426b58ec0e2a45f0f869d46889d02405 # v6.2.0
#              actions/setup-python@83679a892e2d95755f2dac6acb0bfd1e9ac5d548 # v6.1.0
#              actions/setup-python@e797f83bcb11b83ae66e0230d6156d7c80228e7c # v6.0.0
#              actions/setup-python@a309ff8b426b58ec0e2a45f0f869d46889d02405 # v6
#              actions/setup-python@a26af69be951a213d495a4c3e4e4022e16d87065 # v5.6.0
# Usage:       ./github-action-sha.sh
# ==========================================================================================

# Exit immediately on errors, undefined vars, and pipe failures
set -euo pipefail

usage() {
    cat <<EOF >&2
Usage: $0 <github-action>

Example:
    ./github-action-sha.sh actions/checkout
    ./github-action-sha.sh github/codeql-action/upload-sarif
EOF
    exit 1
}

main() {
    # ==========================================================================================
    # CLI ARGUMENT & VALIDDATION
    # ==========================================================================================
    # Check if the correct number of argument was passed
    if [[ $# -ne 1 ]]; then
        usage
    fi

    # ==========================================================================================
    # Normalize input
    # ==========================================================================================
    INPUT="$1"

    # Extract owner/repo only
    REPO="$(cut -d'/' -f1-2 <<< "$INPUT")"
    REPO_URL="https://github.com/${REPO}.git"

    # ==========================================================================================
    # Validate repository exists
    # ==========================================================================================
    if ! GIT_TERMINAL_PROMPT=0 git ls-remote "$REPO_URL" &>/dev/null; then
        echo
        echo "ERROR: Repository not found:"
        echo "  $REPO_URL"
        exit 1
    fi


    # ==========================================================================================
    # Fetch latest 5 version tags
    # ==========================================================================================
    TAGS=$(
        git ls-remote --tags --sort='-version:refname' "$REPO_URL" \
        | awk '!/\^\{\}$/ { print $2 }' \
        | sed 's|refs/tags/||' \
        | head -5
    )

    # ==========================================================================================
    # Output
    # ==========================================================================================
    echo
    echo "Recent 5 release versions"
    echo "--------------------------------------------------------------"

    while read -r TAG; do
        [[ -z "$TAG" ]] && continue
        SHA=$(
            git ls-remote --tags "$REPO_URL" "${TAG}*" \
            | tail -1 \
            | cut -f1
        )
        echo "${INPUT}@${SHA} # ${TAG}"
    done <<< "$TAGS"
}

# Pass all incoming script argument directly into the main function
main "$@"
