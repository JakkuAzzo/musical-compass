# Shared storage deployment

1. Create a new Supabase Free project at https://supabase.com/dashboard. Do not upgrade to a paid plan. Free projects can pause after inactivity; resume in the dashboard.
2. In SQL Editor, run setup.sql once in the new project. Enable the Data API for public schema.
3. In Authentication settings disable public signups and anonymous sign-ins. In Authentication > Users create two separate email/password users (confirm email manually if appropriate). Give each person their own password privately. Copy their UUIDs.
4. In SQL Editor run: INSERT INTO public.compass_members (user_id) VALUES ('FIRST_USER_UUID'), ('SECOND_USER_UUID'); Replace placeholders with actual UUIDs.
5. Edit shared-config.js: set url to the HTTPS project URL (https://PROJECT_REF.supabase.co) and key to the sb_publishable_ key from project settings. Never use service_role, secret keys, passwords or access tokens in GitHub. Only the project URL and publishable key belong in frontend code.
6. Review and merge shared-storage into main. Keep GitHub Pages serving main/root as before. Open the existing Pages URL and expand Shared research collection.
7. On each browser with historical entries, export CSV before signing in. Sign in as the actual contributor, click Import local entries and confirm. Import copies rather than deletes the original musicCompassV1 records. Retrying as the same account ignores previously imported IDs; identical ratings with different legacy IDs or accounts remain separate observations. Existing entries without valid fields must be corrected in local mode first.
8. Refresh shared entries to retrieve changes from another device. Sign out to return to the independent local collection. Sessions are memory-only; sign in again after refresh or expiry. Shared changes require network access; failed writes are reported rather than silently stored as local entries. If a write succeeds but refresh fails, refresh before retrying.
9. Export shared CSV regularly (free plan has no automatic backups). Shared CSV includes contributor UUID, record ID, illustrative flag, creation time and version; do not publish the contributor identifiers without agreement. Illustrative examples should be excluded from measured research. Examples button remains available in local mode.

## Acceptance checks (perform before relying on the dataset)
- Test on two separate browser profiles: A adds a rating, B refreshes and sees it, B can add a separate rating for the same song.
- A can edit/delete A's own rating; B cannot modify it. Open two tabs as A, edit the same record in both, and verify the stale write is rejected.
- Unauthenticated and non-member accounts cannot read or change the table. Check with Supabase's API and a third test user.
- Submit out-of-range coordinates directly via API and verify rejection.
- Import twice as the same account; verify row count is unchanged on retry and local data is retained.
- Verify export includes all shared rows, negative numeric ratings remain numeric, and text starting with spreadsheet formula characters is escaped.
- Disconnect network and test failed writes; reconnect and refresh. Test sign out and session expiry.
- Verify mobile layout, graph rotation, filtering, axis help and research links.

## Operational notes
Public visitors can continue using the local compass without sign-in. Only explicitly allowlisted accounts can read shared ratings. Each contributor can change their own rows only. No realtime subscription or offline write queue is included; use Refresh shared entries. Removing a membership row revokes shared access immediately at the database policy layer. Export before deleting users or records. Schema setup and live two-account tests are not yet performed.
