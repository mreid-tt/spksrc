#!/bin/sh

if [ "${SYNOPKG_DSM_VERSION_MAJOR}" -lt 7 ] || { [ "${SYNOPKG_DSM_VERSION_MAJOR}" -eq 7 ] && [ "${SYNOPKG_DSM_VERSION_MINOR:-0}" -lt 2 ]; }; then
    PACKAGE_DESC="Cette mise à jour du paquet installe la version de Radarr incluse. Votre configuration et votre bibliothèque existantes sont conservées."
    UPDATE_DESC="Les mises à jour de Radarr sont fournies par les mises à jour du paquet SynoCommunity."
else
    PACKAGE_DESC="Cette mise à jour du paquet actualise l'intégration DSM et les scripts du paquet. Elle ne modifie pas votre version actuelle de Radarr."
    UPDATE_DESC="Garder Radarr à jour en utilisant le programme de mise à jour intégré de Radarr.<br>Naviguez vers <b>System>Updates</b> dans l'interface Radarr."
fi

cat > "${SYNOPKG_TEMP_LOGFILE}" <<EOF
[{
    "step_title": "Mettre à jour Radarr",
    "items": [{
        "desc": "${PACKAGE_DESC}"
    },{
        "desc": "${UPDATE_DESC}"
    }]
},{
    "step_title": "Permissions DSM",
    "items": [{
        "desc": "Merci de lire <a target=\"_blank\" href=\"https://docs.synocommunity.com/user-guide/permissions/\">Permission Management</a> pour plus de détails."
    }]
}]
EOF
