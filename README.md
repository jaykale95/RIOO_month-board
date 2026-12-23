# Month Board

One client’s month (4 reels, 4 statics): tracker, dashboard, read-only client link and a daily Slack reminder.

## Run it
1. Create a Supabase project and run `schema.sql` in the SQL editor.
2. In Authentication, disable new sign-ups, then add team users.
3. Put your Supabase URL, anon key and GA4 ID in `index.html`.
4. Run `npx serve .` locally, or deploy to Vercel.
5. Add GitHub secrets `SUPABASE_URL`, `SERVICE_KEY` (service role) and `SLACK_WEBHOOK`. Run the “Daily reminder” action once to test.

Never commit the service key.

## GA4 events
`status_changed`, `post_approved`, `client_view_opened`, `client_link_copied`

## Next
- Client approve or request changes from the link
- TAT per stage, with time spent waiting
- Multiple clients and role-based access
