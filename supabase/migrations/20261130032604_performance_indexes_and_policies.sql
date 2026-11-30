-- Cover foreign keys used by joins and by cascading deletes.
create index if not exists messages_sender_idx on public.messages (sender_id);
create index if not exists profiles_school_idx on public.profiles (school_id);
create index if not exists reports_listing_idx on public.reports (listing_id);
create index if not exists reports_reported_user_idx on public.reports (reported_user_id);
create index if not exists reports_reporter_idx on public.reports (reporter_id);
create index if not exists school_email_domains_school_idx on public.school_email_domains (school_id);

-- One SELECT policy per table instead of two overlapping ones (each extra
-- permissive policy is evaluated for every row).
drop policy "active listings are public" on public.listings;
drop policy "sellers see own listings" on public.listings;
create policy "listings are visible" on public.listings
  for select to anon, authenticated
  using ((status = 'active' and expires_at > now()) or seller_id = (select auth.uid()));

-- Photos are readable whenever their listing is (that covers a seller's own
-- listings too), so the sellers' policy only needs to cover writes.
drop policy "sellers manage own photos" on public.listing_photos;
create policy "sellers add own photos" on public.listing_photos
  for insert to authenticated
  with check (exists (select 1 from public.listings l where l.id = listing_id and l.seller_id = (select auth.uid())));
create policy "sellers update own photos" on public.listing_photos
  for update to authenticated
  using (exists (select 1 from public.listings l where l.id = listing_id and l.seller_id = (select auth.uid())))
  with check (exists (select 1 from public.listings l where l.id = listing_id and l.seller_id = (select auth.uid())));
create policy "sellers delete own photos" on public.listing_photos
  for delete to authenticated
  using (exists (select 1 from public.listings l where l.id = listing_id and l.seller_id = (select auth.uid())));
