#!/bin/sh

if [ "${SYNOPKG_DSM_VERSION_MAJOR}" -lt 7 ] || { [ "${SYNOPKG_DSM_VERSION_MAJOR}" -eq 7 ] && [ "${SYNOPKG_DSM_VERSION_MINOR:-0}" -lt 2 ]; }; then
    UPDATE_DESC="Keep Radarr up-to-date by installing SynoCommunity package updates."
else
    UPDATE_DESC="Keep Radarr up-to-date by using Radarr's built-in updater.<br>Navigate to System>Updates in the Radarr UI."
fi

cat > "${SYNOPKG_TEMP_LOGFILE}" <<EOF
[{
    "step_title": "Starting and updating Radarr",
    "items": [{
        "desc": "The first time Radarr is started it might take a few moments for the interface to become available!<br><br>${UPDATE_DESC}"
    }]
},{
    "step_title": "DSM Permissions",
    "items": [{
        "desc": "Please read <a target=\"_blank\" href=\"https://docs.synocommunity.com/user-guide/permissions/\">Permission Management</a> for details."
    }]
}]
EOF
