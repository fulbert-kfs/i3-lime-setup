# Changelog

## 0.2.0 - 2026-12-20
- CLI `i3-lime` complète (install/theme/login/doctor/check/update/rollback/bootstrap/new-theme).
- Installation idempotente avec état (`~/.config/i3-lime-setup/install.env`), mode `--dry-run`, profils de paquets.
- Support paquets: Debian/Ubuntu/Kali (apt), Arch (pacman), Fedora (dnf), openSUSE (zypper).
- Menu thèmes rofi (`Super+Shift+T`) et lock screen synchronisé au thème actif.
- Rofi power menu thémé.
- Générateur de thèmes (`templates/` + `scripts/new-theme.sh`).
- Previews SVG des thèmes (`docs/previews/`).
- Bootstrap/rollback scripts, Makefile étendu, CI GitHub Actions, check renforcé.

## 0.1.0 - 2026-12-20
- Setup i3 initial (config, thèmes, install/uninstall, README).
