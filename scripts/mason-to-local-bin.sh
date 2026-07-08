#!/usr/bin/env bash
set -euo pipefail

# Copie les binaires installés par Mason (LazyVim) vers ~/.local/bin.
# Au lieu de copier les fichiers bruts (ce qui casse les scripts utilisant
# des chemins relatifs depuis leur emplacement), on crée des wrappers qui
# exécutent les binaires Mason via leur chemin absolu.

MASON_ROOT="${MASON_DIR:-${HOME}/.local/share/nvim/mason}"
MASON_BIN="$MASON_ROOT/bin"
LOCAL_BIN="${HOME}/.local/bin"

if [[ ! -d "$MASON_BIN" ]]; then
  echo "Erreur : le dossier Mason n'existe pas : $MASON_BIN"
  echo "Assure-toi d'avoir déjà installé des serveurs avec Mason sous LazyVim."
  echo "Tu peux aussi forcer un autre dossier Mason avec : MASON_DIR=/chemin/vers/mason $0"
  exit 1
fi

mkdir -p "$LOCAL_BIN"

copied=0
skipped=0

install_wrapper() {
  local name="$1"
  local real_entry="$2"
  local target="$LOCAL_BIN/$name"

  cat > "$target" <<EOF
#!/usr/bin/env bash
# Wrapper généré automatiquement par mason-to-local-bin.sh
# Exécute : $real_entry
exec "$real_entry" "\$@"
EOF
  chmod +x "$target"
  echo "Installé : $name -> $real_entry"
  ((copied++)) || true
}

# 1. Wrappers pour les entrées présentes dans le dossier bin de Mason.
for entry in "$MASON_BIN"/*; do
  [[ -e "$entry" ]] || continue
  [[ -d "$entry" ]] && continue

  name="$(basename "$entry")"

  # Si c'est un lien symbolique cassé, on ignore.
  if [[ -L "$entry" ]] && [[ ! -e "$entry" ]]; then
    echo "Ignoré (lien cassé) : $name"
    ((skipped++)) || true
    continue
  fi

  install_wrapper "$name" "$(realpath "$entry")"
done

# 2. Binaires supplémentaires utiles pour cette config mais non exposés
#    directement dans ~/.local/share/nvim/mason/bin.
MASON_PKG="$MASON_ROOT/packages"

# kotlin-lsp (JetBrains) n'est pas forcément exposé dans le dossier bin de Mason,
# selon la version du registry. On détecte dynamiquement le dossier installé.
KOTLIN_LSP_BIN="$(find "$MASON_PKG/kotlin-lsp" -maxdepth 3 -type f -name intellij-server -print -quit 2>/dev/null || true)"
if [[ -x "$KOTLIN_LSP_BIN" ]]; then
  install_wrapper "kotlin-lsp" "$(realpath "$KOTLIN_LSP_BIN")"
fi

echo ""
echo "Terminé : $copied binaire(s) installé(s) dans $LOCAL_BIN, $skipped ignoré(s)."
echo "Pense à vérifier que ~/.local/bin est dans ton PATH."
