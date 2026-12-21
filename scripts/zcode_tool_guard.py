"""PreToolUse-хук ZCode: блокирует shell-тесты/сборки, требует workspaceIdentifier у xcode MCP, защищает конфиги.

Решение — JSON в stdout с permissionDecision (deny/ask); пропуск — пустой stdout, код 0.
Режим логирования: ZCODE_TOOL_GUARD_LOG=1 — решения пишутся в лог, ничего не блокируется.
"""

import json
import os
import sys
from datetime import datetime
from pathlib import Path

# Список xcode MCP-инструментов, чья схема требует параметр workspaceIdentifier.
# Одноразовая константа: после обновления mcpbridge новый/переименованный инструмент
# молча окажется вне неё.
# Дата: 2026-12-21. Источник: схемы инструментов (LocalToolSearch, запрос
# `select:` по всем именам mcp__xcode__*). Команда обновления: LocalToolSearch
# "select:mcp__xcode__AddEntitlement,...(все имена mcp__xcode__* из листинга
# отложенных инструментов)", затем вычитка схем на наличие workspaceIdentifier.
# Вне списка (параметра в схеме нет): DeviceInteractionEndSession,
# DeviceInteractionStartSession, DeviceInteractionSynthesize, DocumentationSearch,
# XcodeListWorkspaces, XcodeNewProject, XcodeOpenWorkspace.
WORKSPACE_ID_TOOLS = frozenset(
    f"mcp__xcode__{name}"
    for name in (
        "AddEntitlement",
        "AddInfoPlist",
        "BuildProject",
        "DeviceInteractionInstallAndRun",
        "DeviceInteractionStartWorkspaceSession",
        "GetBuildLog",
        "GetCodeCoverage",
        "GetConsoleOutput",
        "GetCrashIssueLogs",
        "GetFieldPerformanceIssueLogs",
        "GetFileCompilerFlags",
        "GetTargetBuildSettings",
        "GetTestList",
        "GetTopCrashIssues",
        "GetTopFieldPerformanceIssues",
        "InvokeDebuggerCommand",
        "LocalizationPlanner",
        "LocalizationStatus",
        "RenderPreview",
        "RunAllTests",
        "RunCodeSnippet",
        "RunProject",
        "RunSomeTests",
        "StopProject",
        "StringCatalogRead",
        "StringCatalogReadMetadata",
        "StringCatalogTranslationContext",
        "StringCatalogWriteStrings",
        "StringCatalogWriteTranslation",
        "UpdateFileCompilerFlags",
        "UpdateTargetBuildSetting",
        "XcodeCloseWorkspace",
        "XcodeListRunDestinations",
        "XcodeListSchemes",
        "XcodeListTargets",
        "XcodeListTemplates",
        "XcodeListTestPlans",
        "XcodeMessageSend",
        "XcodeNewTarget",
        "XcodeRefreshCodeIssuesInFile",
        "XcodeRM",
        "XcodeSwitchRunDestination",
        "XcodeSwitchScheme",
        "XcodeSwitchTestPlan",
    )
)

XCODE_MCP_HINT = "Сборка и тесты — только xcode MCP (BuildProject/RunSomeTests/RunAllTests) с workspaceIdentifier."

# Матчинг по позиции: имя команды и (для make/fastlane) цель-лейн сразу после него.
DENIED_COMMANDS = {"xcodebuild"}
DENIED_MAKE_TARGETS = {"test_ui", "screenshots", "watch_screenshots", "fastlane"}
DENIED_FASTLANE_LANES_PREFIXES = ("screenshots", "watch_screenshots", "run_tests", "scan")
WRAPPERS = {"rtk", "env", "sudo", "bundle", "exec", "xcrun", "time", "nice"}
# Обёртки rtk: «rtk», «rtk proxy», «rtk bypass» — снимаются последовательно.
RTK_SUBCOMMANDS = {"proxy", "bypass"}
# Интерпретаторы: их строка после -c — вложенная команда, анализируется рекурсивно.
SHELL_INTERPRETERS = {"bash", "sh", "zsh", "ksh", "dash"}
# Опции make, принимающие значение отдельным токеном; остальное («--directory=x», «-Cdir») — целиком.
MAKE_VALUE_OPTIONS = {"-C", "-f", "-j", "--directory", "--file", "--jobs"}
SHELL_SPLIT = ("&&", ";", "|")

PROTECTED_SUFFIXES = (".swiftlint.yml", ".swiftformat", "opencode.json")
PROTECTED_DIR_PARTS = (".githooks/", ".agents/rules/")
PROTECTED_EXACT = {".zcode/config.json"}

LOG_PATH = Path("/tmp/zcode_tool_guard.log")


def _split_command(command: str) -> list[str]:
    """Разбить команду по shell-операторам, переводам строк, backticks и подстановкам $(…)."""
    for token in ("$(", ")", "`", "\n"):
        command = command.replace(token, "&&")
    segments: list[str] = []
    for chunk in command.split("&&"):
        segments.extend(chunk.split(";"))
    result: list[str] = []
    for chunk in segments:
        result.extend(chunk.split("|"))
    return result


def _strip_wrappers(tokens: list[str]) -> list[str]:
    while tokens:
        if tokens[0] == "rtk":
            tokens = tokens[2:] if len(tokens) > 1 and tokens[1] in RTK_SUBCOMMANDS else tokens[1:]
        elif tokens[0] in WRAPPERS:
            tokens = tokens[1:]
        elif "=" in tokens[0] and tokens[0].split("=", 1)[0]:
            tokens = tokens[1:]  # env-присваивание: ИМЯ=значение cmd
        else:
            break
    return tokens


def _inner_command(rest: list[str]) -> str | None:
    """Строка после -c у интерпретатора (bash -c "…"); точный «-c» ищем раньше слитных форм вида «-lc»."""
    for needle in ("exact", "glued"):
        for i, token in enumerate(rest):
            if needle == "exact" and token == "-c":
                return " ".join(rest[i + 1:]).strip("\"'") or None
            if needle == "glued" and len(token) > 2 and token.startswith("-") and token.endswith("c"):
                return " ".join(rest[i + 1:]).strip("\"'") or None
    return None


def _make_targets(rest: list[str]) -> list[str]:
    """Цели make: отбросить опции (включая значения отдельным токеном) и присваивания VAR=значение."""
    targets: list[str] = []
    skip_value = False
    for token in rest:
        if skip_value:
            skip_value = False
        elif token in MAKE_VALUE_OPTIONS:
            skip_value = True
        elif token.startswith("-") or "=" in token:
            continue
        else:
            targets.append(token)
    return targets


def _bash_denial(command: str) -> str | None:
    for segment in _split_command(command):
        tokens = _strip_wrappers(segment.split())
        if not tokens:
            continue
        name, rest = tokens[0], tokens[1:]
        if name in DENIED_COMMANDS:
            return XCODE_MCP_HINT
        if name == "swift" and len(rest) >= 1 and rest[0] == "test":
            return XCODE_MCP_HINT
        if name == "make":
            targets = _make_targets(rest)
            if targets and targets[0] in DENIED_MAKE_TARGETS:
                return XCODE_MCP_HINT
        if name == "fastlane" and rest and any(rest[0].startswith(prefix) for prefix in DENIED_FASTLANE_LANES_PREFIXES):
            return XCODE_MCP_HINT
        if name in SHELL_INTERPRETERS:
            inner = _inner_command(rest)
            if inner and (reason := _bash_denial(inner)):
                return reason
    return None


def _is_protected(file_path: str) -> bool:
    if file_path in PROTECTED_EXACT or file_path.endswith(PROTECTED_SUFFIXES):
        return True
    return any(part in file_path for part in PROTECTED_DIR_PARTS)


def decide(tool_name: str, tool_input: object) -> dict | None:
    """Вернуть решение хука: dict с permissionDecision или None (пропуск)."""
    if not isinstance(tool_input, dict):
        return None

    if tool_name == "Bash":
        command = tool_input.get("command")
        if isinstance(command, str):
            reason = _bash_denial(command)
            if reason:
                return _decision("deny", reason)
        return None

    if tool_name in WORKSPACE_ID_TOOLS and not tool_input.get("workspaceIdentifier"):
        return _decision("deny", f"Вызов {tool_name} без workspaceIdentifier — сначала XcodeListWorkspaces.")

    if tool_name in ("Edit", "Write"):
        file_path = tool_input.get("file_path")
        if isinstance(file_path, str) and _is_protected(file_path):
            return _decision("ask", f"Файл {file_path} в защищённой зоне — требуется подтверждение.")

    return None


def _decision(permission: str, reason: str) -> dict:
    return {
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": permission,
            "permissionDecisionReason": reason,
        }
    }


def main() -> int:
    try:
        event = json.load(sys.stdin)
        result = decide(event.get("tool_name"), event.get("tool_input"))
    except Exception:
        return 0  # при ошибке скрипта — пропустить вызов

    if result is None:
        return 0

    if os.environ.get("ZCODE_TOOL_GUARD_LOG") == "1":
        LOG_PATH.parent.mkdir(parents=True, exist_ok=True)
        with LOG_PATH.open("a", encoding="utf-8") as log:
            log.write(f"{datetime.now().isoformat()} {json.dumps({'tool_name': event.get('tool_name'), **result}, ensure_ascii=False)}\n")
        return 0

    print(json.dumps(result, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
