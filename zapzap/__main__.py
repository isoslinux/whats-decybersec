"""Whats-Decybersec executable module."""

import sys

from zapzap.whats_decybersec import apply_first_run_defaults, install_branding

# Before the interface modules are imported: they bind gettext at import time.
install_branding()

from zapzap.app.application import main as _main  # noqa: E402


def main():
    apply_first_run_defaults()
    return _main()


if __name__ == "__main__":
    sys.exit(main())
