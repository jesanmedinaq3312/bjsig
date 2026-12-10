import { getRouteApi } from "@tanstack/react-router";
import { PublicModuleDetail } from "@/components/public/PublicModuleDetail";

const Route = getRouteApi("/modulos/$slug");

export function ModulePage() {
  const module = Route.useLoaderData();
  return <PublicModuleDetail module={module} />;
}
