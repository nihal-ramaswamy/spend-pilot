# Spend Pilot

A Rails 8.1 JSON API backed by PostgreSQL 17.

## Requirements

[Docker](https://docs.docker.com/get-docker/), with Docker Compose. Ruby, PostgreSQL and
libvips all run in containers, so you don't need them on your machine. Run Rails commands
through `make` or `docker compose`, not with your system Ruby.

## Getting started

```bash
make up
```

This starts Docker Desktop if needed (macOS), builds the image, installs gems, creates and
migrates the database, and waits until the app responds. The API is then at
http://localhost:3000, and the health check is at http://localhost:3000/up.

## Common commands

| Command | What it does |
| --- | --- |
| `make up` | Build and start the app and database |
| `make down` | Stop the app and database, and keep the data |
| `make logs` | Follow the app logs |
| `make console` | Open a Rails console |
| `make shell` | Open a shell in the app container |
| `make bundle` | Install gems after changing the `Gemfile` |
| `make db-migrate` | Run migrations |
| `make test` | Run the RSpec tests |
| `make lint` | Check code style with RuboCop |
| `make ci` | Run every CI check |

Run `make` for the full list. For any other Rails command, use
`docker compose run --rm web bin/rails <command>`.

## Configuration

`compose.yaml` sets the development database connection.

| Variable | Purpose |
| --- | --- |
| `DB_HOST` | Database host in every environment |
| `DB_USERNAME`, `DB_PASSWORD` | Database login in development and test |
| `SPENDPILOT_DATABASE_PASSWORD` | Database password in production (the user is `spendpilot`) |
| `RAILS_MASTER_KEY` | Decrypts `config/credentials.yml.enc` in production |

In development, the key is read from `config/master.key`. Git ignores that file, so keep a
copy somewhere safe and never commit it.

## Continuous integration

GitHub Actions runs RuboCop, Brakeman, bundler-audit and RSpec on pull requests and on
pushes to `main`. `make ci` runs the same checks locally.

## Production image

`Dockerfile` builds the production image. `Dockerfile.dev` is for development only.
