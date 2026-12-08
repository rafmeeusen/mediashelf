# MediaShelf

Your personal digital tracking of books, films, TV series, podcasts etc. 
Serves as your "to read", "to listen", "to watch" lists", and also your "have read", "have seen" records.

## Alternatives

Considered and/or tried out, but didn't satisfy me:

- https://github.com/bonukai/MediaTracker
- https://github.com/IgnisDa/ryot


## Features/limitations

### Features

- Self-hosted
- Personal notes and ratings
- Uses online databases to easily add media
- (Mobile) web interface


### Limitations

- single-user app 


## Requirements

- tested on Linux only
- requires docker compose


## Setup

1. Copy `.env.example` to `.env` and set `POSTGRES_PASSWORD` (and optionally
   `TMDB_API_KEY`). Set `PORT` to the port the app should listen on.
2. `docker compose up -d --build`
3. Apply migrations (fresh install only):
   ```
   docker compose exec app uv run --no-sync alembic upgrade head
   ```
4. Open `http://localhost:PORT/` (or your LAN IP — the app binds all
   interfaces on `PORT`).

## Backup and restore

**Careful with -v** `docker compose down -v`: `-v` deletes `db-data` with all your data.

### Backup
```
scripts/backup_db.sh      # custom-format dump into ~/backups/mediashelf/
```

### Restore
```
docker compose down app 
scripts/restore_db.sh FILE.dump
docker compose up -d  app 
```


