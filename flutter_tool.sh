#!/bin/bash

set -e

show_help() {
  echo "Ús: ./flutter_tool.sh [opcions]"
  echo ""
  echo "Opcions disponibles:"
  echo "  --firebase-login         Fer login a Firebase"
  echo "  --flutterfire-config     Configurar Firebase amb flutterfire"
  echo "  -i, --install-apk        Instal·lar APK release en un dispositiu connectat"
  echo "  -a, --build-assets       Generar les icones de l'app (flutter_launcher_icons)"
  echo "  -b, --build-android      Construir l'app Android (.aab release)"
  echo "  -r, --build-release      Construir APK release"
  echo "  -x, --build-linux        Construir l'app Linux (release)"
  echo "  --build-web              Construir l'app Web (release)"
  echo "  -l, --gen-l10n           Generar fitxers de localització"
  echo "  -w, --wipe-cache         Netejar la caché i les dades locals d'Overmaps"
  echo "  -h, --help               Mostrar aquesta ajuda"
}

run_firebase_login=false
run_flutterfire_config=false
run_gen_l10n=false
run_build_assets=false
run_build_android=false
run_build_release=false
run_build_linux=false
run_build_web=false
run_wipe_cache=false
run_install_apk=false

if [ $# -eq 0 ]; then
  show_help
  exit 0
fi

for arg in "$@"; do
  case $arg in
    --firebase-login)
      run_firebase_login=true
      ;;
    --flutterfire-config)
      run_flutterfire_config=true
      ;;
    -i|--install-apk)
      run_install_apk=true
      ;;
    -a|--build-assets)
      run_build_assets=true
      ;;
    -b|--build-android)
      run_build_android=true
      ;;
    -r|--build-release)
      run_build_release=true
      ;;
    -x|--build-linux)
      run_build_linux=true
      ;;
    --build-web)
      run_build_web=true
      ;;
    -l|--gen-l10n)
      run_gen_l10n=true
      ;;
    -w|--wipe-cache)
      run_wipe_cache=true
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      echo "Opció desconeguda: $arg"
      show_help
      exit 1
      ;;
  esac
done

if $run_firebase_login; then
  echo "▶️ firebase login"
  firebase login
fi

if $run_flutterfire_config; then
  echo "▶️ flutterfire configure"
  flutterfire configure
fi

if $run_gen_l10n; then
  echo "▶️ flutter gen-l10n"
  flutter gen-l10n
fi

if $run_build_assets; then
  echo "▶️ dart run flutter_launcher_icons"
  dart run flutter_launcher_icons
fi

if $run_build_android; then
  echo "▶️ flutter build appbundle --release"
  flutter clean
  flutter build appbundle --release
fi

if $run_build_release; then
  echo "▶️ flutter build apk --release"
  flutter clean
  flutter build apk --release
fi

if $run_build_linux; then
  echo "▶️ flutter build linux --release"
  flutter build linux --release
fi

if $run_build_web; then
  echo "▶️ flutter build web --release"
  flutter build web --release
fi

if $run_wipe_cache; then
  echo "▶️ Netejant la caché i les dades locals d'Overmaps"
  rm -rf ~/.local/share/com.xicra.overmaps
  rm -rf ~/.cache/com.xicra.overmaps
  echo "✅ Caché i dades netejades"
fi

if $run_install_apk; then
  echo "▶️ Buscant dispositius connectats..."
  devices=$(adb devices | grep -w "device" | awk '{print $1}')
  if [ -z "$devices" ]; then
    echo "❌ No s'ha trobat cap dispositiu connectat via ADB."
    exit 1
  fi

  echo "Dispositius disponibles:"
  select selected_device in $devices; do
    if [ -n "$selected_device" ]; then
      apk_path="build/app/outputs/flutter-apk/app-release.apk"
      if [ ! -f "$apk_path" ]; then
        echo "❌ No s'ha trobat l'APK: $apk_path"
        echo "▶️ Has executat abans l'opció -r/--build-release?"
        exit 1
      fi
      echo "▶️ Instal·lant APK en $selected_device..."
      adb -s "$selected_device" install -r "$apk_path"
      echo "✅ APK instal·lat correctament!"
      break
    else
      echo "❌ Selecció no vàlida."
    fi
  done
fi
