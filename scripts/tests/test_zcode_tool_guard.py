import unittest

from scripts.zcode_tool_guard import decide


def deny_reason(result: dict) -> str:
    return result["hookSpecificOutput"]["permissionDecisionReason"]


def decision(result: dict | None) -> str | None:
    if result is None:
        return None
    return result["hookSpecificOutput"]["permissionDecision"]


class BashGuardTests(unittest.TestCase):
    def test_xcodebuild_denied(self) -> None:
        result = decide("Bash", {"command": "xcodebuild -version"})
        self.assertEqual("deny", decision(result))
        self.assertIn("xcode MCP", deny_reason(result))

    def test_swift_test_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "swift test"})))

    def test_swift_other_subcommand_passes(self) -> None:
        self.assertIsNone(decide("Bash", {"command": "swiftlint lint"}))

    def test_make_test_ui_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make test_ui"})))

    def test_make_screenshots_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make screenshots"})))

    def test_make_watch_screenshots_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make watch_screenshots"})))

    def test_make_fastlane_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make fastlane"})))

    def test_make_other_target_passes(self) -> None:
        self.assertIsNone(decide("Bash", {"command": "make test_scripts"}))

    def test_make_check_ios_passes(self) -> None:
        # Контракт этапа 2 (swift-standards-adoption): make-цель check-ios с
        # shell-xcodebuild внутри разрешена — bare xcodebuild остаётся
        # запрещённым (test_xcodebuild_denied). Фиксирует текущее поведение
        # guard от дрейфа.
        self.assertIsNone(decide("Bash", {"command": "make check-ios"}))
        self.assertIsNone(decide("Bash", {"command": "make -C . check-ios"}))
        self.assertIsNone(decide("Bash", {"command": "make check-standards"}))

    def test_fastlane_screenshots_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "fastlane screenshots"})))

    def test_fastlane_watch_screenshots_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "fastlane watch_screenshots"})))

    def test_fastlane_run_tests_lane_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "fastlane run_tests_ios"})))

    def test_fastlane_scan_lane_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "fastlane scan_unit"})))

    def test_fastlane_benign_lane_passes(self) -> None:
        self.assertIsNone(decide("Bash", {"command": "fastlane get_next_build_number"}))

    def test_match_by_position_not_substring(self) -> None:
        self.assertIsNone(decide("Bash", {"command": "rg xcodebuild Makefile"}))
        self.assertIsNone(decide("Bash", {"command": "echo make test_ui"}))

    def test_rtk_wrapped_xcodebuild_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "rtk proxy xcodebuild -version"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "rtk bypass swift test"})))

    def test_rtk_wrapped_make_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "rtk make test_ui"})))

    def test_env_and_sudo_wrapped_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "env xcodebuild -version"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "sudo make screenshots"})))

    def test_bundle_exec_wrapped_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "bundle exec fastlane screenshots"})))
        self.assertIsNone(decide("Bash", {"command": "bundle exec fastlane get_next_build_number"}))

    def test_env_assignment_wrapped_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "env FOO=1 xcodebuild -version"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "FOO=1 xcodebuild"})))
        self.assertIsNone(decide("Bash", {"command": "FOO=1 rg xcodebuild Makefile"}))

    def test_compound_command_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "cd /tmp && xcodebuild -version"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "echo hi; swift test"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "cat f | xcodebuild -version"})))

    def test_command_substitution_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "echo $(xcodebuild -version)"})))

    def test_benign_compound_passes(self) -> None:
        self.assertIsNone(decide("Bash", {"command": "cd /tmp && rg xcodebuild Makefile"}))

    def test_newline_separated_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "set -e\nxcodebuild -version"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "echo hi\nmake test_ui"})))

    def test_backtick_substitution_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "`xcodebuild -version`"})))

    def test_xcrun_wrapped_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "xcrun xcodebuild -version"})))

    def test_make_with_C_flag_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make -C . screenshots"})))
        self.assertIsNone(decide("Bash", {"command": "make -C . test_scripts"}))

    def test_time_and_nice_wrapped_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "time xcodebuild -version"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "nice make -C . screenshots"})))
        self.assertIsNone(decide("Bash", {"command": "nice make -C . test_scripts"}))

    def test_shell_interpreter_c_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": 'bash -c "xcodebuild -version"'})))
        self.assertEqual("deny", decision(decide("Bash", {"command": 'sh -c "swift test"'})))
        self.assertEqual("deny", decision(decide("Bash", {"command": 'zsh -lc "make test_ui"'})))

    def test_shell_interpreter_benign_passes(self) -> None:
        self.assertIsNone(decide("Bash", {"command": 'bash -c "ls -la"'}))
        self.assertIsNone(decide("Bash", {"command": "bash scripts/build_docs.sh"}))

    def test_shell_interpreter_compound_c_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": 'bash -c "cd /tmp && xcodebuild -version"'})))

    def test_make_directory_flag_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make --directory=/tmp test_ui"})))
        self.assertEqual("deny", decision(decide("Bash", {"command": "make -Cdir screenshots"})))

    def test_make_target_before_C_denied(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make test_ui -C /tmp"})))

    def test_make_variable_assignment_then_denied_target(self) -> None:
        self.assertEqual("deny", decision(decide("Bash", {"command": "make FOO=1 test_ui"})))

    def test_make_directory_flag_benign_passes(self) -> None:
        self.assertIsNone(decide("Bash", {"command": "make --directory=/tmp test_scripts"}))


class WorkspaceIdentifierGuardTests(unittest.TestCase):
    def test_run_some_tests_without_id_denied(self) -> None:
        result = decide("mcp__xcode__RunSomeTests", {"tests": []})
        self.assertEqual("deny", decision(result))
        self.assertIn("workspaceIdentifier", deny_reason(result))

    def test_run_some_tests_with_empty_id_denied(self) -> None:
        result = decide("mcp__xcode__RunSomeTests", {"workspaceIdentifier": ""})
        self.assertEqual("deny", decision(result))
        self.assertIn("workspaceIdentifier", deny_reason(result))

    def test_build_project_with_id_passes(self) -> None:
        self.assertIsNone(decide("mcp__xcode__BuildProject", {"workspaceIdentifier": "workspace-1"}))

    def test_tool_outside_constant_passes_without_id(self) -> None:
        self.assertIsNone(decide("mcp__xcode__XcodeListWorkspaces", {}))
        self.assertIsNone(decide("mcp__xcode__DocumentationSearch", {"query": "swiftui"}))

    def test_tool_outside_constant_matched_by_exact_name_not_prefix(self) -> None:
        # Prefix matching would block XcodeListWorkspaces-like tools; the constant is exact names.
        self.assertIsNone(decide("mcp__xcode__SomeFutureTool", {}))

    def test_constant_covers_workspace_tools_and_excludes_id_sources(self) -> None:
        from scripts.zcode_tool_guard import WORKSPACE_ID_TOOLS

        for name in (
            "BuildProject", "RunSomeTests", "RunAllTests", "XcodeSwitchScheme", "GetCodeCoverage",
            "LocalizationStatus", "XcodeMessageSend", "XcodeRM", "StringCatalogReadMetadata",
            "StringCatalogWriteStrings", "StringCatalogTranslationContext", "StringCatalogWriteTranslation",
        ):
            self.assertIn(f"mcp__xcode__{name}", WORKSPACE_ID_TOOLS)
        for excluded in ("XcodeListWorkspaces", "XcodeOpenWorkspace", "XcodeNewProject", "DocumentationSearch"):
            self.assertNotIn(f"mcp__xcode__{excluded}", WORKSPACE_ID_TOOLS)


class ProtectedZoneGuardTests(unittest.TestCase):
    def test_edit_swiftlint_yml_asks(self) -> None:
        result = decide("Edit", {"file_path": ".swiftlint.yml"})
        self.assertEqual("ask", decision(result))

    def test_write_swiftformat_asks(self) -> None:
        self.assertEqual("ask", decision(decide("Write", {"file_path": "/repo/.swiftformat"})))

    def test_edit_githooks_asks(self) -> None:
        self.assertEqual("ask", decision(decide("Edit", {"file_path": ".githooks/pre-commit"})))

    def test_edit_zcode_config_asks(self) -> None:
        self.assertEqual("ask", decision(decide("Edit", {"file_path": ".zcode/config.json"})))

    def test_edit_opencode_json_asks(self) -> None:
        self.assertEqual("ask", decision(decide("Write", {"file_path": "/repo/opencode.json"})))

    def test_edit_agents_rules_asks(self) -> None:
        self.assertEqual("ask", decision(decide("Edit", {"file_path": ".agents/rules/test-execution.md"})))

    def test_regular_file_passes(self) -> None:
        self.assertIsNone(decide("Edit", {"file_path": "SwiftUI-SotkaApp/Models/User.swift"}))
        self.assertIsNone(decide("Write", {"file_path": "docs/notes.md"}))


class FallbackTests(unittest.TestCase):
    def test_unknown_tool_passes(self) -> None:
        self.assertIsNone(decide("Grep", {"pattern": "x"}))

    def test_broken_input_passes(self) -> None:
        self.assertIsNone(decide("Bash", "not-a-dict"))
        self.assertIsNone(decide("Bash", None))
        self.assertIsNone(decide("Edit", {}))


if __name__ == "__main__":
    unittest.main()
