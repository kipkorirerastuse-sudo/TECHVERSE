TECHVERSE 2.0 — setup and deployment
====================================

The original TECHVERSE navy, cyan and purple design and layout are preserved.
WhatsApp remains 0708714439, Instagram is @justerror35 and TikTok is
@just.error51. The project works as a static site without backend setup;
shared reviews, newsletter, admin data and analytics require Supabase.
AI replies require the included secure Netlify function and an API key.

LOCAL PREVIEW
-------------
Use a local web server (for example, VS Code Live Server) and open index.html.
Service workers and PWA installation require HTTPS or localhost. The chat
function is only available after deploying with Netlify Functions.

SHARED DATA AND ADMIN DASHBOARD (SUPABASE)
-----------------------------------------
1. Create a Supabase project.
2. In SQL Editor, run supabase-setup.sql.
3. In Authentication > Users, create the site owner's account. Copy that
   user's UUID and run the final INSERT statement shown at the bottom of the
   SQL file, replacing the placeholder. This grants dashboard access.
4. In Project Settings > API, copy the Project URL and publishable (or legacy
   anon) key. Put them in config.js as supabaseUrl and supabaseAnonKey.
   Never put a Supabase secret/service-role key in config.js.
5. Deploy again. Visitors can submit reviews, which remain hidden until
   approved in the Admin dashboard. Newsletter addresses are stored centrally.

AI CHAT ASSISTANT (NETLIFY)
--------------------------
1. Deploy the full project folder through a Git-connected Netlify site or
   Netlify CLI so the netlify/functions/chat.mjs function is built and deployed.
2. In Netlify site environment variables, add OPENAI_API_KEY. Optionally set
   OPENAI_MODEL to a model available to your OpenAI account. Keep this key
   private; never add it to config.js or commit it to a repository.
3. The chat endpoint is /.netlify/functions/chat. Without the environment
   variable, the assistant displays a setup message and the site still works.

DEPLOY AS A PWA
---------------
1. Deploy the project folder, including icons/, netlify/, netlify.toml,
   config.js, manifest.webmanifest and service-worker.js.
2. Use HTTPS. Netlify can host the static site and the chat function together.
3. Visit the deployed site once online so the app shell is cached. Use the
   browser's Install app / Add to Home Screen option.
4. When a new service-worker version is detected, the site offers to reload.
   Increase CACHE_NAME in service-worker.js whenever you release a change.

FEATURE NOTES
-------------
- Reviews are shared when Supabase is configured; new shared reviews need
  admin approval. Without it, visitor-added reviews remain on that device.
- Newsletter subscriptions are shared when Supabase is configured. The
  dashboard lists subscribers; there is no email campaign sender included.
- Visitor analytics count page visits in Supabase (one per browser tab session).
  They do not identify unique people or provide a charting/reporting service.
- The three project demos are simulations; the bank demo handles no real funds,
  the tracker does not request location, and the speed demo measures response
  time rather than full connection bandwidth.
- News cards include links to external publisher coverage. Admins can publish
  additional linked cards from the dashboard.
- The AI key stays on Netlify's server. Do not expose it to website visitors.
- Social links: WhatsApp https://wa.me/254708714439
  Instagram https://www.instagram.com/justerror35/
  TikTok https://www.tiktok.com/@just.error51
