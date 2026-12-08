COMPOSE ?= docker compose
COMPOSE_FILE ?= srcs/docker-compose.yml
ENV_FILE ?= .env
DATA_DIR ?= $(HOME)/data
COMPOSE_CMD = $(COMPOSE) --env-file $(ENV_FILE) -f $(COMPOSE_FILE)

.PHONY: all help build prepare-data up down clean fclean re logs status

all: up

help:
	@printf '%s\n' \
		'Targets:' \
		'  all, up   Build images and start the services' \
		'  build     Build service images without starting containers' \
		'  down      Stop containers; preserve volumes and site data' \
		'  clean     Alias for down' \
		'  re        Recreate the running stack' \
		'  fclean    Remove containers, images, volumes, and site data (asks first)' \
		'  logs      Follow service logs (Ctrl+C stops following)' \
		'  status    Show service status'

build:
	$(COMPOSE_CMD) build

prepare-data:
	mkdir -p "$(DATA_DIR)/mariadb" "$(DATA_DIR)/wordpress"

up: prepare-data
	$(COMPOSE_CMD) up -d --build

down:
	$(COMPOSE_CMD) down --remove-orphans

clean: down

re: prepare-data
	$(COMPOSE_CMD) down --remove-orphans
	$(COMPOSE_CMD) up -d --build

fclean:
	@printf 'This permanently deletes the Inception database and WordPress files. Type "yes" to continue: '; \
	read answer; \
	if [ "$$answer" != "yes" ]; then \
		echo 'Full cleanup cancelled.'; \
		exit 1; \
	fi
	$(COMPOSE_CMD) down --rmi all --volumes --remove-orphans
	docker run --rm --user 0:0 \
		-e HOST_UID=$$(id -u) -e HOST_GID=$$(id -g) \
		-v "$(DATA_DIR)":/data \
		--entrypoint /bin/sh debian:12-slim -ec \
		'rm -rf /data/mariadb /data/wordpress; \
		mkdir -p /data/mariadb /data/wordpress; \
		chown "$$HOST_UID:$$HOST_GID" /data/mariadb /data/wordpress'

logs:
	$(COMPOSE_CMD) logs -f

status:
	$(COMPOSE_CMD) ps
