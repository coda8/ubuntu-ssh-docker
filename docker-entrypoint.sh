#!/usr/bin/env bash
set -euo pipefail

# 默认用户：root（也可在 run 时用 -e SSH_USER=xxx 指定）
SSH_USER="${SSH_USER:-root}"

# 支持 SSH_PUBLIC_KEY(单个) 或 SSH_AUTHORIZED_KEYS(可多行)；不提供则跳过注入，仅启动 sshd
KEYS="${SSH_AUTHORIZED_KEYS:-}"
if [[ -z "$KEYS" && -n "${SSH_PUBLIC_KEY:-}" ]]; then
  KEYS="${SSH_PUBLIC_KEY}"
fi

if [[ -n "$KEYS" ]]; then
  HOME_DIR="$(getent passwd "$SSH_USER" | cut -d: -f6)"
  if [[ -z "$HOME_DIR" ]]; then
    echo "ERROR: user '$SSH_USER' not found in container." >&2
    exit 3
  fi
  SSH_DIR="${HOME_DIR}/.ssh"
  AUTH_KEYS="${SSH_DIR}/authorized_keys"
  mkdir -p "$SSH_DIR"
  chmod 700 "$SSH_DIR"
  printf "%s\n" "$KEYS" >> "$AUTH_KEYS"
  chmod 600 "$AUTH_KEYS"
  chown -R "$SSH_USER:$SSH_USER" "$SSH_DIR" 2>/dev/null || true
fi

exec "$@"
