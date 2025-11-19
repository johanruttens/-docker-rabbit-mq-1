# RabbitMQ Docker - Convenient Commands

.PHONY: help start stop restart logs status clean purge ui test

help: ## Show this help message
	@echo "RabbitMQ Docker - Available Commands:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

start: ## Start RabbitMQ
	docker compose up -d
	@echo "✅ RabbitMQ started"
	@echo "   Management UI: http://localhost:15672"
	@echo "   Username: admin"
	@echo "   Password: admin123"

stop: ## Stop RabbitMQ
	docker compose down

restart: ## Restart RabbitMQ
	docker compose restart
	@echo "✅ RabbitMQ restarted"

logs: ## View RabbitMQ logs
	docker compose logs -f rabbitmq

status: ## Check RabbitMQ status
	docker compose ps
	@echo ""
	@echo "Health check:"
	@docker exec rabbitmq-simple rabbitmq-diagnostics ping || echo "❌ RabbitMQ is not responding"

clean: ## Stop and remove containers
	docker compose down

purge: ## Remove everything including data (⚠️  destructive!)
	docker compose down -v
	@echo "⚠️  All data has been removed"

ui: ## Open Management UI in browser
	@echo "Opening RabbitMQ Management UI..."
	open http://localhost:15672 || xdg-open http://localhost:15672

# RabbitMQ specific commands
queues: ## List all queues
	docker exec rabbitmq-simple rabbitmqctl list_queues

exchanges: ## List all exchanges
	docker exec rabbitmq-simple rabbitmqctl list_exchanges

bindings: ## List all bindings
	docker exec rabbitmq-simple rabbitmqctl list_bindings

connections: ## List all connections
	docker exec rabbitmq-simple rabbitmqctl list_connections

consumers: ## List all consumers
	docker exec rabbitmq-simple rabbitmqctl list_consumers

purge-queue: ## Purge SimpleQueue-1 (removes all messages)
	docker exec rabbitmq-simple rabbitmqctl purge_queue SimpleQueue-1
	@echo "✅ SimpleQueue-1 purged"

test: ## Run basic connectivity test
	@echo "Testing RabbitMQ connectivity..."
	@docker exec rabbitmq-simple rabbitmq-diagnostics ping && echo "✅ RabbitMQ is healthy" || echo "❌ RabbitMQ is not responding"
	@echo ""
	@echo "Queues:"
	@docker exec rabbitmq-simple rabbitmqctl list_queues
	@echo ""
	@echo "Exchanges:"
	@docker exec rabbitmq-simple rabbitmqctl list_exchanges
