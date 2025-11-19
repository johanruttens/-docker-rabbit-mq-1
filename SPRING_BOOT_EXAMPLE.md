# Spring Boot Integration Example

Complete example of how to connect your Spring Boot application to this RabbitMQ setup.

## 📦 Maven Dependencies

Add to your `pom.xml`:

```xml
<dependencies>
    <!-- Spring Boot Starter for AMQP (RabbitMQ) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-amqp</artifactId>
    </dependency>

    <!-- Spring Boot Web (for REST endpoints) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <!-- Lombok (optional, for cleaner code) -->
    <dependency>
        <groupId>org.projectlombok</groupId>
        <artifactId>lombok</artifactId>
        <optional>true</optional>
    </dependency>
</dependencies>
```

## ⚙️ Configuration

### application.yml

```yaml
spring:
  application:
    name: rabbitmq-demo-app

  # RabbitMQ Configuration
  rabbitmq:
    host: localhost
    port: 5672
    username: admin
    password: admin123
    virtual-host: /

    # Connection factory settings
    connection-timeout: 10000

    # Publisher confirmations (optional, for reliability)
    publisher-confirm-type: correlated
    publisher-returns: true

    # Listener settings
    listener:
      simple:
        acknowledge-mode: auto
        retry:
          enabled: true
          initial-interval: 3000
          max-attempts: 3
          multiplier: 2

# Server port
server:
  port: 8080

# Logging
logging:
  level:
    org.springframework.amqp: DEBUG
```

## 📝 Complete Working Example

### 1. Configuration Class

```java
package com.example.rabbitmq.config;

import org.springframework.amqp.core.*;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class RabbitMQConfig {

    // Constants matching your RabbitMQ setup
    public static final String EXCHANGE = "SimpleExchange-1";
    public static final String QUEUE = "SimpleQueue-1";
    public static final String ROUTING_KEY = "simple.routing.key";

    /**
     * Message converter for JSON serialization
     * This allows sending/receiving POJOs instead of raw strings
     */
    @Bean
    public MessageConverter jsonMessageConverter() {
        return new Jackson2JsonMessageConverter();
    }

    /**
     * RabbitTemplate with JSON converter
     */
    @Bean
    public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
        RabbitTemplate template = new RabbitTemplate(connectionFactory);
        template.setMessageConverter(jsonMessageConverter());
        return template;
    }

    // Optional: Declare resources in code (already exist via definitions.json)
    // These beans are useful for referencing in code but not required

    @Bean
    public Queue simpleQueue() {
        return QueueBuilder
            .durable(QUEUE)
            .withArgument("x-message-ttl", 86400000) // 24 hours
            .withArgument("x-max-length", 10000)     // Max 10k messages
            .build();
    }

    @Bean
    public DirectExchange simpleExchange() {
        return new DirectExchange(EXCHANGE, true, false);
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

### 2. Message DTO

```java
package com.example.rabbitmq.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class MessageDTO {
    private String id;
    private String content;
    private LocalDateTime timestamp;
    private String sender;

    public MessageDTO(String content, String sender) {
        this.id = java.util.UUID.randomUUID().toString();
        this.content = content;
        this.timestamp = LocalDateTime.now();
        this.sender = sender;
    }
}
```

### 3. Message Producer

```java
package com.example.rabbitmq.producer;

import com.example.rabbitmq.config.RabbitMQConfig;
import com.example.rabbitmq.dto.MessageDTO;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class MessageProducer {

    private final RabbitTemplate rabbitTemplate;

    /**
     * Send a simple string message
     */
    public void sendMessage(String message) {
        log.info("Sending message: {}", message);

        rabbitTemplate.convertAndSend(
            RabbitMQConfig.EXCHANGE,
            RabbitMQConfig.ROUTING_KEY,
            message
        );

        log.info("Message sent successfully");
    }

    /**
     * Send a structured message (DTO)
     */
    public void sendMessage(MessageDTO messageDTO) {
        log.info("Sending structured message: {}", messageDTO);

        rabbitTemplate.convertAndSend(
            RabbitMQConfig.EXCHANGE,
            RabbitMQConfig.ROUTING_KEY,
            messageDTO
        );

        log.info("Structured message sent successfully");
    }

    /**
     * Send message with custom routing key
     */
    public void sendMessage(String routingKey, String message) {
        log.info("Sending message to routing key {}: {}", routingKey, message);

        rabbitTemplate.convertAndSend(
            RabbitMQConfig.EXCHANGE,
            routingKey,
            message
        );
    }
}
```

### 4. Message Consumer

```java
package com.example.rabbitmq.consumer;

import com.example.rabbitmq.config.RabbitMQConfig;
import com.example.rabbitmq.dto.MessageDTO;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.annotation.RabbitListener;
import org.springframework.stereotype.Component;

@Slf4j
@Component
public class MessageConsumer {

    /**
     * Listen for string messages
     */
    @RabbitListener(queues = RabbitMQConfig.QUEUE)
    public void receiveMessage(String message) {
        log.info("Received message: {}", message);

        // Process the message
        processMessage(message);
    }

    /**
     * Alternative: Listen for structured messages (DTO)
     * Comment out the method above and uncomment this one
     */
    /*
    @RabbitListener(queues = RabbitMQConfig.QUEUE)
    public void receiveMessage(MessageDTO messageDTO) {
        log.info("Received structured message: {}", messageDTO);
        log.info("  ID: {}", messageDTO.getId());
        log.info("  Content: {}", messageDTO.getContent());
        log.info("  Timestamp: {}", messageDTO.getTimestamp());
        log.info("  Sender: {}", messageDTO.getSender());

        processStructuredMessage(messageDTO);
    }
    */

    private void processMessage(String message) {
        // Add your business logic here
        log.info("Processing message: {}", message);

        // Example: Save to database, call external API, etc.
        try {
            // Simulate processing
            Thread.sleep(100);
            log.info("Message processed successfully");
        } catch (InterruptedException e) {
            log.error("Error processing message", e);
            Thread.currentThread().interrupt();
        }
    }

    private void processStructuredMessage(MessageDTO messageDTO) {
        // Add your business logic for structured messages
        log.info("Processing structured message from: {}", messageDTO.getSender());

        // Your processing logic here
    }
}
```

### 5. REST Controller (for testing)

```java
package com.example.rabbitmq.controller;

import com.example.rabbitmq.dto.MessageDTO;
import com.example.rabbitmq.producer.MessageProducer;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/messages")
@RequiredArgsConstructor
public class MessageController {

    private final MessageProducer messageProducer;

    /**
     * Send a simple text message
     * POST http://localhost:8080/api/messages/send
     */
    @PostMapping("/send")
    public ResponseEntity<Map<String, String>> sendMessage(@RequestBody String message) {
        messageProducer.sendMessage(message);

        Map<String, String> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Message sent to RabbitMQ");

        return ResponseEntity.ok(response);
    }

    /**
     * Send a structured message
     * POST http://localhost:8080/api/messages/send-dto
     */
    @PostMapping("/send-dto")
    public ResponseEntity<Map<String, String>> sendStructuredMessage(
            @RequestBody MessageDTO messageDTO) {

        messageProducer.sendMessage(messageDTO);

        Map<String, String> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Structured message sent to RabbitMQ");
        response.put("messageId", messageDTO.getId());

        return ResponseEntity.ok(response);
    }

    /**
     * Quick test endpoint
     * GET http://localhost:8080/api/messages/test
     */
    @GetMapping("/test")
    public ResponseEntity<Map<String, String>> testMessage() {
        String testMessage = "Test message from REST API at " +
                           java.time.LocalDateTime.now();

        messageProducer.sendMessage(testMessage);

        Map<String, String> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Test message sent");
        response.put("content", testMessage);

        return ResponseEntity.ok(response);
    }
}
```

### 6. Main Application

```java
package com.example.rabbitmq;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class RabbitMQDemoApplication {

    public static void main(String[] args) {
        SpringApplication.run(RabbitMQDemoApplication.class, args);

        System.out.println("\n" +
            "╔════════════════════════════════════════════════════════════╗\n" +
            "║                                                            ║\n" +
            "║        RabbitMQ Demo Application Started                  ║\n" +
            "║                                                            ║\n" +
            "║  Test API:                                                 ║\n" +
            "║  GET  http://localhost:8080/api/messages/test              ║\n" +
            "║  POST http://localhost:8080/api/messages/send              ║\n" +
            "║                                                            ║\n" +
            "║  RabbitMQ Management: http://localhost:15672              ║\n" +
            "║                                                            ║\n" +
            "╚════════════════════════════════════════════════════════════╝\n");
    }
}
```

## 🧪 Testing the Application

### 1. Start RabbitMQ

```bash
cd /Users/johanruttens/Repositories/RabbitMQ-Docker-1
make start
```

### 2. Run Your Spring Boot Application

```bash
./mvnw spring-boot:run
```

### 3. Test with cURL

**Send a simple message:**
```bash
curl -X POST http://localhost:8080/api/messages/send \
  -H "Content-Type: text/plain" \
  -d "Hello from cURL!"
```

**Send a structured message:**
```bash
curl -X POST http://localhost:8080/api/messages/send-dto \
  -H "Content-Type: application/json" \
  -d '{
    "content": "This is a test message",
    "sender": "API Test"
  }'
```

**Quick test:**
```bash
curl http://localhost:8080/api/messages/test
```

### 4. Monitor in RabbitMQ UI

1. Open http://localhost:15672
2. Login: admin / admin123
3. Go to **Queues** tab
4. Click on **SimpleQueue-1**
5. See messages being consumed in real-time!

## 📊 Expected Behavior

When you send a message:

1. **REST API** receives request
2. **MessageProducer** sends to RabbitMQ
3. Message appears in **SimpleQueue-1**
4. **MessageConsumer** receives and processes
5. Message is **acknowledged** and removed from queue

**Console Output:**
```
2025-11-15 15:48:00.123  INFO : Sending message: Hello from cURL!
2025-11-15 15:48:00.145  INFO : Message sent successfully
2025-11-15 15:48:00.167  INFO : Received message: Hello from cURL!
2025-11-15 15:48:00.189  INFO : Processing message: Hello from cURL!
2025-11-15 15:48:00.290  INFO : Message processed successfully
```

## 🎯 Advanced Examples

### Error Handling

```java
@Component
public class MessageConsumer {

    @RabbitListener(queues = RabbitMQConfig.QUEUE)
    public void receiveMessage(String message) {
        try {
            processMessage(message);
        } catch (Exception e) {
            log.error("Error processing message: {}", message, e);
            // Message will be requeued based on retry configuration
            throw new AmqpRejectAndDontRequeueException("Processing failed", e);
        }
    }
}
```

### Dead Letter Queue (DLQ)

```java
@Bean
public Queue simpleQueueWithDLQ() {
    return QueueBuilder
        .durable(QUEUE)
        .withArgument("x-dead-letter-exchange", "dlx-exchange")
        .withArgument("x-dead-letter-routing-key", "dlq")
        .build();
}

@Bean
public Queue deadLetterQueue() {
    return new Queue("dlq-queue", true);
}
```

### Message Priority

```java
@Bean
public Queue priorityQueue() {
    return QueueBuilder
        .durable(QUEUE)
        .withArgument("x-max-priority", 10)
        .build();
}

// Send with priority
rabbitTemplate.convertAndSend(EXCHANGE, ROUTING_KEY, message, msg -> {
    msg.getMessageProperties().setPriority(5);
    return msg;
});
```

## 🐛 Troubleshooting

### Connection Refused

**Problem:** Application can't connect to RabbitMQ

**Solution:**
```bash
# Verify RabbitMQ is running
make status

# Check credentials match in application.yml
```

### Messages Not Being Consumed

**Problem:** Messages stay in queue

**Solution:**
1. Check `@RabbitListener` is on a `@Component` class
2. Verify queue name matches: `SimpleQueue-1`
3. Check application logs for errors

### JSON Serialization Errors

**Problem:** Can't deserialize messages

**Solution:**
Add Jackson dependency and ensure MessageConverter is configured:
```xml
<dependency>
    <groupId>com.fasterxml.jackson.core</groupId>
    <artifactId>jackson-databind</artifactId>
</dependency>
```

## 📚 Next Steps

1. **Add validation** to incoming messages
2. **Implement retry logic** for failed messages
3. **Add monitoring** with Spring Boot Actuator
4. **Create multiple consumers** for load balancing
5. **Add message tracing** for debugging
6. **Implement dead letter queues** for failed messages

---

**Happy Coding! 🚀**

For more details, see the main [README.md](README.md)
