#!/usr/bin/env bash
set -euo pipefail
# Only explicit public inputs may enter this repository, including past commits.
while IFS= read -r rev; do
  while IFS= read -r path; do
    case "$path" in
      .github/workflows/release.yml|.gitattributes|.gitignore|LICENSE|NOTICE|README.md|tiviate-remote.patch|ci/prepare.sh|ci/tv-test.sh|ci/verify-apk.sh|ci/audit-public.sh|ci/sdk.sh) ;;
      *) printf 'Unexpected public path\n' >&2; exit 1 ;;
    esac
  done < <(git ls-tree -r --name-only "$rev")
  if git grep -q -I -E 'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|socks5://[^ /]+:[^ /]+@|https?://[^ /]+:[^ /]+@|192[.]168[.][0-9]{1,3}[.][0-9]{1,3}|gh[pousr]_[A-Za-z0-9]{25,}|github_pat_[A-Za-z0-9_]{20,}|[#]EXT(M3U|INF)|[?&](username|password|token)=' "$rev"; then
    printf 'Private data pattern found in public history\n' >&2
    exit 1
  fi
done < <(git rev-list --all)
