# RabbitMQ Docker Setup - Simple Configuration

A ready-to-use RabbitMQ Docker setup with pre-configured exchange and queue for Spring Boot applications.

## 📦 What's Included

- **RabbitMQ 3.12** with Management Plugin
- **Pre-configured Exchange**: `SimpleExchange-1` (Direct type)
- **Pre-configured Queue**: `SimpleQueue-1`
- **Default Binding**: Exchange → Queue with routing key `simple.routing.key`
- **Management UI**: Web interface for monitoring

## 🚀 Quick Start

### Prerequisites

- Docker with Compose plugin installed (Docker Desktop or Docker Engine 20.10+)
- Ports 5672 and 15672 available

### Start RabbitMQ

```bash
cd /Users/johanruttens/Repositories/RabbitMQ-Docker-1

# Start RabbitMQ
docker compose up -d

# Check status
docker compose ps

# View logs
docker compose logs -f rabbitmq
```

### Verify Installation

1. **Management UI**: http://localhost:15672
   - Username: `admin`
   - Password: `admin123`

2. **Check Exchange**: Navigate to "Exchanges" tab
   - Should see `SimpleExchange-1`

3. **Check Queue**: Navigate to "Queues" tab
   - Should see `SimpleQueue-1` (bound to SimpleExchange-1)

## 🔌 Connection Details

### For Spring Boot Applications

Add to your `application.yml` or `application.properties`:

#### application.yml
```yaml
spring:
  rabbitmq:
    host: localhost
    port: 5672
    username: admin
    password: admin123
    virtual-host: /
```

#### application.properties
```properties
spring.rabbitmq.host=localhost
spring.rabbitmq.port=5672
spring.rabbitmq.username=admin
spring.rabbitmq.password=admin123
spring.rabbitmq.virtual-host=/
```

### Maven Dependency

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-amqp</artifactId>
</dependency>
```

### Gradle Dependency

```gradle
implementation 'org.springframework.boot:spring-boot-starter-amqp'
```

## 📊 Pre-configured Resources

### Exchange: SimpleExchange-1

| Property | Value |
|----------|-------|
| **Name** | SimpleExchange-1 |
| **Type** | direct |
| **Durable** | true |
| **Auto-delete** | false |
| **Virtual Host** | / |

### Queue: SimpleQueue-1

| Property | Value |
|----------|-------|
| **Name** | SimpleQueue-1 |
| **Durable** | true |
| **Auto-delete** | false |
| **Virtual Host** | / |
| **TTL** | 24 hours (86400000 ms) |
| **Max Length** | 10,000 messages |

### Binding

| Property | Value |
|----------|-------|
| **Exchange** | SimpleExchange-1 |
| **Queue** | SimpleQueue-1 |
| **Routing Key** | simple.routing.key |
| **Type** | queue |

## 💻 Spring Boot Usage Examples

### 1. Publishing Messages (Producer)

```java
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class MessageProducer {

    @Autowired
    private RabbitTemplate rabbitTemplate;

    public void sendMessage(String message) {
        rabbitTemplate.convertAndSend(
            "SimpleExchange-1",        // Exchange name
            "simple.routing.key",      // Routing key
            message                    // Message payload
        );
        System.out.println("Sent: " + message);
    }
}
```

### 2. Consuming Messages (Consumer)

```java
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;

@Component
public class MessageConsumer {

    @RabbitListener(queues = "SimpleQueue-1")
    public void receiveMessage(String message) {
        System.out.println("Received: " + message);
        // Process message here
    }
}
```

### 3. Configuration Class (Optional)

```java
import org.springframework.amqp.core.*;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    // These are already created by definitions.json,
    // but you can reference them in code

    public static final String EXCHANGE = "SimpleExchange-1";
    public static final String QUEUE = "SimpleQueue-1";
    public static final String ROUTING_KEY = "simple.routing.key";

    // Optional: Declare beans to reference in code
    @Bean
    public Queue simpleQueue() {
        return QueueBuilder.durable(QUEUE).build();
    }

    @Bean
    public DirectExchange simpleExchange() {
        return new DirectExchange(EXCHANGE);
    }

    @Bean
    public Binding binding(Queue simpleQueue, DirectExchange simpleExchange) {
        return BindingBuilder
            .bind(simpleQueue)
            .to(simpleExchange)
            .with(ROUTING_KEY);
    }
}
```

### 4. Complete Example Application

```java
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class RabbitMQTestApplication {

    public static void main(String[] args) {
        SpringApplication.run(RabbitMQTestApplication.class, args);
    }

    @Bean
    public CommandLineRunner runner(MessageProducer producer) {
        return args -> {
            // Send test messages
            for (int i = 1; i <= 5; i++) {
                producer.sendMessage("Test message " + i);
                Thread.sleep(1000);
            }
        };
    }
}
```

## 🛠️ Management Commands

### Docker Compose Commands

```bash
# Start RabbitMQ
docker compose up -d

# Stop RabbitMQ
docker compose down

# Restart RabbitMQ
docker compose restart

# View logs
docker compose logs -f rabbitmq

# Check status
docker compose ps

# Remove everything (including data!)
docker compose down -v
```

### RabbitMQ CLI Commands

```bash
# List queues
docker exec rabbitmq-simple rabbitmqctl list_queues

# List exchanges
docker exec rabbitmq-simple rabbitmqctl list_exchanges

# List bindings
docker exec rabbitmq-simple rabbitmqctl list_bindings

# Check cluster status
docker exec rabbitmq-simple rabbitmqctl cluster_status

# List connections
docker exec rabbitmq-simple rabbitmqctl list_connections

# Purge queue (delete all messages)
docker exec rabbitmq-simple rabbitmqctl purge_queue SimpleQueue-1
```

## 📁 Project Structure

```
RabbitMQ-Docker-1/
├── config/
│   ├── rabbitmq.conf           # RabbitMQ configuration
│   └── definitions.json        # Exchange, queue, binding definitions
├── scripts/
│   └── (future utility scripts)
├── docker-compose.yml          # Docker orchestration
└── README.md                   # This file
```

## 🔧 Configuration Files

### rabbitmq.conf
Main RabbitMQ server configuration:
- Memory and disk thresholds
- Logging settings
- Network configuration
- Management plugin settings

### definitions.json
Initial setup configuration:
- Users and permissions
- Virtual hosts
- Exchanges
- Queues
- Bindings

**Note**: Changes to `definitions.json` only apply on first startup. To reload:
```bash
docker compose down -v
docker compose up -d
```

## 🌐 Ports

| Port | Purpose |
|------|---------|
| **5672** | AMQP protocol (application connections) |
| **15672** | Management UI (web interface) |

## 🔐 Security Considerations

### Default Credentials

⚠️ **Warning**: Default credentials are for **development only**!

- **Username**: admin
- **Password**: admin123

### For Production

1. **Change credentials** in `docker-compose.yml`:
   ```yaml
   RABBITMQ_DEFAULT_USER: your_username
   RABBITMQ_DEFAULT_PASS: your_secure_password
   ```

2. **Update definitions.json** with hashed password

3. **Use environment variables**:
   ```yaml
   environment:
     RABBITMQ_DEFAULT_USER: ${RABBITMQ_USER}
     RABBITMQ_DEFAULT_PASS: ${RABBITMQ_PASS}
   ```

4. **Enable SSL/TLS** for production deployments

5. **Restrict network access** using firewall rules

## 📊 Monitoring

### Management UI Features

Access at http://localhost:15672

- **Overview**: Server status, message rates, connections
- **Connections**: Active client connections
- **Channels**: Communication channels
- **Exchanges**: All exchanges and their properties
- **Queues**: All queues with message counts
- **Admin**: User management, virtual hosts

### Key Metrics to Watch

- **Messages ready**: Messages waiting to be consumed
- **Messages unacknowledged**: Messages being processed
- **Message rate**: Messages/second
- **Consumer count**: Number of active consumers
- **Connection count**: Number of client connections

## 🐛 Troubleshooting

### RabbitMQ won't start

```bash
# Check logs
docker compose logs rabbitmq

# Common issues:
# - Port already in use
# - Configuration syntax error
# - Insufficient memory
```

### Can't connect from Spring Boot

```bash
# Verify RabbitMQ is running
docker compose ps

# Check RabbitMQ logs
docker compose logs rabbitmq

# Test connection
telnet localhost 5672

# Verify credentials in application.yml match docker-compose.yml
```

### Messages not being consumed

```bash
# Check if consumer is registered
docker exec rabbitmq-simple rabbitmqctl list_consumers

# Check queue status
docker exec rabbitmq-simple rabbitmqctl list_queues

# View in Management UI: http://localhost:15672
```

### Reset everything

```bash
# Stop and remove all data
docker compose down -v

# Start fresh
docker compose up -d
```

## 📚 Additional Resources

### Official Documentation
- [RabbitMQ Documentation](https://www.rabbitmq.com/documentation.html)
- [Spring AMQP Documentation](https://spring.io/projects/spring-amqp)
- [Docker Hub - RabbitMQ](https://hub.docker.com/_/rabbitmq)

### Tutorials
- [RabbitMQ Tutorials](https://www.rabbitmq.com/getstarted.html)
- [Spring Boot with RabbitMQ](https://spring.io/guides/gs/messaging-rabbitmq/)

## 🚀 Advanced Usage

### Adding More Exchanges/Queues

Edit `config/definitions.json` and add to the respective sections:

```json
{
  "queues": [
    {
      "name": "SimpleQueue-1",
      ...
    },
    {
      "name": "YourNewQueue",
      "vhost": "/",
      "durable": true,
      "auto_delete": false,
      "arguments": {}
    }
  ],
  "exchanges": [
    {
      "name": "SimpleExchange-1",
      ...
    },
    {
      "name": "YourNewExchange",
      "vhost": "/",
      "type": "topic",
      "durable": true,
      "auto_delete": false,
      "internal": false,
      "arguments": {}
    }
  ]
}
```

Then restart:
```bash
docker compose down -v
docker compose up -d
```

### Exchange Types

RabbitMQ supports different exchange types:

- **direct**: Routes to queues with exact routing key match (current setup)
- **topic**: Routes to queues based on wildcard pattern matching
- **fanout**: Routes to all bound queues (broadcast)
- **headers**: Routes based on message headers

## 📝 Next Steps

1. **Start RabbitMQ**: `docker-compose up -d`
2. **Verify in UI**: http://localhost:15672
3. **Create Spring Boot app** with dependencies
4. **Configure connection** in application.yml
5. **Create producer/consumer** classes
6. **Test message flow**

---

**Happy Messaging! 🐰**

For issues or questions, check the RabbitMQ logs or Management UI.
