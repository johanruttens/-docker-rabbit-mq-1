# 🚀 RabbitMQ Quick Start Guide

Get RabbitMQ running in **2 minutes**!

## Step 1: Start RabbitMQ (30 seconds)

```bash
cd /Users/johanruttens/Repositories/RabbitMQ-Docker-1

# Start RabbitMQ
make start
# or
docker compose up -d
```

**Expected Output:**
```
✅ RabbitMQ started
   Management UI: http://localhost:15672
   Username: admin
   Password: admin123
```

## Step 2: Verify (30 seconds)

### Check Status
```bash
make status
```

### Open Management UI
Open your browser: http://localhost:15672

**Login:**
- Username: `admin`
- Password: `admin123`

### Verify Resources
In the Management UI:

1. Click **"Exchanges"** tab
   - ✅ Should see `SimpleExchange-1`

2. Click **"Queues"** tab
   - ✅ Should see `SimpleQueue-1` (1 message waiting)
   - ✅ Click on queue name to see it's bound to SimpleExchange-1

## Step 3: Test Connection (1 minute)

### Option A: Using Spring Boot

Create `application.yml`:
```yaml
spring:
  rabbitmq:
    host: localhost
    port: 5672
    username: admin
    password: admin123
```

### Option B: Using Management UI

1. Go to **Exchanges** → `SimpleExchange-1`
2. Expand **"Publish message"**
3. Set routing key: `simple.routing.key`
4. Enter message: `Hello RabbitMQ!`
5. Click **"Publish message"**
6. Go to **Queues** → `SimpleQueue-1`
7. ✅ Should see message count increased!

## 🎉 Success!

Your RabbitMQ is running with:

- ✅ **Exchange**: SimpleExchange-1 (direct)
- ✅ **Queue**: SimpleQueue-1
- ✅ **Binding**: Exchange → Queue with routing key `simple.routing.key`
- ✅ **Management UI**: http://localhost:15672

## Quick Commands

```bash
make start        # Start RabbitMQ
make stop         # Stop RabbitMQ
make logs         # View logs
make status       # Check status
make ui           # Open Management UI
make queues       # List queues
make exchanges    # List exchanges
make help         # Show all commands
```

## Connection Details for Spring Boot

```yaml
spring:
  rabbitmq:
    host: localhost
    port: 5672
    username: admin
    password: admin123
    virtual-host: /
```

**Resources:**
- Exchange: `SimpleExchange-1`
- Queue: `SimpleQueue-1`
- Routing Key: `simple.routing.key`

## Next Steps

1. Create Spring Boot application
2. Add dependency: `spring-boot-starter-amqp`
3. Configure connection (see above)
4. Create producer/consumer classes
5. Send/receive messages

See **README.md** for complete Spring Boot examples!

---

**Happy Messaging! 🐰**
