-- Signed-in users could file reports as someone else, and mark their own reports as verified.
-- New reports must be their own and pending. They can edit their own only while pending.
-- The expert review policy is unchanged.
alter policy "Authenticated users can insert reports" on public.reports
  to authenticated
  with check ((select auth.uid()) = user_id and status = 'pending');
alter policy "Users can update their own notes" on public.reports
  to authenticated
  using ((select auth.uid()) = user_id and status = 'pending')
  with check ((select auth.uid()) = user_id and status = 'pending');
