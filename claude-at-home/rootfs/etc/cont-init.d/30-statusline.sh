#!/usr/bin/with-contenv bashio
# Make claude-statusline Claude's status line command, so the Claude Voice
# dashboard learns each session's model and effort. Every other setting stays;
# a status line of your own is remembered and still shown (claude-statusline
# calls it).
set -e

readonly OURS=/usr/bin/claude-statusline
readonly PREVIOUS=/data/claude-at-home-statusline

mkdir -p /data/.claude
settings="$(readlink -f /data/.claude/settings.json)"
[ -s "${settings}" ] || (umask 077; echo '{}' > "${settings}")

if ! jq -e 'type == "object"' "${settings}" >/dev/null 2>&1; then
    bashio::log.warning "settings.json is not valid JSON - status line not set up."
    exit 0
fi

current="$(jq -r '.statusLine.command? // empty' "${settings}")"
[ "${current}" = "${OURS}" ] && exit 0
if [ -n "${current}" ]; then
    printf '%s\n' "${current}" > "${PREVIOUS}"
else
    rm -f /data/claude-at-home-statusline
fi

tmp="${settings}.tmp"
cp -p "${settings}" "${tmp}"
jq --arg c "${OURS}" \
    '.statusLine = ((.statusLine | objects) // {}) + {type: "command", command: $c}' \
    "${settings}" > "${tmp}"
mv -f "${tmp}" "${settings}"
bashio::log.info "Status line set up: the dashboard can show each session's model."
