COMPOSE = docker compose -f srcs/docker-compose.yml
DATA_DIR = /home/haiqbal/data

all:
	@test -f srcs/.env || { echo "Missing srcs/.env; copy srcs/.env.example and configure it."; exit 1; }
	@test -f secrets/db_password.txt || { echo "Missing secrets/db_password.txt."; exit 1; }
	@test -f secrets/db_root_password.txt || { echo "Missing secrets/db_root_password.txt."; exit 1; }
	@test -f secrets/wp_admin_password.txt || { echo "Missing secrets/wp_admin_password.txt."; exit 1; }
	@test -f secrets/credentials.txt || { echo "Missing secrets/credentials.txt."; exit 1; }
	@test -f srcs/requirements/nginx/conf/haiqbal.42.fr.crt || { echo "Missing NGINX TLS certificate; see DEV_DOC.md."; exit 1; }
	@test -f srcs/requirements/nginx/conf/haiqbal.42.fr.key || { echo "Missing NGINX TLS key; see DEV_DOC.md."; exit 1; }
	@mkdir -p $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress
	@$(COMPOSE) up --build -d

down:
	@$(COMPOSE) down

re: down all

clean:
	@$(COMPOSE) down --rmi all --volumes --remove-orphans

fclean: clean
	@rm -rf $(DATA_DIR)/mariadb $(DATA_DIR)/wordpress

.PHONY: all down re clean fclean
