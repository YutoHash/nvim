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
│       └── flash.lua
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

Le design ne fournit pas d’installateur pour ces outils (ils dépendent du système et des projets) ; la configuration Conform utilisera `vim.fn.executable()` pour éviter les erreurs quand un formatter est absent.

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

## Scope exclu

- Pas de migration vers `lazy.nvim` ou un autre gestionnaire.
- Pas d’installation automatique des LSP ou des formatters externes (trop dépendant du système).
- Pas de modification des keymaps générales déjà présentes dans `lua/config/keymaps.lua`.
- Pas de plugins expérimentaux ou très spécifiques à un langage (ex. JDTLS UI, Angular augmente déjà présent via LSP).

## Prochaine étape

Écrire le plan d’implémentation avec `writing-plans` puis exécuter les modifications.
