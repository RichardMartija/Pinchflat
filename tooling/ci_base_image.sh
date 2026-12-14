#!/usr/bin/env bash

get_ci_base_image() {
  local repo_root="$1"
  local image repository remote_url
  local workflow_repository="\${{ github.repository }}"

  if [[ -n "${CI_BASE_IMAGE:-}" ]]; then
    printf '%s\n' "${CI_BASE_IMAGE}"
    return
  fi

  image="$(awk '/^[[:space:]]*CI_BASE_IMAGE:/ {sub(/^[[:space:]]*CI_BASE_IMAGE:[[:space:]]*/, ""); print; exit}' "${repo_root}/.github/workflows/ci.yml")"
  if [[ -z "${image}" ]]; then
    echo "Could not parse CI_BASE_IMAGE from .github/workflows/ci.yml" >&2
    return 1
  fi

  if [[ "${image}" == *"${workflow_repository}"* ]]; then
    repository="${GITHUB_REPOSITORY:-}"
    if [[ -z "${repository}" ]]; then
      remote_url="$(git remote get-url upstream 2>/dev/null || git remote get-url origin 2>/dev/null || true)"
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
    image="${image//"$workflow_repository"/${repository}}"
  fi

  printf '%s\n' "${image}"
}
