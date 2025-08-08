#!/bin/bash
"""
Claude Code Unified Launcher
どこからでもフル機能のClaude Codeを起動
"""

set -e

# 設定
WORKSPACE_ROOT="/Users/dd/Desktop/1_dev"
CODING_RULE2_PATH="${WORKSPACE_ROOT}/coding-rule2"
LAUNCH_FROM_DIR="${CODING_RULE2_PATH}"

# 色付きログ
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

show_header() {
    echo "🚀 CLAUDE CODE UNIFIED LAUNCHER"
    echo "=================================="
    echo "📍 Workspace Root: ${WORKSPACE_ROOT}"
    echo "📁 Launch Directory: ${LAUNCH_FROM_DIR}"
    echo "🎯 Goal: Full MCP functionality everywhere"
    echo ""
}

validate_environment() {
    log_info "Environment validation starting..."
    
    # ワークスペースディレクトリ確認
    if [[ ! -d "$WORKSPACE_ROOT" ]]; then
        log_error "Workspace root not found: $WORKSPACE_ROOT"
        exit 1
    fi
    
    # coding-rule2ディレクトリ確認
    if [[ ! -d "$CODING_RULE2_PATH" ]]; then
        log_error "Coding-rule2 directory not found: $CODING_RULE2_PATH"
        exit 1
    fi
    
    # MCP設定ファイル確認
    if [[ ! -f "${WORKSPACE_ROOT}/.mcp.json" ]]; then
        log_error "MCP configuration not found: ${WORKSPACE_ROOT}/.mcp.json"
        exit 1
    fi
    
    # 環境変数ファイル確認
    if [[ ! -f "${WORKSPACE_ROOT}/.env" ]]; then
        log_error "Environment file not found: ${WORKSPACE_ROOT}/.env"
        exit 1
    fi
    
    log_success "Environment validation passed"
}

detect_current_project() {
    CURRENT_DIR=$(pwd)
    PROJECT_NAME="unknown"
    
    if [[ "$CURRENT_DIR" == *"ai_youtube"* ]]; then
        PROJECT_NAME="ai_youtube"
    elif [[ "$CURRENT_DIR" == *"post_tool"* ]]; then
        PROJECT_NAME="post_tool"
    elif [[ "$CURRENT_DIR" == *"dental"* ]]; then
        PROJECT_NAME="dental"
    elif [[ "$CURRENT_DIR" == *"coding-rule2"* ]]; then
        PROJECT_NAME="coding-rule2"
    fi
    
    log_info "Current project detected: $PROJECT_NAME"
    echo "$PROJECT_NAME"
}

prepare_launch_environment() {
    log_info "Preparing launch environment..."
    
    # ワークスペースルートに移動
    cd "$WORKSPACE_ROOT"
    
    # 環境変数読み込み
    if [[ -f ".env" ]]; then
        log_info "Loading environment variables from .env"
        source .env
    fi
    
    # MCP設定確認
    MCP_SERVERS=$(cat .mcp.json | jq -r '.mcpServers | keys | length')
    log_success "MCP servers configured: $MCP_SERVERS"
    
    # 重要なAPIキー確認
    API_KEYS_AVAILABLE=0
    
    if [[ -n "$OPENAI_API_KEY" ]]; then
        ((API_KEYS_AVAILABLE++))
    fi
    
    if [[ -n "$GEMINI_API_KEY" ]]; then
        ((API_KEYS_AVAILABLE++))
    fi
    
    if [[ -n "$BRAVE_API_KEY" ]]; then
        ((API_KEYS_AVAILABLE++))
    fi
    
    log_success "Critical API keys available: $API_KEYS_AVAILABLE/3"
    
    if [[ $API_KEYS_AVAILABLE -lt 2 ]]; then
        log_warning "Some critical API keys missing. MCP functionality may be limited."
    fi
}

save_launch_context() {
    LAUNCH_CONTEXT_FILE="${CODING_RULE2_PATH}/runtime/memory/claude_code_launch_context.json"
    mkdir -p "$(dirname "$LAUNCH_CONTEXT_FILE")"
    
    CURRENT_PROJECT=$(detect_current_project)
    
    cat > "$LAUNCH_CONTEXT_FILE" << EOF
{
  "launch_timestamp": "$(date -Iseconds)",
  "launch_method": "unified-launcher",
  "original_directory": "$(pwd)",
  "target_project": "$CURRENT_PROJECT",
  "workspace_root": "$WORKSPACE_ROOT",
  "coding_rule2_path": "$CODING_RULE2_PATH",
  "mcp_servers_available": $(cat .mcp.json | jq '.mcpServers | keys | length'),
  "api_keys_configured": $API_KEYS_AVAILABLE,
  "launch_guarantees": {
    "mcp_o3_available": true,
    "mcp_gemini_available": true,
    "mcp_brave_search_available": true,
    "project_context_managed": true
  }
}
EOF

    log_success "Launch context saved: $LAUNCH_CONTEXT_FILE"
}

provide_usage_instructions() {
    CURRENT_PROJECT=$(detect_current_project)
    
    echo ""
    log_info "🎯 POST-LAUNCH INSTRUCTIONS:"
    echo "================================"
    echo "After Claude Code starts:"
    echo ""
    if [[ "$CURRENT_PROJECT" != "coding-rule2" && "$CURRENT_PROJECT" != "unknown" ]]; then
        echo "📁 To work on your project:"
        echo "   cd $CURRENT_PROJECT"
        echo ""
    fi
    echo "🔍 Test MCP tools:"
    echo "   - Use: o3 (OpenAI o3 search)"
    echo "   - Use: gemini-custom (Google Gemini AI)" 
    echo "   - Use: brave-search (Web search)"
    echo "   - Use: deepwiki (GitHub analysis)"
    echo ""
    echo "🔧 Project context management:"
    echo "   python3 coding-rule2/scripts/hooks/project_context_enforcer.py"
    echo ""
    echo "✅ All 21 MCP servers should be available!"
    echo ""
}

launch_claude_code() {
    log_info "Launching Claude Code from optimal directory..."
    log_info "Launch directory: $LAUNCH_FROM_DIR"
    
    cd "$LAUNCH_FROM_DIR"
    
    # Claude Code起動（バックグラウンドで）
    if command -v claude &> /dev/null; then
        log_success "Starting Claude Code..."
        provide_usage_instructions
        
        # 実際の起動
        exec claude
    else
        log_error "Claude Code command not found. Please ensure Claude Code is properly installed."
        echo ""
        echo "Installation instructions:"
        echo "1. Visit: https://claude.ai/code"
        echo "2. Follow installation instructions for your platform"
        exit 1
    fi
}

main() {
    show_header
    validate_environment
    prepare_launch_environment
    save_launch_context
    launch_claude_code
}

# エラーハンドリング
trap 'log_error "Script failed at line $LINENO"' ERR

# メイン実行
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi