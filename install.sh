#!/usr/bin/env bash
# Mob — installe OpenJarvis et le configure.
# Sur un PC Windows : à lancer dans Ubuntu (WSL2), voir README.md.
# Marche aussi tel quel sous Linux et macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/guiidlf-sys/Mob/main/install.sh | bash
#
# Ce que fait ce script, dans l'ordre :
#   1. lance l'installateur officiel d'OpenJarvis (uv, Python, Ollama, code
#      source dans ~/.openjarvis), statistiques d'usage refusées ;
#   2. remplace la config par celle de Mob (sauvegarde de l'ancienne), avec
#      le modèle qu'OpenJarvis recommande pour la mémoire de la machine ;
#   3. télécharge ce modèle et lance le diagnostic.
#
# Variables facultatives :
#   MOB_MODEL         impose un modèle Ollama (défaut : choisi selon la mémoire)
#   OPENJARVIS_HOME   dossier d'installation (défaut : ~/.openjarvis)

set -euo pipefail

OFFICIAL_INSTALLER="${OPENJARVIS_INSTALLER_URL:-https://open-jarvis.github.io/OpenJarvis/install.sh}"
MOB_CONFIG_URL="https://raw.githubusercontent.com/guiidlf-sys/Mob/main/config/config.toml"
FALLBACK_MODEL="qwen3.5:2b"
MOB_MODEL="${MOB_MODEL:-}"
OPENJARVIS_HOME="${OPENJARVIS_HOME:-$HOME/.openjarvis}"
JARVIS="$OPENJARVIS_HOME/.venv/bin/jarvis"
PYTHON="$OPENJARVIS_HOME/.venv/bin/python"
CONFIG="$OPENJARVIS_HOME/config.toml"

say()  { printf '\n\033[1;35m▸ %s\033[0m\n' "$*"; }
fail() { printf '\n\033[1;31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# Le nom du modèle finit dans un fichier TOML : on n'accepte que des
# caractères de nom de modèle, rien qui puisse casser la ligne.
valid_model() { [[ "$1" =~ ^[A-Za-z0-9._:/-]+$ ]]; }

if [[ -n "$MOB_MODEL" ]] && ! valid_model "$MOB_MODEL"; then
    fail "MOB_MODEL invalide : $MOB_MODEL"
fi

# Git Bash / MSYS2 sur Windows : OpenJarvis n'y marche pas, il faut WSL2.
case "$(uname -s 2>/dev/null)" in
    MINGW*|MSYS*|CYGWIN*)
        fail "Sur Windows, lance ce script dans Ubuntu (WSL2), pas dans Git Bash.
  1. PowerShell en administrateur : wsl --install -d Ubuntu-24.04
  2. redémarre le PC, ouvre « Ubuntu » depuis le menu Démarrer
  3. colle à nouveau la commande d'installation dans Ubuntu" ;;
esac

[[ "$(id -u)" -ne 0 ]] || fail "Lance ce script sans sudo : il s'installe dans ton dossier personnel."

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
# Modèle : celui qu'OpenJarvis recommande pour la mémoire détectée, sauf si
# MOB_MODEL en impose un. Sous WSL2, c'est la mémoire allouée à Linux
# (la moitié de celle du PC par défaut) qui compte.
if [[ -z "$MOB_MODEL" ]]; then
    MOB_MODEL="$("$PYTHON" -c 'from openjarvis.core.config import detect_hardware, recommend_model; print(recommend_model(detect_hardware(), "ollama"))' 2>/dev/null || true)"
    if [[ -z "$MOB_MODEL" ]] || ! valid_model "$MOB_MODEL"; then
        MOB_MODEL="$FALLBACK_MODEL"
    fi
    echo "    modèle choisi selon la mémoire de la machine : $MOB_MODEL"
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
