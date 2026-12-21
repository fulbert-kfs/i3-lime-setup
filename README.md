# i3 Lime Setup

Configuration **i3wm** prête à l'emploi, propre et légère, avec un thème sombre **#0D151B** et un accent **#D2F04F** (lime). Pensée pour une installation Kali/Debian (X11) — un script installe les paquets et déploie la config en une commande.

![preview](docs/preview.md)

## Aperçu

- **WM** : i3 (X11) + barre `i3status` (bas, fine) avec bouton power cliquable `⏻`
- **Thème** : fond `#0D151B`, texte `#EAF0EC`, accent `#D2F04F`
- **Lanceur** : rofi (drun/run/window) thème lime
- **Terminal** : Konsole (profil + colorscheme LimeDark)
- **Notifications** : dunst
- **Compositor** : picom (ombres/fades légers)
- **Fond d'écran** : `City_dark.png` (feh)
- **Lock** : i3lock
- **Clavier** : AZERTY (fr) par défaut, bascule FR/US

## Installation rapide

```bash
git clone https://github.com/<TON_USER>/i3-lime-setup.git
cd i3-lime-setup
chmod +x install.sh
./install.sh
```

Puis déconnecte-toi et choisis la session **i3** dans LightDM/GDM/SDDM (ou `startx /usr/bin/i3`).

> Le script fait un backup automatique de tes configs existantes dans `~/.config/i3-lime-backup/<timestamp>/`.

## Ce que fait `install.sh`

1. Installe les paquets nécessaires (i3, rofi, picom, dunst, feh, konsole, xinput, fonts, etc.)
2. Sauvegarde tes configs existantes
3. Déploie les configs dans `~/.config/` (i3, i3status, rofi, dunst, picom, gtk, konsole)
4. Installe le fond d'écran dans `~/Pictures/wallpapers/`
5. Installe la conf Xorg pour le scroll naturel du touchpad (`/etc/X11/xorg.conf.d/99-touchpad-natural.conf`)
6. Recharge le cache des polices

Options :

```bash
./install.sh --no-packages   # ne pas installer les paquets apt
./install.sh --no-backup     # ne pas sauvegarder les configs existantes
./install.sh --help
```

## Raccourcis clavier

| Raccourci | Action |
|---|---|
| `Super + Enter` | Terminal (Konsole) |
| `Super + d` | Lanceur d'applications (rofi) |
| `Super + Shift + d` | Lancer une commande (rofi run) |
| `Super + Tab` | Sélecteur de fenêtres |
| `Alt + F4` | Fermer la fenêtre (ou menu power si aucune fenêtre) |
| `Super + Shift + q` | Fermer la fenêtre |
| `Super + e` | Gestionnaire de fichiers (Thunar/pcmanfm) |
| `Super + b` | Navigateur |
| `Super + l` | Verrouiller + éteindre l'écran |
| `Super + Shift + x` | Verrouiller |
| `Ctrl + Space` | Basculer clavier FR (AZERTY) / US (QWERTY) |
| `Super + j/k/o/;` | Focus gauche/bas/haut/droite |
| `Super + Shift + j/k/o/;` | Déplacer la fenêtre |
| `Super + h` / `Super + v` | Split horizontal / vertical |
| `Super + x` | Basculer layout split |
| `Super + f` | Plein écran |
| `Super + s` / `Super + w` | Layout stacking / tabbed |
| `Super + Space` | Focus flottant/tiling |
| `Super + Shift + Space` | Basculer flottant |
| `Super + r` | Mode resize |
| `Super + 1..4` | Workspaces `all`, `dev`, `sys`, `sec` |
| `Super + Shift + 1..4` | Déplacer fenêtre vers workspace |
| `Super + Shift + c` | Recharger la config i3 |
| `Super + Shift + r` | Redémarrer i3 |
| `Super + Shift + e` | Quitter i3 |
| `Print` | Capture d'écran (plein) |
| `Shift + Print` | Capture d'écran (sélection) |

Touches média : volume, luminosité, play/pause/next/prev.

## Barre (i3status)

Barre en bas, fine (16px), police `0xProto Nerd Font Mono` pour la barre uniquement. Modules : disque, CPU, RAM, batterie, Wi-Fi, Ethernet, volume, heure — et un bouton **`⏻`** à droite qui ouvre le menu power (lock/suspend/hibernate/logout/reboot/shutdown/écran off).

## Structure du repo

```text
.
├── install.sh                  # Installeur (apt + déploiement)
├── uninstall.sh                # Restauration du dernier backup
├── README.md
├── LICENSE
├── wallpapers/
│   └── City_dark.png
└── config/
    ├── i3/                     # config i3 + scripts (powermenu, altf4, toggle clavier, touchpad, statusbar)
    ├── i3status/
    ├── rofi/                   # config + thème lime
    ├── dunst/
    ├── picom/
    ├── gtk-3.0/                # GTK2/3
    ├── konsole/                # profil + colorscheme LimeDark
    └── xorg/                   # scroll naturel touchpad (libinput)
```

## Personnalisation

- Couleurs : modifie les variables en haut de `config/i3/config` (`$bg`, `$accent`, `$fg`, etc.) puis `i3-msg reload`.
- Fond d'écran : remplace `wallpapers/City_dark.png` et/ou change le chemin dans `config/i3/config`.
- Workspaces : section `Workspaces` dans `config/i3/config`.
- Police barre : `bar { font pango:... }` dans `config/i3/config`.

## Dépannage

- **i3 n'apparaît pas dans LightDM** : vérifie `ls /usr/share/xsessions/i3.desktop` et que `i3` est installé (`which i3`).
- **Pas d'icônes dans la barre** : la barre utilise `0xProto Nerd Font Mono`. L'installateur tente de la télécharger automatiquement (curl+unzip). Sinon installe-la depuis https://www.nerdfonts.com/font-downloads puis `fc-cache -fv`.
- **Scroll touchpad non inversé** : vérifie `xinput list-props "SynPS/2 Synaptics TouchPad" | grep Natural` (doit être à `1`). La conf Xorg est dans `/etc/X11/xorg.conf.d/99-touchpad-natural.conf`.
- **Pas de réseau dans la barre** : `nm-applet` doit tourner (autostarté par la config i3).
- **Le bouton ⏻ ne répond pas** : redémarre i3 (`Super+Shift+R`).

## Publier sur GitHub

```bash
cd ~/Projets/i3-lime-setup
# crée un repo vide sur GitHub puis :
git remote add origin git@github.com:<TON_USER>/i3-lime-setup.git
git push -u origin main
```

## Licence

MIT — voir [LICENSE](LICENSE).
