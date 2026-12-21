# Thèmes

Chaque thème est un dossier contenant :

- `theme.env` — variables de couleurs (source de vérité)
- `*.colorscheme` — schéma de couleurs Konsole

## Thèmes inclus

| Nom | Style | Accent | Fond |
|---|---|---|---|
| `lime` | Sombre, accent lime (défaut) | `#D2F04F` | `#0D151B` |
| `nord` | Palette Nord, frais et calme | `#88C0D0` | `#2E3440` |
| `catppuccin` | Catppuccin Mocha, doux | `#CBA6F7` | `#1E1E2E` |
| `graphite` | Monochrome, minimal | `#FFFFFF` | `#111111` |
| `omarchy` | Teal/noir, style Omarchy | `#4FD6BE` | `#111216` |
| `apple-dark` | Sobre, Apple-inspired sombre | `#0A84FF` | `#1C1C1E` |
| `apple-light` | Clair, Apple-inspired | `#0071E3` | `#F5F5F7` |

## Changer de thème

Après installation :

```bash
i3-lime-theme nord
# ou
~/.config/i3-lime-setup/scripts/apply-theme.sh nord
```

Puis recharge i3 : `i3-msg reload` (et rouvre Konsole).

## Créer ton propre thème

1. Copie un dossier existant :

```bash
cp -r themes/lime themes/mon-theme
```

2. Édite `themes/mon-theme/theme.env` (couleurs BG/FG/ACCENT...).
3. Renomme/édite le fichier `.colorscheme` Konsole et mets `KONSOLE_SCHEME` au bon nom.
4. Applique :

```bash
./scripts/apply-theme.sh mon-theme
```

Les variables `theme.env` :

- `BG`, `BG2`, `BG3` — fonds (principal, secondaire, surfaces)
- `FG`, `FG_DIM` — texte principal / atténué
- `ACCENT`, `ACCENT2` — couleur d'accent (bordure fenêtre active, bouton power, sélection)
- `URGENT` — alertes
- `BLACK` — texte sur fond accent
- `GTK_THEME`, `ICON_THEME` — thèmes GTK/icônes
- `KONSOLE_SCHEME` — nom du colorscheme Konsole
