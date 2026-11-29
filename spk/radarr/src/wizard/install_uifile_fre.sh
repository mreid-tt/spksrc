#!/bin/sh

if [ "${SYNOPKG_DSM_VERSION_MAJOR}" -lt 7 ] || { [ "${SYNOPKG_DSM_VERSION_MAJOR}" -eq 7 ] && [ "${SYNOPKG_DSM_VERSION_MINOR:-0}" -lt 2 ]; }; then
    UPDATE_DESC="Garder Radarr à jour en installant les mises à jour du paquet SynoCommunity."
else
    UPDATE_DESC="Garder Radarr à jour en utilisant le programme de mise à jour intégré de Radarr.<br>Naviguez vers System>Updates dans l'interface Radarr."
fi

cat > "${SYNOPKG_TEMP_LOGFILE}" <<EOF
[{
    "step_title": "Démarrer et mettre à jour Radarr",
    "items": [{
        "desc": "Lors du premier démarrage de Radarr, l'interface peut mettre quelques instants à être disponible !<br><br>${UPDATE_DESC}"
    }]
},{
    "step_title": "Permissions DSM",
    "items": [{
        "desc": "Merci de lire <a target=\"_blank\" href=\"https://docs.synocommunity.com/user-guide/permissions/\">Permission Management</a> pour plus de détails."
    }]
}]
EOF
