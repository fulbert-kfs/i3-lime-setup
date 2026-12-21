SHELL := /usr/bin/env bash
THEME ?= lime

.PHONY: help install install-no-packages themes theme check uninstall login

help:
	@echo "i3 Lime Setup"
	@echo ""
	@echo "Targets:"
	@echo "  make install             Install packages + deploy config (interactive theme choice)"
	@echo "  make install-no-packages Deploy config only (no apt)"
	@echo "  make themes              List available themes"
	@echo "  make theme THEME=nord    Apply a theme (after install)"
	@echo "  make login THEME=nord    Install login screen theme (LightDM; needs sudo)"
	@echo "  make check               Validate scripts/configs"
	@echo "  make uninstall           Restore latest backup"

install:
	@bash ./install.sh

install-no-packages:
	@bash ./install.sh --no-packages

themes:
	@bash ./install.sh --list-themes

theme:
	@bash ./scripts/apply-theme.sh $(THEME)

login:
	@bash ./scripts/install-login.sh $(THEME)

check:
	@bash ./scripts/check.sh

uninstall:
	@bash ./uninstall.sh
