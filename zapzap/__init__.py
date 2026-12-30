from PyQt6.QtCore import QFileInfo, QUrl

__version__ = '7.5.3'
__appname__ = 'ZapZap'
__comment__ = 'WhatsApp Messenger for linux'
__domain__ = 'com.rtosta'
__desktopid__ = 'com.rtosta.zapzap'
__appid__ = 'zapzap-application'

__author__ = 'Rafael Tosta'
__email__ = 'rafa.ecomp@gmail.com'
__website__ = 'https://rtosta.com/zapzap/'
__bugreport__ = 'https://github.com/rafatosta/zapzap/issues'
__releases__ = 'https://github.com/rafatosta/zapzap/releases'
__licence__ = 'GNU General Public License v3.0'

__downloadPage__ = 'https://rtosta.com/zapzap/#download'

__whatsapp_url__ = 'https://web.whatsapp.com/'
__allowed_hosts__ = [
    QUrl(__whatsapp_url__).host().lower(),
    "webtp.whatsapp.net",
    "static.whatsapp.net"
]

# Link para pegar o userAgent: http://httpbin.org/user-agent
import sys
if sys.platform == "win32":
    # User agent para Windows, para evitar que o WhatsApp Web mostre a mensagem de "navegador não suportado", porém aparece a mensagem de baixar aplicativo nativo. Usar o do linux funciona e permite realizar as chamadas.
    __user_agent__ = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
elif sys.platform == "darwin":
    __user_agent__ = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
else:
    __user_agent__ = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

LIMITE_USERS = 5

APP_PATH = QFileInfo(__file__).absolutePath()

# --- Whats-Decybersec -----------------------------------------------------------
# Identidad propia. Va al final, sin tocar las líneas de arriba, para que la
# versión y los datos de ZapZap se integren sin conflictos.
__upstream__ = __appname__
__upstream_url__ = 'https://github.com/rafatosta/zapzap'
__appname__ = 'Whats-Decybersec'
__domain__ = 'io.github.isoslinux'
__desktopid__ = 'io.github.isoslinux.WhatsDecybersec'
__appid__ = 'whats-decybersec-application'
__repository__ = 'isoslinux/whats-decybersec'
__website__ = f'https://github.com/{__repository__}'
__bugreport__ = f'{__website__}/issues'
__releases__ = f'{__website__}/releases'
__downloadPage__ = f'{__releases__}/latest'
