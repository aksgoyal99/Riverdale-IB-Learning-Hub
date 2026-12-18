# Riverdale Learning Hub

The school's own IB learning platform (EYP, PYP and MYP): curriculum, classes, units, tasks, gradebook and term grades, student work and portfolio, service learning, attendance, behaviour notes, announcements, reports and a parent view. It is a custom replacement for ManageBac.

## How it is put together

- **Front end:** a single page of plain HTML and JavaScript, no framework and no build tools.
- **Data and logins:** Supabase (project "Managebac"). Everyone signs in with email and password; their role (admin, teacher, student, parent) comes from the `hub_profiles` table.
- **Hosting:** Netlify project `riverdale-ib-learning-hub` (https://riverdale-ib-learning-hub.netlify.app), which publishes the `web/` folder.

## Files

| Path | What it is |
|---|---|
| `index.html` | The main app source (also runs on its own with sample data and a "Viewing as" switcher). |
| `build_web.py` | Turns `index.html` into the Supabase login version at `web/index.html`. |
| `web/index.html` | The page that is published. Generated: edit `index.html`, then run the build. |
| `web/config.js` | Supabase URL and publishable key (safe to be public; access is controlled by row-level security). |
| `sql/01_schema.sql` | Tables and security rules. |
| `sql/02_seed.sql` | Made-up sample school data. |
| `sql/03_test_users.sql` | Six test logins. Passwords are `CHANGE_ME` placeholders; set real ones before running and don't commit them. |
| `netlify.toml` | Tells Netlify to publish `web/` with no build step. |

## Making a change

1. Edit `index.html`.
2. Run `python3 build_web.py` to regenerate `web/index.html`.
3. Open a pull request. Once it is merged to `main`, Netlify publishes it automatically.

All student data in this repository is made up.
