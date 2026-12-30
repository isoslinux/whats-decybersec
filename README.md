# Whats-Decybersec

**WhatsApp para Linux, limpio.** Una aplicación de escritorio que abre WhatsApp
en su propia ventana y no añade nada más: ni publicidad, ni peticiones de
donación, ni barras o menús de por medio.

## De qué va

WhatsApp no ofrece una aplicación oficial para Linux, y muchas de las
alternativas añaden avisos y botones que no hacen falta. Este proyecto parte de
[ZapZap](https://github.com/rafatosta/zapzap), un buen cliente de código abierto
creado por Rafael Tosta, y lo deja en lo esencial.

- **Solo WhatsApp.** Al abrirlo se ve WhatsApp Web, sin nada alrededor.
- **Las opciones de WhatsApp Web.** Se carga la página oficial, así que sus
  funciones nuevas llegan solas.
- **Integrado en el escritorio.** Ventana propia, notificaciones, icono en la
  bandeja, inicio con el sistema y varias cuentas.
- **Código abierto.** Se puede revisar, modificar y compartir.

## Qué cambia respecto a ZapZap

- Se han quitado las donaciones, sus recordatorios y la página para informar de
  problemas.
- La barra lateral y el menú vienen ocultos; se pueden volver a activar en la
  configuración.
- No hay asistente inicial: se abre directamente el código QR.
- Tiene nombre, icono y paquetes propios.

## Instalar

| Sistema | Paquete |
|---|---|
| Fedora | `sudo dnf install ./whats-decybersec-*.noarch.rpm` |

Por ahora solo se publica el paquete de Fedora. El `.deb` y el `.AppImage` se
pueden construir con `empaquetado/`, pero dependen del motor web de Ubuntu, que
en la 26.04 no recibe los parches de seguridad recientes.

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
- **La aplicación:** `.github/workflows/whats-decybersec.yml` propone cada
  versión estable nueva de ZapZap en un pull request. El paquete se publica
  solo cuando alguien lo revisa y lo fusiona con «Create a merge commit».

## Desarrollo

Lo propio está en `zapzap/whats_decybersec.py` y `empaquetado/`; el paquete de Python
conserva el nombre `zapzap` para poder integrar sus versiones. El resto de la
documentación, en [docs/](docs/README.md), es la de ZapZap.

## Aviso

Es un proyecto independiente, sin relación con WhatsApp ni con Meta. WhatsApp es
una marca de su propietario.

## Licencia

Versión modificada de ZapZap desde la 7.5.3 (diciembre de 2026).

GPL-3.0 o posterior, igual que ZapZap. Ver [LICENSE](LICENSE).
