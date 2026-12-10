#!/bin/sh
# Apply the root ownership and setuid mode Netdata needs for its privileged
# plugins. This runs as root from the wizard-created boot-up task, at install,
# upgrade, and every boot; it does not use sudo and does not depend on a file
# the package user can modify.

PKG_NAME=netdata
PKG_DIR=/var/packages/${PKG_NAME}
PKG_VERSION="${1:-}"
# Bump when this script changes, so an upgrade waits for the new copy.
TASK_BUILD=5
SCRIPT_FILE=${PKG_DIR}/scripts/scheduled_task_bootup
PLUGIN_DIR=${PKG_DIR}/target/usr/libexec/netdata/plugins.d
PLUGINS="apps.plugin systemd-journal.plugin local-listeners network-viewer.plugin ndsudo go.d.plugin ipmi.plugin"
LOG=/var/log/packages/netdata.log
UPTIME=$(cut -d. -f1 /proc/uptime 2>/dev/null || echo 0)
P=$(printf '\045')
STAT_FORMAT="${P}U:${P}G ${P}a"

log() {
    [ "$(id -u)" = 0 ] || return 0
    mkdir -p /var/log/packages
    line="$(date "+${P}Y/${P}m/${P}d ${P}H:${P}M:${P}S")	netdata scheduled task: $*"
    echo "$line" >> "${LOG}"
}

# The install and upgrade wizards can run the task before the new package files
# are installed. During an upgrade the old package is still in place, so wait
# for DSM's installation marker to appear and clear. At boot, uptime is low and
# the task applies at once; a manual run has no version argument and also skips.
if [ -n "${PKG_VERSION}" ] && [ "${UPTIME}" -gt 300 ]; then
    i=0
    while [ ! -e "${PKG_DIR}/installing" ] && [ "${i}" -lt 90 ]; do
        i=$((i + 1))
        sleep 1
    done
    while [ -e "${PKG_DIR}/installing" ] && [ "${i}" -lt 600 ]; do
        i=$((i + 1))
        sleep 1
    done
fi

ready() {
    [ -f "${PKG_DIR}/INFO" ] || return 1
    [ -d "${PLUGIN_DIR}" ] || return 1
    [ ! -e "${PKG_DIR}/installing" ] || return 1
    [ -z "${PKG_VERSION}" ] || grep -q "^version=\"${PKG_VERSION}\"$" "${PKG_DIR}/INFO" || return 1
    # On reinstall the version can already match: wait for this script version
    # to be in place, so the modes land on the new package files, not the old.
    grep -q "^TASK_BUILD=${TASK_BUILD}$" "${SCRIPT_FILE}" 2>/dev/null || return 1
}

i=0
while ! ready; do
    i=$((i + 1))
    if [ "${i}" -gt 120 ]; then
        log "timed out waiting for package ${PKG_VERSION:-files}"
        exit 0
    fi
    sleep 5
done

changed=0
failed=0
missing=0
for PLUGIN in ${PLUGINS}; do
    FILE="${PLUGIN_DIR}/${PLUGIN}"
    if [ ! -f "${FILE}" ]; then
        log "missing ${PLUGIN}"
        missing=$((missing + 1))
        continue
    fi

    MODE=4750
    # local-listeners is executed unprivileged by the go.d service discovery
    # discoverer, so it still needs world-execute to be spawnable.
    [ "${PLUGIN}" = "local-listeners" ] && MODE=4755
    EXPECTED="root:synocommunity ${MODE}"
    BEFORE=$(stat -c "${STAT_FORMAT}" "${FILE}" 2>/dev/null)

    if ! chown root:synocommunity "${FILE}" 2>/dev/null; then
        log "failed to set root:synocommunity on ${PLUGIN}"
        failed=$((failed + 1))
        continue
    fi
    if ! chmod "${MODE}" "${FILE}" 2>/dev/null; then
        log "failed to set mode ${MODE} on ${PLUGIN}"
        failed=$((failed + 1))
        continue
    fi

    AFTER=$(stat -c "${STAT_FORMAT}" "${FILE}" 2>/dev/null)
    if [ "${AFTER}" != "${EXPECTED}" ]; then
        log "failed to verify ${PLUGIN}: expected ${EXPECTED}, got ${AFTER:-unreadable}"
        failed=$((failed + 1))
        continue
    fi
    [ "${BEFORE}" = "${AFTER}" ] || changed=$((changed + 1))
done

[ "${missing}" -eq 0 ] || log "missing ${missing} helper plugin(s)"
if [ "${failed}" -gt 0 ]; then
    log "completed with ${failed} failure(s); ${changed} plugin(s) changed"
    exit 1
fi
log "applied root ownership and setuid modes for ${PKG_VERSION:-installed package}; ${changed} plugin(s) changed"

# Restart only when a mode changed; at boot the helpers may already be correct.
if [ "${changed}" -gt 0 ] && synopkg status "${PKG_NAME}" 2>/dev/null | grep -q '"status":"running"'; then
    log "restarting ${PKG_NAME} after applying helper modes"
    synopkg restart "${PKG_NAME}" >/dev/null 2>&1 || log "failed to restart ${PKG_NAME}"
fi
