# Sama Fathi — Portfolio

Persian RTL personal portfolio, hosted as a static site on GitHub Pages.

## Files
- `index.html`: public portfolio
- `admin.html`: sign-in protected content manager
- `site-config.js`: public Supabase URL and anon key
- `supabase.sql`: database, access policies and image bucket setup

## Publish with GitHub Pages
1. Open repository Settings → Pages.
2. Under Build and deployment choose **Deploy from a branch**.
3. Select branch **main**, folder **/(root)**, then Save.
4. The site URL will be `https://sana-2101.github.io/sama-portfolio/`.

## Enable the online admin
1. Create a Supabase project.
2. Open SQL Editor and run all of `supabase.sql`.
3. In Authentication → Users, create the administrator account (email + password).
4. Copy that user's UUID, then run the final commented INSERT in the SQL file after replacing the placeholder with the UUID.
5. In Project Settings → API, copy the Project URL and the **anon/public** key. Put them in `site-config.js`.
6. Commit the updated `site-config.js` to GitHub.
7. Open `/admin.html` on your published website and sign in.

The anon/public key is intended for browser use. **Never** put the Supabase service_role key in this repository. Row Level Security policies restrict edits to the UUID registered in `admin_users`.

## Notes
- Public content is loaded from Supabase; edits made in admin appear on the public page without editing HTML.
- The initial resume content is included in the homepage. Once Supabase is configured, new records are managed from the admin panel.
- Project URLs that were truncated in the provided resume have deliberately not been guessed. Only the complete BoilerPars URL is linked.
- Image uploads are limited to 5 MB and common web image formats.
