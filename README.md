# nix-config

Configuration NixOS déclarative d'ekinof : flakes, [flake-parts](https://flake.parts), [import-tree](https://github.com/vic/import-tree) et [Home Manager](https://github.com/nix-community/home-manager). Le dépôt suit le *dendritic pattern* : chaque fichier de `modules/` est un module flake-parts, chargé automatiquement.

| Couche | Choix | Fichier |
| --- | --- | --- |
| Compositeur | Niri | `features/desktop.nix` |
| Barre, lanceur, notifications | DankMaterialShell (Dux) | `features/desktop.nix` |
| Thème | Catppuccin Mocha, accent Mauve | `features/theme.nix` |
| Shell + prompt | Zsh + Starship | `features/terminal.nix` |
| Terminal | Ghostty | `features/terminal.nix` |
| Outils CLI | vim, bat, zoxide, yazi, fzf, ripgrep, fd, jq… | `features/cli-tooling.nix` |
| IDE | VS Code, JetBrains Toolbox, PhpStorm | `features/coding/ide.nix` |
| Conteneurs | Docker | `features/coding/docker.nix` |
| Git | git, GitHub CLI | `features/coding/git.nix` |
| Applis de bureau | Nautilus, File Roller, Loupe, Evince… | `features/gnome-apps.nix` |
| Mots de passe + SSH | Proton Pass | `features/security.nix` |
| Navigateur | Helium | `features/browser.nix` |
| Audio / vidéo | VLC | `features/media.nix` |

## Structure

```text
nix-config/
├── flake.nix                 # inputs + import-tree ./modules
├── flake.lock                # versions figées
└── modules/
    ├── flake-modules.nix     # active flake.modules, systèmes supportés
    ├── hosts/
    │   └── nixvm/            # un dossier par machine
    │       ├── default.nix               # assemble la machine : features + Home Manager
    │       ├── configuration.nix         # socle : boot, réseau, langue, clavier, compte
    │       └── hardware-configuration.nix  # matériel, généré puis enveloppé
    ├── features/             # une capacité par fichier (nixos.* et/ou homeManager.*)
    │   └── coding/
    └── users/
        └── ekinof.nix        # base Home Manager du compte
```

Une feature déclare `flake.modules.nixos.<nom>` (système) et/ou `flake.modules.homeManager.<nom>` (compte). Un hôte choisit ses features dans son `default.nix`. Un fichier ou dossier dont le nom commence par `_` est ignoré par import-tree.

## Ajouter un nouveau PC

Dans la suite, remplace `monpc` par le nom de la nouvelle machine.

### 1. Installer NixOS de base

1. Télécharger l'ISO **Graphical, 64-bit Intel/AMD** sur [nixos.org/download](https://nixos.org/download/) et la copier sur une clé USB.
2. Démarrer dessus et lancer l'installeur :
   - Langue : Français ; fuseau : Europe/Paris.
   - Clavier : English (US), variante **English (Macintosh)** (MX Mechanical Mini Mac).
   - Utilisateur : **ekinof**.
   - Bureau : **No desktop**.
   - Cocher **Allow unfree software**.
   - Partitions : effacer le disque, swap avec hibernation sur un portable, sans hibernation sinon.
3. Redémarrer et se connecter en console.

### 2. Récupérer le dépôt

```bash
nix-shell -p git gh
gh auth login
gh repo clone ekinof/nix-config ~/nix-config
cd ~/nix-config
```

### 3. Créer le dossier de l'hôte

```bash
mkdir -p modules/hosts/monpc

# matériel : copié depuis l'installation, enveloppé en module flake-parts
{
  echo '{'
  echo '  flake.modules.nixos.monpcHardware ='
  sed 's/^/    /' /etc/nixos/hardware-configuration.nix
  echo '  ;'
  echo '}'
} > modules/hosts/monpc/hardware-configuration.nix

# partir de la config de la VM
cp modules/hosts/nixvm/configuration.nix modules/hosts/monpc/
cp modules/hosts/nixvm/default.nix modules/hosts/monpc/
```

### 4. Adapter les deux fichiers copiés

**`modules/hosts/monpc/configuration.nix`**
- `nixvmConfiguration` → `monpcConfiguration`
- `nixos.nixvmHardware` → `nixos.monpcHardware`
- `networking.hostName = "monpc";`
- Supprimer `virtualisation.vmware.guest.enable` (propre à VMware).
- Comparer avec `/etc/nixos/configuration.nix` généré par l'installeur et reporter ce qui manque (chiffrement LUKS `boot.initrd.luks…`, chargeur de démarrage différent…).
- Selon le matériel, par exemple :
  - carte NVIDIA : `hardware.graphics.enable = true;`, `services.xserver.videoDrivers = [ "nvidia" ];`, `hardware.nvidia.open = true;`
  - Bluetooth : `hardware.bluetooth.enable = true;`
  - périphériques Logitech (récepteur Bolt) : `hardware.logitech.wireless.enable = true;` et `hardware.logitech.wireless.enableGraphical = true;` (Solaar)
- Garder `system.stateVersion` à la version de NixOS **installée sur ce PC** et ne plus le changer ensuite.

**`modules/hosts/monpc/default.nix`**
- `flake.nixosConfigurations.nixvm` → `flake.nixosConfigurations.monpc`
- `nixos.nixvmConfiguration` → `nixos.monpcConfiguration`
- Ajouter ou retirer des features dans les listes `nixos.*` et `hm.*`.

### 5. Construire

```bash
git add -A        # un flake ne voit que les fichiers suivis par git
sudo nixos-rebuild switch --flake .#monpc \
  --extra-experimental-features "nix-command flakes"
reboot
```

Le premier build télécharge plusieurs Go. L'option `--extra-experimental-features` n'est utile qu'à ce premier build : ensuite, la config active les flakes elle-même.

### 6. Après le premier démarrage

1. À l'écran de connexion, entrer le mot de passe : Niri démarre directement.
2. Ouvrir Ghostty (⌘ + T) et lancer `dms setup` : choisir `sudo`, **Niri**, systemd **Yes**. L'erreur finale sur `~/.config/ghostty/config` (lecture seule) est normale : Ghostty est géré par Home Manager.
3. DMS → Personalization → Theme & Colors → **Custom** → `~/.config/dms/custom-themes/catppuccin.json`, puis Mocha et Mauve.
4. Tester le clavier : ⌥ droit + e puis e = é ; la touche en haut à gauche = §.
5. Proton Pass : se connecter et activer l'agent SSH.
6. Committer et pousser le nouvel hôte :
   ```bash
   git add -A
   git commit -m "feat(hosts): add monpc"
   git push
   ```

## Au quotidien

| Action | Commande |
| --- | --- |
| Appliquer la config | `git add -A && sudo nixos-rebuild switch --flake ~/nix-config#<hôte>` |
| Mettre à jour les paquets | `nix flake update` puis la commande ci-dessus |
| Revenir à la version précédente | `sudo nixos-rebuild switch --rollback`, ou choisir une ancienne entrée au démarrage |
| Nettoyer le store | automatique (`nix.gc`, versions de plus de 7 jours) |

Messages de commit au format [Conventional Commits](https://www.conventionalcommits.org/fr/) : `feat(coding): …`, `fix(host): …`, `chore: update flake.lock`, `refactor: …`, `style(theme): …`.

## Pièges connus

- **`attribute '…' missing`** : une feature appelée dans `default.nix` n'existe pas (fichier supprimé ou renommé), ou le fichier n'a pas été ajouté avec `git add`.
- **`attribute 'environment.systemPackages' already defined`** : une même option écrite deux fois dans un fichier. Regrouper dans une seule liste.
- **`read-only file system`** sur un fichier de `~/.config` : il est géré par Home Manager. Le modifier dans le dépôt, pas à la main.
- Les groupes ajoutés à la main (`usermod`) sont réécrits au rebuild : les déclarer dans `extraGroups`.
