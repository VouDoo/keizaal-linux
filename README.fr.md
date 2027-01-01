# keizaal-linux

[English](README.md) | **Français**

Installez [Keizaal Online](https://keizaal.com), le serveur de jeu de rôle sur Skyrim, sous Linux.

Keizaal ne prend officiellement en charge que Windows. Ces scripts lancent son launcher dans le préfixe
Proton de Skyrim et contournent ce qui n'y fonctionne pas. Keizaal utilise sa propre copie du jeu :
vos fichiers et sauvegardes Skyrim habituels ne sont pas touchés.

Testé uniquement sur Arch/CachyOS pour l'instant. Ce projet n'est affilié ni à Keizaal Online
ni à Bethesda.

## Prérequis

- Steam (pas en Flatpak ni en Snap), avec Skyrim Special Edition installé et lancé une fois
- `protontricks`, `winetricks`, `curl` et `xdg-utils`
- Un chemin de bibliothèque Steam sans espaces
- Assez d'espace libre pour une deuxième copie de Skyrim et les mods dans la bibliothèque Steam, plus une
  copie temporaire du jeu dans votre dossier personnel
- Un compte [Nexus Mods](https://www.nexusmods.com) (gratuit, ça suffit)
- Un compte Discord ayant rejoint le [Discord de Keizaal](https://discord.gg/keizaal)

## Installation

Avec Steam ouvert et connecté à votre compte :

```bash
./install.sh
```

1. Gardez le dossier proposé par défaut pour le launcher, et fermez le launcher s'il s'ouvre tout seul.
2. Quand le script le demande, ouvrez **Keizaal Online** depuis le menu des applications et démarrez
   l'installation en un clic (**One-click install**). Gardez `C:\Modding\Keizaal` comme emplacement,
   et laissez le script tourner jusqu'à ce qu'il affiche « Done ».
3. Dans le launcher, connectez Nexus Mods. Mod Organizer 2 s'ouvre et se ferme tout seul.
4. Avec un compte Nexus gratuit, cliquez sur « Slow download » sur chaque page qui s'ouvre.
5. Connectez-vous avec Discord, choisissez un serveur, puis appuyez sur **PLAY**.

Si le script est interrompu, relancez-le : il saute ce qui est déjà fait.

## Jouer

Lancez toujours le jeu depuis **Keizaal Online**, pas depuis Steam. N'ajoutez pas de mods et ne les mettez
pas à jour vous-même : le serveur vérifie la liste exacte, et le launcher s'occupe des mises à jour.

## Désinstallation

```bash
./uninstall.sh
```

Cela supprime le launcher, son entrée de menu et `C:\Modding\Keizaal`, y compris les mods et les éventuelles
sauvegardes de ce dossier. Quelques petites choses restent dans le préfixe : les bibliothèques Windows,
`cmdkey.exe` et la connexion à Nexus Mods. Pour supprimer aussi cette connexion, déconnectez-vous d'abord
de Nexus Mods dans le launcher.

## Fonctionnement

- **Téléchargement du jeu :** le launcher ne peut pas communiquer avec le client Steam Linux. Le script
  télécharge donc via Steam la version de Skyrim requise par Keizaal, et fournit les fichiers quand le
  launcher les demande. Cette version est définie par `DEPOTS` dans `install.sh`. Si Keizaal en change,
  le script s'arrête et affiche les nouveaux numéros à y mettre.
- **Connexion à Nexus :** Mod Organizer 2 a besoin de `cmdkey`, absent de Wine. `cmdkey.exe` est un petit
  remplaçant. Son code source et sa commande de compilation sont dans `cmdkey.c`.
- **Mises à jour du launcher :** protontricks arrête tout quand le launcher se ferme, y compris la mise à
  jour que celui-ci vient de démarrer. L'entrée de menu utilise `keizaal-online.sh`, qui attend la fin de
  la mise à jour.
- **Liens :** l'entrée de menu ouvre aussi les liens `nxm://` (téléchargements Nexus) et `skyrim-rp://`
  (connexion Discord) avec le launcher.

## Dépannage

| Problème | À vérifier |
|---|---|
| Bloqué sur « Waiting for Steam to start Game data... » | `install.sh` doit tourner pendant l'installation en un clic |
| Mod Organizer 2 se ferme après quelques secondes, sans se connecter | `windows/system32/cmdkey.exe` doit exister dans le préfixe. Relancez `install.sh` |
| « Restart & Update » ferme le launcher, mais la version ne change pas | Récupérez la dernière version de ce projet et relancez `install.sh` |
| « Slow download » ne fait rien | `xdg-mime query default x-scheme-handler/nxm` doit afficher `keizaal.desktop` |
| Lancement bloqué par « Mod conflicts » avec des fichiers `cc...` et `_ResourcePack` | Cliquez sur **Repair** : ce sont des extras officiels que le serveur n'utilise pas |
| Bloqué sur le menu principal de Skyrim | Ne cliquez jamais sur Nouveau, Continuer ou Charger (New, Continue, Load). Appuyez sur `F2` pour afficher l'écran de Keizaal, ou choisissez un autre serveur dans le launcher |
| Clavier et souris ignorés en jeu | Certains claviers sont détectés comme des manettes. Fermez le jeu et mettez `bGamepadEnable=0` dans `Modding/Keizaal/ModOrganizer/profiles/Keizaal Online/skyrimprefs.ini` |

Le préfixe est `<bibliothèque Steam>/steamapps/compatdata/489830/pfx/drive_c/`. Journaux :

- Launcher : `users/steamuser/AppData/Roaming/skyrim-rp-launcher/logs/main.log` dans le préfixe
- Mod Organizer 2 : `Modding/Keizaal/ModOrganizer/logs/` dans le préfixe
- Steam : `~/.steam/steam/logs/console_log.txt`

## Licence

[MIT](LICENSE)
