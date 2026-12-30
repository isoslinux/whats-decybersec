"""Lo propio de Whats-Decybersec sobre ZapZap: nombre visible y valores iniciales.

Se concentra aquí para que integrar versiones nuevas de ZapZap sea sencillo.
"""

import gettext

from zapzap import __appname__, __upstream__

FIRST_RUN_KEY = "whats_decybersec/defaults_applied"

# Solo se ve WhatsApp: sin columna, menú ni asistente propios. Todo se puede
# volver a activar en Configuración (Ctrl+P) y nunca se sobrescribe después.
FIRST_RUN_DEFAULTS = {
    "system/sidebar": False,
    "system/menubar": False,
    "system/unified_sidebar_enabled": False,
    "onboarding/initial_setup_completed": True,
}

_installed = False


def _rebrand(text):
    return text.replace(__upstream__, __appname__)


def install_branding():
    """Cambia el nombre en los textos sin tocar los catálogos de ZapZap.

    Debe llamarse antes de importar la interfaz, que hace
    ``from gettext import gettext as _``.
    """
    global _installed
    if _installed:
        return
    _installed = True
    original_gettext, original_ngettext = gettext.gettext, gettext.ngettext
    gettext.gettext = lambda message: _rebrand(original_gettext(message))
    gettext.ngettext = lambda one, many, n: _rebrand(
        original_ngettext(one, many, n)
    )


def apply_first_run_defaults():
    from zapzap.core.config.settings_manager import SettingsManager

    if SettingsManager.get(FIRST_RUN_KEY, False):
        return
    for key, value in FIRST_RUN_DEFAULTS.items():
        if not SettingsManager.contains(key):
            SettingsManager.set(key, value)
    SettingsManager.set(FIRST_RUN_KEY, True)
