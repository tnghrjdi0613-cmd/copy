# Flowmate Team Planner

Korean team planner for weekly tasks, attendance, ESHG issues, KPI tracking, equipment yield, calendar events, and a shared Gomoku board.

## Supabase setup

The app uses Supabase Auth, Postgres, and Realtime. Each repository deployment is one shared team.

1. Create a Supabase project.
2. In **SQL Editor**, run [`supabase/schema.sql`](./supabase/schema.sql).
3. In **Authentication → Users**, create an email/password account for each team member. Keep public sign-ups disabled.
4. Add each created user to `team_members` from the SQL Editor. Replace the email for each user:

   ```sql
   insert into public.team_members (user_id, email)
   select id, email from auth.users where email = 'person@example.com'
   on conflict (user_id) do update set email = excluded.email;
   ```

5. In [`config.js`](./config.js), set `supabaseUrl` and `supabaseAnonKey` using the project's API URL and **anon/publishable** key.
   Never put a `service_role` or secret key in this public repository. Row-level security in the SQL schema restricts data to `team_members`.
6. Commit `config.js` and wait for GitHub Pages to redeploy. Sign in with an invited account.

The first team member to sign in initializes the shared planner. If that browser has older local planner data, it is imported; otherwise the sample data is used. Later changes are stored in Supabase and broadcast to connected team members.

## GitHub Pages

In repository **Settings → Pages**, choose **Deploy from a branch**, select `main` and `/(root)`, then save.
