#!/system/bin/sh
# Re-añade Google Play Services (canal de avisos FCM) a la lista que respeta el congelador
# de HyperOS cuando el gestor de bateria de Xiaomi la reescribe. Solo añade; no toca el resto.
# Lo ejecuta la macro "Proteger avisos" de MacroDroid via Shizuku.
for P in com.google.android.gms; do
  M=$(settings get system MILLET_NO_RESTRICT_APP)
  case ", $M," in *", $P,"*) ;; *) [ "$M" = "null" ] || [ -z "$M" ] && settings put system MILLET_NO_RESTRICT_APP "$P" || settings put system MILLET_NO_RESTRICT_APP "$M, $P"; echo "$(date '+%F %T') re-anadido $P" >> /data/local/tmp/proteger_avisos.log;; esac
done
