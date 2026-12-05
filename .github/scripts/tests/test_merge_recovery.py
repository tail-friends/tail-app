"""Trusted API merge reconciliation and delivery retry regressions."""
import copy
import unittest
from test_project_status import project_status


class MergeRecoveryTests(unittest.TestCase):
    def setUp(self):
        self.previous = {"applied_prs": [20], "notification_events": ["pr:20"]}
        self.status = {"applied_prs": [20, 198, 203], "review_items": []}
        self.pulls = [self.pull(n) for n in [198, 203]]

    def pull(self, number, base="develop", merged=True):
        return {"number": number, "base": {"ref": base}, "title": "UI $(exit 99)",
                "merged_at": "2026-12-05T12:00:00Z" if merged else None}

    def digest(self, event="push", payload=None, previous=None, pulls=None):
        return project_status.build_notification(
            event, payload if payload is not None else {"ref": "refs/heads/develop"},
            previous if previous is not None else self.previous, self.status, [],
            self.pulls if pulls is None else pulls)

    def test_multiple_and_squash_or_rebase_merges_use_api_not_push_message(self):
        self.assertEqual([198, 203], self.digest()["pr_numbers"])
        self.assertEqual([198, 203], self.digest(pulls=self.pulls * 12)["pr_numbers"])

    def test_direct_push_wrong_base_and_unmerged_do_not_count(self):
        self.assertEqual("none", self.digest(pulls=[])["kind"])
        self.assertEqual("none", self.digest(payload={"ref": "refs/heads/main"})["kind"])
        for pull in [self.pull(198, base="main"), self.pull(198, merged=False)]:
            self.assertEqual("none", self.digest(pulls=[pull])["kind"])

    def test_failed_delivery_retains_identical_retry_without_mutating_previous(self):
        snapshot = copy.deepcopy(self.previous)
        self.assertEqual(self.digest(), self.digest())
        self.assertEqual(snapshot, self.previous)

    def test_successful_delivery_and_reexecution_do_not_repeat(self):
        previous = {"applied_prs": [20, 198, 203],
                    "notification_events": ["pr:20", "pr:198", "pr:203"]}
        self.assertEqual("none", self.digest(previous=previous)["kind"])

    def test_schedule_and_manual_recover_missed_merges(self):
        for event in ["schedule", "workflow_dispatch", "repository_dispatch"]:
            self.assertEqual([198, 203], self.digest(event=event)["pr_numbers"])

    def test_missing_baseline_never_notifies_all_history(self):
        self.assertEqual("none", self.digest(previous={})["kind"])

    def test_invalid_metadata_is_review_item_without_ui_completion(self):
        self.status = {"applied_prs": [20], "review_items": [{"pr_number": 198}]}
        self.assertEqual([198], self.digest()["pr_numbers"])

    def test_figma_and_merge_in_same_run_are_one_combined_notification(self):
        self.status.update(figma={"current_version": {"id": "new"}}, designs=[])
        previous = {**self.previous, "figma": {"current_version": {"id": "old"}}}
        notification = project_status.build_notification(
            "repository_dispatch", {}, previous, self.status, ["12"], self.pulls)
        self.assertEqual("figma-change", notification["kind"])
        self.assertEqual([198, 203], notification["pr_numbers"])
        self.assertEqual(2, len(notification["merge_details"]))

    def test_delivery_receipt_follows_send_and_deploy_not_build(self):
        from pathlib import Path
        root = Path(__file__).resolve().parents[3]
        workflow = (root / '.github/workflows/project-status.yml').read_text(encoding='utf-8')
        self.assertNotIn('pull_request_target:', workflow)
        self.assertIn('branches: [develop]', workflow)
        self.assertLess(workflow.index('Send project status notification'), workflow.index('Record successful delivery'))
        self.assertLess(workflow.index('Record successful delivery'), workflow.index('name: project-status-state'))
        self.assertIn("needs: [build, deploy]", workflow)
        self.assertNotIn('pull_request.head', workflow)

