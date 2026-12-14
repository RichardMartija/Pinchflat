#!/usr/bin/env bash

get_ci_base_image() {
  local repo_root="$1"
  local repository remote_url

  if [[ -n "${CI_BASE_IMAGE:-}" ]]; then
    printf '%s\n' "${CI_BASE_IMAGE}"
    return
  fi

  repository="${GITHUB_REPOSITORY:-}"
  if [[ -z "${repository}" ]]; then
    remote_url="$(git -C "${repo_root}" remote get-url origin 2>/dev/null || git -C "${repo_root}" remote get-url upstream 2>/dev/null || true)"
    case "${remote_url}" in
      https://github.com/*) repository="${remote_url#https://github.com/}" ;;
      http://github.com/*) repository="${remote_url#http://github.com/}" ;;
      git@github.com:*) repository="${remote_url#git@github.com:}" ;;
      ssh://git@github.com/*) repository="${remote_url#ssh://git@github.com/}" ;;
      *)
        echo "Could not resolve the GitHub repository from a remote URL" >&2
        return 1
        ;;
    esac
    repository="${repository%.git}"
  fi

  repository="$(printf '%s' "${repository}" | tr '[:upper:]' '[:lower:]')"
  printf 'ghcr.io/%s/pinchflat-ci-base:smoke-tested\n' "${repository}"
}
