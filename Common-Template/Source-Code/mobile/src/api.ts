export type RouteStop = {
  id: number;
  name: string;
  address: string;
};

export async function planRoute(origin: RouteStop, stops: RouteStop[]) {
  const baseUrl = process.env.EXPO_PUBLIC_API_BASE_URL;
  if (!baseUrl) return stops;

  const response = await fetch(`${baseUrl}/routes/plan`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ origin, stops }),
  });
  if (!response.ok) throw new Error('Route planning failed');
  const result = (await response.json()) as { ordered_stops: RouteStop[] };
  return result.ordered_stops;
}
