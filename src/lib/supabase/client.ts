import type { SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "./database.types";
import { SUPABASE_KEY, SUPABASE_URL } from "./env";

let client: Promise<SupabaseClient<Database>> | undefined;

/**
 * Supabase client for Client Components. The library is loaded on first use,
 * so it isn't part of the JavaScript every page downloads before it becomes
 * interactive. Safe to call repeatedly (the same client is returned).
 */
export function getClient(): Promise<SupabaseClient<Database>> {
  client ??= import("@supabase/ssr").then(({ createBrowserClient }) => createBrowserClient<Database>(SUPABASE_URL, SUPABASE_KEY));
  return client;
}
