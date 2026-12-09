# RK² — rksqr.com

A single-file static rebuild of rksqr.com: no WordPress, no build step. Host it on GitHub Pages.

## Setup

```bash
chmod +x fetch-assets.sh
./fetch-assets.sh        # downloads images and PDFs from the live site, converts renders to WebP
git add . && git commit -m "RK² static site" && git push
```

Then go to **Settings → Pages**, choose your branch and `/ (root)`, and set the custom domain `rksqr.com`.

## Structure

```
index.html            all markup, CSS and JS
assets/img/           WebP renders (…-1200.webp / …-2400.webp), logo.png
assets/icons/         amenity icons
assets/docs/          rk2-brochure.pdf, rk2-floor-plans.pdf
assets/src/           original downloads (ignored by git)
```

## Configuration

Edit the `CONFIG` object at the top of the `<script>` in `index.html`:

| Key | Purpose |
|---|---|
| `FORM_ENDPOINT` | URL that receives the enquiry as a JSON POST (Formspree, Web3Forms, a Google Apps Script web app, or a Cloudflare Worker that writes to Baserow). When it's empty, the success screen hands the lead off to WhatsApp with the message already filled in. |
| `WHATSAPP` | Number used for WhatsApp links |
| `PDFS` | Brochure and floor-plan sources for the viewer |
| `YT_ID`, `YT_END` | Background film and the second where it stops |

To replace a PDF, drop the new file into `assets/docs/` with the same name.

## Analytics

The page pushes these events to `window.dataLayer`, so GTM/GA4 can pick them up: `enquiry_open`, `enquiry_step`, `generate_lead`, `pdf_open`, `video_play`, `amenity_open`, `promo_shown`.
