#!/usr/bin/env bash
# sync-repos.sh — Pull/fetch all git repositories in immediate subdirectories.
#
# For each subdirectory that is a git repository:
#   • runs 'git pull' against 'origin' (or the first available remote if there
#     is no remote named 'origin')
#   • runs 'git fetch <remote>' for every other configured remote
#
# The script lists the repositories it found and asks for confirmation before
# making any changes.

set -uo pipefail

SCRIPT_NAME="$(basename "$0")"
TARGET_DIR="."
DRY_RUN=false
SKIP_REPOS=()   # repo names to skip unconditionally (populated by --skip)

# ── Terminal colors (degrade gracefully when not a tty or no color support) ───
if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && tput colors >/dev/null 2>&1; then
    RED=$'\033[0;31m'
    GREEN=$'\033[0;32m'
    YELLOW=$'\033[1;33m'
    BLUE=$'\033[0;34m'
    BOLD=$'\033[1m'
    NC=$'\033[0m'
else
    RED='' GREEN='' YELLOW='' BLUE='' BOLD='' NC=''
fi

SEP="────────────────────────────────────────────────────────────"

# ── Logging helpers ────────────────────────────────────────────────────────────
info() { printf "${BLUE}[INFO]${NC}  %s\n"  "$*"; }
ok()   { printf "${GREEN}[OK]${NC}    %s\n"  "$*"; }
warn() { printf "${YELLOW}[WARN]${NC}  %s\n"  "$*"; }
err()  { printf "${RED}[ERROR]${NC} %s\n"  "$*" >&2; }

# ── Usage ──────────────────────────────────────────────────────────────────────
usage() {
    cat <<EOF
Usage: $SCRIPT_NAME [OPTIONS] [DIRECTORY]

Scans the immediate subdirectories of DIRECTORY (default: current directory),
identifies git repositories, and for each one:

  • runs 'git pull' against 'origin' (falls back to first remote if no origin)
  • runs 'git fetch <remote>' for every other configured remote

Repositories that are already up to date are skipped automatically.
Before making any changes, lists the repositories found and asks for
confirmation.

OPTIONS
  -d DIR, --dir DIR     Base directory to scan (default: current directory)
  -s NAME, --skip NAME  Skip a repository by name; comma-separated names or
                        repeated flags are both accepted
  -n, --dry-run         Show what would be done; make no changes
  -h, --help            Print this message and exit

ARGUMENTS
  DIRECTORY             Positional shorthand for --dir DIR

EXAMPLES
  $SCRIPT_NAME
  $SCRIPT_NAME /path/to/workspace
  $SCRIPT_NAME --dry-run
  $SCRIPT_NAME --skip netcdf-c
  $SCRIPT_NAME --skip netcdf-c,netcdf-fortran
  $SCRIPT_NAME -s netcdf-c -s netcdf-java
EOF
}

# Helper: split a comma-separated string and append each token to SKIP_REPOS
add_skip() {
    local IFS=','
    local token
    for token in $1; do
        [[ -n "$token" ]] && SKIP_REPOS+=("$token")
    done
}

# Helper: return 0 if NAME is in SKIP_REPOS
is_skipped() {
    local name="$1" s
    for s in "${SKIP_REPOS[@]+"${SKIP_REPOS[@]}"}"; do
        [[ "$s" == "$name" ]] && return 0
    done
    return 1
}

# ── Argument parsing ───────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            usage; exit 0 ;;
        -n|--dry-run)
            DRY_RUN=true; shift ;;
        -d|--dir)
            if [[ $# -lt 2 ]]; then
                err "'$1' requires an argument"
                exit 1
            fi
            TARGET_DIR="$2"; shift 2 ;;
        --dir=*)
            TARGET_DIR="${1#*=}"; shift ;;
        -s|--skip)
            if [[ $# -lt 2 ]]; then
                err "'$1' requires an argument"
                exit 1
            fi
            add_skip "$2"; shift 2 ;;
        --skip=*)
            add_skip "${1#*=}"; shift ;;
        --)
            shift; break ;;
        -*)
            err "Unknown option: $1"
            usage >&2
            exit 1 ;;
        *)
            TARGET_DIR="$1"; shift ;;
    esac
done

# ── Validate target directory ──────────────────────────────────────────────────
if [[ ! -d "$TARGET_DIR" ]]; then
    err "Directory not found: $TARGET_DIR"
    exit 1
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"  # canonicalize to absolute path

# ── Discover git repos in immediate subdirectories ────────────────────────────
# .git may be a directory (standard clone) or a file (worktree / submodule).
REPOS=()
for entry in "$TARGET_DIR"/*/; do
    [[ -d "$entry" ]] || continue
    [[ -e "${entry}.git" ]] || continue
    is_skipped "$(basename "${entry%/}")" && continue
    REPOS+=("$entry")
done

if [[ ${#REPOS[@]} -eq 0 ]]; then
    warn "No git repositories found in: $TARGET_DIR"
    exit 0
fi

# ── Pre-flight summary ─────────────────────────────────────────────────────────
echo
count="${#REPOS[@]}"
noun="$([ "$count" -eq 1 ] && echo repository || echo repositories)"
printf "${BOLD}Found %d git %s${NC}  (base: %s)\n" "$count" "$noun" "$TARGET_DIR"
echo

# Fetch all remotes for every repo so behind counts reflect current remote state.
printf "${BOLD}Checking remote status...${NC}\n"
echo
FETCH_FAILED_REPOS=()
for repo in "${REPOS[@]}"; do
    name="$(basename "${repo%/}")"
    printf "  Fetching %-26s" "$name"
    if git -C "$repo" fetch --all --quiet 2>/dev/null; then
        branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD 2>/dev/null)"

        behind=""
        behind="$(git -C "$repo" rev-list --count "HEAD..@{u}" 2>/dev/null)" || true
        if [[ -z "$behind" && -n "$branch" && "$branch" != "HEAD" ]]; then
            behind="$(git -C "$repo" rev-list --count "HEAD..origin/${branch}" 2>/dev/null)" || true
        fi

        ahead=""
        ahead="$(git -C "$repo" rev-list --count "@{u}..HEAD" 2>/dev/null)" || true
        if [[ -z "$ahead" && -n "$branch" && "$branch" != "HEAD" ]]; then
            ahead="$(git -C "$repo" rev-list --count "origin/${branch}..HEAD" 2>/dev/null)" || true
        fi

        f_dirty=0; f_unmerged=0; f_untracked=0
        while IFS= read -r sl; do
            [[ -z "$sl" ]] && continue
            xy="${sl:0:2}"
            if   [[ "$xy" == "??" ]]; then
                f_untracked=$((f_untracked + 1))
            elif [[ "${sl:0:1}" == "U" || "${sl:1:1}" == "U" \
                  || "$xy" == "AA" || "$xy" == "DD" ]]; then
                f_unmerged=$((f_unmerged + 1))
            else
                f_dirty=$((f_dirty + 1))
            fi
        done < <(git -C "$repo" status --porcelain 2>/dev/null)

        f_fork_behind=""
        if git -C "$repo" remote 2>/dev/null | grep -q "^upstream$"; then
            f_fork_behind="$(git -C "$repo" rev-list --count "main..upstream/main" 2>/dev/null)" || true
        fi

        suffix=""
        if [[ -n "$ahead" && "$ahead" -gt 0 ]]; then
            suffix+="${YELLOW}↑ ${ahead} ahead${NC}"
        fi
        if [[ "$f_dirty" -gt 0 ]]; then
            [[ -n "$suffix" ]] && suffix+=" · "
            suffix+="${YELLOW}~ ${f_dirty} dirty${NC}"
        fi
        if [[ "$f_unmerged" -gt 0 ]]; then
            [[ -n "$suffix" ]] && suffix+=" · "
            suffix+="${RED}! ${f_unmerged} unmerged${NC}"
        fi
        if [[ "$f_untracked" -gt 0 ]]; then
            [[ -n "$suffix" ]] && suffix+=" · "
            suffix+="${BLUE}? ${f_untracked} untracked${NC}"
        fi
        if [[ -n "$f_fork_behind" && "$f_fork_behind" -gt 0 ]]; then
            [[ -n "$suffix" ]] && suffix+=" · "
            suffix+="${YELLOW}fork ↑ ${f_fork_behind}${NC}"
        fi

        if [[ "$f_unmerged" -gt 0 ]]; then
            icon="${RED}–${NC}"
        elif [[ -n "$suffix" ]] || [[ -n "$behind" && "$behind" -gt 0 ]]; then
            icon="${BLUE}–${NC}"
        else
            icon="${GREEN}✓${NC}"
        fi

        if [[ -n "$suffix" ]]; then
            printf "%b  %b\n" "$icon" "$suffix"
        else
            printf "%b\n" "$icon"
        fi
    else
        printf "${RED}✗${NC}  (fetch failed — count may be stale)\n"
        FETCH_FAILED_REPOS+=("$name")
    fi
done
echo

NEEDS_UPDATE=0
for repo in "${REPOS[@]}"; do
    name="$(basename "${repo%/}")"

    branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD 2>/dev/null)"
    [[ -z "$branch" ]] && branch="(unknown)"

    # Behind count: try configured upstream (@{u}), fall back to origin/<branch>.
    behind=""
    behind="$(git -C "$repo" rev-list --count "HEAD..@{u}" 2>/dev/null)" || true
    if [[ -z "$behind" && "$branch" != "(unknown)" ]]; then
        behind="$(git -C "$repo" rev-list --count "HEAD..origin/${branch}" 2>/dev/null)" || true
    fi

    if [[ -z "$behind" ]]; then
        behind_str="${YELLOW}unknown${NC}"
    elif [[ "$behind" -eq 0 ]]; then
        behind_str="${GREEN}up to date${NC}"
    else
        noun_c="$([ "$behind" -eq 1 ] && echo commit || echo commits)"
        behind_str="${YELLOW}${behind} ${noun_c} behind${NC}"
    fi

    # Ahead count: local commits not yet on remote
    ahead=""
    ahead="$(git -C "$repo" rev-list --count "@{u}..HEAD" 2>/dev/null)" || true
    if [[ -z "$ahead" && "$branch" != "(unknown)" ]]; then
        ahead="$(git -C "$repo" rev-list --count "origin/${branch}..HEAD" 2>/dev/null)" || true
    fi

    # Local working-tree status: dirty, unmerged, untracked
    dirty_count=0; unmerged_count=0; untracked_count=0
    while IFS= read -r status_line; do
        [[ -z "$status_line" ]] && continue
        xy="${status_line:0:2}"
        if [[ "$xy" == "??" ]]; then
            untracked_count=$((untracked_count + 1))
        elif [[ "${status_line:0:1}" == "U" || "${status_line:1:1}" == "U" \
              || "$xy" == "AA" || "$xy" == "DD" ]]; then
            unmerged_count=$((unmerged_count + 1))
        else
            dirty_count=$((dirty_count + 1))
        fi
    done < <(git -C "$repo" status --porcelain 2>/dev/null)

    # Build local-state indicator string for display
    local_str=""
    if [[ -n "$ahead" && "$ahead" -gt 0 ]]; then
        local_str+="${YELLOW}↑ ${ahead} ahead${NC}"
    fi
    if [[ "$dirty_count" -gt 0 ]]; then
        [[ -n "$local_str" ]] && local_str+=" · "
        local_str+="${YELLOW}~ ${dirty_count} dirty${NC}"
    fi
    if [[ "$unmerged_count" -gt 0 ]]; then
        [[ -n "$local_str" ]] && local_str+=" · "
        local_str+="${RED}! ${unmerged_count} unmerged${NC}"
    fi
    if [[ "$untracked_count" -gt 0 ]]; then
        [[ -n "$local_str" ]] && local_str+=" · "
        local_str+="${BLUE}? ${untracked_count} untracked${NC}"
    fi

    # Fork check: if 'upstream' remote exists, compare local main against upstream/main
    fork_str=""
    if git -C "$repo" remote 2>/dev/null | grep -q "^upstream$"; then
        up_behind=""
        up_behind="$(git -C "$repo" rev-list --count "main..upstream/main" 2>/dev/null)" || true
        if [[ -z "$up_behind" ]]; then
            fork_str="${YELLOW}↑ fork · upstream/main status unknown${NC}"
        elif [[ "$up_behind" -gt 0 ]]; then
            noun_u="$([ "$up_behind" -eq 1 ] && echo commit || echo commits)"
            fork_str="${YELLOW}↑ fork · main is ${up_behind} ${noun_u} behind upstream/main${NC}"
        fi
    fi

    # Collect remotes; prefer origin as pull target, gather extras for fetch
    pull_remote=""; extra_fetch=""
    while IFS= read -r r; do
        [[ -z "$r" ]] && continue
        if [[ "$r" == "origin" || -z "$pull_remote" ]]; then
            pull_remote="$r"
        else
            extra_fetch+=" $r"
        fi
    done < <(git -C "$repo" remote 2>/dev/null)
    extra_fetch="${extra_fetch# }"  # trim leading space

    # Determine action annotation
    has_local_issues=false
    { [[ -n "$ahead" && "$ahead" -gt 0 ]] || [[ "$dirty_count" -gt 0 ]] \
          || [[ "$unmerged_count" -gt 0 ]]; } && has_local_issues=true

    if [[ -n "$behind" && "$behind" -eq 0 ]]; then
        bullet="${YELLOW}⊘${NC}"
        action="  ${YELLOW}(skipped — up to date)${NC}"
    elif [[ -z "$pull_remote" ]]; then
        bullet="${YELLOW}⊘${NC}"
        action="  ${YELLOW}(skipped — no remotes)${NC}"
    elif [[ "$has_local_issues" == true ]]; then
        bullet="${YELLOW}⊘${NC}"
        action="  ${YELLOW}(skipped — local changes pending)${NC}"
    else
        bullet="${BLUE}•${NC}"
        action=""
        [[ -n "$extra_fetch" ]] && action="  (+ fetch: ${extra_fetch})"
        NEEDS_UPDATE=$((NEEDS_UPDATE + 1))
    fi

    printf "  %b ${BOLD}%-26s${NC}  ${GREEN}%-30s${NC}  %b%s\n" \
        "$bullet" "$name" "$branch" "$behind_str" "$action"
    [[ -n "$fork_str" ]] && printf "    %b\n" "$fork_str"
    [[ -n "$local_str" ]] && printf "    %b\n" "$local_str"
done
echo

if [[ $NEEDS_UPDATE -eq 0 ]]; then
    ok "All repositories are up to date."
    exit 0
fi

if [[ "$DRY_RUN" == true ]]; then
    info "Dry run — no changes will be made."
    exit 0
fi

# ── Confirmation ───────────────────────────────────────────────────────────────
read -r -p "Proceed with update? [y/N] " answer
case "$answer" in
    [yY]|[yY][eE][sS]) ;;
    *) info "Aborted."; exit 0 ;;
esac

echo

# ── Update each repository ─────────────────────────────────────────────────────
PASS=0
FAIL=0
SKIP=0

for repo in "${REPOS[@]}"; do
    name="$(basename "${repo%/}")"
    printf "${BOLD}%s${NC}\n" "$SEP"
    printf "${BOLD}  %s${NC}\n" "$name"
    printf "${BOLD}%s${NC}\n" "$SEP"

    # Collect remotes for this repo
    remotes=()
    while IFS= read -r r; do
        [[ -n "$r" ]] && remotes+=("$r")
    done < <(git -C "$repo" remote 2>/dev/null)

    if [[ ${#remotes[@]} -eq 0 ]]; then
        warn "No remotes configured — skipping."
        SKIP=$((SKIP + 1))
        echo
        continue
    fi

    # Skip repos that are already up to date (tracking refs updated in pre-flight)
    cur_branch="$(git -C "$repo" rev-parse --abbrev-ref HEAD 2>/dev/null)"
    cur_behind=""
    cur_behind="$(git -C "$repo" rev-list --count "HEAD..@{u}" 2>/dev/null)" || true
    if [[ -z "$cur_behind" && -n "$cur_branch" ]]; then
        cur_behind="$(git -C "$repo" rev-list --count "HEAD..origin/${cur_branch}" 2>/dev/null)" || true
    fi
    if [[ -n "$cur_behind" && "$cur_behind" -eq 0 ]]; then
        info "Already up to date — skipping."
        SKIP=$((SKIP + 1))
        echo
        continue
    fi

    # Skip repos with local changes that would block a clean pull
    cur_dirty=0; cur_unmerged=0
    while IFS= read -r status_line; do
        [[ -z "$status_line" ]] && continue
        xy="${status_line:0:2}"
        [[ "$xy" == "??" ]] && continue
        if [[ "${status_line:0:1}" == "U" || "${status_line:1:1}" == "U" \
              || "$xy" == "AA" || "$xy" == "DD" ]]; then
            cur_unmerged=$((cur_unmerged + 1))
        else
            cur_dirty=$((cur_dirty + 1))
        fi
    done < <(git -C "$repo" status --porcelain 2>/dev/null)

    if [[ "$cur_dirty" -gt 0 || "$cur_unmerged" -gt 0 ]]; then
        warn "Local changes present — skipping to avoid conflicts."
        SKIP=$((SKIP + 1))
        echo
        continue
    fi

    cur_ahead=""
    cur_ahead="$(git -C "$repo" rev-list --count "@{u}..HEAD" 2>/dev/null)" || true
    if [[ -z "$cur_ahead" && -n "$cur_branch" ]]; then
        cur_ahead="$(git -C "$repo" rev-list --count "origin/${cur_branch}..HEAD" 2>/dev/null)" || true
    fi
    if [[ -n "$cur_ahead" && "$cur_ahead" -gt 0 ]]; then
        warn "Local commits ahead of remote — skipping (push or merge first)."
        SKIP=$((SKIP + 1))
        echo
        continue
    fi

    repo_failed=false

    # Determine the pull target: prefer 'origin', else fall back to first remote
    pull_remote="${remotes[0]}"
    for r in "${remotes[@]}"; do
        if [[ "$r" == "origin" ]]; then
            pull_remote="origin"
            break
        fi
    done

    # ── git pull ──────────────────────────────────────────────────────────────
    info "git pull  (remote: $pull_remote)"
    if git -C "$repo" pull 2>&1 | sed 's/^/    /'; then
        ok "pull complete"
    else
        warn "git pull failed"
        repo_failed=true
    fi

    # ── git fetch for all other remotes ───────────────────────────────────────
    for remote in "${remotes[@]}"; do
        [[ "$remote" == "$pull_remote" ]] && continue
        info "git fetch $remote"
        if git -C "$repo" fetch "$remote" 2>&1 | sed 's/^/    /'; then
            ok "fetch $remote complete"
        else
            warn "git fetch $remote failed"
            repo_failed=true
        fi
    done

    if [[ "$repo_failed" == false ]]; then
        PASS=$((PASS + 1))
    else
        FAIL=$((FAIL + 1))
    fi

    echo
done

# ── Final summary ──────────────────────────────────────────────────────────────
printf "${BOLD}%s${NC}\n" "$SEP"
printf "  ${GREEN}✓${NC}  Updated:  %d\n" "$PASS"
[[ $SKIP -gt 0 ]] && printf "  ${YELLOW}⊘${NC}  Skipped:  %d\n" "$SKIP"
[[ $FAIL -gt 0 ]] && printf "  ${RED}✗${NC}  Failed:   %d\n" "$FAIL"
echo

[[ $FAIL -gt 0 ]] && exit 1 || exit 0
