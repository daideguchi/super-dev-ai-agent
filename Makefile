# Super Dev AI Agent - Global Commands
# The Ultimate Development Environment Unification System

# === Core Variables ===
PROJECT_ROOT := $(shell pwd)
CONFIG_DIR := $(PROJECT_ROOT)/config
SCRIPTS_DIR := $(PROJECT_ROOT)/scripts

.PHONY: help setup dev-launch test-mcp health-check new-project clean install-deps config-setup config-test config-backup config-restore

# Default help
help: ## 🆘 Super Dev AI Agent Commands
	@echo "🤖 Super Dev AI Agent - Command Reference"
	@echo "========================================"
	@echo ""
	@echo "🚀 Quick Start:"
	@echo "  setup            - 🔧 Initial setup and configuration"
	@echo "  dev-launch       - 🚀 Launch development environment"
	@echo "  test-mcp         - 🧪 Test all MCP server connections"
	@echo "  health-check     - 📊 Complete system health check"
	@echo ""
	@echo "📁 Project Management:"
	@echo "  new-project      - 📂 Create new project (usage: make new-project PROJECT_NAME=myapp)"
	@echo "  list-projects    - 📋 List all projects"
	@echo ""
	@echo "🔧 Configuration:"
	@echo "  config-setup     - ⚙️  Interactive configuration setup"
	@echo "  config-test      - 🧪 Test configuration validity"
	@echo "  config-backup    - 💾 Backup current configuration"
	@echo "  config-restore   - 🔄 Restore configuration from backup"
	@echo ""
	@echo "🛠️ Maintenance:"
	@echo "  install-deps     - 📦 Install system dependencies"
	@echo "  clean           - 🧹 Clean temporary files"
	@echo "  update          - ⬆️ Update Super Dev AI Agent"
	@echo ""
	@echo "💡 Pro Tips:"
	@echo "  • Run 'make setup' for first-time initialization"
	@echo "  • Use 'make dev-launch' from any project directory"
	@echo "  • Always run 'make test-mcp' after configuration changes"

# === SETUP & INITIALIZATION ===

setup: ## 🔧 Initial setup and configuration
	@echo "🤖 Super Dev AI Agent - Initial Setup"
	@echo "====================================="
	@echo "Setting up your AI-powered development environment..."
	@$(MAKE) install-deps
	@$(MAKE) config-setup
	@$(MAKE) test-mcp
	@echo ""
	@echo "✅ Setup completed! Run 'make dev-launch' to start coding."

install-deps: ## 📦 Install system dependencies
	@echo "📦 Installing dependencies..."
	@if command -v npm >/dev/null 2>&1; then \
		echo "  ✅ Node.js/npm found"; \
	else \
		echo "  ❌ Node.js/npm required. Please install from https://nodejs.org/"; \
		exit 1; \
	fi
	@if command -v python3 >/dev/null 2>&1; then \
		echo "  ✅ Python3 found"; \
	else \
		echo "  ❌ Python3 required. Please install Python 3.8+"; \
		exit 1; \
	fi
	@if command -v claude >/dev/null 2>&1; then \
		echo "  ✅ Claude Code found"; \
	else \
		echo "  ⚠️ Claude Code not found. Install from https://claude.ai/code"; \
	fi
	@echo "✅ Dependencies check completed"

config-setup: ## ⚙️ Interactive configuration setup
	@echo "⚙️ Configuration Setup"
	@echo "====================="
	@if [ ! -f ".env" ]; then \
		echo "Creating .env from template..."; \
		cp config/environment.template .env; \
		echo "✅ .env file created from template"; \
		echo ""; \
		echo "📝 Next steps:"; \
		echo "   1. Edit .env file with your API keys"; \
		echo "   2. Get API keys from:"; \
		echo "      • OpenAI: https://platform.openai.com/api-keys"; \
		echo "      • Google AI: https://aistudio.google.com/app/apikey"; \
		echo "      • Brave Search: https://api.search.brave.com/app/keys"; \
		echo "   3. Run 'make test-mcp' to verify configuration"; \
	else \
		echo "✅ .env file already exists"; \
	fi
	@if [ ! -f ".mcp.json" ]; then \
		echo "Creating .mcp.json from template..."; \
		cp config/mcp-unified.json.template .mcp.json; \
		echo "✅ .mcp.json file created from template"; \
	else \
		echo "✅ .mcp.json file already exists"; \
	fi

# === CORE DEVELOPMENT COMMANDS ===

dev-launch: ## 🚀 Launch development environment with full AI capabilities
	@echo "🚀 Launching Super Dev AI Agent Environment"
	@echo "==========================================="
	@echo "📍 Current directory: $(shell pwd)"
	@echo "🎯 Launching with full MCP functionality..."
	@echo ""
	@if [ -f "scripts/launcher/claude-code-unified-launcher.sh" ]; then \
		bash scripts/launcher/claude-code-unified-launcher.sh; \
	else \
		echo "⚠️ Launcher script not found. Running basic launch..."; \
		if command -v claude >/dev/null 2>&1; then \
			echo "Starting Claude Code..."; \
			claude; \
		else \
			echo "❌ Claude Code not installed. Please install from https://claude.ai/code"; \
		fi \
	fi

test-mcp: ## 🧪 Test all MCP server connections
	@echo "🧪 Testing MCP Server Functionality"
	@echo "==================================="
	@if [ -f "scripts/testing/mcp_functionality_tester.py" ]; then \
		python3 scripts/testing/mcp_functionality_tester.py; \
	else \
		echo "❌ MCP tester not found"; \
	fi

health-check: ## 📊 Complete system health check
	@echo "📊 Super Dev AI Agent Health Check"
	@echo "=================================="
	@echo "🔍 Environment Check:"
	@if [ -f ".env" ]; then \
		echo "  ✅ .env file found"; \
	else \
		echo "  ❌ .env file missing - run 'make config-setup'"; \
	fi
	@if [ -f ".mcp.json" ]; then \
		echo "  ✅ .mcp.json file found"; \
	else \
		echo "  ❌ .mcp.json file missing - run 'make config-setup'"; \
	fi
	@echo ""
	@echo "🎯 MCP Servers:"
	@$(MAKE) test-mcp

# === PROJECT MANAGEMENT ===

new-project: ## 📂 Create new project (usage: make new-project PROJECT_NAME=myapp)
	@if [ -z "$(PROJECT_NAME)" ]; then \
		echo "❌ PROJECT_NAME required. Usage: make new-project PROJECT_NAME=myapp"; \
		exit 1; \
	fi
	@echo "📂 Creating new project: $(PROJECT_NAME)"
	@mkdir -p projects/$(PROJECT_NAME)
	@cd projects/$(PROJECT_NAME) && \
		echo "# $(PROJECT_NAME)" > README.md && \
		echo "" >> README.md && \
		echo "Created with Super Dev AI Agent 🤖" >> README.md && \
		ln -sf ../../.env .env && \
		ln -sf ../../.mcp.json .mcp.json
	@echo "✅ Project '$(PROJECT_NAME)' created at projects/$(PROJECT_NAME)"
	@echo ""
	@echo "🎯 Next steps:"
	@echo "   cd projects/$(PROJECT_NAME)"
	@echo "   make dev-launch"

list-projects: ## 📋 List all projects
	@echo "📋 Super Dev AI Agent Projects"
	@echo "=============================="
	@if [ -d "projects" ] && [ "$$(ls -A projects 2>/dev/null)" ]; then \
		for project in projects/*/; do \
			if [ -d "$$project" ]; then \
				project_name=$$(basename "$$project"); \
				echo "📁 $$project_name"; \
				if [ -f "$$project/README.md" ]; then \
					echo "   $$(head -1 $$project/README.md 2>/dev/null | sed 's/^# //')"; \
				fi \
			fi \
		done \
	else \
		echo "No projects found. Create one with 'make new-project PROJECT_NAME=myapp'"; \
	fi

# === CONFIGURATION MANAGEMENT ===

config-test: ## 🧪 Test configuration validity
	@echo "🧪 Configuration Test"
	@echo "===================="
	@python3 scripts/safety/safe_config_manager.py test

config-backup: ## 💾 Backup current configuration
	@echo "💾 Creating Configuration Backup"
	@echo "==============================="
	@mkdir -p backups
	@timestamp=$$(date +%Y%m%d_%H%M%S); \
	cp .env backups/.env.backup.$$timestamp 2>/dev/null || true; \
	cp .mcp.json backups/.mcp.json.backup.$$timestamp 2>/dev/null || true; \
	echo "✅ Backup created: backups/*backup.$$timestamp"

config-restore: ## 🔄 Restore configuration from backup
	@echo "🔄 Configuration Restore"
	@echo "======================"
	@if [ -d "backups" ]; then \
		echo "Available backups:"; \
		ls -la backups/*.backup.* 2>/dev/null || echo "No backups found"; \
		echo ""; \
		echo "To restore, specify backup timestamp:"; \
		echo "   make config-restore BACKUP=20231208_143022"; \
	else \
		echo "No backup directory found"; \
	fi
	@if [ -n "$(BACKUP)" ]; then \
		if [ -f "backups/.env.backup.$(BACKUP)" ]; then \
			cp backups/.env.backup.$(BACKUP) .env; \
			echo "✅ Restored .env from backup $(BACKUP)"; \
		fi; \
		if [ -f "backups/.mcp.json.backup.$(BACKUP)" ]; then \
			cp backups/.mcp.json.backup.$(BACKUP) .mcp.json; \
			echo "✅ Restored .mcp.json from backup $(BACKUP)"; \
		fi \
	fi

# === MAINTENANCE ===

clean: ## 🧹 Clean temporary files
	@echo "🧹 Cleaning temporary files..."
	@rm -rf __pycache__
	@rm -rf .pytest_cache
	@rm -rf *.pyc
	@rm -rf .DS_Store
	@echo "✅ Cleanup completed"

update: ## ⬆️ Update Super Dev AI Agent
	@echo "⬆️ Super Dev AI Agent Update"
	@echo "============================"
	@echo "Checking for updates..."
	@if [ -d ".git" ]; then \
		git pull origin main; \
		echo "✅ Update completed"; \
	else \
		echo "⚠️ Not a git repository. Please download the latest version manually."; \
	fi

# === DEVELOPMENT UTILITIES ===

debug: ## 🐛 Debug mode - show all variables
	@echo "🐛 Debug Information"
	@echo "=================="
	@echo "PROJECT_ROOT: $(PROJECT_ROOT)"
	@echo "CONFIG_DIR: $(CONFIG_DIR)"
	@echo "SCRIPTS_DIR: $(SCRIPTS_DIR)"
	@echo "PWD: $(shell pwd)"
	@echo ""
	@echo "Environment files:"
	@ls -la .env .mcp.json 2>/dev/null || echo "Configuration files not found"

# === ALIASES FOR CONVENIENCE ===

launch: dev-launch  ## Alias for dev-launch
test: test-mcp     ## Alias for test-mcp
status: health-check  ## Alias for health-check