#!/bin/sh

if [ "${SYNOPKG_DSM_VERSION_MAJOR}" -lt 7 ] || { [ "${SYNOPKG_DSM_VERSION_MAJOR}" -eq 7 ] && [ "${SYNOPKG_DSM_VERSION_MINOR:-0}" -lt 2 ]; }; then
    PACKAGE_DESC="This package update installs the Radarr version included in this package. Your existing configuration and library are preserved."
    UPDATE_DESC="Radarr updates are provided through SynoCommunity package updates."
else
    PACKAGE_DESC="This package update refreshes the DSM integration and package scripts. It does not modify your current Radarr version."
    UPDATE_DESC="Keep Radarr up-to-date by using Radarr's built-in updater.<br>Navigate to <b>System>Updates</b> in the Radarr UI."
fi

cat > "${SYNOPKG_TEMP_LOGFILE}" <<EOF
[{
    "step_title": "Updating Radarr",
    "items": [{
        "desc": "${PACKAGE_DESC}"
    },{
        "desc": "${UPDATE_DESC}"
    }]
}, {
    "step_title": "DSM Permissions",
    "items": [{
        "desc": "Please read <a target=\"_blank\" href=\"https://docs.synocommunity.com/user-guide/permissions/\">Permission Management</a> for details."
    }]
}]
EOF
