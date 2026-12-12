import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import type { TenantOverview } from "../types";
import { TenantDirectoryPanel } from "./TenantDirectoryPanel";

function tenant(overrides: Partial<TenantOverview> = {}): TenantOverview {
  return {
    tenant_id: "qa-active",
    tenant_name: "QA Empresa",
    tenant_slug: "qa-empresa",
    tenant_active: true,
    tenant_status: "activa",
    tenant_type: "company",
    parent_tenant_id: null,
    branch_manager_name: null,
    branch_manager_worker_id: null,
    plan_code: null,
    plan_name: null,
    subscription_status: null,
    isolation_mode: null,
    deployment_status: null,
    max_users: null,
    member_count: 3,
    ...overrides,
  };
}

function setup(overrides: Partial<React.ComponentProps<typeof TenantDirectoryPanel>> = {}) {
  const props = {
    tenants: [tenant()],
    branding: [],
    showTrash: false,
    busy: false,
    enteringTenantId: null,
    onCreateTenant: vi.fn(),
    onToggleTrash: vi.fn(),
    onConfigureTenant: vi.fn(),
    onOpenOnboarding: vi.fn(),
    onOpenClone: vi.fn(),
    onEditTenant: vi.fn(),
    onSetTenantLifecycle: vi.fn(),
    onEnterCompany: vi.fn(),
    ...overrides,
  };
  render(<TenantDirectoryPanel {...props} />);
  return props;
}

describe("TenantDirectoryPanel callback contract", () => {
  it("forwards configuration using the tenant id", () => {
    const current = tenant();
    const onConfigureTenant = vi.fn();
    setup({ tenants: [current], onConfigureTenant });
    fireEvent.click(screen.getByRole("button", { name: "Configurar" }));
    expect(onConfigureTenant).toHaveBeenCalledExactlyOnceWith(current.tenant_id);
  });

  it.each([
    ["Bienvenida", "onOpenOnboarding"],
    ["Clonar", "onOpenClone"],
    ["Editar", "onEditTenant"],
    ["Entrar", "onEnterCompany"],
  ] as const)("forwards %s to the original tenant callback", (label, callback) => {
    const current = tenant();
    const handler = vi.fn();
    setup({ tenants: [current], [callback]: handler });
    fireEvent.click(screen.getByRole("button", { name: label }));
    expect(handler).toHaveBeenCalledExactlyOnceWith(current);
  });

  it("forwards creation without arguments", () => {
    const onCreateTenant = vi.fn();
    setup({ onCreateTenant });
    fireEvent.click(screen.getByRole("button", { name: "Nueva empresa" }));
    expect(onCreateTenant).toHaveBeenCalledExactlyOnceWith();
  });

  it("keeps both directory filters controlled by the coordinator", () => {
    const onToggleTrash = vi.fn();
    setup({ onToggleTrash });
    fireEvent.click(screen.getByRole("button", { name: /Papelera/ }));
    fireEvent.click(screen.getByRole("button", { name: /Empresas/ }));
    expect(onToggleTrash.mock.calls).toEqual([[true], [false]]);
  });

  it.each([
    [true, "Pausar sistema", "suspendida"],
    [false, "Reactivar sistema", "activa"],
  ] as const)("preserves lifecycle target when active is %s", (active, label, status) => {
    const current = tenant({ tenant_active: active });
    const onSetTenantLifecycle = vi.fn();
    setup({ tenants: [current], onSetTenantLifecycle });
    fireEvent.click(screen.getByRole("button", { name: label }));
    expect(onSetTenantLifecycle).toHaveBeenCalledExactlyOnceWith(current, status);
  });

  it("archives the selected live tenant, not an archived sibling", () => {
    const current = tenant();
    const archived = tenant({
      tenant_id: "qa-trash",
      tenant_status: "cortada",
      tenant_active: false,
    });
    const onSetTenantLifecycle = vi.fn();
    setup({ tenants: [current, archived], onSetTenantLifecycle });
    fireEvent.click(screen.getByRole("button", { name: "Mover a papelera" }));
    expect(onSetTenantLifecycle).toHaveBeenCalledExactlyOnceWith(current, "cortada");
  });

  it("restores only the archived tenant from the trash", () => {
    const archived = tenant({
      tenant_id: "qa-trash",
      tenant_status: "cortada",
      tenant_active: false,
    });
    const onSetTenantLifecycle = vi.fn();
    setup({ tenants: [tenant(), archived], showTrash: true, onSetTenantLifecycle });
    fireEvent.click(screen.getByRole("button", { name: "Restaurar" }));
    expect(onSetTenantLifecycle).toHaveBeenCalledExactlyOnceWith(archived, "activa");
  });

  it("does not dispatch mutations while busy", () => {
    const onEditTenant = vi.fn();
    const onOpenClone = vi.fn();
    const onOpenOnboarding = vi.fn();
    const onSetTenantLifecycle = vi.fn();
    const onEnterCompany = vi.fn();
    setup({
      busy: true,
      onEditTenant,
      onOpenClone,
      onOpenOnboarding,
      onSetTenantLifecycle,
      onEnterCompany,
    });
    for (const label of [
      "Editar",
      "Clonar",
      "Bienvenida",
      "Pausar sistema",
      "Mover a papelera",
      "Entrar",
    ]) {
      fireEvent.click(screen.getByRole("button", { name: label }));
    }
    for (const handler of [
      onEditTenant,
      onOpenClone,
      onOpenOnboarding,
      onSetTenantLifecycle,
      onEnterCompany,
    ]) {
      expect(handler).not.toHaveBeenCalled();
    }
  });

  it("does not enter an inactive company", () => {
    const onEnterCompany = vi.fn();
    setup({ tenants: [tenant({ tenant_active: false })], onEnterCompany });
    fireEvent.click(screen.getByRole("button", { name: "Entrar" }));
    expect(onEnterCompany).not.toHaveBeenCalled();
  });
});
