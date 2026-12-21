SHELL := /usr/bin/env bash
THEME ?= lime
PROFILE ?= laptop

.PHONY: help install install-no-packages themes theme check uninstall login doctor update bootstrap rollback previews new-theme profiles

help:
	@echo "i3 Lime Setup"
	@echo ""
	@echo "Targets:"
	@echo "  make install             Install packages + deploy config (interactive theme choice)"
	@echo "  make install-no-packages Deploy config only (no apt)"
	@echo "  make themes              List available themes"
	@echo "  make profiles            List package profiles"
	@echo "  make theme THEME=nord    Apply a theme (after install)"
	@echo "  make login THEME=nord    Install login screen theme (LightDM; needs sudo)"
	@echo "  make doctor              Check system/install health"
	@echo "  make check               Validate scripts/configs"
	@echo "  make update              Pull latest repo changes"
	@echo "  make bootstrap           Clone/update + install (uses scripts/bootstrap.sh)"
	@echo "  make previews            Generate theme preview SVGs"
	@echo "  make rollback            Restore latest backup"
	@echo "  make uninstall           Restore latest backup"

install:
	@bash ./install.sh --profile $(PROFILE)

install-no-packages:
	@bash ./install.sh --no-packages --profile $(PROFILE)

themes:
	@bash ./bin/i3-lime list-themes

profiles:
	@bash ./bin/i3-lime list-profiles

theme:
	@bash ./bin/i3-lime theme $(THEME)

login:
	@bash ./bin/i3-lime login $(THEME)

doctor:
	@bash ./bin/i3-lime doctor

check:
	@bash ./bin/i3-lime check

update:
	@bash ./bin/i3-lime update

bootstrap:
	@bash ./scripts/bootstrap.sh --theme $(THEME) --profile $(PROFILE)

previews:
	@bash ./scripts/theme-preview.sh

rollback:
	@bash ./scripts/rollback.sh

new-theme:
	@bash ./bin/i3-lime new-theme $(NAME)

uninstall:
	@bash ./uninstall.sh
