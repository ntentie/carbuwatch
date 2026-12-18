# Image officielle Python, version "slim" (légère) avec une version précise
FROM python:3.15.3-slim

# Python n'écrit pas de fichiers .pyc et affiche les logs tout de suite
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Dossier de travail dans le conteneur
WORKDIR /app

# 1) Les dépendances d'abord : Docker garde cette étape en cache tant que requirements.txt ne change pas
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 2) Puis le code
COPY etl.py .

# Sécurité : on n'exécute pas l'ETL en tant que root
RUN useradd --create-home --uid 10001 etl
USER etl

# Lance l'ETL une fois ; le conteneur s'arrête quand le script se termine
CMD ["python", "etl.py"]
