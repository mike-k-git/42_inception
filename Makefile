F = ./srcs/compose.yaml

up: | deps
	@docker compose -f $(F) up --detach --force-recreate #--quiet-build

stop:
	@docker compose -f $(F) stop

start:
	@docker compose -f $(F) start

rm:
	@docker compose -f $(F) rm

ps:
	@docker compose -f $(F) ps

clean:
	@docker compose -f $(F) down --remove-orphans --rmi=all -v
	sudo rm -rf ${HOME}/data/mariadb ${HOME}/data/wordpress

deps:
	@mkdir -p $(HOME)/data/mariadb $(HOME)/data/wordpress

PHONY: up stop start rm ps down clean
