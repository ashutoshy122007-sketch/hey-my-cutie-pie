# Hey, My Cutie Pie! 💙

A small, static New Year diary website. GitHub Pages serves `index.html` directly.

## Deploy with GitHub Pages

1. Push this folder to a GitHub repository.
2. In the repository, open **Settings → Pages**.
3. Under **Build and deployment**, choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
4. Wait for the Pages deployment to finish. The site URL appears in **Settings → Pages**.

## Supabase answer tracking

The page is configured with the Supabase project URL and its public publishable key. It records every YES/NO button click, timestamp, and random browser ID, including repeated clicks and changing from NO to YES. It does not collect page views or names.

Before answers can be saved:

1. Open the Supabase project's **SQL Editor**.
2. Run [`tracking-schema.sql`](./tracking-schema.sql) to create or update the `responses` table and enable its restricted insert policy. The script migrates the earlier one-response-per-browser table without deleting existing rows.
3. Check submitted answers in **Table Editor → responses**.

The key in `index.html` is a public client key. Never put a database password or `service_role`/secret key in this site or in GitHub.
