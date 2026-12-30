Name:           chat-limpio
Version:        %{version_app}
Release:        1
Summary:        Cliente de escritorio limpio para WhatsApp Web
License:        GPL-3.0-or-later
URL:            https://github.com/isoslinux/chat-limpio
BuildArch:      noarch

Requires:       python3
Requires:       python3-pyqt6
Requires:       python3-pyqt6-webengine
Requires:       qt6-qtsvg
Requires:       qt6-qtwayland
# Vídeos H.264: está en RPM Fusion; sin ese repositorio, dnf lo ignora.
Recommends:     libavcodec-freeworld

# La aplicación no se instala en site-packages: sirve para cualquier Python.
%global __requires_exclude ^python\\(abi\\)
%global __brp_python_bytecompile %{nil}

%description
Abre WhatsApp Web en su propia ventana, sin publicidad ni avisos de donación.
Versión modificada de ZapZap. Proyecto no afiliado a WhatsApp ni a Meta.

%install
bash %{raiz}/empaquetado/instalar-arbol.sh %{buildroot} RPM

%files
%license /usr/share/doc/chat-limpio/copyright
/usr/bin/chat-limpio
/usr/share/chat-limpio
/usr/share/applications/io.github.isoslinux.ChatLimpio.desktop
/usr/share/icons/hicolor/scalable/apps/io.github.isoslinux.ChatLimpio.svg
