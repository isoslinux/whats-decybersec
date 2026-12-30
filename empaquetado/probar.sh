#!/usr/bin/env bash
# Pruebas que debe pasar cada versión antes de proponerse o publicarse.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
for prueba in whats_decybersec unified_sidebar settings_lazy_loading \
    about_settings_ui notifications_settings_ui update_checker \
    global_mute single_instance_lock; do
  python3 -m unittest discover -s tests -q -p "test_$prueba.py"
done
