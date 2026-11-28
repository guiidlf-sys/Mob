#!/usr/bin/env bash
# Mob — installe OpenJarvis et le configure pour un MacBook Air 8 Go.
#
#   curl -fsSL https://raw.githubusercontent.com/guiidlf-sys/Mob/main/install.sh | bash
#
# Ce que fait ce script, dans l'ordre :
#   1. lance l'installateur officiel d'OpenJarvis (uv, Python, Ollama, code
#      source dans ~/.openjarvis), statistiques d'usage refusées ;
#   2. remplace la config par celle de Mob (sauvegarde de l'ancienne) ;
#   3. télécharge le modèle choisi et lance le diagnostic.
#
# Variables facultatives :
#   MOB_MODEL         modèle Ollama (défaut : qwen3.5:2b)
#   OPENJARVIS_HOME   dossier d'installation (défaut : ~/.openjarvis)

set -euo pipefail

OFFICIAL_INSTALLER="${OPENJARVIS_INSTALLER_URL:-https://open-jarvis.github.io/OpenJarvis/install.sh}"
MOB_CONFIG_URL="https://raw.githubusercontent.com/guiidlf-sys/Mob/main/config/config.toml"
MOB_MODEL="${MOB_MODEL:-qwen3.5:2b}"
OPENJARVIS_HOME="${OPENJARVIS_HOME:-$HOME/.openjarvis}"
JARVIS="$OPENJARVIS_HOME/.venv/bin/jarvis"
CONFIG="$OPENJARVIS_HOME/config.toml"

say()  { printf '\n\033[1;35m▸ %s\033[0m\n' "$*"; }
fail() { printf '\n\033[1;31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# Le nom du modèle finit dans un fichier TOML : on n'accepte que des
# caractères de nom de modèle, rien qui puisse casser la ligne.
[[ "$MOB_MODEL" =~ ^[A-Za-z0-9._:/-]+$ ]] || fail "MOB_MODEL invalide : $MOB_MODEL"

[[ "$(id -u)" -ne 0 ]] || fail "Lance ce script sans sudo : il s'installe dans ton dossier personnel."

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "Note : cette config est pensée pour un Mac, mais OpenJarvis marche aussi ici."
fi

# ── 1. Installateur officiel ───────────────────────────────────────
say "1/3 Installation d'OpenJarvis (installateur officiel, ~3 min)"
curl -fsSL "$OFFICIAL_INSTALLER" | bash -s -- --no-analytics

[[ -x "$JARVIS" ]] || fail "jarvis introuvable dans $JARVIS : l'installation officielle a échoué (voir plus haut)."

# ── 2. Config Mob ──────────────────────────────────────────────────
say "2/3 Configuration de Mob"
# Config à côté du script si on l'a cloné, sinon téléchargée depuis le dépôt.
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
TMP_CONFIG="$(mktemp)"
trap 'rm -f "$TMP_CONFIG"' EXIT
if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/config/config.toml" ]]; then
    cp "$SCRIPT_DIR/config/config.toml" "$TMP_CONFIG"
else
    curl -fsSL "$MOB_CONFIG_URL" -o "$TMP_CONFIG"
fi
sed -i.bak "s|^default_model = \".*\"|default_model = \"$MOB_MODEL\"|" "$TMP_CONFIG"
rm -f "$TMP_CONFIG.bak"

if [[ -f "$CONFIG" ]]; then
    BACKUP="$CONFIG.avant-mob.$(date +%Y%m%d-%H%M%S)"
    cp "$CONFIG" "$BACKUP"
    echo "    ancienne config sauvegardée : $BACKUP"
fi
cp "$TMP_CONFIG" "$CONFIG"
echo "    config Mob installée : $CONFIG (modèle $MOB_MODEL)"

# ── 3. Modèle + diagnostic ─────────────────────────────────────────
say "3/3 Téléchargement du modèle $MOB_MODEL"
if command -v ollama >/dev/null 2>&1; then
    ollama pull "$MOB_MODEL" || echo "    ⚠ téléchargement interrompu — relance : ollama pull $MOB_MODEL"
else
    echo "    ⚠ ollama introuvable — ouvre l'app Ollama puis : ollama pull $MOB_MODEL"
fi

"$JARVIS" doctor || true

cat <<EOF

✅ OpenJarvis est installé et configuré en Mob.

  Ouvre un NOUVEAU terminal, puis :
    jarvis chat                      discuter
    jarvis ask "Combien font 12*7 ?"  une question, une réponse
    jarvis gui                       l'interface dans le navigateur
    jarvis doctor                    vérifier que tout va bien

  Désinstaller : jarvis-uninstall
EOF
