#!/usr/bin/env python3
"""
Claude Code Startup Guide System
全プロジェクトでのClaude Code統一起動ガイド
"""

import os
import sys
from pathlib import Path
import json

class ClaudeCodeStartupGuide:
    def __init__(self):
        self.project_root = Path("/Users/dd/Desktop/1_dev/coding-rule2")
        self.current_dir = Path.cwd()
        
    def detect_project_context(self):
        """現在のプロジェクト文脈を検出"""
        cwd_str = str(self.current_dir)
        
        if "ai_youtube" in cwd_str:
            return {
                "project": "ai_youtube",
                "description": "AI YouTube - 動画生成システム",
                "recommended_startup": "coding-rule2ディレクトリからClaude Code起動推奨"
            }
        elif "dental" in cwd_str:
            return {
                "project": "dental",
                "description": "Dental System",
                "recommended_startup": "coding-rule2ディレクトリからClaude Code起動推奨"
            }
        elif "post_tool" in cwd_str:
            return {
                "project": "post_tool",
                "description": "投稿ツール - ブログ・SNS統合システム",
                "recommended_startup": "coding-rule2ディレクトリからClaude Code起動推奨"
            }
        else:
            return {
                "project": "unknown",
                "description": "Unknown Project",
                "recommended_startup": "coding-rule2ディレクトリからClaude Code起動推奨"
            }
    
    def show_startup_guide(self):
        """Claude Code起動ガイド表示"""
        context = self.detect_project_context()
        
        print("🚨 CLAUDE CODE STARTUP GUIDE")
        print("=" * 50)
        print(f"📁 Current Project: {context['project']}")
        print(f"📝 Description: {context['description']}")
        print()
        print("🎯 RECOMMENDED STARTUP PROCESS:")
        print("1. Terminal: cd /Users/dd/Desktop/1_dev/coding-rule2")
        print("2. Start Claude Code from coding-rule2 directory")
        print("3. Navigate to project using 'cd' command")
        print("4. All MCP tools (o3, gemini, brave-search) will work")
        print()
        print("🔧 WHY THIS WORKS:")
        print("- MCP configuration (.mcp.json) loaded from coding-rule2")
        print("- Environment variables (.env) loaded properly")
        print("- All 21 MCP servers available")
        print("- Project context automatically detected")
        print()
        print("⚠️  AVOID:")
        print("- Starting Claude Code from individual project directories")
        print("- May result in missing MCP tools (o3, gemini, brave)")
        print()
        print(f"📍 Current Directory: {self.current_dir}")
        print(f"📋 Recommended: cd /Users/dd/Desktop/1_dev/coding-rule2")
        print("=" * 50)
    
    def create_project_guide_files(self):
        """各プロジェクトディレクトリにガイドファイル作成"""
        project_dirs = [
            "/Users/dd/Desktop/1_dev/ai_youtube",
            "/Users/dd/Desktop/1_dev/post_tool", 
            "/Users/dd/Desktop/1_dev/dental"  # 追加可能
        ]
        
        guide_content = """# Claude Code 起動ガイド

## 🚨 重要：統一起動方法

### 推奨手順：
1. `cd /Users/dd/Desktop/1_dev/coding-rule2`
2. Claude Code を起動
3. `cd projects/YOUR_PROJECT` で作業開始

### なぜこの方法？
- ✅ o3, gemini, brave-search が使用可能
- ✅ 全21個のMCPサーバーアクセス
- ✅ 環境変数完全読み込み
- ✅ プロジェクト文脈自動検出

### ❌ 避けるべき：
- このディレクトリから直接Claude Code起動
- MCP不具合の原因となります

**起動ガイド実行**: `python3 /Users/dd/Desktop/1_dev/coding-rule2/scripts/tools/claude_code_startup_guide.py`
"""
        
        for project_dir in project_dirs:
            if Path(project_dir).exists():
                guide_file = Path(project_dir) / "CLAUDE_CODE_STARTUP_GUIDE.md"
                with open(guide_file, 'w') as f:
                    f.write(guide_content)
                print(f"✅ Created guide: {guide_file}")

def main():
    """起動ガイドメイン実行"""
    guide = ClaudeCodeStartupGuide()
    
    if "--create-guides" in sys.argv:
        guide.create_project_guide_files()
    else:
        guide.show_startup_guide()

if __name__ == "__main__":
    main()