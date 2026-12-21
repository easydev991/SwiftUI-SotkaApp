#!/usr/bin/env python3
import glob
import json
import os
import sys

project = os.environ.get("ZCODE_PROJECT_DIR") or os.getcwd()
sources = sorted(glob.glob(os.path.join(project, ".agents", "rules", "*.md")))
parts = []
for path in sources:
    try:
        with open(path, encoding="utf-8") as f:
            parts.append(f.read().strip())
    except OSError:
        pass
if parts:
    context = "Проектные правила (автоинжект):\n\n" + "\n\n---\n\n".join(parts)
else:
    context = (
        "Внимание: session-rules.py не нашёл ни одного файла правил "
        "в .agents/rules/*.md — проверь пути."
    )
json.dump(
    {"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": context}},
    sys.stdout,
    ensure_ascii=False,
)
