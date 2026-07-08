# Guide LSP et UI de cette configuration Neovim

Ce document explique comment fonctionnent le LSP, les diagnostics et les
indicateurs visuels de cette configuration. Il sert de reference pour ajouter
un serveur, debugger un probleme ou comprendre ce qui s'affiche a l'ecran.

## Architecture generale

```
~/.config/nvim/
├── init.lua                     -- Point d'entree : keymaps globaux, PATH, UI rapide
├── lua/config/options.lua       -- Options Vim de base
├── lua/config/keymaps.lua       -- Raccourcis generaux (diagnostics, fenetres, git...)
├── lua/plugins/init.lua         -- Charge les configurations de plugins
├── lua/plugins/lsp.lua          -- Configuration des serveurs LSP
├── lua/plugins/diagnostics.lua  -- Icones et affichage des diagnostics
├── lua/plugins/lualine.lua      -- Barre de statut + indicateur LSP
├── lua/plugins/fidget.lua       -- Notifications de progression LSP
├── scripts/sync-plugins-native.sh  -- Installe/met a jour les plugins Git
└── scripts/mason-to-local-bin.sh   -- Cree les wrappers LSP dans ~/.local/bin
```

Les plugins eux-memes sont dans `~/.config/nvim/pack/plugins/start/` (chargement
natif par Neovim, sans gestionnaire de plugins).

## LSP (Language Server Protocol)

### Qu'est-ce que c'est ?

Un serveur LSP est un programme externe qui analyse ton code et fournit des
fonctionnalites a Neovim :

- completion
- diagnostics (erreurs/avertissements)
- hover (documentation au survol avec `K`)
- goto definition (`gd`)
- references (`gr`)
- rename (`<leader>cr`)
- code actions (`<leader>ca`)

### Comment un serveur est-il demarre ?

1. Quand tu ouvres un fichier, Neovim detecte son `filetype`.
2. Il consulte la configuration `vim.lsp.config("nom-du-serveur")`.
3. Il cherche la racine du projet avec `root_markers`.
4. Il lance le binaire defini dans `cmd`.
5. Les capacites LSP sont negociees et le serveur commence a analyser.

Pour Kotlin, le serveur est `kotlin-lsp` (officiel JetBrains). Il importe le
projet Gradle/Maven, ce qui peut prendre du temps. La progression s'affiche
via **fidget.nvim** en bas a droite.

### Ou sont les binaires ?

Les serveurs sont installes via Mason (souvent dans une autre config ou a la
main) dans `~/.local/share/nvim/mason/packages/`.

Le script `scripts/mason-to-local-bin.sh` cree des wrappers dans
`~/.local/bin/` qui pointent vers les binaires Mason. `init.lua` ajoute
`~/.local/bin` au PATH de Neovim.

### Comment ajouter un nouveau serveur LSP ?

1. Installe le binaire (Mason, brew, manuel...) et assure-toi qu'il est dans
   `~/.local/bin` ou dans le PATH.
2. Ajoute la configuration dans `lua/plugins/lsp.lua` :

   ```lua
   vim.lsp.config("mon-serveur", {
     cmd = { "mon-serveur", "--stdio" },
     filetypes = { "monlang" },
     root_markers = { ".git", "fichier-config" },
   })
   ```

3. Ajoute `"mon-serveur"` dans la liste `vim.lsp.enable({ ... })`.
4. Redemarre Neovim.

## Diagnostics

### Ce que tu vois a l'ecran

- **Gouttiere (signcolumn)** : une icone a gauche du numero de ligne :
  - `✗` erreur
  - `⚠` avertissement
  - `➤` hint
  - `ℹ` info
- **Texte virtuel** : un petit `●` suivi du message en fin de ligne.
- **Underline** : le code concerne est souligne.
- **Fenetre flottante** : apparaît avec `<leader>cd` ou lors d'un saut de
  diagnostic.

### Raccourcis diagnostics

| Raccourci | Action |
|-----------|--------|
| `<leader>cd` | Afficher le diagnostic de la ligne |
| `]d` / `[d` | Diagnostic suivant / precedent |
| `]e` / `[e` | Erreur suivante / precedente |
| `]w` / `[w` | Avertissement suivant / precedent |
| `<leader>ud` | Activer / desactiver les diagnostics |
| `<leader>xx` | Ouvrir Trouble (liste centralisee) |
| `<leader>xX` | Ouvrir Trouble (buffer courant) |

## Indicateur LSP dans la statusline

Dans la barre de statut en bas (lualine), a droite du `filetype`, tu vois par
exemple :

```text
LSP: kotlin-lsp
```

ou

```text
LSP: lua_ls, jdtls
```

Si aucun LSP n'est attache, cette section est vide.

## Progression LSP avec fidget.nvim

En bas a droite, fidget affiche les taches en cours :

- `kotlin-lsp  Indexing project...`
- `kotlin-lsp  Build: configure build...`

Une coche `✓` indique que la tache est terminee. Cela permet de savoir si le
serveur est encore en train d'importer le projet ou s'il est pret.

## Raccourcis LSP essentiels

| Raccourci | Action |
|-----------|--------|
| `K` | Hover (documentation) |
| `gd` | Aller a la definition |
| `gD` | Aller a la declaration |
| `gI` | Aller a l'implementation |
| `gy` | Aller a la definition de type |
| `gr` | Trouver les references |
| `gK` | Aide sur la signature |
| `<C-s>` (insertion) | Aide sur la signature |
| `<leader>ca` | Code action |
| `<leader>cr` | Renommer |
| `<leader>cI` | LspInfo (serveurs actifs) |
| `<leader>lh` | Hover via Lspsaga |
| `<leader>lp` | Peek definition via Lspsaga |
| `<leader>lo` | Outline via Lspsaga |

## Resolution des problemes courants

### "No information available" sur println / String / Thread

Verifie que `intellij.jdkForSymbolResolution` est configure dans
`lua/plugins/lsp.lua`. Le JDK est detecte automatiquement via `JAVA_HOME` ou
`/usr/libexec/java_home`. Sans JDK, kotlin-lsp ne peut pas resoudre les
symboles du JDK et de la stdlib.

### Le LSP Kotlin ne s'attache pas

1. Verifie que `kotlin-lsp` est dans le PATH : `:echo executable('kotlin-lsp')`
2. Verifie que le wrapper `~/.local/bin/kotlin-lsp` existe et pointe vers la
   bonne version.
3. Verifie les `root_markers` : ouvre un fichier a la racine du projet et
   lance `:LspInfo`.

### Multi-module non reconnu

Assure-toi d'ouvrir Neovim a la racine du projet ou que `settings.gradle.kts`
est present. La config cherche dans cet ordre :
`workspace.json` > `settings.gradle` > `gradlew` > `.git` > `build.gradle`.

### Lualine affiche un warning au demarrage

Avant, c'etait le theme `catppuccin` non trouve. Maintenant le theme est
regle sur `auto` pour s'adapter au colorscheme actuel.

## Mise a jour des plugins

```bash
bash ~/.config/nvim/scripts/sync-plugins-native.sh
```

Puis redemarre Neovim. Ce script clone ou met a jour tous les plugins listes.

## Mise a jour des serveurs LSP

Si tu utilises Mason dans une autre installation (LazyVim, etc.) :

```bash
:MasonInstall kotlin-lsp
```

Puis recree les wrappers :

```bash
bash ~/.config/nvim/scripts/mason-to-local-bin.sh
```
