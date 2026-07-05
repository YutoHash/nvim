# Design — Ajout de plugins essentiels à la configuration Neovim

## Contexte

La configuration actuelle (`~/.config/nvim`) utilise le gestionnaire de plugins natif de Neovim (`pack/plugins/start/`) sans Lazy, Packer ou autre. Les plugins déjà présents dans `pack/plugins/start/` sont :

- `which-key.nvim` : aide aux raccourcis
- `telescope.nvim` : fuzzy finder
- `nvim-tree.lua` : explorateur de fichiers
- `nvim-lspconfig` : configurations serveur pour le LSP natif (Nvim 0.11+)
- `kotlin-vim` : support Kotlin
- `plenary.nvim` : dépendance de Telescope
- `nvim-web-devicons` : icônes pour Nvim-Tree

Les options, keymaps et une tabline maison sont définies dans `lua/config/`.

## Objectif

Ajouter un bundle cohérent de plugins essentiels pour transformer l’éditeur en environnement de développement efficace, tout en conservant le gestionnaire `pack` natif et la structure actuelle.

## Approche retenue

**Approche B — Complet sans excès.**

On ajoute les plugins qui apportent le plus de valeur avec une complexité maîtrisée :

- Coloration / parsing avancé
- Indicateurs Git en temps réel
- Autocomplétion LSP + snippets
- Formatage automatique au sauvegarde
- Navigation et commentaires rapides
- Barre d’état moderne et colorscheme cohérent
- Diagnostics et TODO centralisés

## Plugins choisis

| Plugin | Rôle |
|--------|------|
| `nvim-treesitter/nvim-treesitter` | Coloration syntaxique avancée et parsing pour Kotlin, Java, TypeScript, TSX, HTML, CSS, YAML, JSON, Bash, Lua, etc. |
| `lewis6991/gitsigns.nvim` | Indicateurs Git dans la gouttière, blame, hunk diff, navigation entre hunks |
| `windwp/nvim-autopairs` | Fermeture automatique des parenthèses, guillemets, crochets |
| `folke/ts-comments.nvim` | Commentaires rapides (`gc`, `gcc`) adaptés au langage |
| `nvim-lualine/lualine.nvim` | Barre d’état et ligne d’onglets de buffers moderne |
| `catppuccin/nvim` | Colorscheme cohérent avec plusieurs variantes |
| `hrsh7th/nvim-cmp` | Moteur d’autocomplétion |
| `L3MON4D3/LuaSnip` | Moteur de snippets |
| `saadparwaiz1/cmp_luasnip` | Source nvim-cmp pour LuaSnip |
| `hrsh7th/cmp-nvim-lsp` | Source nvim-cmp pour le LSP natif |
| `stevearc/conform.nvim` | Formatage automatique au sauvegarde via les outils externes du système |
| `folke/trouble.nvim` | Liste centralisée des diagnostics, références, quickfix |
| `folke/todo-comments.nvim` | Mise en évidence et navigation des TODO / FIXME / NOTE |
| `folke/flash.nvim` | Recherche et navigation par caractères / mots améliorée |
| `mfussenegger/nvim-dap` | Client DAP (Debug Adapter Protocol) pour le debugging |
| `rcarriga/nvim-dap-ui` | Interface graphique pour nvim-dap |
| `nvim-neotest/nvim-nio` | Dépendance de nvim-dap-ui |
| `theHamsta/nvim-dap-virtual-text` | Affichage des valeurs de variables en ligne pendant le debug |

## Organisation des fichiers

```
~/.config/nvim/
├── init.lua                      # require("plugins")
├── lua/
│   ├── config/
│   │   ├── options.lua           # inchangé
│   │   └── keymaps.lua           # keymaps générales conservées
│   └── plugins/
│       ├── init.lua              # charge tous les modules de configuration
│       ├── treesitter.lua
│       ├── gitsigns.lua
│       ├── autopairs.lua
│       ├── ts-comments.lua
│       ├── lualine.lua
│       ├── catppuccin.lua
│       ├── cmp.lua
│       ├── luasnip.lua
│       ├── conform.lua
│       ├── trouble.lua
│       ├── todo-comments.lua
│       ├── flash.lua
│       ├── dap.lua
│       ├── dap-ui.lua
│       └── dap-virtual-text.lua
├── pack/plugins/start/           # plugins installés par git
│   ├── which-key.nvim/
│   ├── telescope.nvim/
│   ├── nvim-tree.lua/
│   ├── nvim-lspconfig/
│   └── (nouveaux plugins clonés ici)
└── scripts/
    └── sync-plugins-native.sh    # clone / met à jour tous les plugins via git
```

## Intégration avec la config existante

1. **`init.lua`** : ajouter `require("plugins")` après les `require("config.*")`.
2. **Tabline maison** : remplacer par `lualine.nvim` configuré avec onglets de buffers.
3. **Colorscheme** : activer `catppuccin-mocha` par défaut.
4. **Keymaps** : les nouveaux raccourcis spécifiques aux plugins restent dans les fichiers `lua/plugins/*.lua` pour garder `keymaps.lua` concentré sur les raccourcis généraux.
5. **LSP** : on garde `vim.lsp.enable()` natif. `nvim-cmp` se branche sur les capabilities LSP via `cmp-nvim-lsp`.

## Gestion des plugins natifs

Comme il n’y a pas de gestionnaire moderne, on fournit un script `scripts/sync-plugins-native.sh` qui :

- Définit la liste des plugins sous forme `utilisateur/repo`.
- Clone chaque dépôt dans `pack/plugins/start/` s’il n’existe pas.
- Met à jour (`git pull`) chaque dépôt existant.
- Nettoie éventuellement les dépôts orphelins.

Ce script est inspiré du commentaire déjà présent dans `init.lua` mais n’existait pas encore.

## Dépendances externes

Les plugins suivants ont besoin d’outils installés sur le système :

- **Treesitter** : `git`, `gcc` (ou `clang`) pour compiler les parsers.
- **Conform** :
  - Kotlin : `ktfmt`
  - Java : `google-java-format` (ou le formatter du projet)
  - TypeScript / HTML / CSS / YAML / JSON : `prettier`
  - Shell : `shfmt`
  - Lua : `stylua`
- **Gitsigns** : `git`
- **LSP** : déjà configurés (`kotlin-lsp`, `angularls`, `ts_ls`, `jdtls`).
- **DAP (Java/Kotlin)** :
  - `java-debug` (com.microsoft.java.debug.plugin) pour JDTLS
  - `kotlin-debug-adapter` pour Kotlin

Le design ne fournit pas d’installateur pour ces outils (ils dépendent du système et des projets) ; la configuration Conform utilisera `vim.fn.executable()` pour éviter les erreurs quand un formatter est absent. La configuration DAP utilisera des chemins configurables pointant par défaut vers `~/.local/share/nvim/dap-adapters/`.

## Keymaps et interactions prévues

- **Autocomplétion** :
  - `<C-Space>` : ouvrir le menu
  - `<C-n>` / `<C-p>` : naviguer
  - `<CR>` : confirmer
  - `<Tab>` / `<S-Tab>` : naviguer ou expandre un snippet
- **Snippets** : triggers LuaSnip classiques (`if`, `for`, `fn`, etc. selon les snippets installés).
- **Formatage** : format au sauvegarde (`BufWritePre`) via `conform.nvim`. Mapping manuel `<leader>cf` déjà présent.
- **Git** :
  - `]h` / `[h` : hunk suivant / précédent
  - `<leader>ghp` : preview du hunk
  - `<leader>ghs` : stage hunk
  - `<leader>ghr` : reset hunk
  - `<leader>gb` : blame ligne
- **Commentaires** : `gcc` (ligne), `gc` (motion/visuel).
- **Trouble** : `<leader>xx` (diagnostics), `<leader>xX` (buffer diagnostics), `<leader>cs` (symbols), `<leader>cl` (LSP references).
- **TODO comments** : `<leader>st` (chercher les TODO), `<leader>sT` (tous les types).
- **Flash** : `s` + caractères pour sauter n’importe où.
- **DAP (debug)** :
  - `<F5>` : démarrer / continuer
  - `<F10>` : step over
  - `<F11>` : step into
  - `<F12>` : step out
  - `<leader>db` : toggle breakpoint
  - `<leader>dB` : breakpoint conditionnel
  - `<leader>dr` : ouvrir REPL
  - `<leader>du` : toggle DAP UI
  - `<leader>de` : évaluer l’expression sous le curseur

## DAP — Java / Kotlin

La configuration DAP (`lua/plugins/dap.lua`) fournit :

1. **Adapter Java** via `jdtls` et le bundle `java-debug` :
   - Utilise `jdtls` comme serveur LSP et source de lancement DAP.
   - Charge le jar `com.microsoft.java.debug.plugin-VERSION.jar` depuis `~/.local/share/nvim/dap-adapters/java-debug/`.
   - Mapping `<F5>` lance la classe principale courante ou demande laquelle exécuter.

2. **Adapter Kotlin** via `kotlin-debug-adapter` :
   - Utilise le serveur `kotlin-debug-adapter` installé sur le système.
   - Configuration par défaut attachée au projet courant (root markers identiques à ceux de `kotlin-lsp`).

3. **UI DAP** :
   - `nvim-dap-ui` s’ouvre automatiquement au démarrage d’une session et se ferme à la fin.
   - `nvim-dap-virtual-text` affiche les valeurs des variables à côté des lignes courantes.

Les adapters doivent être installés manuellement. Le spec inclut une note dans le README/script indiquant les commandes d’installation typiques.

## Error handling

- Toutes les configurations plugin utilisent `pcall(require, ...)` ou la structure `return { ... }` protégée par le `init.lua` central.
- Si un formatter externe est absent, `conform.nvim` affiche un message explicite sans bloquer le sauvegarde.
- Si Treesitter échoue à compiler un parser, il passe en mode gracieux.

## Testing / vérification

1. Lancer `scripts/sync-plugins-native.sh` pour installer les plugins.
2. Ouvrir Neovim et exécuter `:checkhealth` pour vérifier Treesitter, LSP, etc.
3. Ouvrir un fichier Kotlin, Java, TypeScript ou YAML et vérifier :
   - la coloration améliorée,
   - l’autocomplétion LSP,
   - le formatage au sauvegarde,
   - les indicateurs Git dans la gouttière.
4. Exécuter `:TSInstallInfo` pour confirmer les parsers installés.
5. Tester `<leader>xx` (Trouble) et `<leader>st` (TODO comments).
6. Ouvrir un projet Java ou Kotlin, placer un breakpoint avec `<leader>db`, puis lancer `<F5>` pour vérifier que DAP démarre.

## Scope exclu

- Pas de migration vers `lazy.nvim` ou un autre gestionnaire.
- Pas d’installation automatique des LSP ou des formatters externes (trop dépendant du système).
- Pas de modification des keymaps générales déjà présentes dans `lua/config/keymaps.lua`.
- Pas de plugins expérimentaux ou très spécifiques à un langage (ex. JDTLS UI, Angular augmente déjà présent via LSP).

## External tools to install manually

- `ktfmt` — Kotlin formatter
- `google-java-format` — Java formatter
- `prettier` — TS/JS/HTML/CSS/YAML/JSON formatter
- `shfmt` — shell formatter
- `stylua` — Lua formatter
- `java-debug` — `com.microsoft.java.debug.plugin-VERSION.jar` in `~/.local/share/nvim/dap-adapters/java-debug/`
- `kotlin-debug-adapter` — Kotlin DAP adapter

## Prochaine étape

Écrire le plan d’implémentation avec `writing-plans` puis exécuter les modifications.
