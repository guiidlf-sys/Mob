# Mob — OpenJarvis, installé et configuré

Mob est maintenant une installation prête à l'emploi de
[OpenJarvis](https://github.com/open-jarvis/OpenJarvis), un assistant IA
personnel qui tourne **entièrement sur ton Mac** : gratuit, privé, sans
compte ni clé d'API.

## Installer — une commande

Ouvre le Terminal sur ton Mac et colle :

```bash
curl -fsSL https://raw.githubusercontent.com/guiidlf-sys/Mob/main/install.sh | bash
```

Compte environ 3 minutes, plus le téléchargement du modèle (~2 Go). Si macOS
propose d'installer les « outils de ligne de commande Xcode », accepte.

Ce que le script fait :

1. lance l'**installateur officiel** d'OpenJarvis (uv, Python, Ollama, le
   code dans `~/.openjarvis`) en **refusant les statistiques d'usage** ;
2. remplace la config par [`config/config.toml`](config/config.toml), en
   gardant une sauvegarde de l'ancienne ;
3. télécharge le modèle et lance `jarvis doctor`.

## S'en servir

Ouvre un **nouveau** terminal, puis :

| Commande | Effet |
|---|---|
| `jarvis chat` | discuter |
| `jarvis ask "Combien font 12*7 ?"` | une question, une réponse |
| `jarvis gui` | l'interface graphique dans le navigateur |
| `jarvis doctor` | vérifier que tout fonctionne |
| `jarvis memory index ~/Documents/notes` | lui faire lire tes notes |
| `jarvis-uninstall` | tout désinstaller |

## Ce que la config règle

- **Modèle `qwen3.5:2b`** : celui qu'OpenJarvis choisit lui-même pour 8 Go
  de mémoire. Le 4b tient aussi, mais il fait ramer le Mac dès que le
  navigateur est ouvert. Pour l'essayer quand même :
  ```bash
  curl -fsSL https://raw.githubusercontent.com/guiidlf-sys/Mob/main/install.sh | MOB_MODEL=qwen3.5:4b bash
  ```
- **Agent avec outils** : calculatrice, réflexion, recherche web (DuckDuckGo,
  sans clé), lecture de fichiers, mémoire. Les outils qui exécutent des
  commandes ou du code (`shell_exec`, `code_interpreter`) sont **exclus**
  exprès : un petit modèle ne doit pas lancer de commandes sur ton Mac.
- **En français**, heure de Paris.
- **Rien ne sort du Mac** : statistiques désactivées, télémétrie et
  historique stockés en local (SQLite), serveur accessible depuis le Mac
  seulement, profil de sécurité `personal` (secrets masqués dans les
  journaux).

Pour changer un réglage après coup : `jarvis config set <clé> <valeur>`, ou
modifie `~/.openjarvis/config.toml`.

## Limites, honnêtement

Un modèle de 2 milliards de paramètres sur un MacBook Air répond vite et sans
rien coûter, mais il est loin d'un grand modèle cloud : il se trompe plus
souvent et utilise parfois mal ses outils. C'est la contrepartie du « gratuit
et privé » sur 8 Go de mémoire.

## L'ancien Mob

L'ancien projet (web app, app iPhone, raccourci Siri, Jarvis en Python, relais
Cloudflare) a été retiré de cette branche à la demande de son propriétaire.
Il reste entier dans l'historique git :

```bash
git log --oneline -- docs/index.html     # retrouver un ancien commit
git checkout <commit> -- docs            # en restaurer une partie
```
