#!/usr/bin/env bash

amend_and_push() {
  local -a add_args=()
  local -a commit_args=()
  local -a push_args=()
  local section=0
  local arg

  for arg in "$@"; do
    if [[ "$arg" == "--" ]]; then
      if ((section >= 2)); then
        echo "git amn: expected at most two '--' separators" >&2
        return 2
      fi
      ((section += 1))
      continue
    fi

    case $section in
    0) add_args+=("$arg") ;;
    1) commit_args+=("$arg") ;;
    2) push_args+=("$arg") ;;
    esac
  done

  local original_hooks_dir
  original_hooks_dir="$(git rev-parse --path-format=absolute --git-path hooks)" || return

  local temporary_hooks_dir
  temporary_hooks_dir="$(mktemp -d "${TMPDIR:-/tmp}/git-amn-hooks.XXXXXX")" || return
  trap 'rm -rf -- "$temporary_hooks_dir"' RETURN

  local hook_path
  local hook_name
  for hook_path in "$original_hooks_dir"/*; do
    [[ -x "$hook_path" ]] || continue

    hook_name="${hook_path##*/}"
    [[ "$hook_name" == "pre-commit" ]] && continue

    cat >"$temporary_hooks_dir/$hook_name" <<'EOF'
#!/bin/sh
hook_name=${0##*/}
exec "$AMN_ORIGINAL_HOOKS_DIR/$hook_name" "$@"
EOF
    chmod +x "$temporary_hooks_dir/$hook_name"
  done

  echo "Calling:" >&2
  if ((${#add_args[@]})); then
    printf '  git add' >&2
    printf ' %q' "${add_args[@]}" >&2
    printf '\n' >&2
  else
    echo "  git add (skipped; using the current index)" >&2
  fi
  printf '  git commit --amend (pre-commit skipped)' >&2
  printf ' %q' "${commit_args[@]}" >&2
  printf '\n' >&2
  printf '  git psh --force-with-lease' >&2
  printf ' %q' "${push_args[@]}" >&2
  printf '\n---\n' >&2

  if ((${#add_args[@]})); then
    git add "${add_args[@]}" || return
  fi

  AMN_ORIGINAL_HOOKS_DIR="$original_hooks_dir" \
    git -c core.hooksPath="$temporary_hooks_dir" commit --amend "${commit_args[@]}" || return

  git psh --force-with-lease "${push_args[@]}"
}
