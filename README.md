# Whats-Decybersec

WhatsApp Web en su propia ventana para Linux, sin publicidad, sin peticiones de
donación y sin barras añadidas: al abrirlo solo se ve WhatsApp.

Es una versión modificada de [ZapZap](https://github.com/rafatosta/zapzap), de
Rafael Tosta, desde su versión 7.5.3 (diciembre de 2026). No está afiliada a
WhatsApp ni a Meta.

## Instalar

| Sistema | Paquete |
|---|---|
| Fedora | `sudo dnf install ./whats-decybersec-*.noarch.rpm` |
| Ubuntu 25.04 o posterior, Debian 13 | `sudo apt install ./whats-decybersec_*_all.deb` |
| Cualquier otra | Dar permiso de ejecución al `.AppImage` y abrirlo |

En Fedora, los vídeos de WhatsApp necesitan además el descodificador H.264, que
está en [RPM Fusion](https://rpmfusion.org/Configuration):

```bash
sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
sudo dnf install libavcodec-freeworld
```

## Usar

La primera vez se enlaza con el móvil escaneando el código QR. La configuración
propia (cuentas, notificaciones, inicio con el sistema, barra lateral) se abre
con `Ctrl+P` o desde el icono de la bandeja.

## Actualizaciones

- **Funciones de WhatsApp:** llegan solas, porque se carga WhatsApp Web.
- **La aplicación:** `.github/workflows/whats-decybersec.yml` integra cada versión
  estable nueva de ZapZap y publica los paquetes.

## Desarrollo

Lo propio está en `zapzap/whats_decybersec.py` y `empaquetado/`; el paquete de Python
conserva el nombre `zapzap` para poder integrar sus versiones. El resto de la
documentación, en [docs/](docs/README.md), es la de ZapZap.

## Licencia

GPL-3.0 o posterior, igual que ZapZap. Ver [LICENSE](LICENSE).
