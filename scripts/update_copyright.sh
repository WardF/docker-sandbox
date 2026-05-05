#!/usr/bin/env bash
# update_copyright.sh
#
# Updates existing project copyright years or adds missing copyright notices
# in the netcdf-c project.
#
# USAGE
#   update_copyright.sh [--dry-run] [--missing] <project_root> <year> [file_type]
#
#   --dry-run     Show which files would change, but do not modify them
#   --missing     Find files that are missing a copyright notice; with
#                 --dry-run, list them, otherwise insert a new notice
#   project_root  – absolute or relative path to the netcdf-c root directory
#   year          – copyright year to update to or insert, e.g. 2026
#   file_type     Optional file suffix filter, e.g. .c or .sh
#
# WHAT IT UPDATES
#   The script touches only copyright notices that belong to the project
#   (i.e. lines / blocks that mention Unidata, UCAR, University Corporation
#   for Atmospheric Research, or that reference the project's own COPYRIGHT
#   file).  Third-party copyright notices (Kitware, HDF Group, Sun
#   Microsystems, Free Software Foundation, …) are left untouched.
#
#   Three patterns are handled:
#
#   1. Year-range on a single line that contains a project-ownership marker:
#        Copyright 2012-2018, see the COPYRIGHT file …
#        Copyright 2005-2018, UCAR/Unidata
#        This is part of Unidata's package. Copyright 2005-2018, see …
#      → end year is updated to <year>
#
#   2. Single year on such a line:
#        Copyright 2025 Unidata
#        Copyright 2018, see the COPYRIGHT file for more information.
#      → year is replaced with <year>
#
#   3. Multi-line year list followed by a "University Corporation" line:
#        Copyright 1993, 1994, …, 2002,
#        2003, …, 2014,
#        2015, 2016, 2017, 2018
#        University Corporation for Atmospheric Research/Unidata.
#      → last year in the list is updated to <year>
#
# EXCLUDED PATHS
#   .git/   build/

set -euo pipefail

# ---------------------------------------------------------------------------
# Colors (disabled automatically when stdout is not a terminal)
# ---------------------------------------------------------------------------
if [[ -t 1 ]]; then
    C_RESET=$'\033[0m'
    C_BOLD=$'\033[1m'
    C_GREEN=$'\033[32m'
    C_YELLOW=$'\033[33m'
    C_CYAN=$'\033[36m'
    C_RED=$'\033[31m'
    C_DIM=$'\033[2m'
else
    C_RESET='' C_BOLD='' C_GREEN='' C_YELLOW='' C_CYAN='' C_RED='' C_DIM=''
fi

# ---------------------------------------------------------------------------
# Argument validation
# ---------------------------------------------------------------------------
usage() {
    echo "Usage: $0 [--dry-run] [--missing] <project_root> <year> [file_type]" >&2
    echo "" >&2
    echo "  --dry-run     Show which files would change without modifying them" >&2
    echo "  --missing     Find files missing a copyright notice; with"         >&2
    echo "                --dry-run list them, otherwise insert a new notice" >&2
    echo "  project_root  Path to the root directory of the netcdf-c project" >&2
    echo "  year          Copyright year to update to or insert (4-digit, e.g. 2026)" >&2
    echo "  file_type     Optional file suffix filter, e.g. .c or .sh" >&2
    exit 1
}

DRY_RUN=0
MISSING_MODE=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        --missing)
            MISSING_MODE=1
            shift
            ;;
        -h|--help)
            usage
            ;;
        --*)
            echo "${C_RED}Error:${C_RESET} unknown option '$1'." >&2
            usage
            ;;
        *)
            break
            ;;
    esac
done

[[ $# -eq 2 || $# -eq 3 ]] || usage

ROOT_DIR="${1%/}"   # strip any trailing slash
NEW_YEAR="$2"
FILE_TYPE_FILTER="${3:-}"

if [[ ! -d "$ROOT_DIR" ]]; then
    echo "${C_RED}Error:${C_RESET} '$ROOT_DIR' is not a directory." >&2
    exit 1
fi

if [[ ! "$NEW_YEAR" =~ ^[12][0-9]{3}$ ]]; then
    echo "${C_RED}Error:${C_RESET} '$NEW_YEAR' is not a valid 4-digit year." >&2
    exit 1
fi

if [[ -n "$FILE_TYPE_FILTER" && "$FILE_TYPE_FILTER" != .* ]]; then
    echo "${C_RED}Error:${C_RESET} file_type '$FILE_TYPE_FILTER' must start with '.' (for example, .c or .sh)." >&2
    exit 1
fi

if (( DRY_RUN )); then
    echo "${C_YELLOW}${C_BOLD}Dry-run mode — no files will be modified.${C_RESET}"
fi
if (( MISSING_MODE )); then
    echo "${C_CYAN}${C_BOLD}Scanning${C_RESET} ${C_BOLD}${ROOT_DIR}${C_RESET} → checking for missing copyright notices using ${C_BOLD}${NEW_YEAR}${C_RESET}"
else
    echo "${C_CYAN}${C_BOLD}Scanning${C_RESET} ${C_BOLD}${ROOT_DIR}${C_RESET} → updating copyright end-year to ${C_BOLD}${NEW_YEAR}${C_RESET}"
fi
if [[ -n "$FILE_TYPE_FILTER" ]]; then
    echo "${C_DIM}       File type filter: ${FILE_TYPE_FILTER}${C_RESET}"
fi
echo ""

# ---------------------------------------------------------------------------
# Perl script applied to every eligible file (passed via stdin / ARGV).
# The target year is injected through the environment variable
# UPDATE_COPYRIGHT_YEAR so that the single-quoted heredoc needs no escaping.
# ---------------------------------------------------------------------------
read -r -d '' PERL_SCRIPT <<'PERL_END' || true

my $new_year = $ENV{UPDATE_COPYRIGHT_YEAR};

# Slurp the entire file so that multi-line patterns work.
my $content = do { local $/; <> };

# -----------------------------------------------------------------------
# Pattern A – Blocks that include "University Corporation".
#
# Covers both:
#   • single-line year ranges:
#       Copyright 2005-2018 University Corporation …
#   • multi-line year lists:
#       Copyright 1993, …, 2002,
#       2003, …, 2014,
#       2015, 2016, 2017, 2018
#       University Corporation for Atmospheric Research/Unidata.
#
# Strategy: match the entire text from "copyright" up to and including
# "University Corporation" using a tempered-greedy token (which prevents
# skipping over an earlier occurrence of the anchor).  Then, within that
# captured block, replace the last 4-digit year – i.e. the one whose
# only non-digit followers before "University Corporation" satisfy \D*.
# -----------------------------------------------------------------------
$content =~ s{
    (                                          # $1: the whole block
        \b copyright \b                        #   starts at "copyright"
        (?:(?!university\s+corporation).)*     #   any char (incl. \n) that is
                                               #   NOT the start of "University Corporation"
        university\s+corporation               #   end anchor
    )
}{
    (my $b = $1) =~
        s/(?<!\/)[12]\d{3}(?=\D*\buniversity\s+corporation)/$new_year/si;
    $b
}gesxi;

# -----------------------------------------------------------------------
# Pattern B – Per-line updates.
#
# For every line that contains BOTH:
#   (a) the word "copyright"  AND
#   (b) one of: Unidata, UCAR, "see … COPYRIGHT", or "COPYRIGHT … file"
#
# apply two sub-substitutions:
#   1. year ranges  YYYY-ZZZZ  →  YYYY-new_year
#   2. standalone years  YYYY  →  new_year
#      (years that are the start of a range, i.e. followed by -<digit>,
#       are intentionally skipped by the (?!-\d) lookahead)
#
# This handles:
#   • Copyright 2025 Unidata
#   • Copyright 2018, UCAR/Unidata
#   • This is part of Unidata's package. Copyright 2005-2018, see
#   • # Copyright 2018, see the COPYRIGHT file for more information.
#   • # Copyright 2012-2018, see the COPYRIGHT file for more information.
# -----------------------------------------------------------------------
$content =~ s{^([^\n]*)$}{
    my $line = $1;
    if (   $line =~ /\bcopyright\b/i
        && (   $line =~ /\b(?:Unidata|UCAR)\b/i
            || (   $line =~ /^\s*[#<\/*!\-;]*\s*copyright\b/i
                && $line =~ /\bsee\b[^\n]*\bCOPYRIGHT\b|\bCOPYRIGHT\b[^\n]*\bfile\b/i
               )
           )
       ) {
        # Replace year ranges first so the start year keeps its -suffix
        # and is therefore excluded from the standalone-year pass below.
        # (?<!\/) prevents matching years inside URL path segments (e.g. pull/2024).
        $line =~ s/(?<!\/)(\b[12]\d{3})-[12]\d{3}\b/$1-$new_year/g;

        # Replace only the rightmost standalone year on the line (not the
        # start of a range, not preceded by '/').  The greedy leading group
        # ensures we match only the last occurrence, so comma-separated lists
        # like "Copyright 2005, 2008, 2018, UCAR" only update the final year.
        $line =~ s/^(.*\b)(?<!\/)([12]\d{3})\b(?!-\d)/$1$new_year/;
    }
    $line
}gime;

print $content;

PERL_END

# ---------------------------------------------------------------------------
# Missing-notice helpers
# ---------------------------------------------------------------------------
_missing_notice_for_file() {
    local file="$1"
    local base first_line=''

    base=$(basename "$file")
    IFS= read -r first_line < "$file" || true

    if [[ "$first_line" == '#!'* ]]; then
        printf '# Copyright %s University Corporation for Atmospheric Research/Unidata.\n' "$NEW_YEAR"
        printf '# See the COPYRIGHT file for more information.\n'
        return 0
    fi

    case "$base" in
        *.html|*.htm|*.html.in|*.htm.in)
            printf '<!-- Copyright %s University Corporation for Atmospheric Research/Unidata. -->\n' "$NEW_YEAR"
            printf '<!-- See the COPYRIGHT file for more information. -->\n'
            ;;
        *.c|*.h|*.cc|*.cpp|*.cxx|*.css|*.js|*.y|*.l)
            printf '/* Copyright %s University Corporation for Atmospheric Research/Unidata.\n' "$NEW_YEAR"
            printf '   See the COPYRIGHT file for more information. */\n'
            ;;
        *.sh|*.sh.in|*.bash|*.zsh|*.ksh|*.cmake|*.cmake.in|*.am|*.ac|*.m4|*.mk|*.mak|*.make|*.pl|*.pm|*.py|*.yaml|*.yml|*.gitignore|*.ctest|*.pc.in|CMakeLists.txt|Makefile|Makefile.*|bootstrap|compile|config.guess|config.sub|configure|depcomp|install-sh|missing|mclean|test-driver|test-driver-verbose|wjna)
            printf '# Copyright %s University Corporation for Atmospheric Research/Unidata.\n' "$NEW_YEAR"
            printf '# See the COPYRIGHT file for more information.\n'
            ;;
        *)
            return 1
            ;;
    esac
}

_insert_missing_notice() {
    local file="$1"
    local out_file="$2"
    local notice first_line=''

    if ! notice=$(_missing_notice_for_file "$file"); then
        return 1
    fi

    if IFS= read -r first_line < "$file" && [[ "$first_line" == '#!'* ]]; then
        printf '%s\n' "$first_line" > "$out_file"
        printf '%s\n\n' "$notice" >> "$out_file"
        tail -n +2 "$file" >> "$out_file"
    else
        printf '%s\n\n' "$notice" > "$out_file"
        cat "$file" >> "$out_file"
    fi
}

# ---------------------------------------------------------------------------
# Spinner helpers
# ---------------------------------------------------------------------------
SPINNER_PID=''
SPINNER_MSG=''

_spinner_start() {
    SPINNER_MSG="$1"
    (
        local chars='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
        local i=0
        while true; do
            printf "\r${C_CYAN}%s${C_RESET} %s " \
                "${chars:$((i % ${#chars})):1}" "$SPINNER_MSG"
            (( i++ )) || true
            sleep 0.08
        done
    ) &
    SPINNER_PID=$!
    disown "$SPINNER_PID" 2>/dev/null || true
}

_spinner_stop() {
    if [[ -n "$SPINNER_PID" ]]; then
        kill "$SPINNER_PID" 2>/dev/null || true
        wait "$SPINNER_PID" 2>/dev/null || true
        SPINNER_PID=''
        printf "\r\033[K"   # clear the spinner line
    fi
}

# Only run the spinner when attached to a terminal
_maybe_spinner_start() { [[ -t 1 ]] && _spinner_start "$1" || true; }
_maybe_spinner_stop()  { [[ -t 1 ]] && _spinner_stop          || true; }

# Pre-allocate a single temp file reused for every file comparison.
tmp_out=$(mktemp)
trap '_maybe_spinner_stop; rm -f "$tmp_out"' EXIT

# ---------------------------------------------------------------------------
# Walk every file in the project tree (skip .git/ and build/ branches).
# ---------------------------------------------------------------------------
updated=0
skipped=0
scanned=0
unsupported=0

# Collect file list first so we can show total progress.
# (mapfile is bash 4+; this loop works on macOS bash 3.2 as well.)
ALL_FILES=()
while IFS= read -r f; do
    if [[ -n "$FILE_TYPE_FILTER" && "$f" != *"$FILE_TYPE_FILTER" ]]; then
        continue
    fi
    ALL_FILES+=("$f")
done < <(
    find "$ROOT_DIR" -type f \
        ! -path "*/.git/*" \
        ! -path "*/build/*"
)
total=${#ALL_FILES[@]}

if (( MISSING_MODE )); then
    _maybe_spinner_start "Scanning files for missing notices (0 / $total)…"
else
    _maybe_spinner_start "Scanning files (0 / $total)…"
fi

for file in "${ALL_FILES[@]}"; do

    (( scanned++ )) || true

    # Update spinner message every 25 files
    if (( scanned % 25 == 0 )) && [[ -n "$SPINNER_PID" ]]; then
        if (( MISSING_MODE )); then
            SPINNER_MSG="Scanning files for missing notices ($scanned / $total)…"
        else
            SPINNER_MSG="Scanning files ($scanned / $total)…"
        fi
    fi

    # Skip non-text files (binaries, compiled objects, images, …).
    if ! file --mime "$file" 2>/dev/null | grep -q 'text/'; then
        (( skipped++ )) || true
        continue
    fi

    # Compute the relative path for display.
    rel_path="${file#${ROOT_DIR}/}"

    if (( MISSING_MODE )); then
        if grep -qi 'copyright' "$file" 2>/dev/null; then
            continue
        fi

        if ! _insert_missing_notice "$file" "$tmp_out"; then
            (( unsupported++ )) || true
            continue
        fi
    else
        # Skip files that contain no copyright notice at all (quick filter).
        if ! grep -qi 'copyright' "$file" 2>/dev/null; then
            continue
        fi

        # Run Perl into the temp file and compare with the original.
        UPDATE_COPYRIGHT_YEAR="$NEW_YEAR" \
            perl -0777 -e "$PERL_SCRIPT" "$file" > "$tmp_out"
    fi

    if ! diff -q "$file" "$tmp_out" >/dev/null 2>&1; then
        _maybe_spinner_stop

        # Capture the changed lines (unified diff, -/+ only, skip ---/+++ headers)
        # before potentially overwriting $file.
        diff_lines=$(diff -u "$file" "$tmp_out" 2>/dev/null \
            | grep '^[+-]' | grep -v '^---\|^+++' || true)

        if (( DRY_RUN )); then
            if (( MISSING_MODE )); then
                label="${C_YELLOW}would add${C_RESET}"
            else
                label="${C_YELLOW}would update${C_RESET}"
            fi
        else
            # Overwrite in-place, preserving file permissions and ownership.
            cat "$tmp_out" > "$file"
            if (( MISSING_MODE )); then
                label="${C_GREEN}added${C_RESET}"
            else
                label="${C_GREEN}updated${C_RESET}"
            fi
        fi

        echo "  ${label}  ${rel_path}"
        # Print each removed/added line indented, with red/green colouring.
        while IFS= read -r dline; do
            if [[ "$dline" == -* ]]; then
                echo "      ${C_RED}-${dline:1}${C_RESET}"
            else
                echo "      ${C_GREEN}+${dline:1}${C_RESET}"
            fi
        done <<< "$diff_lines"

        (( updated++ )) || true
        if (( MISSING_MODE )); then
            _maybe_spinner_start "Scanning files for missing notices ($scanned / $total)…"
        else
            _maybe_spinner_start "Scanning files ($scanned / $total)…"
        fi
    fi

done

_maybe_spinner_stop

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
if (( DRY_RUN )); then
    if (( MISSING_MODE )); then
        action_label="would add"
    else
        action_label="would update"
    fi
else
    if (( MISSING_MODE )); then
        action_label="added"
    else
        action_label="updated"
    fi
fi

if (( updated > 0 )); then
    if (( MISSING_MODE )); then
        echo "${C_GREEN}${C_BOLD}✔ Done.${C_RESET}  ${C_BOLD}${updated}${C_RESET} file(s) ${action_label} — missing copyright notices handled with year ${C_BOLD}${NEW_YEAR}${C_RESET}."
    else
        echo "${C_GREEN}${C_BOLD}✔ Done.${C_RESET}  ${C_BOLD}${updated}${C_RESET} file(s) ${action_label} — copyright end-year set to ${C_BOLD}${NEW_YEAR}${C_RESET}."
    fi
else
    if (( MISSING_MODE )); then
        echo "${C_CYAN}${C_BOLD}✔ Done.${C_RESET}  No insertable files are missing a copyright notice."
    else
        echo "${C_CYAN}${C_BOLD}✔ Done.${C_RESET}  All copyright notices are already up to date."
    fi
fi
if (( MISSING_MODE )); then
    echo "       ${C_DIM}(${scanned} files scanned, ${skipped} binary/non-text skipped, ${unsupported} unsupported text format(s) skipped)${C_RESET}"
else
    echo "       ${C_DIM}(${scanned} files scanned, ${skipped} binary/non-text skipped)${C_RESET}"
fi
