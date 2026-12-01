#!/usr/bin/env bash

die() {
    printf '%s\n' "$*" >&2
    exit 1
}

mode=WorkingTree
repository=.
commit=
parent=
base=
target=
tip_to_tip=

while (( $# )); do
    case $1 in
        --mode|--repository|--commit|--parent|--base|--target)
            (( $# >= 2 )) || die "Missing value for $1."
            case $1 in
                --mode) mode=$2 ;;
                --repository) repository=$2 ;;
                --commit) commit=$2 ;;
                --parent) parent=$2 ;;
                --base) base=$2 ;;
                --target) target=$2 ;;
            esac
            shift 2
            ;;
        --tip-to-tip)
            tip_to_tip=1
            shift
            ;;
        *) die "Unknown argument: $1." ;;
    esac
done

case $mode in
    [Ww][Oo][Rr][Kk][Ii][Nn][Gg][Tt][Rr][Ee][Ee])
        [[ -z $commit && -z $parent && -z $base && -z $target && -z $tip_to_tip ]] ||
            die 'WorkingTree mode accepts only Repository.'
        mode=WorkingTree
        ;;
    [Cc][Oo][Mm][Mm][Ii][Tt])
        [[ -n $commit && -z $base && -z $target && -z $tip_to_tip ]] ||
            die 'Commit mode requires Commit and accepts an optional Parent.'
        mode=Commit
        ;;
    [Bb][Rr][Aa][Nn][Cc][Hh])
        [[ -n $base && -n $target && -z $commit && -z $parent ]] ||
            die 'Branch mode requires Base and Target and accepts TipToTip.'
        mode=Branch
        ;;
    *) die "Unknown mode: $mode." ;;
esac

root=$(git --no-optional-locks -C "$repository" rev-parse --show-toplevel) ||
    die 'Cannot resolve the repository root.'

review_git() {
    local status
    git --no-optional-locks --no-pager -C "$root" "$@" || {
        status=$?
        die "Git failed: $1 (exit $status)."
    }
}

resolve_commit() {
    # Git supplies a native repository path. Preserve the revision verbatim under MSYS.
    MSYS2_ARG_CONV_EXCL='*' review_git rev-parse --verify --end-of-options "${1}^{commit}"
}

diff_flags=(--no-ext-diff --no-textconv --no-color --no-relative --no-exit-code)

case $mode in
    WorkingTree)
        if head=$(git --no-optional-locks -C "$root" rev-parse --verify --quiet 'HEAD^{commit}'); then
            printf '=== Tracked changes against %s ===\n' "$head"
            review_git diff "${diff_flags[@]}" "$head" --
        elif [[ $? -ne 1 ]]; then
            die 'Cannot resolve HEAD.'
        fi
        printf '=== Staged changes ===\n'
        review_git diff --cached "${diff_flags[@]}" --
        printf '=== Unstaged changes ===\n'
        review_git diff "${diff_flags[@]}" --
        printf '=== Untracked paths ===\n'
        review_git ls-files --others --exclude-standard
        ;;
    Commit)
        target_id=$(resolve_commit "$commit") || exit 1
        ancestry=$(review_git rev-list --parents -n 1 "$target_id") || exit 1
        IFS=' ' read -r -a ancestors <<< "$ancestry"
        base_id=
        if [[ -n $parent ]]; then
            base_id=$(resolve_commit "$parent") || exit 1
            direct_parent=
            for candidate in "${ancestors[@]:1}"; do
                if [[ $candidate == "$base_id" ]]; then
                    direct_parent=1
                    break
                fi
            done
            [[ -n $direct_parent && $base_id != "$target_id" ]] ||
                die 'Parent must identify a direct parent of Commit.'
        elif (( ${#ancestors[@]} > 2 )); then
            die 'Merge commit requires an explicit Parent.'
        elif (( ${#ancestors[@]} == 2 )); then
            base_id=${ancestors[1]}
        fi
        if [[ -n $base_id ]]; then
            printf '=== Commit %s -> %s ===\n' "$base_id" "$target_id"
            review_git diff "${diff_flags[@]}" "$base_id" "$target_id" --
        else
            printf '=== Root commit %s ===\n' "$target_id"
            review_git diff-tree --root --no-commit-id -r -p "${diff_flags[@]}" "$target_id" --
        fi
        ;;
    Branch)
        base_tip=$(resolve_commit "$base") || exit 1
        target_id=$(resolve_commit "$target") || exit 1
        base_id=$base_tip
        if [[ -z $tip_to_tip ]]; then
            base_id=$(review_git merge-base --all "$base_tip" "$target_id") || exit 1
            [[ -n $base_id && $base_id != *$'\n'* ]] ||
                die 'Multiple merge bases. Specify a comparison baseline.'
        fi
        printf '=== Branch base tip %s, comparison %s -> %s ===\n' "$base_tip" "$base_id" "$target_id"
        review_git diff "${diff_flags[@]}" "$base_id" "$target_id" --
        ;;
esac
