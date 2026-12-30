from pathlib import Path

from PyQt6.QtCore import QUrl
from PyQt6.QtGui import QDesktopServices

from gettext import gettext as _

from zapzap import __bugreport__
from zapzap.features.alerts.alert_manager import AlertManager
import logging

logger = logging.getLogger(__name__)


class DialogDumpHandler:

    ISSUE_URL = __bugreport__

    @staticmethod
    def show_dialog(zip_path: Path) -> None:
        folder_path = zip_path.parent
        folder_url = QUrl.fromLocalFile(str(folder_path))

        # Debug auxiliar (opcional)
        logger.info(f"Showing crash dialog for dump at: {zip_path}")
        logger.info(f"Folder URL: {folder_url.toString()}")

        # Los fallos de esta versión no son del autor de ZapZap: sin su correo.
        message = "\n".join(
            line
            for line in _(
                "A diagnostic report was generated automatically at:\n\n"
                "{path}\n\n"
                "Please send this file to support so we can investigate the issue.\n\n"
                "Report channels:\n"
                " - Issue tracker: {issue_url}\n"
                " - Email: {email}"
            ).splitlines()
            if "{email}" not in line
        )

        open_folder = AlertManager.critical_action(
            None,
            _("Unexpected Error"),
            _("The application encountered an unexpected error."),
            message.format(
                path=zip_path,
                issue_url=DialogDumpHandler.ISSUE_URL,
            ),
            _("Open folder"),
        )

        if open_folder:
            QDesktopServices.openUrl(folder_url)
