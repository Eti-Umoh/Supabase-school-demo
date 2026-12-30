import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { logout } from "../login/actions";

export default async function PupilsPage() {
  const supabase = await createClient();

  // 1. Who is logged in? If nobody, send them to the login page.
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) redirect("/login");

  // 2. Ask for ALL pupils. Note: there is no "where school = ..." here.
  const { data: pupils, error } = await supabase
    .from("pupils")
    .select("id, full_name, class_name, schools(name)")
    .order("full_name");

  if (error) {
    return <p className="p-6 text-red-600">Error: {error.message}</p>;
  }

  const schoolName =
    (pupils?.[0]?.schools as unknown as { name: string } | null)?.name ??
    "No school";

  return (
    <main className="mx-auto mt-16 max-w-2xl p-6">
      <div className="mb-6 flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-semibold">{schoolName}</h1>
          <p className="text-sm text-gray-500">Logged in as {user.email}</p>
        </div>
        <form action={logout}>
          <button className="rounded border px-3 py-1">Log out</button>
        </form>
      </div>

      <table className="w-full text-left">
        <thead>
          <tr className="border-b">
            <th className="py-2">Pupil</th>
            <th className="py-2">Class</th>
          </tr>
        </thead>
        <tbody>
          {pupils?.map((p) => (
            <tr key={p.id} className="border-b">
              <td className="py-2">{p.full_name}</td>
              <td className="py-2">{p.class_name}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <p className="mt-4 text-sm text-gray-500">
        {pupils?.length ?? 0} pupils visible to you
      </p>
    </main>
  );
}