# nix-config

Configuration NixOS déclarative d'ekinof : flakes, [flake-parts](https://flake.parts), [import-tree](https://github.com/vic/import-tree) et [Home Manager](https://github.com/nix-community/home-manager). Le dépôt suit le *dendritic pattern* : chaque fichier de `modules/` est un module flake-parts, chargé automatiquement.

> **Le dépôt doit être cloné dans `~/nix-config`.** La config de Niri et les fonds d'écran sont des liens modifiables vers `~/nix-config/assets/` ; ailleurs, ces liens seraient cassés.

| Couche | Choix | Fichier |
| --- | --- | --- |
| Compositeur | Niri (config dans `assets/niri/`) | `features/desktop.nix` |
| Barre, lanceur, notifications | DankMaterialShell (Dux) | `features/desktop.nix` |
| Fonds d'écran | `assets/wallpapers/` → `~/Pictures/Wallpapers` | `features/desktop.nix` |
| Thème | Catppuccin Mocha, accent Mauve | `features/theme.nix` |
| Shell + prompt | Zsh + Starship | `features/terminal.nix` |
| Terminal | Ghostty | `features/terminal.nix` |
| Outils CLI | vim, bat, zoxide, yazi, fzf, ripgrep, fd, jq… | `features/cli-tooling.nix` |
| IDE | VS Code, JetBrains Toolbox, PhpStorm | `features/coding/ide.nix` |
| Conteneurs | Docker | `features/coding/docker.nix` |
| Git | git, GitHub CLI | `features/coding/git.nix` |
| IA | Claude Code, Claude Desktop, opencode (CLI + appli), T3 Code | `features/ai.nix` |
| Internet | Firefox (par défaut, thème Catppuccin), Helium, Deluge, Proton VPN | `features/internet.nix` |
| Communication | Discord, Proton Mail | `features/communication.nix` |
| Bureautique | Obsidian | `features/office.nix` |
| Stockage | Proton Drive (proton-drive-sync, expérimental) | `features/storage.nix` |
| Multimédia | VLC, GIMP, Feishin (Navidrome) | `features/multimedia.nix` |
| Jeux | Steam (+ Proton-GE, GameMode), Heroic (GOG, Epic) | `features/gaming.nix` |
| Applis de bureau | Nautilus, File Roller, Loupe, Evince, Mission Center… | `features/gnome-apps.nix` |
| Mots de passe + SSH | Proton Pass | `features/security.nix` |

## Structure

```text
nix-config/
├── flake.nix                 # inputs + import-tree ./modules
├── flake.lock                # versions figées
├── assets/                   # fichiers non-Nix, liés dans ~ par Home Manager
│   ├── niri/                 # ~/.config/niri (modifiable, rechargé à chaud)
│   └── wallpapers/           # ~/Pictures/Wallpapers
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

Les fichiers de `assets/` sont reliés avec `mkOutOfStoreSymlink` : ils restent modifiables (pas dans `/nix/store`), donc DMS peut réécrire `assets/niri/dms/colors.kdl` et les changements apparaissent dans `git status`.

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
  - carte **AMD** (Radeon) : pilote libre déjà intégré, rien à installer. Exemple complet dans `hosts/gaming-amd/configuration.nix`.
    ```nix
    hardware.graphics = { enable = true; enable32Bit = true; };   # Vulkan 64 et 32 bits (Steam)
    hardware.amdgpu.initrd.enable = true;                          # pilote chargé dès le démarrage
    services.lact.enable = true;                                   # fréquences, ventilateurs
    boot.kernelPackages = pkgs.linuxPackages_latest;               # utile pour un GPU très récent
    ```
  - carte **NVIDIA** (GeForce) : pilote propriétaire.
    ```nix
    hardware.graphics = { enable = true; enable32Bit = true; };
    services.xserver.videoDrivers = [ "nvidia" ];   # nécessaire même sous Wayland
    hardware.nvidia.open = true;                    # true pour RTX 20xx et plus récentes, false avant
    hardware.nvidia.modesetting.enable = true;      # requis par Niri (Wayland)
    ```
  - processeur : `hardware.cpu.amd.updateMicrocode = true;` (AMD) ou `hardware.cpu.intel.updateMicrocode = true;` (Intel).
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
2. La config Niri vient du dépôt (`assets/niri/`) : pas besoin de `dms setup`. Régler les écrans de ce PC dans DMS → Affichages (écrit dans `assets/niri/dms/outputs.kdl`), puis vérifier avec `niri validate`.
3. DMS → Personalization → Theme & Colors → **Custom** → `~/.config/dms/custom-themes/catppuccin.json`, puis Mocha et Mauve.
4. Tester le clavier : ⌥ droit + e puis e = é ; la touche en haut à gauche = §.
5. Fond d'écran : DMS → Wallpaper & colors → survoler l'aperçu → choisir une image dans `~/Pictures/Wallpapers`. (Le bouton « Importer » de la section Material n'accepte que des modèles `.json`.)
6. Firefox installe et active tout seul le thème Catppuccin au premier lancement (le relancer une fois si besoin).
7. Se connecter aux applis : Proton Pass (activer l'agent SSH), Proton Mail, Proton VPN, Proton Drive, Discord, Obsidian, Feishin (serveur Navidrome), `gh auth login`, `claude`.
8. Committer et pousser le nouvel hôte :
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
| Vérifier la config Niri | `niri validate` |
| Nettoyer le store | automatique (`nix.gc`, versions de plus de 7 jours) |

Messages de commit au format [Conventional Commits](https://www.conventionalcommits.org/fr/) : `feat(coding): …`, `fix(host): …`, `chore: update flake.lock`, `refactor: …`, `style(theme): …`.

## Pièges connus

- **`attribute '…' missing`** : une feature appelée dans `default.nix` n'existe pas (fichier supprimé ou renommé), ou le fichier n'a pas été ajouté avec `git add`.
- **`attribute 'environment.systemPackages' already defined`** : une même option écrite deux fois dans un fichier. Regrouper dans une seule liste.
- **`read-only file system`** sur un fichier de `~/.config` : il est géré par Home Manager. Le modifier dans le dépôt, pas à la main.
- Les groupes ajoutés à la main (`usermod`) sont réécrits au rebuild : les déclarer dans `extraGroups`.
- **`duplicate node`** au `niri validate` : une option Niri définie deux fois (souvent une couleur ajoutée à la main alors que DMS la gère dans `assets/niri/dms/`). Ne pas modifier les couleurs à la main.
- **`droits insuffisants … .git/objects`** : une commande `git` a été lancée avec `sudo`. Réparer avec `sudo chown -R $USER:users ~/nix-config`, et ne jamais utiliser `sudo` pour git.
- Une feature créée mais absente de la liste de `hosts/<hôte>/default.nix` n'est pas installée.
