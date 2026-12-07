COMPOSE_FILE = srcs/docker-compose.yml

all:
	@mkdir -p /home/haiqbal/data/mariadb
	@mkdir -p /home/haiqbal/data/wordpress
	@docker compose -f $(COMPOSE_FILE) up --build -d

down:
	@docker compose -f $(COMPOSE_FILE) down

re: down all

clean:
	@docker compose -f $(COMPOSE_FILE) down -v
	@docker system prune -af

fclean: clean
	@rm -rf /home/haiqbal/data/mariadb
	@rm -rf /home/haiqbal/data/wordpress

.PHONY: all down re clean fclean
