
from enum import Enum
from PyQt6.QtGui import QImage, QPixmap, QIcon
from PyQt6.QtCore import QSize


class TrayIcon:

    class Type(Enum):
        Default = "default"
        SLight = "symbolic_light"
        SDark = "symbolic_dark"

    _DEFAULT = """<?xml version="1.0" encoding="utf-8"?>
<svg viewBox="0 0 256 256" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
  <g>
    <rect x="16" y="16" width="224" height="224" rx="56" fill="#1f9d63"/>
    <path fill="#ffffff" d="M 84 68 H 172 A 24 24 0 0 1 196 92 V 144 A 24 24 0 0 1 172 168 H 124 L 88 200 V 168 H 84 A 24 24 0 0 1 60 144 V 92 A 24 24 0 0 1 84 68 Z"/>
    <circle cx="90" cy="120" r="13" fill="#1f9d63"/>
    <circle cx="128" cy="120" r="13" fill="#1f9d63"/>
    <circle cx="166" cy="120" r="13" fill="#1f9d63"/>
  </g>
  {notify}
</svg>
"""

    _SYMBOLIC = """<?xml version="1.0" encoding="utf-8"?>
<svg viewBox="0 0 256 256" xmlns="http://www.w3.org/2000/svg">
  <g>
    <path fill="{color}" d="M 60 32 H 196 A 36 36 0 0 1 232 68 V 148 A 36 36 0 0 1 196 184 H 120 L 64 232 V 184 H 60 A 36 36 0 0 1 24 148 V 68 A 36 36 0 0 1 60 32 Z"/>
  </g>
  {notify}
</svg>
"""

    _DEFAULT_NOTIFICATION = """
  <rect y="116.592" width="{width}" height="136.107" style="fill: rgb(255, 0, 0); stroke: rgb(255, 0, 0);" rx="19.653" ry="19.653" x="{x}"/>
  <text style="fill: rgb(255, 255, 255); font-family: Arial, sans-serif; font-size: 65.9885px; text-anchor: end; white-space: pre;" transform="matrix(2.154438, 0, 0, 1.833654, -279.152802, -210.015335)" x="244.638" y="238.631">{number}</text>
"""

    @staticmethod
    def getIcon(theme=Type.Default, qtd=0) -> QIcon:
        """
        theme: default, symbolic_light, symbolic_dark
        qtd: quantidade
        """

        qtd = 999 if qtd >= 1000 else qtd

        # Determine notification size based on qtd
        data = TrayIcon._getNotificationData(qtd)
        notification = TrayIcon._DEFAULT_NOTIFICATION.format(
            x=data['x'], width=data['width'], number=qtd)
        n = notification if qtd > 0 else ""

        # Select the correct SVG template based on theme
        svg_str = TrayIcon._getSvgByTheme(theme, n)
        return TrayIcon.__build(svg_str)

    @staticmethod
    def _getNotificationData(qtd) -> dict:
        """Helper function to determine notification size based on qtd"""
        if len(str(qtd)) == 1:
            return dict(width=100.1, x=152.6)
        elif len(str(qtd)) == 2:
            return dict(width=180.3, x=72.5)
        else:
            return dict(width=249.428, x=3.286)

    @staticmethod
    def _getSvgByTheme(theme, notify) -> str:
        """Helper function to get SVG string based on theme"""
        if theme == TrayIcon.Type.Default:
            return TrayIcon._DEFAULT.format(notify=notify)
        elif theme == TrayIcon.Type.SLight:
            return TrayIcon._SYMBOLIC.format(color='#ffffff', notify=notify)
        else:
            return TrayIcon._SYMBOLIC.format(color='#241f31', notify=notify)

    @staticmethod
    def __build(svg_str) -> QIcon:
        svg_bytes = bytearray(svg_str, encoding='utf-8')
        qimg = QImage.fromData(svg_bytes, 'SVG')
        qpix = QPixmap.fromImage(qimg)
        return QIcon(qpix.scaled(QSize(128, 128)))
