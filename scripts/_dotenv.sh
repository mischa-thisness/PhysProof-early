#!/bin/bash
# _dotenv.sh — Read named keys from a .env file without executing it.
#
# Source this file: . "$(dirname "$0")/_dotenv.sh"
#
# `set -a; source .env` runs every line of .env as shell code and exports
# every secret in it (session cookies, HA_TOKEN, CF tokens, the sync key) to
# every child: npm, esbuild, wrangler and the Python generators (audit
# 2026-11, SEC-4/SEC-19). These helpers parse only the keys a script names,
# never evaluate a line, and do not export what they set.
#
# Accepted line forms (anything else is ignored):
#   KEY=value        export KEY=value
#   KEY="value"      KEY='value'        (one pair of matching outer quotes is
#                                        stripped; nothing inside is expanded)
#
# Provides:
#   dotenv_get FILE KEY        print KEY's value (last assignment wins, as with
#                              `source`); status 1 when FILE or KEY is absent
#   dotenv_load FILE KEY...    set each KEY found in FILE as a shell variable,
#                              overriding the environment as `source` did. A
#                              KEY that was not already exported stays
#                              unexported, so children do not inherit it.

dotenv_get() {
    local file="$1" key="$2" line value found=1
    [ -f "$file" ] || return 1
    case "$key" in
        ''|[0-9]*|*[!A-Za-z0-9_]*) return 1 ;;
    esac
    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%$'\r'}"
        line="${line#"${line%%[![:space:]]*}"}"
        case "$line" in
            "export $key="*) value="${line#"export $key="}" ;;
            "$key="*) value="${line#"$key="}" ;;
            *) continue ;;
        esac
        case "$value" in
            \"*\") value="${value#\"}"; value="${value%\"}" ;;
            \'*\') value="${value#\'}"; value="${value%\'}" ;;
        esac
        found=0
    done < "$file"
    [ "$found" -eq 0 ] || return 1
    printf '%s\n' "$value"
}

dotenv_load() {
    local file="$1" key value
    shift
    [ -f "$file" ] || return 0
    for key in "$@"; do
        if value=$(dotenv_get "$file" "$key"); then
            printf -v "$key" '%s' "$value"
        fi
    done
    return 0
}
