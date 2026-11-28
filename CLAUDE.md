# Mob — contexte persistant

## Ce qu'est le projet maintenant

À la demande explicite de l'utilisateur, **tout l'ancien projet a été
remplacé** par un kit d'installation d'[OpenJarvis](https://github.com/open-jarvis/OpenJarvis)
(framework d'IA personnelle locale, Stanford, Apache 2.0). Il a choisi la
forme « kit » plutôt qu'une copie intégrale du code (2 237 fichiers) : le
code d'OpenJarvis est récupéré depuis le dépôt officiel à l'installation,
donc il reste à jour. **Ne recopie pas le code d'OpenJarvis dans ce dépôt.**

- `install.sh` : lance l'installateur officiel (`--no-analytics`), pose
  `config/config.toml` dans `~/.openjarvis/` (sauvegarde de l'ancienne),
  `ollama pull` du modèle, `jarvis doctor`.
- `config/config.toml` : la config Mob.
- `tests/check_config.py` + `.github/workflows/check.yml` : vérifient que
  le **vrai** OpenJarvis accepte la config (chaque lundi aussi, pour
  repérer un changement de format en amont).

L'ancien projet (web app `docs/`, app iOS `mobile/`, raccourci, `jarvis.py`,
relais `worker/`) reste dans l'historique git. Le site GitHub Pages servait
`docs/` depuis `main` : il a disparu avec la fusion de la PR #11.

## Matériel de l'utilisateur et choix qui en découlent

**PC Windows**, pas de Mac (l'utilisateur l'a précisé après une première version écrite
pour un MacBook Air, sur la foi de l'ancien CLAUDE.md : ne réintroduis pas
d'hypothèse Mac). Mémoire et carte graphique inconnues. D'où :

- **WSL2 + `install.sh`**, pas l'installateur Windows natif d'OpenJarvis :
  celui-ci exige Python, Git, Rust et les outils de compilation MSVC
  (plusieurs Go), et la doc d'OpenJarvis recommande WSL2. `install.sh`
  refuse Git Bash/MSYS avec les étapes WSL2 en français.
- **Modèle choisi à l'installation** par `recommend_model(detect_hardware(),
  "ollama")` d'OpenJarvis, repli `qwen3.5:2b` si l'appel échoue ;
  `MOB_MODEL` l'impose. Sous WSL2, Linux ne voit que la moitié de la RAM
  du PC par défaut. `config/config.toml` garde `qwen3.5:2b` comme valeur de
  repli (le test `check_config.py` s'y attend).
- **Local uniquement** : décision tranchée avec l'utilisateur dans l'ancien
  projet (gratuit + privé). Ne bascule pas vers un fournisseur cloud sans
  qu'il le redemande. L'installateur officiel passe
  `--prefer-cloud-when-available`, sans effet ici : notre config écrase la
  sienne et impose `engine = "ollama"`.

## Ce qui a été vérifié, et comment

Dans un conteneur cloud (pas sur le PC de l'utilisateur) :

- le vrai paquet `openjarvis` installé depuis le dépôt : `jarvis config show`
  charge la config sans erreur, chaque champ est relu par `load_config()`
  (16/16), les 6 outils existent dans le `ToolRegistry`, `jarvis doctor` ne
  signale aucun échec ;
- `install.sh` de bout en bout avec un **faux** installateur officiel (qui
  doit fournir `.venv/bin/jarvis` **et** `.venv/bin/python`, en scripts
  relais : un lien symbolique perd le venv) (le
  vrai est sur `open-jarvis.github.io`, bloqué par le proxy du conteneur) :
  sauvegarde de l'ancienne config, choix auto du modèle (15,7 Go → 4b),
  `MOB_MODEL` imposé, refus sous root, sous Git Bash (faux `uname`), et d'un
  `MOB_MODEL` contenant des guillemets ou un `;`.

**Pas vérifié** : Ollama et le modèle (ollama.com bloqué dans le
conteneur), donc aucune vraie réponse du modèle. Rien n'a tourné sous
Windows/WSL2.
Ne prétends pas le contraire.

## Pièges trouvés en lisant le code d'OpenJarvis

- L'installateur refuse de tourner **en root**. En conteneur, teste avec un
  utilisateur ordinaire.
- `[analytics] choice_recorded = true` est **nécessaire** en plus de
  `enabled = false` : sans lui, l'interface redemande le consentement.
- `security.profile = "personal"` masque les secrets dans les journaux et
  garde le serveur sur `127.0.0.1`. Le profil `server`, lui, ouvre sur
  `0.0.0.0` : ne le mets pas.
- `web_search` en mode `auto` retombe sur DuckDuckGo sans clé.
- `shell_exec` et `code_interpreter` sont exclus exprès : un petit modèle
  qui lance des commandes sur le PC de l'utilisateur, non.

## Conventions

- **Vérifie contre le code réel d'OpenJarvis**, jamais contre la doc seule
  ni de mémoire : clone le dépôt, installe-le, fais charger la config par
  `load_config()`. La doc et le code divergent parfois.
- Si tu touches à la config, relance `tests/check_config.py`.
- L'utilisateur parle français : réponses, messages et prompt système en
  français.
- Termine chaque modification par un commit + push.
