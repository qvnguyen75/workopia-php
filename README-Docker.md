# Workopia PHP - Docker Setup

Dit project is nu geconfigureerd om te draaien met Docker.

## Vereisten

- Docker
- Docker Compose

## Installatie en Uitvoering

### 1. Clone het project
```bash
git clone <repository-url>
cd workopia-php
```

### 2. Start de containers
```bash
docker-compose up -d
```

### 3. Toegang tot de applicatie

- **Applicatie**: http://localhost:7777
- **phpMyAdmin**: http://localhost:7778
- **Database**: localhost:3309

## Services

### App Service
- **Poort**: 7777
- **Image**: Custom PHP 8.2 met Apache
- **Document Root**: `/var/www/html/public`

### Database Service
- **Poort**: 3309
- **Database**: workopia
- **Gebruiker**: workopia_user
- **Wachtwoord**: workopia_password

### phpMyAdmin Service
- **Poort**: 7778
- **Gebruiker**: workopia_user
- **Wachtwoord**: workopia_password

## Handige Commands

### Containers starten
```bash
docker-compose up -d
```

### Containers stoppen
```bash
docker-compose down
```

### Logs bekijken
```bash
docker-compose logs -f app
```

### Database resetten
```bash
docker-compose down -v
docker-compose up -d
```

### In container inloggen
```bash
docker-compose exec app bash
```

## Development

Voor development kun je de volumes gebruiken om code changes direct te zien:

```bash
docker-compose up -d
```

De applicatie code wordt gemount in de container, dus wijzigingen zijn direct zichtbaar.

## Productie

Voor productie deployment:

1. Kopieer `env.example` naar `.env` en pas de waarden aan
2. Zet `APP_ENV=production` in je environment
3. Build de image: `docker-compose build`
4. Start de services: `docker-compose up -d`
