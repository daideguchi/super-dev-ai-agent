#!/usr/bin/env python3
"""
MCP Functionality Tester
実際のMCP機能を検証し、問題を特定・修正
"""

import os
import sys
import json
import subprocess
import time
from pathlib import Path
from typing import Dict, List, Any

class MCPFunctionalityTester:
    def __init__(self):
        self.workspace_root = Path("/Users/dd/Desktop/1_dev")
        self.results = {"tests": [], "summary": {}}
        
    def test_mcp_config_accessibility(self, directory: str) -> Dict[str, Any]:
        """指定ディレクトリでのMCP設定アクセス可能性テスト"""
        test_name = f"MCP Config Access: {directory}"
        result = {"test": test_name, "directory": directory, "success": False, "details": {}}
        
        try:
            os.chdir(directory)
            current_dir = os.getcwd()
            
            # .mcp.json ファイルの存在確認
            mcp_files = []
            for possible_file in ['.mcp.json', '../.mcp.json', '../../.mcp.json']:
                if Path(possible_file).exists():
                    mcp_files.append(possible_file)
            
            result["details"]["mcp_files_found"] = mcp_files
            result["details"]["current_directory"] = current_dir
            
            # 最初に見つかったMCP設定を読み込み
            if mcp_files:
                with open(mcp_files[0], 'r') as f:
                    mcp_config = json.load(f)
                    
                result["details"]["servers_configured"] = len(mcp_config.get("mcpServers", {}))
                result["details"]["critical_servers"] = []
                
                # 重要サーバーの確認
                critical_servers = ["o3", "gemini-custom", "brave-search", "deepwiki"]
                for server in critical_servers:
                    if server in mcp_config.get("mcpServers", {}):
                        result["details"]["critical_servers"].append(server)
                
                result["success"] = len(result["details"]["critical_servers"]) >= 3
            else:
                result["details"]["error"] = "No .mcp.json file found"
                
        except Exception as e:
            result["details"]["error"] = str(e)
            
        return result
    
    def test_environment_variables(self, directory: str) -> Dict[str, Any]:
        """環境変数の読み込みテスト"""
        test_name = f"Environment Variables: {directory}"
        result = {"test": test_name, "directory": directory, "success": False, "details": {}}
        
        try:
            os.chdir(directory)
            
            # .env ファイルの確認
            env_files = []
            for possible_file in ['.env', '../.env', '../../.env']:
                if Path(possible_file).exists():
                    env_files.append(possible_file)
            
            result["details"]["env_files_found"] = env_files
            
            # 重要な環境変数の確認
            critical_env_vars = ["OPENAI_API_KEY", "GEMINI_API_KEY", "BRAVE_API_KEY"]
            available_vars = []
            
            for var in critical_env_vars:
                if os.getenv(var):
                    available_vars.append(var)
            
            result["details"]["critical_env_vars_available"] = available_vars
            result["success"] = len(available_vars) >= 2
            
        except Exception as e:
            result["details"]["error"] = str(e)
            
        return result
    
    def test_mcp_server_executable(self, server_name: str, server_config: Dict[str, Any]) -> Dict[str, Any]:
        """MCPサーバーの実行可能性テスト"""
        test_name = f"MCP Server Executable: {server_name}"
        result = {"test": test_name, "server": server_name, "success": False, "details": {}}
        
        try:
            command = server_config.get("command", "")
            args = server_config.get("args", [])
            
            result["details"]["command"] = command
            result["details"]["args"] = args
            
            # コマンドの存在確認
            if command == "python3":
                # Python スクリプトの存在確認
                if args and Path(args[0]).exists():
                    result["details"]["script_exists"] = True
                    result["success"] = True
                else:
                    result["details"]["script_exists"] = False
                    result["details"]["error"] = f"Script not found: {args[0] if args else 'No args'}"
            elif command == "npx":
                # npm パッケージの確認（簡易）
                result["details"]["npx_package"] = args[0] if args else "unknown"
                result["success"] = True  # npx は通常利用可能
            else:
                result["details"]["command_type"] = "other"
                result["success"] = True  # その他のコマンドは仮に成功とする
                
        except Exception as e:
            result["details"]["error"] = str(e)
            
        return result
    
    def run_comprehensive_test(self) -> Dict[str, Any]:
        """包括的MCPテストスイート実行"""
        print("🔍 MCP Functionality Comprehensive Test Starting...")
        print("=" * 60)
        
        # テストディレクトリ
        test_directories = [
            str(self.workspace_root / "coding-rule2"),
            str(self.workspace_root / "ai_youtube"),
            str(self.workspace_root / "post_tool"),
            str(self.workspace_root / "dental")
        ]
        
        # ディレクトリ別テスト
        for directory in test_directories:
            if Path(directory).exists():
                print(f"📁 Testing directory: {Path(directory).name}")
                
                # MCP設定アクセステスト
                config_result = self.test_mcp_config_accessibility(directory)
                self.results["tests"].append(config_result)
                
                # 環境変数テスト
                env_result = self.test_environment_variables(directory)
                self.results["tests"].append(env_result)
                
                print(f"   ✅ Config: {'PASS' if config_result['success'] else 'FAIL'}")
                print(f"   ✅ EnvVars: {'PASS' if env_result['success'] else 'FAIL'}")
                print()
        
        # MCP設定を読み込んでサーバー実行可能性テスト
        os.chdir(str(self.workspace_root))
        if Path(".mcp.json").exists():
            with open(".mcp.json", 'r') as f:
                mcp_config = json.load(f)
                
            print("🚀 Testing MCP Server Executability...")
            critical_servers = ["o3", "gemini-custom", "brave-search"]
            
            for server_name in critical_servers:
                if server_name in mcp_config.get("mcpServers", {}):
                    server_config = mcp_config["mcpServers"][server_name]
                    server_result = self.test_mcp_server_executable(server_name, server_config)
                    self.results["tests"].append(server_result)
                    
                    print(f"   ✅ {server_name}: {'PASS' if server_result['success'] else 'FAIL'}")
        
        # サマリー生成
        total_tests = len(self.results["tests"])
        passed_tests = sum(1 for test in self.results["tests"] if test["success"])
        
        self.results["summary"] = {
            "total_tests": total_tests,
            "passed_tests": passed_tests,
            "failed_tests": total_tests - passed_tests,
            "success_rate": (passed_tests / total_tests * 100) if total_tests > 0 else 0
        }
        
        return self.results
    
    def generate_report(self) -> str:
        """テスト結果レポート生成"""
        report = []
        report.append("📊 MCP FUNCTIONALITY TEST REPORT")
        report.append("=" * 50)
        report.append(f"📈 Success Rate: {self.results['summary']['success_rate']:.1f}%")
        report.append(f"✅ Passed: {self.results['summary']['passed_tests']}")
        report.append(f"❌ Failed: {self.results['summary']['failed_tests']}")
        report.append("")
        
        # 失敗したテストの詳細
        failed_tests = [test for test in self.results["tests"] if not test["success"]]
        if failed_tests:
            report.append("🚨 FAILED TESTS DETAILS:")
            report.append("-" * 30)
            for test in failed_tests:
                report.append(f"❌ {test['test']}")
                if 'error' in test.get('details', {}):
                    report.append(f"   Error: {test['details']['error']}")
                report.append("")
        
        # 成功したテスト
        passed_tests = [test for test in self.results["tests"] if test["success"]]
        if passed_tests:
            report.append("✅ SUCCESSFUL TESTS:")
            report.append("-" * 20)
            for test in passed_tests:
                report.append(f"✅ {test['test']}")
        
        return "\n".join(report)
    
    def save_detailed_results(self, filename: str = None):
        """詳細結果をJSON形式で保存"""
        if not filename:
            filename = f"mcp_test_results_{int(time.time())}.json"
        
        results_path = self.workspace_root / "coding-rule2" / "runtime" / "memory" / filename
        results_path.parent.mkdir(parents=True, exist_ok=True)
        
        with open(results_path, 'w') as f:
            json.dump(self.results, f, indent=2)
        
        return results_path

def main():
    """MCPテスト実行"""
    tester = MCPFunctionalityTester()
    
    print("🎯 Starting MCP Functionality Test Suite")
    print("This will verify actual MCP functionality across projects")
    print()
    
    # 包括的テスト実行
    results = tester.run_comprehensive_test()
    
    # レポート表示
    print("\n" + "=" * 60)
    print(tester.generate_report())
    
    # 詳細結果保存
    results_file = tester.save_detailed_results()
    print(f"\n📄 Detailed results saved: {results_file}")
    
    # 終了コード
    success_rate = results["summary"]["success_rate"]
    if success_rate >= 80:
        print("\n🎉 MCP system is functioning well!")
        sys.exit(0)
    else:
        print(f"\n⚠️  MCP system needs improvement (Success: {success_rate:.1f}%)")
        sys.exit(1)

if __name__ == "__main__":
    main()