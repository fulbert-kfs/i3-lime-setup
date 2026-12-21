# i3 Lime Setup

Une configuration **i3wm** complète, propre et prête à l'emploi pour Linux (X11).  
Un script installe tout, déploie la config, et te laisse choisir ton **thème** au moment de l'installation (ou plus tard).

![Aperçu i3 Lime Setup](docs/screenshot.png)

## Pourquoi ce projet

- Installation en **une commande** (paquets + configs + fond d'écran + police)
- **4 thèmes** inclus (lime, nord, catppuccin, graphite) + facile d'en créer un
- Config **lisible** et modifiable (variables de couleurs, scripts séparés)
- Sauvegarde automatique de tes anciennes configs
- Désinstallation / restauration propre

## Aperçu rapide

- **WM** : i3 (X11) + barre `i3status` (bas, fine) avec bouton power `⏻` cliquable
- **Lanceur** : rofi (drun/run/window)
- **Terminal** : Konsole (profil + colorscheme par thème)
- **Notifications** : dunst
- **Compositor** : picom (ombres/fades légers)
- **Fond d'écran** : `City_dark.png` (feh)
- **Lock** : i3lock
- **Clavier** : AZERTY (fr) par défaut, bascule FR/US `Ctrl+Space`
- **Touchpad** : scroll naturel (libinput + conf Xorg)

## Installation

```bash
git clone https://github.com/<TON_USER>/i3-lime-setup.git
cd i3-lime-setup
chmod +x install.sh
./install.sh
```

Le script te propose de choisir un thème :

```
1) lime         Lime Dark          accent #D2F04F  fond #0D151B
2) nord         Nord               accent #88C0D0  fond #2E3440
3) catppuccin   Catppuccin Mocha   accent #CBA6F7  fond #1E1E2E
4) graphite     Graphite           accent #FFFFFF  fond #111111
```

Puis déconnecte-toi et choisis la session **i3** dans LightDM/GDM/SDDM (ou `startx /usr/bin/i3`).

### Options d'installation

```bash
./install.sh --theme nord      # choisir le thème directement
./install.sh --list-themes     # lister les thèmes
./install.sh --no-packages     # ne pas installer les paquets apt
./install.sh --no-backup       # ne pas sauvegarder les configs existantes
./install.sh --help
```

> Les backups sont sauvegardés dans `~/.config/i3-lime-backup/<timestamp>/`.

## Changer de thème après installation

```bash
i3-lime-theme nord
# ou
~/.config/i3-lime-setup/scripts/apply-theme.sh nord
```

Puis `i3-msg reload` (et rouvre Konsole pour le colorscheme).  
Les thèmes sont copiés dans `~/.config/i3-lime-setup/themes/` lors de l'installation.

Voir [themes/README.md](themes/README.md) pour créer ton propre thème.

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

## Barre

Barre en bas (16px). Modules : disque, CPU, RAM, batterie, Wi-Fi, Ethernet, volume, heure.  
Bouton **`⏻`** à droite (clic) : menu power (lock / suspend / hibernate / logout / reboot / shutdown / écran off).

> La barre utilise la police `0xProto Nerd Font Mono` (installée automatiquement par le script si absente).

## Structure du projet

```text
.
├── install.sh                  # Installeur (paquets + déploiement + choix du thème)
├── uninstall.sh                # Restauration du dernier backup
├── scripts/
│   └── apply-theme.sh          # Applique un thème aux configs
├── themes/                     # Thèmes (lime, nord, catppuccin, graphite)
│   ├── lime/
│   ├── nord/
│   ├── catppuccin/
│   └── graphite/
├── wallpapers/
│   └── City_dark.png
└── config/                     # Configs de base déployées dans ~/.config/
    ├── i3/                     # config + scripts (powermenu, altf4, toggle clavier, touchpad, statusbar)
    ├── i3status/
    ├── rofi/
    ├── dunst/
    ├── picom/
    ├── gtk-3.0/
    ├── konsole/
    └── xorg/
```

## Personnalisation

- **Thème** : `i3-lime-theme <nom>` ou édite `themes/<nom>/theme.env`
- **Couleurs manuelles** : variables en haut de `~/.config/i3/config` (`$bg`, `$accent`, `$fg`, ...)
- **Fond d'écran** : remplace `~/Pictures/wallpapers/City_dark.png` ou change le chemin dans `~/.config/i3/config`
- **Workspaces** : section "Workspaces" dans `~/.config/i3/config`
- **Raccourcis** : section "Keybindings" dans `~/.config/i3/config`

## Dépannage

- **i3 n'apparaît pas dans LightDM** : `ls /usr/share/xsessions/i3.desktop` et `which i3`
- **Barre cassée / JSON** : `~/.config/i3/statusbar.sh` (wrapper) et `i3status -c ~/.config/i3status/config`
- **Pas d'icônes dans la barre** : installe `0xProto Nerd Font Mono` puis `fc-cache -fv`
- **Scroll touchpad non inversé** : `xinput list-props "SynPS/2 Synaptics TouchPad" | grep Natural` (doit être à `1`). Conf Xorg : `/etc/X11/xorg.conf.d/99-touchpad-natural.conf`
- **Pas de réseau dans la barre** : `nm-applet` doit tourner

## Désinstallation

```bash
./uninstall.sh
```

Restaure le dernier backup trouvé dans `~/.config/i3-lime-backup/`.

## Publier sur GitHub

```bash
cd ~/Projets/i3-lime-setup
# crée un repo vide sur GitHub puis :
git remote add origin git@github.com:<TON_USER>/i3-lime-setup.git
git push -u origin main
```

## Licence

MIT — voir [LICENSE](LICENSE).
