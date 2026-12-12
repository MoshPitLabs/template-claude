"""Exercise the installed hook commands without Workbench or live projects."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

SOURCE = Path(__file__).resolve().parents[1]
CODEX = (SOURCE / "core/hooks.json").exists()
PLATFORM = "codex" if CODEX else "claude"
PREFIX = "mcp__enfusion_mcp__" if CODEX else "mcp__enfusion-mcp__"
VERIFY = PREFIX + "wb_validate_scripts"
PASS = "## wb_validate_scripts: sample.gproj\n\nVerdict: ✅ Script validation successful (script.log, 1.0s; idle Workbench process terminated)."


class Gate(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        cls.root = Path(temp.name) / "repo"
        subprocess.run(["git", "init", "-q", cls.root], check=True)
        subprocess.run(["bash", SOURCE / f"sync-{PLATFORM}-config.sh", "--pack", "arma",
                        "--no-backup", temp.name, "repo"], stdin=subprocess.DEVNULL,
                       stdout=subprocess.DEVNULL, check=True)
        base = cls.root / ("." + PLATFORM)
        cls.hooks = json.loads((base / ("hooks.json" if CODEX else "settings.json")).read_text())["hooks"]

    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.env = dict(os.environ, TMPDIR=temp.name, CLAUDE_PROJECT_DIR=str(self.root))
        self.agent = None

    def send(self, event, tool="", **fields):
        data = dict(hook_event_name=event, cwd=str(self.root), session_id=self.id(),
                    tool_name=tool, agent_id=self.agent, **fields)
        commands = [hook["command"] for group in self.hooks[event]
                    if re.search(group.get("matcher", ""), tool)
                    for hook in group["hooks"] if "gate" in hook["command"]]
        self.assertEqual(len(commands), 1)
        result = subprocess.run(["bash", "-c", commands[0]], cwd=self.root, env=self.env,
                                input=json.dumps(data), text=True, capture_output=True, check=True)
        return json.loads(result.stdout or "{}").get("decision")

    def stop(self, retry=False):
        return self.send("SubagentStop" if self.agent else "Stop", stop_hook_active=retry)

    def verify(self, response, during=None):
        self.send("PreToolUse", VERIFY, tool_use_id="v")
        if during:
            during()
        self.send("PostToolUse", VERIFY, tool_use_id="v", tool_response=response)

    def test_verdict(self):
        self.assertIsNone(self.stop())
        self.send("PostToolUse", PREFIX + "script_create")
        self.assertEqual(self.stop(), "block")
        self.assertIsNone(self.stop(retry=True))
        for value in [None, "TIMEOUT", "Verdict: ❌ Script validation failed", "ok",
                      {"isError": True, "content": [{"text": PASS}]},
                      PASS + "\n⚠️ Workbench did not open this project",
                      PASS + "\n### Errors (1 unique)"]:
            self.verify(value)
            self.assertEqual(self.stop(), "block", value)
        self.verify({"content": [{"type": "text", "text": PASS}]})
        self.assertIsNone(self.stop())
        self.send("PreToolUse", VERIFY)
        self.assertEqual(self.stop(), "block")

    def test_edit_and_isolation(self):
        self.agent = "child"
        if CODEX:
            self.send("PostToolUse", "apply_patch", tool_input={"command": "*** Update File: a.txt\n*** Move to: b.c"})
        else:
            self.send("PostToolUse", "Write", tool_input={"file_path": "b.c"})
        self.assertEqual(self.stop(), "block")
        self.agent = None
        self.assertIsNone(self.stop())
        self.agent = "child"
        self.verify([{"type": "text", "text": PASS}])
        self.assertIsNone(self.stop())

    def test_shell(self):
        self.send("PreToolUse", "Bash")
        (self.root / "ignored.txt").touch()
        self.assertIsNone(self.stop())
        script = self.root / "shell.c"
        subprocess.run(["bash", "-c", "echo partial > shell.c; exit 1"], cwd=self.root)
        self.assertEqual(self.stop(), "block")
        self.verify(PASS, during=lambda: script.write_text("changed during verification"))
        self.assertEqual(self.stop(), "block")
        self.verify(PASS)
        self.assertIsNone(self.stop())
        # A background write after the pass also invalidates it.
        script.write_text("late write")
        self.assertEqual(self.stop(), "block")
        self.verify(PASS)
        self.send("PreToolUse", "Bash")
        script.unlink()
        self.assertEqual(self.stop(), "block")

    def test_invalid_state(self):
        self.send("PreToolUse", "Bash")
        directory = Path(self.env["TMPDIR"]) / f"team-gate-{os.getuid()}"
        for state in directory.iterdir():
            if not state.suffix:
                state.write_text("{")
        self.assertEqual(self.stop(), "block")


if __name__ == "__main__":
    unittest.main()
