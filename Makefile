SHELL := /usr/bin/env bash
THEME ?= lime
PROFILE ?= laptop

.PHONY: help install install-no-packages themes theme check uninstall login doctor update

help:
	@echo "i3 Lime Setup"
	@echo ""
	@echo "Targets:"
	@echo "  make install             Install packages + deploy config (interactive theme choice)"
	@echo "  make install-no-packages Deploy config only (no apt)"
	@echo "  make themes              List available themes"
	@echo "  make theme THEME=nord    Apply a theme (after install)"
	@echo "  make login THEME=nord    Install login screen theme (LightDM; needs sudo)"
	@echo "  make doctor              Check system/install health"
	@echo "  make check               Validate scripts/configs"
	@echo "  make update              Pull latest repo changes"
	@echo "  make uninstall           Restore latest backup"

install:
	@bash ./install.sh --profile $(PROFILE)

install-no-packages:
	@bash ./install.sh --no-packages --profile $(PROFILE)

themes:
	@bash ./bin/i3-lime list-themes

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

uninstall:
	@bash ./uninstall.sh
