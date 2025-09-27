#!/usr/bin/env bash
set -euo pipefail

: "${USERNAME:=node}"
: "${PUID:=1000}"
: "${PGID:=1000}"
: "${TZ:=Etc/UTC}"
: "${PASSWORD:=password}"
: "${VS_SERVER_SSH_PORT:=22}"
: "${DEFAULT_WORKSPACE:=/config/workspace}"

# Adjust timezone
ln -snf /usr/share/zoneinfo/"$TZ" /etc/localtime
echo "$TZ" > /etc/timezone

# Remap UID/GID at runtime
current_gid=$(id -g "$USERNAME")
if [[ "$current_gid" != "$PGID" ]]; then
    if getent group "$PGID" >/dev/null; then
        target_group=$(getent group "$PGID" | cut -d: -f1)
        usermod -g "$PGID" "$USERNAME"
    else
        groupmod -o -g "$PGID" "$(id -gn "$USERNAME")"
    fi
fi

current_uid=$(id -u "$USERNAME")
if [[ "$current_uid" != "$PUID" ]]; then
    usermod -o -u "$PUID" "$USERNAME"
fi

# Set password
echo "${USERNAME}:${PASSWORD}" | chpasswd

# Prep dirs
mkdir -p /config "$DEFAULT_WORKSPACE"

# Chown the necessary directories
chown -R "$USERNAME":"$(id -gn "$USERNAME")" /config "$DEFAULT_WORKSPACE"
chown "$USERNAME":"$(id -gn "$USERNAME")" /home/"$USERNAME"
chown "$USERNAME":"$(id -gn "$USERNAME")" /home/"$USERNAME"/.bashrc /home/"$USERNAME"/.profile /home/"$USERNAME"/.bash_logout 2>/dev/null || true

# Fix permissions on mounted volumes
chown -R "$USERNAME":"$(id -gn "$USERNAME")" /home/"$USERNAME"/.vscode-server 2>/dev/null || true

# Ensure SSH config exists (in case volume mount shadows it)
if [ ! -f /etc/ssh/sshd_config ]; then
    cp -r /etc/ssh.default/* /etc/ssh/
fi

# Generate SSH host keys if they don't exist
if [ ! -f /etc/ssh/ssh_host_rsa_key ]; then
    ssh-keygen -A
fi

# Friendly MOTD
cat >/etc/motd <<EOF
Connect with:
  ssh ${USERNAME}@<host> -p ${VS_SERVER_SSH_PORT}
Default workspace: $DEFAULT_WORKSPACE
EOF

# Start Docker daemon
dockerd &

# Start SSH
exec /usr/sbin/sshd -D -e
