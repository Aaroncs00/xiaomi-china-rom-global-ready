#!/bin/bash
# =====================================================================
#  03 — PRUEBA DE VoLTE (llamadas 4G) Y BANDA (solo LEE)
#  Ejecútalo MIENTRAS tienes una llamada normal en curso.
#  VoLTE OK = voz por LTE y la llamada marcada como HD.
# =====================================================================
# MENU: REVISAR | Prueba de VoLTE y banda | durante una llamada
cd "$(dirname "$0")"; source lib/comun.sh
titulo 3 "Prueba de VoLTE" "Ejecútalo con una llamada normal en curso."; conectar
paso "Llamada actual"
en_movil "" << 'PHONE'
st=$(dumpsys telephony.registry 2>/dev/null | grep -m1 -oE 'mCallState=[0-9]')
echo "    · Estado: $st (2 = en llamada)"
echo "    · Voz: $(dumpsys telephony.registry 2>/dev/null | grep -m1 -oE 'getRilVoiceRadioTechnology=[0-9]+\([A-Za-z_]+\)')"
echo "    · Datos: $(dumpsys telephony.registry 2>/dev/null | grep -m1 -oE 'getRilDataRadioTechnology=[0-9]+\([A-Za-z_]+\)')"
echo "    · Canal (EARFCN): $(dumpsys telephony.registry 2>/dev/null | grep -m1 -oE 'mChannelNumber=[0-9]+')  → 6150-6449 = banda 20"
hd=$(dumpsys telecom 2>/dev/null | grep -c 'prop=\[ HD\]')
echo; [ "$hd" -gt 0 ] && echo " ✅ Llamada HD → VoLTE funcionando" || echo " ▸ No se detecta llamada HD (¿estás en llamada?). Si en llamada la voz no es LTE, VoLTE no funciona con tu operador."
PHONE
