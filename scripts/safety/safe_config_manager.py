#!/usr/bin/env python3
"""
Safe Configuration Manager
設定ファイルの安全な管理・変更支援ツール
失敗から学んだ安全プロトコル実装
"""

import os
import sys
import json
import shutil
import hashlib
import subprocess
from datetime import datetime
from pathlib import Path
from typing import Dict, Any, Optional, List
import difflib

class SafeConfigManager:
    """設定ファイル安全管理システム"""
    
    # 保護レベル定義
    PROTECTION_LEVELS = {
        ".mcp.json": "CRITICAL",
        ".env": "CRITICAL", 
        "settings.json": "CRITICAL",
        "workspace.json": "HIGH",
        "package.json": "HIGH",
        "Makefile": "MEDIUM"
    }
    
    def __init__(self):
        self.workspace_root = Path("/Users/dd/Desktop/1_dev")
        self.backup_dir = self.workspace_root / "coding-rule2" / "runtime" / "config_backups"
        self.backup_dir.mkdir(parents=True, exist_ok=True)
        self.change_log = []
        
    def get_file_hash(self, filepath: Path) -> str:
        """ファイルのSHA256ハッシュを計算"""
        if not filepath.exists():
            return ""
        with open(filepath, 'rb') as f:
            return hashlib.sha256(f.read()).hexdigest()
    
    def create_backup(self, filepath: Path) -> Path:
        """設定ファイルのバックアップ作成"""
        if not filepath.exists():
            raise FileNotFoundError(f"File not found: {filepath}")
            
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        backup_name = f"{filepath.name}.backup.{timestamp}"
        backup_path = self.backup_dir / backup_name
        
        shutil.copy2(filepath, backup_path)
        
        # バックアップメタデータ保存
        metadata = {
            "original_path": str(filepath),
            "backup_path": str(backup_path),
            "timestamp": timestamp,
            "hash": self.get_file_hash(filepath),
            "size": filepath.stat().st_size
        }
        
        metadata_path = backup_path.with_suffix('.json')
        with open(metadata_path, 'w') as f:
            json.dump(metadata, f, indent=2)
            
        return backup_path
    
    def analyze_change_impact(self, filepath: Path, new_content: str) -> Dict[str, Any]:
        """変更の影響を分析"""
        filename = filepath.name
        protection_level = self.PROTECTION_LEVELS.get(filename, "LOW")
        
        impact = {
            "file": str(filepath),
            "protection_level": protection_level,
            "risks": [],
            "affected_systems": [],
            "estimated_impact": "UNKNOWN"
        }
        
        # ファイル別の影響分析
        if filename == ".mcp.json":
            impact["affected_systems"] = ["All MCP servers", "Claude Code functionality", "API integrations"]
            impact["risks"] = [
                "MCP server connection failures",
                "Loss of AI tool access (o3, gemini, brave-search)",
                "Project-specific MCP disruption"
            ]
            impact["estimated_impact"] = "CRITICAL"
            
        elif filename == ".env":
            impact["affected_systems"] = ["API authentication", "Database connections", "Third-party services"]
            impact["risks"] = [
                "API key exposure or loss",
                "Service authentication failures",
                "Data access disruption"
            ]
            impact["estimated_impact"] = "CRITICAL"
            
        elif filename == "settings.json":
            impact["affected_systems"] = ["Claude Code behavior", "Hooks", "Extensions"]
            impact["risks"] = [
                "Claude Code malfunction",
                "Hook execution failures",
                "Development workflow disruption"
            ]
            impact["estimated_impact"] = "HIGH"
            
        return impact
    
    def show_diff(self, filepath: Path, new_content: str) -> str:
        """変更差分を表示"""
        if not filepath.exists():
            return "File does not exist - will be created"
            
        with open(filepath, 'r') as f:
            old_content = f.read()
            
        old_lines = old_content.splitlines(keepends=True)
        new_lines = new_content.splitlines(keepends=True)
        
        diff = difflib.unified_diff(
            old_lines, new_lines,
            fromfile=f"{filepath.name} (current)",
            tofile=f"{filepath.name} (proposed)",
            lineterm=''
        )
        
        return ''.join(diff)
    
    def request_approval(self, filepath: Path, new_content: str, reason: str = "") -> bool:
        """ユーザーに変更承認を求める"""
        filename = filepath.name
        protection_level = self.PROTECTION_LEVELS.get(filename, "LOW")
        
        print("\n" + "="*60)
        print("🔒 CONFIGURATION CHANGE REQUEST")
        print("="*60)
        print(f"📄 File: {filepath}")
        print(f"🛡️  Protection Level: {protection_level}")
        
        if protection_level == "CRITICAL":
            print("⚠️  WARNING: This is a CRITICAL configuration file!")
            print("   Changes may affect system functionality!")
        
        if reason:
            print(f"📝 Reason: {reason}")
        
        # 影響分析表示
        impact = self.analyze_change_impact(filepath, new_content)
        if impact["risks"]:
            print("\n🚨 Potential Risks:")
            for risk in impact["risks"]:
                print(f"   - {risk}")
        
        if impact["affected_systems"]:
            print("\n🔧 Affected Systems:")
            for system in impact["affected_systems"]:
                print(f"   - {system}")
        
        # 差分表示
        print("\n📊 Proposed Changes:")
        print("-"*40)
        diff = self.show_diff(filepath, new_content)
        if diff:
            print(diff[:1000])  # 最初の1000文字のみ表示
            if len(diff) > 1000:
                print(f"\n... ({len(diff) - 1000} more characters)")
        else:
            print("No differences detected")
        
        print("-"*40)
        
        # 承認リクエスト
        print("\n❓ Do you approve this change?")
        print("   [y] Yes, proceed with change")
        print("   [n] No, cancel change")
        print("   [b] Create backup only")
        print("   [d] Show full diff")
        
        while True:
            choice = input("\nYour choice [y/n/b/d]: ").lower().strip()
            
            if choice == 'y':
                return True
            elif choice == 'n':
                print("❌ Change cancelled")
                return False
            elif choice == 'b':
                backup_path = self.create_backup(filepath)
                print(f"✅ Backup created: {backup_path}")
                return False
            elif choice == 'd':
                print("\nFull diff:")
                print(diff)
            else:
                print("Invalid choice. Please enter y, n, b, or d.")
    
    def safe_update_config(self, filepath: Path, new_content: str, reason: str = "") -> bool:
        """設定ファイルを安全に更新"""
        filepath = Path(filepath).resolve()
        
        # 保護レベルチェック
        filename = filepath.name
        protection_level = self.PROTECTION_LEVELS.get(filename, "LOW")
        
        # CRITICALファイルは必ず承認が必要
        if protection_level == "CRITICAL":
            if not self.request_approval(filepath, new_content, reason):
                return False
        
        # バックアップ作成
        if filepath.exists():
            backup_path = self.create_backup(filepath)
            print(f"✅ Backup created: {backup_path}")
        
        # ファイル更新
        try:
            with open(filepath, 'w') as f:
                f.write(new_content)
            
            # 変更ログ記録
            self.change_log.append({
                "timestamp": datetime.now().isoformat(),
                "file": str(filepath),
                "reason": reason,
                "backup": str(backup_path) if filepath.exists() else None
            })
            
            print(f"✅ Successfully updated: {filepath}")
            
            # 変更後のテスト実行を促す
            if filename == ".mcp.json":
                print("\n💡 Recommended: Run 'make claude-test' to verify MCP functionality")
            elif filename == ".env":
                print("\n💡 Recommended: Verify API keys are working correctly")
            
            return True
            
        except Exception as e:
            print(f"❌ Error updating file: {e}")
            if filepath.exists() and backup_path:
                print("💡 You can restore from backup using:")
                print(f"   cp {backup_path} {filepath}")
            return False
    
    def list_backups(self, filename: Optional[str] = None) -> List[Dict[str, Any]]:
        """バックアップ一覧表示"""
        backups = []
        
        pattern = f"{filename}.backup.*" if filename else "*.backup.*"
        for backup_file in self.backup_dir.glob(pattern):
            if backup_file.suffix != '.json':  # メタデータファイルを除外
                metadata_file = backup_file.with_suffix('.json')
                if metadata_file.exists():
                    with open(metadata_file, 'r') as f:
                        metadata = json.load(f)
                        backups.append(metadata)
        
        return sorted(backups, key=lambda x: x['timestamp'], reverse=True)
    
    def restore_from_backup(self, backup_path: Path, target_path: Optional[Path] = None) -> bool:
        """バックアップから復元"""
        backup_path = Path(backup_path)
        
        if not backup_path.exists():
            print(f"❌ Backup not found: {backup_path}")
            return False
        
        # メタデータ読み込み
        metadata_file = backup_path.with_suffix('.json')
        if metadata_file.exists():
            with open(metadata_file, 'r') as f:
                metadata = json.load(f)
                target_path = target_path or Path(metadata['original_path'])
        
        if not target_path:
            print("❌ Target path not specified and no metadata found")
            return False
        
        # 現在のファイルをバックアップ
        if target_path.exists():
            temp_backup = self.create_backup(target_path)
            print(f"📦 Current file backed up: {temp_backup}")
        
        # 復元実行
        try:
            shutil.copy2(backup_path, target_path)
            print(f"✅ Successfully restored: {target_path}")
            print(f"   from backup: {backup_path}")
            return True
        except Exception as e:
            print(f"❌ Restore failed: {e}")
            return False

def main():
    """CLI インターフェース"""
    manager = SafeConfigManager()
    
    if len(sys.argv) < 2:
        print("Safe Configuration Manager")
        print("Usage:")
        print("  python safe_config_manager.py update <file> <content> [reason]")
        print("  python safe_config_manager.py backup <file>")
        print("  python safe_config_manager.py list [filename]")
        print("  python safe_config_manager.py restore <backup_path> [target_path]")
        print("  python safe_config_manager.py test")
        sys.exit(1)
    
    command = sys.argv[1]
    
    if command == "update" and len(sys.argv) >= 4:
        filepath = Path(sys.argv[2])
        content = sys.argv[3]
        reason = sys.argv[4] if len(sys.argv) > 4 else ""
        manager.safe_update_config(filepath, content, reason)
        
    elif command == "backup" and len(sys.argv) >= 3:
        filepath = Path(sys.argv[2])
        backup_path = manager.create_backup(filepath)
        print(f"✅ Backup created: {backup_path}")
        
    elif command == "list":
        filename = sys.argv[2] if len(sys.argv) > 2 else None
        backups = manager.list_backups(filename)
        
        if backups:
            print(f"\n📦 Found {len(backups)} backup(s):")
            for backup in backups[:10]:  # 最新10件表示
                print(f"  - {backup['timestamp']}: {backup['original_path']}")
                print(f"    Size: {backup['size']} bytes, Path: {backup['backup_path']}")
        else:
            print("No backups found")
            
    elif command == "restore" and len(sys.argv) >= 3:
        backup_path = Path(sys.argv[2])
        target_path = Path(sys.argv[3]) if len(sys.argv) > 3 else None
        manager.restore_from_backup(backup_path, target_path)
        
    elif command == "test":
        print("🧪 Testing Safe Config Manager...")
        
        # テストファイル作成
        test_file = manager.workspace_root / "test_config.json"
        test_content = '{"test": true}'
        
        # 安全更新テスト
        if manager.safe_update_config(test_file, test_content, "Testing safe update"):
            print("✅ Test passed")
            # クリーンアップ
            test_file.unlink()
        else:
            print("❌ Test failed")
    
    else:
        print("Invalid command or arguments")
        sys.exit(1)

if __name__ == "__main__":
    main()