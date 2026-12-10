LABEL := com.janosmiko.ghostty-layout-cursor
BIN   := $(HOME)/.local/bin/ghostty-layout-cursor
PLIST := $(HOME)/Library/LaunchAgents/$(LABEL).plist
LOG   := $(HOME)/Library/Logs/ghostty-layout-cursor.log
FLAGS := $(HOME)/.config/ghostty/shaders/ghostty-layout-cursor

.DEFAULT_GOAL := help
.PHONY: help build install uninstall

help: ## Show this help
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

build: ## Build the binary
	swiftc -O -framework Carbon -framework Cocoa main.swift -o ghostty-layout-cursor

install: build ## Install the binary and start the LaunchAgent
	install -m 755 ghostty-layout-cursor $(BIN)
	mkdir -p $(FLAGS)
	install -m 644 flags/*.glsl $(FLAGS)/
	sed -e 's|__LABEL__|$(LABEL)|' -e 's|__BIN__|$(BIN)|' -e 's|__LOG__|$(LOG)|' launchagent.plist > $(PLIST)
	launchctl bootout gui/$$(id -u)/$(LABEL) 2>/dev/null || true
	launchctl bootstrap gui/$$(id -u) $(PLIST)

uninstall: ## Stop the LaunchAgent and delete the installed files
	launchctl bootout gui/$$(id -u)/$(LABEL) 2>/dev/null || true
	rm -f $(BIN) $(PLIST) $(HOME)/.config/ghostty/layout-cursor
	rm -rf $(FLAGS)
