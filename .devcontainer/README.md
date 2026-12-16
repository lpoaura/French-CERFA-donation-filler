# cerfaFiller Dev Container Configuration

Ce dossier contient la configuration pour développer avec [VSCode Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

## Prérequis

- [VSCode](https://code.visualstudio.com/) avec l'extension **Remote - Containers** installée
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) ou Docker Engine + Docker Compose

## Utilisation

### 1. Ouvrir le projet dans VSCode

```bash
code /home/lpofredc/Projects/cerfaFiller
```

### 2. Ouvrir dans le Dev Container

- Appuyez sur `F1` ou `Ctrl+Shift+P`
- Tapez "Remote-Containers: Reopen in Container" ou "Reopen Folder in Container"
- VSCode va construire l'image et démarrer les services

### 3. Accéder à l'application

Une fois le conteneur démarré :

```bash
# Dans le terminal du conteneur
source /app/.venv/bin/activate
python manage.py runserver 0.0.0.0:8000
```

L'application sera accessible sur : [http://localhost:8000](http://localhost:8000)

## Structure des fichiers

- **`devcontainer.json`** : Configuration principale de VSCode
- **`Dockerfile`** : Image de développement avec tous les outils nécessaires
- **`docker-compose.devcontainer.yml`** : Services pour l'environnement de développement
- **`setup.sh`** : Script d'initialisation exécuté au démarrage
- **`.env.dev`** : Variables d'environnement pour le développement

## Services disponibles

| Service | Port | Description |
|---------|------|-------------|
| app | 8000 | Serveur Django en développement |
| app | 5678 | Port de débogage (debugpy) |
| db | 5432 | Base de données PostgreSQL |

## Commandes utiles

### Démarrer/arrêter les services

```bash
# Démarrer tous les services (app + db)
docker compose -f compose.yml -f .devcontainer/docker-compose.devcontainer.yml up -d

# Arrêter les services
docker compose -f compose.yml -f .devcontainer/docker-compose.devcontainer.yml down

# Rebuild de l'image de développement
docker compose -f .devcontainer/docker-compose.devcontainer.yml build
```

### Exécuter des commandes dans le conteneur

```bash
# Accéder au shell du conteneur
docker exec -it cerfafiller-dev bash

# Exécuter une commande directement
docker exec -it cerfafiller-dev python manage.py migrate

# Lancer le server de développement
docker exec -it cerfafiller-dev bash -c "source /app/.venv/bin/activate && python manage.py runserver 0.0.0.0:8000"
```

### Base de données

```bash
# Se connecter à PostgreSQL
psql -h localhost -U dbuser -d cerfafiller_dev

# Réinitialiser la base de données
python manage.py flush
python manage.py migrate
python manage.py loaddata legal_forms.json group.json  # Optionnel
```

### Développement avec le débogueur

1. Lancez le serveur avec le débogueur :
   ```bash
   python -m debugpy --listen 0.0.0.0:5678 --wait-for-client manage.py runserver 0.0.0.0:8000
   ```

2. Dans VSCode, allez dans l'onglet "Run and Debug" (Ctrl+Shift+D)
3. Cliquez sur "Run > Add Configuration..." et sélectionnez "Python > Remote Attach"
4. Modifiez la configuration pour utiliser `localhost:5678`
5. Lancez le débogage

## Personnalisation

### Changer les identifiants de la base de données

Modifiez les variables dans `.devcontainer/docker-compose.devcontainer.yml` :
```yaml
environment:
  POSTGRES_USER: dbuser
  POSTGRES_PASSWORD: dbpassword
  POSTGRES_DB: cerfafiller_dev
```

Et mettez à jour `DATABASE_URL` dans `.env.dev` :
```bash
DATABASE_URL=postgres://dbuser:dbpassword@db:5432/cerfafiller_dev
```

### Ajouter des dépendances Python

1. ajouter dans `pyproject.toml`
2. régénérer le `requirements.txt` avec Poetry : `poetry export -f requirements.txt --output requirements.txt --without-hashes`
3. Rebuild du conteneur : `docker compose -f .devcontainer/docker-compose.devcontainer.yml build`

### Changer la version de Python

Modifiez la version dans le Dockerfile :
```dockerfile
FROM python:3.12-slim-bookworm
```

## Dépannage

### Erreur de permissions sur les volumes

Sur Linux, assurez-vous que votre UID/GID correspondent à ceux du conteneur.
Modifiez dans `.devcontainer/Dockerfile` :
```dockerfile
ARG USER_UID=1000
ARG USER_GID=1000
```

Remplacez par votre UID réel (`id -u`) et GID (`id -g`).

### PostgreSQL ne démarre pas

Vérifiez que le port 5432 est libre :
```bash
docker ps
docker logs cerfafiller-db-dev
```

Supprimez le volume PostgreSQL pour tout réinitialiser :
```bash
docker volume rm cerfafiller_dev-postgres-data
```

### Le conteneur ne se construit pas

Vérifiez que Docker a assez de ressources (au moins 4Go de RAM recommandés).

## Extensions VSCode recommandées

Les extensions suivantes seront automatiquement installées :

- **Python** : Support complet pour Python
- **Pylance** : Analyse de code statique
- **Black Formatter** : Formattage de code
- **isort** : Tri des imports
- **flake8** : Analyse de code
- **SQLTools** : Gestion des bases de données
- **Django** : Support Django
- **Jinja** : Support des templates Jinja2
- **GitLens** : Supercharger Git
- **Error Lens** : Meilleure visualisation des erreurs
- **Code Spell Checker** : Correcteur orthographique

## Variables d'environnement de développement

Les variables spécifiques au développement sont dans `.env.dev`. Ne modifiez JAMAIS `.env` qui est pour la production.

## Bonnes pratiques

1. **Ne committez jamais** :
   - `.env` (utilisez `.env.sample` pour l'exemple)
   - `.venv/`
   - `__pycache__/`
   - `.vscode/` (sauf si partage intentionnel)

2. Toujours tester les migrations avant de les committer :
   ```bash
   python manage.py migrate --noinput
   python manage.py test
   ```

3. Utilisez `pre-commit` pour la qualité du code :
   ```bash
   pre-commit run --all-files
   ```
