from PyQt6.QtCore import QFileInfo, QUrl

__version__ = '7.5.3'
__appname__ = 'Chat Limpio'
# Proyecto del que deriva; los catálogos de traducción conservan su nombre.
__upstream__ = 'ZapZap'
__upstream_url__ = 'https://github.com/rafatosta/zapzap'
__comment__ = 'WhatsApp Messenger for linux'
__domain__ = 'io.github.isoslinux'
__desktopid__ = 'io.github.isoslinux.ChatLimpio'
__appid__ = 'chat-limpio-application'

__author__ = 'Rafael Tosta'
__email__ = 'rafa.ecomp@gmail.com'
__repository__ = 'isoslinux/chat-limpio'
__website__ = f'https://github.com/{__repository__}'
__bugreport__ = f'{__website__}/issues'
__releases__ = f'{__website__}/releases'
__licence__ = 'GNU General Public License v3.0'

__downloadPage__ = f'{__releases__}/latest'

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
