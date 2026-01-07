.PHONY: help build up down logs shell init new get_deps

UID := $(shell id -u)
GID := $(shell id -g)

help: ## Mostra esta mensagem de ajuda
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

build: ## Constrói as imagens Docker
	docker compose build

up: ## Inicia os containers em modo daemon
	docker compose up -d

down: ## Para e remove os containers
	docker compose down

logs: ## Mostra os logs dos containers
	docker compose logs -f

shell: ## Abre um shell no container da aplicação
	docker compose exec app /bin/bash

init_step1: ## Inicializa o projeto Phoenix (Passo 1)
	docker compose run app mix phx.new . --app elixir_website --database postgres

init_step2: ## Inicializa o projeto Phoenix (Passo 2)
	docker compose run app mix deps.get

init_step3:
	docker compose run app mix ecto.create

init: init_step1 init_step2 init_step3 ## Inicializa o projeto Phoenix completo

new: ## Cria um novo projeto Phoenix
	docker compose run --rm app mix phx.new . --app elixir_website

get_deps: ## Instala as dependências do projeto
	docker compose run --rm app mix deps.get

serve: ## Inicia o servidor Phoenix
	docker compose run app mix phx.server

fix_perms: ## Corrige as permissões dos arquivos do projeto
	@echo "Corrigindo permissões dos arquivos do projeto para UID=$(UID) e GID=$(GID)"
	@sudo chown -R $(UID):$(GID) .
	@sudo chmod -R u+rwX .
	@echo "finalizado."
