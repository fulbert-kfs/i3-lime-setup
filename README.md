# i3 Lime Setup

Une configuration **i3wm** complète, propre et prête à l'emploi pour Linux (X11).  
Un script installe tout, déploie la config, et te laisse choisir ton **thème** au moment de l'installation (ou plus tard).

![Aperçu i3 Lime Setup](docs/screenshot.png)

## Pourquoi ce projet

- Installation en **une commande** (paquets + configs + fond d'écran + police)
- **7 thèmes** inclus (lime, nord, catppuccin, graphite, omarchy, apple-dark, apple-light) + facile d'en créer un
- **CLI `i3-lime`** : installer, changer de thème, diagnostiquer, mettre à jour
- **Menu de thèmes** (`Super+Shift+T`) + écran de verrouillage synchronisé au thème
- Config **lisible** et modifiable (variables de couleurs, scripts séparés)
- Script d'**écran de connexion** LightDM (slick-greeter / lightdm-gtk-greeter)
- `Makefile` + `scripts/check.sh` + CI GitHub Actions
- Sauvegarde automatique de tes anciennes configs + désinstallation propre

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
git clone https://github.com/fulbert-kfs/i3-lime-setup.git
cd i3-lime-setup
chmod +x install.sh
./install.sh
```

Le script te propose de choisir un thème (exemples) :

- `lime` — Lime Dark (accent #D2F04F, fond #0D151B)
- `nord` — Nord
- `catppuccin` — Catppuccin Mocha
- `graphite` — Graphite monochrome
- `omarchy` — style Omarchy (teal/noir)
- `apple-dark` — Apple-inspired sombre (sobre, bleu système)
- `apple-light` — Apple-inspired clair

Puis déconnecte-toi et choisis la session **i3** dans LightDM/GDM/SDDM (ou `startx /usr/bin/i3`).

### Options d'installation

```bash
./install.sh --theme nord                 # choisir le thème directement
./install.sh --theme apple-dark --profile laptop
./install.sh --with-login                 # configure aussi l'écran de connexion LightDM
./install.sh --dry-run --no-packages      # simuler sans rien modifier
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

> Les backups sont sauvegardés dans `~/.config/i3-lime-backup/<timestamp>/`.

## Changer de thème après installation

```bash
i3-lime theme nord
# ou menu rofi
i3-lime theme --menu
# raccourci i3
# Super+Shift+T
```

Puis `i3-msg reload` (et rouvre Konsole pour le colorscheme).  
Les thèmes sont copiés dans `~/.config/i3-lime-setup/themes/` lors de l'installation.

Voir [themes/README.md](themes/README.md) pour créer ton propre thème.

## CLI

```bash
i3-lime install --theme lime --profile laptop
i3-lime theme nord
i3-lime theme --menu
i3-lime login apple-dark
i3-lime doctor
i3-lime check
i3-lime update
```

Profils de paquets (`--profile`): `minimal`, `laptop`, `dev`, `pentest`.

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
| `Super + Shift + t` | Menu de thèmes (rofi) |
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

## Écran de connexion (LightDM)

Le projet inclut une config pour l'écran de connexion (fond d'écran + thème GTK/icônes + horloge) :

```bash
sudo ./scripts/install-login.sh apple-dark
# ou pendant l'installation
./install.sh --with-login --theme apple-dark
```

Greeters supportés automatiquement :
- `lightdm-gtk-greeter` (Kali/XFCE courant)
- `slick-greeter`

Fichiers modèles : `config/lightdm/`.

## Structure du projet

```text
.
├── install.sh                  # Installeur (paquets + déploiement + choix du thème)
├── uninstall.sh                # Restauration du dernier backup
├── Makefile                    # Raccourcis (install/theme/login/check)
├── scripts/
│   ├── apply-theme.sh          # Applique un thème aux configs
│   ├── install-login.sh        # Configure LightDM (écran de connexion)
│   └── check.sh                # Vérifie la syntaxe/structure
├── themes/                     # Thèmes (lime, nord, catppuccin, graphite, omarchy, apple-*)
│   ├── lime/
│   ├── nord/
│   ├── catppuccin/
│   ├── graphite/
│   ├── omarchy/
│   ├── apple-dark/
│   └── apple-light/
├── wallpapers/
│   └── City_dark.png
├── config/                     # Configs de base déployées dans ~/.config/
│   ├── i3/                     # config + scripts (powermenu, altf4, toggle clavier, touchpad, statusbar)
│   ├── i3status/
│   ├── rofi/
│   ├── dunst/
│   ├── picom/
│   ├── gtk-3.0/
│   ├── konsole/
│   ├── xorg/
│   └── lightdm/                # modèles greeter
└── docs/
```

## Personnalisation

- **Thème** : `i3-lime-theme <nom>` ou édite `themes/<nom>/theme.env`
- **Nouveau thème** : copie `themes/lime` → `themes/mon-theme`, édite `theme.env` + `.colorscheme`
- **Couleurs manuelles** : variables en haut de `~/.config/i3/config` (`$bg`, `$accent`, `$fg`, ...)
- **Fond d'écran** : remplace `~/Pictures/wallpapers/City_dark.png` ou change le chemin dans `~/.config/i3/config`
- **Workspaces** : section "Workspaces" dans `~/.config/i3/config`
- **Raccourcis** : section "Keybindings" dans `~/.config/i3/config`
- **Design Apple/Omarchy** : applique `apple-dark`, `apple-light` ou `omarchy` (les thèmes ajustent accent, fond, GTK et Konsole).  
  Le design "Apple" est volontairement sobre : hiérarchie claire, contraste net, peu de décoration, feedback visible (inspiré des principes Apple : clarté, profondeur, cohérence).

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
git remote add origin https://github.com/fulbert-kfs/i3-lime-setup.git
git push -u origin main
```

## Licence

MIT — voir [LICENSE](LICENSE).
