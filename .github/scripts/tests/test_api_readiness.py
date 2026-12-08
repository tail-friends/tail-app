"""Source-backed API catalog and independent integration tracking regressions."""
import copy
import json
import sys
import unittest

from test_project_status import ROOT, load_registry, merged_pr, project_status as status
sys.path.insert(0, str(ROOT / '.github/scripts'))
import pr_metadata


def catalog():
    return json.loads((ROOT / 'project-status/data/api-tasks.json').read_text(encoding='utf-8'))


class ApiReadinessTests(unittest.TestCase):
    def setUp(self):
        self.catalog = catalog()
        self.designs = load_registry()
        self.task = self.catalog['tasks'][0]

    def body(self, verified=True):
        # Simulation only: no real PR, endpoint request or completion is written.
        return (f'API 연동 완료 여부: {"완료" if verified else "확인 필요"}\n'
                'API 연동 완료 범위: 개체 등록 Request/Response 및 오류 처리\n'
                'API 연동 완료 근거: 실제 API 연동 요청·응답 및 인증 오류 테스트 검증\n'
                f'API 연동 완료 검증 커밋: {"c" * 40}\n'
                '<!-- tail-status\nwork_type: API\nplatforms: Android\n'
                f'figma_numbers: 03\napi_work_ids: {self.task["id"]}\n'
                f'completed: {str(verified).lower()}\ncompleted_scope: 개체 등록 연동\n-->' )

    def apply(self, body=None, base='develop'):
        return status.apply_merged_prs(self.designs, self.catalog,
                                      [merged_pr(999001, body or self.body(), base=base)],
                                      '2026-10-26T00:00:00+09:00')

    def test_catalog_is_backed_by_unique_app_operations_only(self):
        inventory = json.loads((ROOT / 'docs/api/backend-api-inventory.json').read_text(encoding='utf-8'))
        self.assertEqual({'app': 69, 'admin': 10, 'development': 2, 'infrastructure': 1}, inventory['counts'])
        self.assertEqual(82, len(inventory['operations']))
        actual = {(t['method'], t['path']) for t in self.catalog['tasks']}
        expected = {(o['method'], o['path']) for o in inventory['operations'] if o['category'] == 'app'}
        self.assertEqual(expected, actual)
        self.assertEqual(69, len(actual))
        self.assertEqual(69, len({t['id'] for t in self.catalog['tasks']}))
        self.assertEqual(inventory['source'], self.catalog['source'])
        self.assertEqual('develop', self.catalog['source']['branch'])
        self.assertRegex(self.catalog['source']['commit_sha'], r'^[a-f0-9]{40}$')
        self.assertFalse(self.catalog['source']['runtime_openapi_verified'])

    def test_all_screens_mapped_without_changing_ui_registry(self):
        mapping = json.loads((ROOT / 'docs/api/screen-api-mapping.json').read_text(encoding='utf-8'))
        numbers = {d['figma_number'] for d in self.designs}
        self.assertEqual(numbers, {s['figma_number'] for s in mapping['screens']})
        self.assertEqual(89, len(mapping['screens']))
        ids = {t['id'] for t in self.catalog['tasks']}
        for task in self.catalog['tasks']:
            self.assertLessEqual(set(task['figma_numbers']), numbers)
            self.assertEqual('proposed', task['mapping_status'])
        for screen in mapping['screens']:
            self.assertLessEqual(set(screen['api_work_ids']), ids)
        missing = next(s for s in mapping['screens'] if s['figma_number'] == '02-1')
        self.assertEqual([], missing['api_work_ids'])

    def test_foundations_exclusions_and_unverified_ios_not_completed(self):
        progress = status.calculate_progress(self.designs, self.catalog)
        for platform in ('android', 'ios'):
            self.assertEqual(69, progress['api'][platform]['total'])
            self.assertEqual(0, progress['api'][platform]['complete'])
            self.assertEqual(0.0, progress['api'][platform]['percent'])
            self.assertTrue(all(t['integration'][platform]['initial_verification'] == 'unverified'
                                for t in self.catalog['tasks']))
        self.assertEqual(3, len(self.catalog['foundation_tasks']))
        self.assertEqual(progress['ui'], status.calculate_progress(self.designs, {'tasks': []})['ui'])

    def test_dependencies_are_registered_and_acyclic(self):
        nodes = {t['id']: t['depends_on'] for t in self.catalog['tasks'] + self.catalog['foundation_tasks']}
        done = set()
        while len(done) < len(nodes):
            ready = {key for key, dependencies in nodes.items() if set(dependencies) <= done}
            self.assertTrue(ready - done, 'Missing dependency or cycle')
            done |= ready

    def test_verified_android_api_updates_only_android_and_deduplicates(self):
        ui = copy.deepcopy(self.designs)
        self.apply()
        self.apply()
        self.assertEqual('complete', self.task['integration']['android']['status'])
        self.assertEqual('not_started', self.task['integration']['ios']['status'])
        self.assertEqual([999001], self.task['integration']['android']['related_prs'])
        self.assertEqual(1, len(self.task['integration']['android']['completion_history']))
        self.assertEqual(ui, self.designs)
        self.assertEqual(1, status.calculate_progress(self.designs, self.catalog)['api']['android']['complete'])

    def test_metadata_generator_accepts_registered_id_but_not_foundation_as_endpoint(self):
        body = (f'작업 종류: API\nAPI 작업 ID: {self.task["id"]}\n' + self.body())
        pull = {**merged_pr(999001, body), 'state': 'open', 'draft': False}
        result = pr_metadata.plan(pull, ['android-app/lib/core/network/api_client.dart'], [],
                                  {'designs': self.designs}, self.catalog)
        self.assertEqual([self.task['id']], result['metadata']['api_work_ids'])
        self.assertEqual(['android'], result['metadata']['platforms'])
        pull['body'] = body.replace(self.task['id'], 'FOUNDATION-NETWORK')
        result = pr_metadata.plan(pull, ['android-app/lib/core/network/api_client.dart'], [],
                                  {'designs': self.designs}, self.catalog)
        self.assertFalse(result['metadata']['completed'])
        self.assertEqual([], result['metadata']['api_work_ids'])

    def test_ci_only_stale_head_main_merge_or_false_cannot_complete(self):
        for body, base in [(self.body(False), 'develop'),
                           (self.body().replace('c' * 40, 'd' * 40), 'develop'),
                           (self.body().replace('실제 API 연동 요청·응답 및 인증 오류 테스트 검증', 'CI 성공'), 'develop'),
                           (self.body(), 'main')]:
            self.setUp()
            self.apply(body, base)
            self.assertNotEqual('complete', self.task['integration']['android']['status'])

    def test_old_ui_and_api_history_survive_catalog_extension(self):
        self.apply()
        old_task = copy.deepcopy(self.task)
        previous = {'designs': copy.deepcopy(self.designs), 'api_tasks': [old_task],
                    'notification_events': ['pr:999001'], 'figma': {'current_version': {'id': 'v1'}}}
        previous['designs'][0]['review_required'] = True
        fresh = catalog()
        status.preserve_previous_progress(self.designs, fresh, previous)
        self.assertEqual('complete', fresh['tasks'][0]['integration']['android']['status'])
        self.assertEqual(old_task['integration']['android']['completion_history'],
                         fresh['tasks'][0]['integration']['android']['completion_history'])
        self.assertTrue(self.designs[0]['review_required'])
        self.assertEqual(['pr:999001'], previous['notification_events'])

    def test_digest_names_verified_api_without_duplicate_or_false_completion(self):
        _, history, applied = self.apply()
        pull = merged_pr(999001, self.body())
        state = {'history': history, 'applied_prs': applied, 'review_items': []}
        previous = {'applied_prs': [20], 'notification_events': ['pr:20']}
        notice = status.build_notification('push', {'ref': 'refs/heads/develop'}, previous, state, [], [pull, pull])
        self.assertEqual([999001], notice['pr_numbers'])
        self.assertEqual([self.task['id']], notice['completed_api_work_ids'])
        self.assertIn('API 연동 완료', notice['details'][0])
        self.assertIn(self.task['id'], notice['details'][0])
        history[0]['completed'] = False
        notice = status.build_notification('push', {'ref': 'refs/heads/develop'}, previous, state, [], [pull])
        self.assertEqual([], notice['completed_api_work_ids'])
        self.assertIn('API 검증 대기', notice['details'][0])
        previous.update(applied_prs=applied, notification_events=['pr:20', 'pr:999001'])
        self.assertEqual('none', status.build_notification('push', {'ref': 'refs/heads/develop'}, previous, state, [], [pull])['kind'])
