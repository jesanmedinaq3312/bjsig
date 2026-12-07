import { getRouteApi } from "@tanstack/react-router";
import { PublicLanding } from "@/views/PublicLanding";

const Route = getRouteApi("/");

export function HomePage() {
  const { landing } = Route.useLoaderData();
  return <PublicLanding initialLanding={landing} />;
}
