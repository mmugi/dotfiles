MAKEFILE      := $(firstword $(MAKEFILE_LIST))
DOTFILES_ROOT := $(realpath $(dir $(MAKEFILE)))
SCRIPT_DIR    := $(DOTFILES_ROOT)/scripts
LIB_DIR       := $(DOTFILES_ROOT)/lib
TEST_DIR      := $(DOTFILES_ROOT)/test
CONFIG_DIR    := $(DOTFILES_ROOT)/configs
SHELL         := /usr/bin/env bash
.DEFAULT_GOAL := help

# sh 版の配置スクリプトを検証するシェル。存在しないものは飛ばす。
SH_TEST_SHELLS ?= /bin/sh /bin/dash /opt/homebrew/bin/bash

.SUFFIXES:

## Makefile
.PHONY: help
help: ## Show this help message.
	@$(SCRIPT_DIR)/make/help.sh "$(MAKEFILE)"

## Git
.PHONY: git-enable git-sign
git-enable: ## Enable the dotfiles git config from the global git config.
	@$(SCRIPT_DIR)/git/git-enable.sh
git-sign: ## Configure git commit signing settings.
	@$(SCRIPT_DIR)/git/git-sign.sh

## Shell
.PHONY: shell-enable
shell-enable: ## Enable the dotfiles shell config from ~/.<shell>rc (TARGET_SHELL=bash|zsh required).
	@$(SCRIPT_DIR)/shell/shell-enable.sh $(TARGET_SHELL)

## Homebrew
.PHONY: brew-diff brew-dump
brew-diff: ## Show differences between installed brew package and those in the dotfiles Brewfile.
	@$(SCRIPT_DIR)/brew/brew-diff.sh
brew-dump: ## Write all installed packages into a Brewfile in dotfiles.
	@$(SCRIPT_DIR)/brew/brew-dump.sh

## Development
.PHONY: test test-sh lint
test: ## Run the bash library and config tests.
	@for t in $(TEST_DIR)/lib/bash/*.sh $(TEST_DIR)/configs/*/*.sh; do \
		echo "--- $${t#$(DOTFILES_ROOT)/} ---"; \
		bash "$$t" || exit 1; \
	done
test-sh: ## Run the sh deployment tests on every available shell.
	@for s in $(SH_TEST_SHELLS); do \
		[ -x "$$s" ] || continue; \
		echo "--- $$s ---"; \
		TEST_SH="$$s" "$$s" $(TEST_DIR)/deploy.sh || exit 1; \
	done
lint: ## Run shellcheck over the shell scripts and stylua over the Neovim config.
	@shellcheck -s bash $(LIB_DIR)/bash/*.sh $(LIB_DIR)/bash/themes/*.sh \
		$(TEST_DIR)/lib/bash/*.sh $(TEST_DIR)/configs/*/*.sh $(SCRIPT_DIR)/*/*.sh \
		$(CONFIG_DIR)/claude/.claude/*.sh \
		$(CONFIG_DIR)/claude/.claude/hooks/*.sh
	@shellcheck -s sh $(DOTFILES_ROOT)/install.sh $(DOTFILES_ROOT)/uninstall.sh \
		$(LIB_DIR)/sh/*.sh $(TEST_DIR)/helper.sh $(TEST_DIR)/deploy.sh
	@stylua --check $(CONFIG_DIR)/nvim/.config/nvim
