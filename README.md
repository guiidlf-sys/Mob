# Mob — OpenJarvis, installé et configuré

Mob est une installation prête à l'emploi de
[OpenJarvis](https://github.com/open-jarvis/OpenJarvis), un assistant IA
personnel qui tourne **entièrement sur ton PC** : gratuit, privé, sans
compte ni clé d'API.

## Installer sur un PC Windows

OpenJarvis tourne sous Windows via **WSL2** (un Ubuntu intégré à Windows) :
c'est la voie que recommande OpenJarvis lui-même. La version Windows
« native » demande d'installer Python, Git, Rust et les outils de
compilation Visual Studio (plusieurs Go) : on l'évite.

**1. Installer Ubuntu (une seule fois).** Clic droit sur le menu Démarrer →
« Terminal (administrateur) » ou « PowerShell (administrateur) », puis :

```powershell
wsl --install -d Ubuntu-24.04
```

**Redémarre le PC.** Au redémarrage, une fenêtre Ubuntu s'ouvre et demande de
choisir un **nom d'utilisateur** et un **mot de passe** (les caractères du mot
de passe ne s'affichent pas, c'est normal). Si elle ne s'ouvre pas : menu
Démarrer → « Ubuntu ».

**2. Installer Mob.** Dans la fenêtre **Ubuntu** (pas PowerShell), colle :

```bash
curl -fsSL https://raw.githubusercontent.com/guiidlf-sys/Mob/main/install.sh | bash
```

Compte environ 3 minutes, plus le téléchargement du modèle (de 2 à 6 Go selon
ta mémoire). Si on te demande ton mot de passe, c'est celui d'Ubuntu.

**3. Discuter.** Ferme et rouvre Ubuntu, puis :

```bash
jarvis chat
```

> Sur Linux ou macOS, seule l'étape 2 compte : colle la même commande dans un
> terminal.

## S'en servir

Toujours dans Ubuntu :

| Commande | Effet |
|---|---|
| `jarvis chat` | discuter |
| `jarvis ask "Combien font 12*7 ?"` | une question, une réponse |
| `jarvis gui` | l'interface graphique, à ouvrir dans ton navigateur Windows |
| `jarvis doctor` | vérifier que tout fonctionne |
| `jarvis memory index /mnt/c/Users/<toi>/Documents` | lui faire lire tes documents Windows |
| `jarvis-uninstall` | tout désinstaller |

Tes fichiers Windows sont visibles depuis Ubuntu sous `/mnt/c/`.

## Ce que la config règle

- **Le modèle est choisi selon ta mémoire** (ou celle de ta carte NVIDIA
  s'il y en a une), par la règle d'OpenJarvis lui-même : `qwen3.5:2b` jusqu'à ~8 Go utilisables, puis 4b, 9b, 27b. Sous
  WSL2, Ubuntu reçoit par défaut **la moitié** de la mémoire du PC : un PC à
  16 Go donne donc le 2b. Pour imposer un modèle :
  ```bash
  curl -fsSL https://raw.githubusercontent.com/guiidlf-sys/Mob/main/install.sh | MOB_MODEL=qwen3.5:4b bash
  ```
- **Agent avec outils** : calculatrice, réflexion, recherche web (DuckDuckGo,
  sans clé), lecture de fichiers, mémoire. Les outils qui exécutent des
  commandes ou du code (`shell_exec`, `code_interpreter`) sont **exclus**
  exprès : un petit modèle ne doit pas lancer de commandes sur ton PC.
- **En français**, heure de Paris.
- **Rien ne sort du PC** : statistiques désactivées, télémétrie et
  historique stockés en local (SQLite), serveur accessible depuis le PC
  seulement, profil de sécurité `personal` (secrets masqués dans les
  journaux).

Pour changer un réglage après coup : `jarvis config set <clé> <valeur>`, ou
modifie `~/.openjarvis/config.toml` (dans Ubuntu).

## Carte graphique

Avec une carte **NVIDIA** et ses pilotes Windows à jour, WSL2 l'utilise
automatiquement : les réponses arrivent nettement plus vite. Sans carte
graphique dédiée, tout tourne sur le processeur — ça marche, plus lentement.

## Limites, honnêtement

Un petit modèle local répond sans rien coûter, mais il est loin d'un grand
modèle cloud : il se trompe plus souvent et utilise parfois mal ses outils.
C'est la contrepartie du « gratuit et privé ».

## L'ancien Mob

L'ancien projet (web app, app iPhone, raccourci Siri, Jarvis en Python, relais
Cloudflare) a été retiré à la demande de son propriétaire. Il reste entier
dans l'historique git :

```bash
git log --oneline -- docs/index.html     # retrouver un ancien commit
git checkout <commit> -- docs            # en restaurer une partie
```
