# Docker Compose V2 - Important Info

## 🔄 Docker Compose Version Difference

Your system uses **Docker Compose V2** (the modern version).

### The Change:

| Old Version (V1) | New Version (V2) |
|------------------|------------------|
| `docker-compose` (hyphen) | `docker compose` (space) |
| Standalone tool | Built into Docker CLI |
| Python-based | Go-based (faster) |

### ✅ What Works on Your System:

```bash
# ✅ CORRECT (Docker Compose V2)
docker compose up -d
docker compose down
docker compose ps
docker compose logs

# ❌ WRONG (Old V1 syntax)
docker-compose up -d
# Error: command not found: docker-compose
```

---

## 🔍 How to Check Your Version

```bash
# Check Docker version
docker --version
# Docker version 24.0.0 or higher = Compose V2 built-in

# Check Compose version
docker compose version
# Docker Compose version v2.x.x
```

---

## 📝 All Commands Updated

I've updated **all files** in this project to use `docker compose` (space):

- ✅ `Makefile` - All make commands
- ✅ `README.md` - Documentation examples
- ✅ `QUICKSTART.md` - Quick start guide
- ✅ `PROJECT_SUMMARY.md` - Summary examples

---

## 🚀 Usage Examples

### Using Make (Recommended)

The Makefile handles everything for you:

```bash
make start    # Uses: docker compose up -d
make stop     # Uses: docker compose down
make logs     # Uses: docker compose logs -f
```

### Using Docker Compose Directly

If you prefer to use Docker directly:

```bash
# Start RabbitMQ
docker compose up -d

# Stop RabbitMQ
docker compose down

# View logs
docker compose logs -f rabbitmq

# Check status
docker compose ps

# Restart
docker compose restart

# Remove everything including data
docker compose down -v
```

---

## 💡 Why the Change?

**Docker Compose V2** advantages:
- ✅ **Faster**: Written in Go instead of Python
- ✅ **Built-in**: No separate installation needed
- ✅ **Better integration**: Part of Docker CLI
- ✅ **Same features**: All V1 features plus new ones
- ✅ **Official**: Recommended by Docker

---

## 🔧 Compatibility Notes

### docker-compose.yml File

The **filename** `docker-compose.yml` stays the same! Only the **command** changes:

```bash
# File is still named: docker-compose.yml
# But command is: docker compose (space)

docker compose -f docker-compose.yml up -d
```

### Switching Between Versions

If you need to use V1 for some reason:

```bash
# Install standalone docker-compose (V1)
brew install docker-compose

# Then you can use both:
docker-compose up -d  # V1 standalone
docker compose up -d  # V2 built-in
```

But **V2 is recommended** and what we use in this project.

---

## ✅ Everything Now Works

All commands in this project now use the correct `docker compose` syntax:

```bash
# These all work correctly:
make start
make stop
make logs
make status

# Direct commands also work:
docker compose up -d
docker compose ps
docker compose logs rabbitmq
```

---

## 📚 References

- [Docker Compose V2 Documentation](https://docs.docker.com/compose/cli-command/)
- [Migrating to Compose V2](https://docs.docker.com/compose/migrate/)
- [Docker Compose Release Notes](https://docs.docker.com/compose/release-notes/)

---

**Summary**: Use `docker compose` (space) everywhere! ✨
