"""Existing Discord message generation only; network calls are forbidden."""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


@unittest.skipUnless(shutil.which("bash") and shutil.which("jq"), "Bash and jq required")
class DiscordDryRunTests(unittest.TestCase):
    def test_merge_digest_matches_dashboard_and_failure_never_claims_progress(self):
        ui = {"state": "ready", "merged": 63, "total": 89,
              "percent": 70.8, "remaining_percent": 29.2}
        data = {"progress": {"ui": {"android": ui, "ios": {**ui, "merged": 21, "percent": 23.6}},
                             "api": {"android": {"state": "preparing"}, "ios": {"state": "preparing"}}}}
        event = {"kind": "merge-digest", "pr_numbers": [198, 203],
                 "details": ["#198 UI $(exit 99)", "#203 @everyone"]}
        payload = self.run_message("project-status", STATUS_DATA_JSON=json.dumps(data),
                                  STATUS_NOTIFICATION_JSON=json.dumps(event),
                                  STATUS_PAGE_URL="https://tail-friends.github.io/tail-app/")
        fields = {f["name"]: f["value"] for f in payload["embeds"][0]["fields"]}
        self.assertIn("63/89", fields["Android UI"])
        self.assertIn("70.8%", fields["Android UI"])
        self.assertIn("#198", payload["embeds"][0]["description"])
        self.assertEqual([], payload["allowed_mentions"]["parse"])
        failure = self.run_message("project-status-failure", STATUS_RUN_URL="https://github.com/tail-friends/tail-app/actions/runs/1")
        self.assertIn("실패", failure["content"])
        self.assertNotIn("70.8%", json.dumps(failure))

    def run_message(self, kind, **changes):
        env = {**os.environ, "DRY_RUN":"1", "DISCORD_WEBHOOK_URL":"",
               "PR_TITLE":"UI preview $(exit 99)", "PR_NUMBER":"100", "PR_BASE":"develop",
               "PR_URL":"https://github.com/tail-friends/tail-app/pull/100", "PR_AUTHOR":"author",
               "PR_BODY":"## Summary\nUI only, no API", "PR_REVIEWERS":"reviewer author",
               "PR_MERGED_BY":"reviewer", "REVIEW_AUTHOR":"reviewer", "REVIEW_BODY":"Review example",
               "DISCORD_USER_MAP":json.dumps({"author":"111111111111111111","reviewer":"222222222222222222"}),
               "DISCORD_APP_MENTIONS":"<@111111111111111111> <@222222222222222222>", **changes}
        shell = 'function curl() { echo "network forbidden" >&2; return 99; }; export -f curl; '
        if os.name == "nt":
            # Native Windows jq needs binary stdout for Bash command substitutions.
            shell += 'function jq() { command jq.exe -b "$@"; }; export -f jq; '
        shell += 'bash .github/scripts/discord-notify.sh "$1"'
        result = subprocess.run([shutil.which("bash"), "-c", shell, "--", kind], env=env,
                                cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(0, result.returncode, result.stderr)
        return json.loads(result.stdout)

    def test_api_digest_shows_confirmed_ids_and_independent_platform_rates(self):
        from test_project_status import project_status
        progress = {"state": "ready", "complete": 0, "total": 69,
                    "percent": 0.0, "remaining_percent": 100.0}
        ui = {"state": "ready", "merged": 89, "total": 89,
              "percent": 100.0, "remaining_percent": 0.0}
        data = {"progress": {"ui": {"android": ui, "ios": ui},
                             "api": {"android": {**progress, "complete": 1, "percent": 1.4,
                                                  "remaining_percent": 98.6}, "ios": progress}}}
        task_id = "API-SPECIES-GET-SPECIES-LIST"
        state = {"applied_prs": [999001], "review_items": [],
                 "history": [{"kind": "merge", "pr_number": 999001, "work_type": "API",
                              "api_work_ids": [task_id], "platforms": ["android"], "completed": True}]}
        pull = {"number": 999001, "title": "Simulation only", "merged_at": "2026-12-08T00:00:00Z",
                "base": {"ref": "develop"}}
        event = project_status.build_notification("push", {"ref": "refs/heads/develop"},
                                                  {"applied_prs": [20]}, state, [], [pull])
        payload = self.run_message("project-status", STATUS_DATA_JSON=json.dumps(data),
                                  STATUS_NOTIFICATION_JSON=json.dumps(event),
                                  STATUS_PAGE_URL="https://tail-friends.github.io/tail-app/")
        fields = {field["name"]: field["value"] for field in payload["embeds"][0]["fields"]}
        self.assertIn("1/69", fields["Android API"])
        self.assertIn("1.4%", fields["Android API"])
        self.assertIn("0/69", fields["iOS API"])
        self.assertIn(task_id, payload["embeds"][0]["description"])
        self.assertIn("API 연동 완료", payload["embeds"][0]["description"])
        self.assertEqual([], payload["allowed_mentions"]["parse"])
        legacy_event = {"kind": "merge", "pr_number": 999001, "title": "Simulation only",
                        "url": "https://github.com/tail-friends/tail-app/pull/999001",
                        "scope": "Simulation only", "figma_numbers": ["03-4"],
                        "api_work_ids": [task_id]}
        legacy = self.run_message("project-status", STATUS_DATA_JSON=json.dumps(data),
                                  STATUS_NOTIFICATION_JSON=json.dumps(legacy_event),
                                  STATUS_PAGE_URL="https://tail-friends.github.io/tail-app/")
        self.assertIn(task_id, legacy["embeds"][0]["description"])

    def test_existing_pr_notifications_and_reviewer_mentions(self):
        for kind in ("pr-opened", "review-requested", "pr-merged"):
            with self.subTest(kind=kind):
                payload = self.run_message(kind)
                self.assertIn("#100", payload["embeds"][0]["title"])
                self.assertEqual([], payload["allowed_mentions"]["parse"])
                if kind != "pr-merged":
                    self.assertIn("<@222222222222222222>", payload["content"])
                    self.assertNotIn("<@111111111111111111>", payload["content"])
        fallback = self.run_message("review-requested", PR_REVIEWERS="")
        self.assertIn("<@222222222222222222>", fallback["content"])
        self.assertNotIn("<@111111111111111111>", fallback["content"])

    def test_approve_and_changes_requested_mention_author(self):
        for state in ("approved", "changes_requested"):
            payload = self.run_message("review", REVIEW_STATE=state)
            self.assertIn("<@111111111111111111>", payload["content"])
            self.assertEqual(["111111111111111111"], payload["allowed_mentions"]["users"])

    def test_status_keeps_ui_and_api_progress_separate(self):
        ready = {"state":"ready","percent":6.7,"remaining_percent":93.3}
        data = {"progress":{"ui":{"android":ready,"ios":ready},
                            "api":{"android":{"state":"preparing"},"ios":{"state":"preparing"}}}}
        notification = {"kind":"merge","pr_number":100,"title":"UI example","scope":"Debug UI only",
                        "url":"https://github.com/tail-friends/tail-app/pull/100", "figma_numbers":["04"],"api_work_ids":[]}
        payload = self.run_message("project-status", STATUS_DATA_JSON=json.dumps(data),
                                  STATUS_NOTIFICATION_JSON=json.dumps(notification),
                                  STATUS_PAGE_URL="https://tail-friends.github.io/tail-app/")
        fields = {f["name"]:f["value"] for f in payload["embeds"][0]["fields"]}
        self.assertIn("6.7%", fields["Android UI"])
        self.assertIn("93.3%", fields["Android UI"])
        self.assertEqual("집계 준비 중", fields["Android API"])
        self.assertEqual("집계 준비 중", fields["iOS API"])
        self.assertIn("https://tail-friends.github.io/tail-app/",fields["전체 현황표"])


if __name__ == "__main__":
    unittest.main()
