#!/bin/bash
# Super Dev AI Agent - Setup Script
# Automated setup for the ultimate AI development environment

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

log_header() {
    echo -e "${PURPLE}$1${NC}"
}

show_banner() {
    log_header "
    ░██████╗██╗░░░██╗██████╗░███████╗██████╗░  ██████╗░███████╗██╗░░░██╗
    ██╔════╝██║░░░██║██╔══██╗██╔════╝██╔══██╗  ██╔══██╗██╔════╝██║░░░██║
    ╚█████╗░██║░░░██║██████╔╝█████╗░░██████╔╝  ██║░░██║█████╗░░╚██╗░██╔╝
    ░╚═══██╗██║░░░██║██╔═══╝░██╔══╝░░██╔══██╗  ██║░░██║██╔══╝░░░╚████╔╝░
    ██████╔╝╚██████╔╝██║░░░░░███████╗██║░░██║  ██████╔╝███████╗░░╚██╔╝░░
    ╚═════╝░░╚═════╝░╚═╝░░░░░╚══════╝╚═╝░░╚═╝  ╚═════╝░╚══════╝░░░╚═╝░░░

                        🤖 AI AGENT SETUP 🤖
    "
    echo -e "${CYAN}The Ultimate Development Environment Unification System${NC}"
    echo -e "${CYAN}for AI-Powered Developers${NC}"
    echo ""
}

check_dependencies() {
    log_header "🔍 Checking Dependencies"
    echo "================================"
    
    # Check Python
    if command -v python3 >/dev/null 2>&1; then
        python_version=$(python3 --version)
        log_success "Python found: $python_version"
    else
        log_error "Python 3 is required but not installed"
        echo "Please install Python 3.8+ from https://python.org"
        exit 1
    fi
    
    # Check Node.js
    if command -v node >/dev/null 2>&1; then
        node_version=$(node --version)
        log_success "Node.js found: $node_version"
    else
        log_warning "Node.js not found (recommended for MCP servers)"
        echo "Install from https://nodejs.org for full functionality"
    fi
    
    # Check npm
    if command -v npm >/dev/null 2>&1; then
        npm_version=$(npm --version)
        log_success "npm found: v$npm_version"
    else
        log_warning "npm not found (comes with Node.js)"
    fi
    
    # Check Claude Code
    if command -v claude >/dev/null 2>&1; then
        log_success "Claude Code CLI found"
    else
        log_warning "Claude Code CLI not found"
        echo "Install from https://claude.ai/code for full functionality"
    fi
    
    # Check Git
    if command -v git >/dev/null 2>&1; then
        git_version=$(git --version)
        log_success "Git found: $git_version"
    else
        log_error "Git is required but not installed"
        exit 1
    fi
    
    echo ""
}

setup_configuration() {
    log_header "⚙️ Setting Up Configuration"
    echo "================================"
    
    # Create .env file
    if [ ! -f ".env" ]; then
        log_info "Creating .env file from template..."
        cp config/environment.template .env
        log_success ".env file created"
        
        echo ""
        log_warning "IMPORTANT: You need to add your API keys to .env file"
        echo "Edit .env and add your API keys for:"
        echo "  • OpenAI (for o3 MCP server)"
        echo "  • Google Gemini (for gemini-custom MCP server)"
        echo "  • Brave Search (for brave-search MCP server)"
        echo ""
        echo "Get API keys from:"
        echo "  • OpenAI: https://platform.openai.com/api-keys"
        echo "  • Google AI: https://aistudio.google.com/app/apikey"
        echo "  • Brave Search: https://api.search.brave.com/app/keys"
        echo ""
    else
        log_success ".env file already exists"
    fi
    
    # Create .mcp.json file
    if [ ! -f ".mcp.json" ]; then
        log_info "Creating .mcp.json file from template..."
        cp config/mcp-unified.json.template .mcp.json
        log_success ".mcp.json file created"
    else
        log_success ".mcp.json file already exists"
    fi
    
    echo ""
}

install_mcp_dependencies() {
    log_header "📦 Installing MCP Dependencies"
    echo "================================"
    
    if command -v npm >/dev/null 2>&1; then
        log_info "Installing MCP server packages..."
        
        # Install common MCP servers
        npm install -g @modelcontextprotocol/server-brave-search 2>/dev/null || log_warning "Failed to install brave-search MCP"
        npm install -g @upstash/context7-mcp 2>/dev/null || log_warning "Failed to install context7 MCP"
        npm install -g @modelcontextprotocol/server-filesystem 2>/dev/null || log_warning "Failed to install filesystem MCP"
        npm install -g @modelcontextprotocol/server-github 2>/dev/null || log_warning "Failed to install github MCP"
        npm install -g @modelcontextprotocol/server-memory 2>/dev/null || log_warning "Failed to install memory MCP"
        npm install -g o3-search-mcp 2>/dev/null || log_warning "Failed to install o3 MCP"
        
        log_success "MCP server installation completed"
    else
        log_warning "npm not available, skipping MCP server installation"
        echo "Install Node.js and npm, then run: make install-deps"
    fi
    
    echo ""
}

setup_directory_structure() {
    log_header "📁 Setting Up Directory Structure"
    echo "================================"
    
    # Create necessary directories
    mkdir -p backups
    mkdir -p projects
    mkdir -p logs
    
    log_success "Directory structure created"
    echo ""
}

create_first_project() {
    log_header "🚀 Creating Your First Project"
    echo "================================"
    
    echo "Would you like to create a sample project? (y/N): "
    read -r create_sample
    
    if [[ $create_sample =~ ^[Yy]$ ]]; then
        project_name="my-first-ai-project"
        log_info "Creating sample project: $project_name"
        
        mkdir -p projects/$project_name
        cd projects/$project_name
        
        cat > README.md << EOF
# My First AI Project

Welcome to your AI-powered development project!

## Quick Start

\`\`\`bash
# Launch with full AI capabilities
make dev-launch

# Test MCP functionality  
make test-mcp

# Check system health
make health-check
\`\`\`

## Available AI Tools

- **o3**: OpenAI o3 reasoning and search
- **gemini-custom**: Google Gemini AI integration
- **brave-search**: Real-time web search
- **deepwiki**: GitHub repository analysis
- And 17+ more specialized MCP servers!

## Next Steps

1. Edit your code with AI assistance
2. Use Claude Code's MCP tools for enhanced development
3. Enjoy the productivity boost!

---
*Created with Super Dev AI Agent 🤖*
EOF
        
        # Create symbolic links for configuration
        ln -sf ../../.env .env
        ln -sf ../../.mcp.json .mcp.json
        
        cd ../..
        log_success "Sample project created at projects/$project_name"
    fi
    
    echo ""
}

show_next_steps() {
    log_header "🎯 Setup Complete! Next Steps"
    echo "================================"
    echo ""
    echo "1. 🔑 Add your API keys to .env file:"
    echo "   nano .env"
    echo ""
    echo "2. 🧪 Test your configuration:"
    echo "   make test-mcp"
    echo ""
    echo "3. 🚀 Launch your development environment:"
    echo "   make dev-launch"
    echo ""
    echo "4. 📂 Create a new project:"
    echo "   make new-project PROJECT_NAME=my-awesome-app"
    echo ""
    echo "5. 📖 Get help anytime:"
    echo "   make help"
    echo ""
    log_success "Super Dev AI Agent is ready to supercharge your development!"
    echo ""
    echo -e "${PURPLE}🎉 Happy coding with AI! 🎉${NC}"
}

run_setup() {
    show_banner
    check_dependencies
    setup_configuration
    install_mcp_dependencies
    setup_directory_structure
    create_first_project
    show_next_steps
}

# Main execution
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    run_setup
fi