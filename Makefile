
# =====================================================================
# ArtiShop : Makefile du projet
# =====================================================================

# Partie B : variables
APP      := artishop
PORT     ?= 3000
NPM      := npm
NODE     := node
URL      := http://localhost:$(PORT)
PID_FILE := .$(APP).pid
LOG_FILE := $(APP).log

# Partie D : fonctions
VERSION  := $(shell $(NODE) -p "require('./package.json').version")
SRC      := $(wildcard src/*.js src/data/*.js public/*)
DIST     := dist
ARCHIVE  := $(DIST)/$(APP)-$(VERSION).tar.gz

# Partie E : conditions
ifeq ($(CI),true)
  INSTALL_CMD := $(NPM) ci
else
  INSTALL_CMD := $(NPM) install
endif

# Déclaration des cibles
.PHONY: help install start dev test test-unit test-integration \
        coverage check health package start-bg stop restart \
        status ci clean distclean

# Aide
help: ## Affiche cette aide
	@echo "ArtiShop $(VERSION) : commandes disponibles"
	@grep -E '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*## "}; {printf "  make %-20s %s\n", $$1, $$2}'

# Installation incrémentale
install: node_modules ## Installe les dépendances

node_modules: package.json package-lock.json
	$(INSTALL_CMD)
	@touch $@

# Lancement du serveur
start: node_modules ## Lance ArtiShop
	PORT=$(PORT) $(NPM) start

dev: node_modules ## Lance ArtiShop en mode dev
	PORT=$(PORT) $(NPM) run dev

# =====================================================================
# Activité 6 : intégration des tests
# =====================================================================

test-unit: node_modules ## Lance les tests unitaires
	$(NPM) run test:unit

test-integration: node_modules ## Lance les tests d'intégration
	$(NPM) run test:integration

test: test-unit test-integration ## Lance tous les tests

coverage: node_modules ## Mesure la couverture du code
	$(NPM) run coverage

check: test ## Alias de test

health: ## Vérifie que le serveur répond
	@curl -fsS $(URL)/health && echo "" || \
		(echo "ArtiShop ne répond pas sur $(URL)" && exit 1)

# =====================================================================
# Livraison : création de l'archive après validation des tests
# =====================================================================

package: test $(ARCHIVE) ## Crée l'archive si les tests passent

$(ARCHIVE): $(SRC) package.json package-lock.json README.md | $(DIST)
	tar -czf $@ src public package.json package-lock.json README.md
	@echo "Archive créée : $@"

$(DIST):
	mkdir -p $@

# Serveur en arrière-plan
start-bg: node_modules ## Lance ArtiShop en arrière-plan
	@if [ -f $(PID_FILE) ] && kill -0 $$(cat $(PID_FILE)) 2>/dev/null; then \
		echo "ArtiShop tourne déjà (PID $$(cat $(PID_FILE)))"; \
	else \
		PORT=$(PORT) $(NODE) src/server.js > $(LOG_FILE) 2>&1 & echo $$! > $(PID_FILE); \
		echo "ArtiShop démarré sur $(URL) (PID $$(cat $(PID_FILE)), logs : $(LOG_FILE))"; \
	fi

stop: ## Arrête le serveur
	@if [ -f $(PID_FILE) ]; then \
		kill $$(cat $(PID_FILE)) 2>/dev/null || true; \
		rm -f $(PID_FILE); \
		echo "ArtiShop arrêté"; \
	else \
		echo "ArtiShop ne tourne pas"; \
	fi

restart: ## Redémarre le serveur
	@$(MAKE) --no-print-directory stop
	@$(MAKE) --no-print-directory start-bg

status: ## Indique si le serveur tourne
	@if [ -f $(PID_FILE) ] && kill -0 $$(cat $(PID_FILE)) 2>/dev/null; then \
		echo "ArtiShop tourne (PID $$(cat $(PID_FILE))) sur $(URL)"; \
	else \
		echo "ArtiShop est arrêté"; \
	fi

# Intégration continue
ci: ## Installation stricte + tests + archive
	@$(MAKE) --no-print-directory CI=true install test package

# Nettoyage
clean: ## Supprime l'archive et les logs
	rm -rf $(DIST) $(LOG_FILE)

distclean: stop clean ## Remet le projet à l'état du dépôt Git
	rm -rf node_modules
