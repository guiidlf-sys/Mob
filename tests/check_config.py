"""Vérifie que config/config.toml est accepté tel quel par OpenJarvis.

À lancer avec le Python d'un environnement où openjarvis est installé :
    OPENJARVIS_HOME=$(mktemp -d) python tests/check_config.py

Repère le jour où OpenJarvis renomme ou retire un champ que Mob utilise :
un champ inconnu serait sinon ignoré sans bruit.
"""

import os
import shutil
import sys
from pathlib import Path

home = Path(os.environ["OPENJARVIS_HOME"])
shutil.copy(Path(__file__).resolve().parent.parent / "config" / "config.toml",
            home / "config.toml")

from openjarvis.core.config import load_config  # noqa: E402
from openjarvis.core.registry import ToolRegistry  # noqa: E402
import openjarvis.tools  # noqa: E402,F401  (enregistre les outils)

c = load_config()
checks = {
    "moteur ollama": c.engine.default == "ollama",
    "modèle qwen3.5:2b": c.intelligence.default_model == "qwen3.5:2b",
    "agent orchestrator": c.agent.default_agent == "orchestrator",
    "prompt en français": c.agent.system_prompt.startswith("Tu es Mob"),
    "statistiques coupées": c.analytics.enabled is False,
    "choix statistiques enregistré": c.analytics.choice_recorded is True,
    "profil sécurité personal": c.security.profile == "personal",
    "serveur local uniquement": c.server.host == "127.0.0.1",
    "fuseau Europe/Paris": c.system_prompt.timezone == "Europe/Paris",
    "aucun outil d'exécution": not {"shell_exec", "code_interpreter"}
    & set(c.agent.tools.split(",")),
}
for tool in c.agent.tools.split(","):
    checks[f"outil {tool} existe"] = ToolRegistry.contains(tool)

failed = [name for name, ok in checks.items() if not ok]
for name, ok in checks.items():
    print(("✓ " if ok else "✗ ") + name)
print(f"\n{len(checks) - len(failed)}/{len(checks)} contrôles OK")
sys.exit(1 if failed else 0)
