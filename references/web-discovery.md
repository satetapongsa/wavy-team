# Web discoverability: SEO, AEO, GEO and AI-agent readiness (`/wavy-team seo`)

Goal: make the user's site findable by search engines, answer engines, and AI agents or crawlers, without spam tactics. Audit what exists, fix what is missing, and report what could not be verified. No tool can guarantee rankings or citations; say so.

## 1. Crawlability and indexing (do first)
- `robots.txt` at the site root: valid, points to the sitemap, does not block pages you want indexed. Do not use it to hide private pages (use auth or `noindex`).
- `sitemap.xml`: canonical URLs only, with accurate `lastmod`, split at 50,000 URLs or 50 MB. Referenced in `robots.txt`.
- One canonical URL per page (`<link rel="canonical">`), consistent trailing slash and https, redirects are 301 not chains.
- Status codes: real 404 for missing pages, no soft 404, no `noindex` left from staging.
- Content is in the HTML the crawler receives. Many AI crawlers do not run JavaScript, so prefer server-rendered or static HTML for key content.
- Speed and stability: Core Web Vitals (LCP, INP, CLS), compressed images, no layout shift.
- Mobile friendly, HTTPS, no intrusive interstitials.

## 2. On-page SEO
- Unique `<title>` (about 50-60 chars) and meta description (about 150-160 chars) per page.
- One `<h1>`, logical heading order, descriptive link text, image `alt` text.
- Clean, readable URLs. Internal links so every important page is reachable within a few clicks.
- `hreflang` for multi-language pages (Thai and English, for example), each pointing back.
- Open Graph and Twitter card tags for link previews.

## 3. Structured data (helps search and AI understand entities)
Use JSON-LD that matches visible content: `Organization`, `WebSite`, `BreadcrumbList`, `Article`, `Product`, `FAQPage`, `SoftwareApplication`, `LocalBusiness` as fits. Validate with the Rich Results Test or Schema.org validator. Never mark up content that is not on the page.

## 4. AEO (answer engine optimization)
- Put a short, direct answer (1-3 sentences) right under a question-style heading, then detail below.
- Use lists, tables and step sequences for how-to and comparison content.
- Cover real questions users ask; keep facts current and dated.
- Add `FAQPage` or `HowTo` markup only where the page really contains them.

## 5. GEO (generative engine optimization) and AI-agent readiness
- Allow or block AI crawlers deliberately in `robots.txt`. Know the difference:
  - Search/answer crawlers (appear in AI answers): `OAI-SearchBot`, `Claude-SearchBot`, `PerplexityBot`
  - Training crawlers: `GPTBot`, `ClaudeBot`, `CCBot`, `Google-Extended` (token), `Applebot-Extended` (token)
  - User-triggered fetchers: `ChatGPT-User`, `Claude-User`
  Ask the user which they want; blocking training does not have to block search visibility. Check each vendor's current docs for names.
- Optionally publish `/llms.txt` (a markdown index of key pages with one-line summaries). It is a proposed convention; not all engines read it, so treat it as low-cost and unproven.
- Make pages quotable: clear claims, named sources, statistics with dates, author and organization identity, an About and Contact page.
- Consistent entity naming across the site, schema `sameAs` links to official profiles.
- Serve clean text versions where practical (for example `.md` alongside key docs pages) and keep content out of images and scripts.
- For agent actions (booking, buying): stable URLs, accessible forms with real labels, no CAPTCHA wall on read-only pages, and an API or `openapi.json` if you want agents to act.

## 6. Verify (only report what was run)
- `curl -sI <url>` for status and headers, `curl -s <url>/robots.txt`, `<url>/sitemap.xml`
- Fetch a page without JavaScript (curl) and confirm the key text is present
- Lighthouse for performance, accessibility and SEO scores
- Structured data validator, search console coverage reports (needs the user's account)
- Log or analytics check for AI crawler hits, if logs exist

## 7. Report
```
Discoverability result
Done and verified: ...
Fixed (before/after): ...
Open (priority, fix): ...
Not verified (needs live site, account or tool): ...
Note: no change here guarantees ranking or AI citation.
```
