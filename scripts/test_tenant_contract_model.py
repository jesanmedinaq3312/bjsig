"""Offline contract model for tenant/RUT visibility.

This intentionally does NOT execute PostgreSQL RLS, Supabase Auth/JWT, or any
migration. Passing tests are not evidence that the remote policies are applied
or behave correctly. All fixture data is synthetic and kept in SQLite memory.
"""

from __future__ import annotations

import sqlite3
import unittest
from dataclasses import dataclass, field


@dataclass(frozen=True)
class Actor:
    role: str
    active_tenant_id: str | None
    worker_rut: str | None = None
    authorized_tenants: frozenset[str] = field(default_factory=frozenset)


def normalize_rut(value: str | None) -> str:
    if value is None:
        return ""
    return "".join(char for char in value.upper() if char not in ".-" and not char.isspace())


def visible_assignments(
    connection: sqlite3.Connection,
    actor: Actor,
    *,
    requested_tenant_id: str | None = None,
    requested_worker_rut: str | None = None,
) -> list[tuple[str, str, str, int]]:
    """Return rows allowed by the model; request filters can only narrow scope."""
    tenant_id = actor.active_tenant_id
    if not tenant_id or tenant_id not in actor.authorized_tenants:
        return []

    if requested_tenant_id is not None and requested_tenant_id != tenant_id:
        return []

    if actor.role == "worker":
        own_rut = normalize_rut(actor.worker_rut)
        if not own_rut:
            return []
        if requested_worker_rut is not None and normalize_rut(requested_worker_rut) != own_rut:
            return []
    elif actor.role not in {"admin", "company_owner", "human_resources", "developer", "superadmin"}:
        return []

    rows = connection.execute(
        """SELECT assignment_id, tenant_id, worker_rut, active
           FROM shift_assignments
           WHERE tenant_id = ?
           ORDER BY assignment_id""",
        (tenant_id,),
    ).fetchall()

    if actor.role == "worker":
        own_rut = normalize_rut(actor.worker_rut)
        rows = [row for row in rows if normalize_rut(row[2]) == own_rut]

    if requested_worker_rut is not None:
        request_rut = normalize_rut(requested_worker_rut)
        rows = [row for row in rows if normalize_rut(row[2]) == request_rut]

    return rows


class TenantContractModelTests(unittest.TestCase):
    def setUp(self) -> None:
        self.connection = sqlite3.connect(":memory:")
        self.connection.execute(
            """CREATE TABLE shift_assignments (
                   assignment_id TEXT PRIMARY KEY,
                   tenant_id TEXT NOT NULL,
                   worker_rut TEXT,
                   active INTEGER NOT NULL
               )"""
        )
        self.connection.executemany(
            "INSERT INTO shift_assignments VALUES (?, ?, ?, ?)",
            [
                ("a1-active", "tenant-a", "11.111.111-1", 1),
                ("a1-inactive", "tenant-a", "11111111-1", 0),
                ("a2-active", "tenant-a", "22.222.222-2", 1),
                ("b1-active", "tenant-b", "33.333.333-3", 1),
            ],
        )
        self.connection.commit()

    def tearDown(self) -> None:
        self.connection.close()

    def ids(self, rows: list[tuple[str, str, str, int]]) -> list[str]:
        return [row[0] for row in rows]

    def test_worker_reads_only_own_rows_in_active_tenant(self) -> None:
        actor = Actor("worker", "tenant-a", "11111111-1", frozenset({"tenant-a"}))
        self.assertEqual(
            self.ids(visible_assignments(self.connection, actor)),
            ["a1-active", "a1-inactive"],
        )

    def test_worker_cannot_read_another_worker_in_same_tenant(self) -> None:
        actor = Actor("worker", "tenant-a", "11111111-1", frozenset({"tenant-a"}))
        rows = visible_assignments(self.connection, actor, requested_worker_rut="22.222.222-2")
        self.assertEqual(self.ids(rows), [])

    def test_worker_cannot_expand_scope_by_changing_tenant_filter(self) -> None:
        actor = Actor("worker", "tenant-a", "11111111-1", frozenset({"tenant-a"}))
        rows = visible_assignments(self.connection, actor, requested_tenant_id="tenant-b")
        self.assertEqual(self.ids(rows), [])

    def test_worker_b_reads_only_own_rows(self) -> None:
        actor = Actor("worker", "tenant-b", "33.333.333-3", frozenset({"tenant-b"}))
        self.assertEqual(self.ids(visible_assignments(self.connection, actor)), ["b1-active"])

    def test_worker_without_tenant_or_rut_sees_nothing(self) -> None:
        missing_tenant = Actor("worker", None, "11111111-1", frozenset({"tenant-a"}))
        missing_rut = Actor("worker", "tenant-a", None, frozenset({"tenant-a"}))
        self.assertEqual(self.ids(visible_assignments(self.connection, missing_tenant)), [])
        self.assertEqual(self.ids(visible_assignments(self.connection, missing_rut)), [])

    def test_rut_formatting_is_normalized_without_crossing_identity(self) -> None:
        actor = Actor("worker", "tenant-a", "11.111.111-1", frozenset({"tenant-a"}))
        self.assertEqual(
            self.ids(visible_assignments(self.connection, actor)),
            ["a1-active", "a1-inactive"],
        )
        rows = visible_assignments(self.connection, actor, requested_worker_rut="22.222.222-2")
        self.assertEqual(self.ids(rows), [])

    def test_admin_a_cannot_jump_to_tenant_b(self) -> None:
        actor = Actor("admin", "tenant-a", authorized_tenants=frozenset({"tenant-a"}))
        self.assertEqual(
            self.ids(visible_assignments(self.connection, actor)),
            ["a1-active", "a1-inactive", "a2-active"],
        )
        self.assertEqual(
            self.ids(visible_assignments(self.connection, actor, requested_tenant_id="tenant-b")),
            [],
        )

    def test_developer_can_read_assigned_tenant_only(self) -> None:
        assigned = Actor("developer", "tenant-a", authorized_tenants=frozenset({"tenant-a"}))
        unassigned = Actor("developer", "tenant-b", authorized_tenants=frozenset({"tenant-a"}))
        self.assertEqual(
            self.ids(visible_assignments(self.connection, assigned)),
            ["a1-active", "a1-inactive", "a2-active"],
        )
        self.assertEqual(self.ids(visible_assignments(self.connection, unassigned)), [])

    def test_superadmin_context_switch_is_explicit_and_tenant_scoped(self) -> None:
        allowed = frozenset({"tenant-a", "tenant-b"})
        actor_a = Actor("superadmin", "tenant-a", authorized_tenants=allowed)
        actor_b = Actor("superadmin", "tenant-b", authorized_tenants=allowed)
        self.assertEqual(
            self.ids(visible_assignments(self.connection, actor_a)),
            ["a1-active", "a1-inactive", "a2-active"],
        )
        self.assertEqual(self.ids(visible_assignments(self.connection, actor_b)), ["b1-active"])

    def test_unknown_role_sees_nothing(self) -> None:
        actor = Actor("guest", "tenant-a", authorized_tenants=frozenset({"tenant-a"}))
        self.assertEqual(self.ids(visible_assignments(self.connection, actor)), [])

    def test_inactive_assignment_is_not_filtered_by_the_rls_contract(self) -> None:
        actor = Actor("worker", "tenant-a", "11111111-1", frozenset({"tenant-a"}))
        rows = visible_assignments(self.connection, actor)
        active_by_id = {row[0]: row[3] for row in rows}
        self.assertEqual(active_by_id, {"a1-active": 1, "a1-inactive": 0})


if __name__ == "__main__":
    unittest.main(verbosity=2)
