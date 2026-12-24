# i3 Lime Setup

Setup **i3wm** complet, propre et installable en une commande, pensé pour **Kali Linux (XFCE installé, X11)** mais compatible Debian/Ubuntu/Arch/Fedora/openSUSE.

![i3 Lime Setup desktop](docs/screenshot.png)

## Pourquoi ce projet

- Installation en **une commande** (paquets + configs + fond d'écran + police)
- **7 thèmes** inclus (lime, nord, catppuccin, graphite, omarchy, apple-dark, apple-light) + générateur de thèmes
- **CLI `i3-lime`** : installer, changer de thème, diagnostiquer, mettre à jour, rollback
- **Menu de thèmes** (`Super+Shift+T`) + écran de verrouillage synchronisé au thème
- **Dry-run**, profils de paquets, détection OS (Debian/Arch/Fedora/openSUSE)
- Config **lisible** et modifiable (variables de couleurs, scripts séparés)
- Script d'**écran de connexion** LightDM (slick-greeter / lightdm-gtk-greeter)
- `Makefile` + `scripts/check.sh` + CI GitHub Actions
- Sauvegarde automatique de tes anciennes configs + désinstallation/rollback propre

## Aperçu des thèmes

| | | |
|---|---|---|
| ![lime](docs/previews/lime.svg) | ![nord](docs/previews/nord.svg) | ![catppuccin](docs/previews/catppuccin.svg) |
| ![graphite](docs/previews/graphite.svg) | ![omarchy](docs/previews/omarchy.svg) | ![apple-dark](docs/previews/apple-dark.svg) |
| ![apple-light](docs/previews/apple-light.svg) |  |  |

## Installation rapide

```bash
git clone https://github.com/fulbert-kfs/i3-lime-setup.git
cd i3-lime-setup
./install.sh
```

Ou bootstrap en un bloc :

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/fulbert-kfs/i3-lime-setup/main/scripts/bootstrap.sh)" -- --theme lime --profile laptop
```

L'installeur te propose un thème, installe les paquets (selon l'OS), sauvegarde tes configs existantes, puis déploie le setup.

### Options d'installation

```bash
./install.sh --theme nord                 # choisir le thème directement
./install.sh --theme apple-dark --profile laptop
./install.sh --with-login                 # configure aussi l'écran de connexion LightDM
./install.sh --dry-run --no-packages      # simuler sans rien modifier
./install.sh --profile dev                # minimal|laptop|dev|pentest
./install.sh --list-themes
./install.sh --help
```

Équivalent CLI / Makefile :

```bash
./bin/i3-lime install --theme omarchy --profile dev
./bin/i3-lime theme --menu
./bin/i3-lime doctor
make install PROFILE=laptop
make theme THEME=omarchy
make login THEME=apple-dark
make check
```

## CLI

```bash
i3-lime install --theme lime --profile laptop
i3-lime theme nord
i3-lime theme --menu
i3-lime new-theme mytheme --accent "#7aa2f7" --bg "#1a1b26"
i3-lime login apple-dark
i3-lime doctor
i3-lime check
i3-lime update
i3-lime rollback
i3-lime list-themes
i3-lime list-profiles
```

Profils de paquets (`--profile`): `minimal`, `laptop`, `dev`, `pentest`.

## Ce que ça installe / configure

- **i3wm + i3status** (barre en bas, compacte, tout à droite)
- **Rofi** (lanceur + menu thème + menu power)
- **Dunst** (notifications)
- **Picom** (compositor léger)
- **Konsole** (terminal par défaut) + profil/couleurs
- **GTK/icônes** (Papirus, thème sombre/clair selon le thème)
- **feh** (fond d'écran `~/Pictures/wallpapers/City_dark.png`)
- **Lock** : script `~/.config/i3/lock.sh` synchronisé au thème (i3lock-color si dispo)
- **Presse-papier** : `xfce4-clipman`, icône systray native placée avant l'icône réseau via `clipman-tray-order.sh`
- Police de la barre : **0xProto Nerd Font Mono** (téléchargée automatiquement si absente)

## Raccourcis clavier

| Raccourci | Action |
|---|---|
| `Super + Enter` | Terminal (Konsole) |
| `Super + d` | Lanceur d'applications (rofi) |
| `Super + Tab` | Sélecteur de fenêtres (rofi) |
| `Super + e` | Gestionnaire de fichiers (Thunar) |
| `Super + b` | Navigateur |
| `Alt + F4` | Fermer la fenêtre / menu power si aucune fenêtre |
| `Super + l` | Verrouiller + éteindre l'écran |
| `Super + Shift + x` | Verrouiller |
| `Super + Shift + t` | Menu de thèmes (rofi) |
| `Super + Shift + v` | Historique presse-papier (rofi/xfce4-clipman) |
| `Ctrl + Space` | Basculer clavier FR (AZERTY) / US (QWERTY) |
| `Super + 1..4` | Workspaces: `all`, `dev`, `sys`, `sec` |
| `Super + Shift + 1..4` | Déplacer la fenêtre vers un workspace |
| `Super + h` / `Super + v` | Split horizontal / vertical |
| `Super + f` | Plein écran |
| `Super + r` | Mode resize |
| `Super + Shift + c` | Recharger la config i3 |
| `Super + Shift + r` | Redémarrer i3 |
| `Print` | Capture écran (plein) |
| `Shift + Print` | Capture zone |
| `Super + Print` | Capture fenêtre active |

> Les captures sont enregistrées dans `~/Pictures/Screenshots/`.

## Changer de thème après installation

```bash
i3-lime theme nord
# ou menu rofi
i3-lime theme --menu
# raccourci i3
# Super+Shift+T

# Couleurs personnalisées
i3-lime color --accent "#7aa2f7" --bg "#1a1b26" --fg "#c0caf5"
i3-lime color --show
i3-lime color --reset   # revient au thème/couleurs de base (lime)
```

Puis `i3-msg reload` (et rouvre Konsole pour le colorscheme).  
Les thèmes sont copiés dans `~/.config/i3-lime-setup/themes/` lors de l'installation.

## Couleurs personnalisées

Tu peux modifier les couleurs sans créer un thème complet :

```bash
i3-lime color --show
i3-lime color --accent "#7aa2f7" --accent2 "#5e8bd8"
i3-lime color --bg "#1a1b26" --bg2 "#24283b" --bg3 "#414868"
i3-lime color --fg "#c0caf5" --fg-dim "#9aa5ce"
i3-lime color --reset
```

`--reset` remet les couleurs de base actuelles (thème `lime`).

## Créer un nouveau thème

```bash
i3-lime new-theme mytheme --label "My Theme" --accent "#7aa2f7" --bg "#1a1b26" --fg "#c0caf5"
i3-lime theme mytheme
```

Le générateur crée `themes/mytheme/theme.env` + un colorscheme Konsole à partir des templates.

## Écran de connexion (LightDM)

Le projet inclut un script pour appliquer le même thème à l'écran de connexion LightDM :

```bash
sudo ./scripts/install-login.sh apple-dark
# ou
i3-lime login apple-dark
```

Le script configure **slick-greeter** (s'il est présent) ou **lightdm-gtk-greeter**, avec le fond d'écran du projet.

## Support OS / paquets

Le mapping automatique cible : Debian/Ubuntu/Kali (apt), Arch (pacman), Fedora (dnf), openSUSE (zypper).  
Sur une autre distro, utilise `--no-packages` puis installe les dépendances listées dans `install.sh`.

## Désinstallation / rollback

```bash
./uninstall.sh
# ou
i3-lime rollback
```

Le dernier backup est restauré (créé dans `~/.config/i3-lime-backup/<timestamp>/`).

## Structure

```text
.
├── bin/i3-lime
├── lib/common.sh
├── install.sh
├── uninstall.sh
├── Makefile
├── VERSION
├── config/
│   ├── i3/ (config, lock.sh, powermenu.sh, theme-menu.sh, statusbar.sh...)
│   ├── rofi/ (config.rasi, theme.rasi, powermenu.rasi)
│   ├── dunst/ i3status/ picom/ gtk-3.0/ konsole/ lightdm/ xorg/
├── scripts/ (apply-theme.sh, install-login.sh, doctor.sh, update.sh, bootstrap.sh, rollback.sh, new-theme.sh, check.sh)
├── templates/ (theme.env.tmpl, Konsole.colorscheme.tmpl)
├── themes/
│   ├── lime/ nord/ catppuccin/ graphite/ omarchy/ apple-dark/ apple-light/
└── docs/ (screenshot.png, previews/*.svg)
```

## Notes

- Testé sur Kali (X11). Fonctionne aussi sous Debian/Ubuntu/Arch/Fedora/openSUSE avec adaptation mineure.
- Le touchpad est configuré en **scroll naturel** (inversé). Modifie `config/i3/touchpad-natural-scroll.sh` si tu veux le comportement classique.
- La conf Xorg du touchpad est installée dans `/etc/X11/xorg.conf.d/` (nécessite `sudo`).
- Pas de `sudo` dans cette session de dev : les tests système (apt/LightDM install réelle) ne sont pas exécutés ici; validation faite via `scripts/check.sh` et dry-run.

## Licence

MIT — voir [LICENSE](LICENSE).
