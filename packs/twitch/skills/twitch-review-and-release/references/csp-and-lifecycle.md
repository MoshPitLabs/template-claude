# CSP, guidelines and life cycle

Checked against dev.twitch.tv on 2026-12-01.

## Content Security Policy (https://dev.twitch.tv/docs/extensions/#restrictions-on-content; https://dev.twitch.tv/docs/extensions/life-cycle/#asset-hosting)

- Configured only in the developer console; `<meta>` tags may not set it.
- Console allowlists: "Allowlist for Image Domains", "Allowlist for Media Domains", "Allowlist for URL Fetching Domains". The Capabilities tab also has "Allowlist URLs", "Allowlisted Panel URLs" and "Allowlist Config URLs" (life-cycle/#capabilities).
- Directives documented: `default-src` (extension files and the Helper), `script-src` (extension files, Helper, Google Analytics), `connect-src`, `img-src` (includes the Twitch image CDN `https://static-cdn.jtvnw.net`), `media-src`, `style-src`, `font-src`; `frame-src` and `block-all-mixed-content` not allowed; the example also sets `frame-ancestors`. The two pages show different example policies (life-cycle uses broader `img-src` and `connect-src`); trust the console's effective policy.
- No inline scripts without a nonce or hash; no iframes; HTTPS or WSS to external sources such as the EBS; fonts and scripts hosted in the extension files except Google Fonts and Google Analytics; with Webpack and local fonts use a file loader.
- Iframe sandbox: `allow-forms allow-scripts allow-same-origin allow-popups allow-popups-to-escape-sandbox`.
- Change log 2026-07-31: updated Google Analytics URLs in `connect-src`, `script-src`, `img-src`; `blob:` added to `connect-src`; Twitch image CDN added to `img-src`.

## Guidelines (https://dev.twitch.tv/docs/extensions/guidelines-and-policies/)

1.1 review channels must be live during review; 1.3 insufficient testing instructions fail review; 2.1 no Flash; 2.2 no iframes; 2.4 audio only with volume controls, muted by default; 2.5 human-readable JavaScript; 2.6 libraries not combined into minified or obfuscated files; 2.8 all front-end HTML, CSS and JavaScript in the zip; 2.9 Helper first script in all HTML files; 2.12 list every URL the front end fetches with each submission; 3.2 mobile initial load from the CDN ≤ 1 MB; 4.2 describe chat interaction; 4.3 no Twitch name, branding, logo, global emotes or Glitch; 4.4 no advertising or sponsorship; 4.6 visible off-site indicator; 7.1 user content only after Twitch ID access.

## Life cycle (https://dev.twitch.tv/docs/extensions/life-cycle/)

- Local Test: every version starts here; assets come from the testing base URI (HTTPS, ends with `/`, default `https://localhost:8080/`); visible to the test list.
- Hosted Test: assets uploaded as a `.zip` (Files > Upload Version) to the Twitch CDN; to change version details, return to Local Test. The zip "cannot contain executable formats or files other than assets required to run the Extension" (#files).
- Review: one version at a time, 8–14 days, resubmitting resets the queue place. Pending Action: fix and resubmit without a new version. Rejected: terminal, client ID permanently revoked. Approved: release any time; returning to test means another full review. Released: live, cannot be updated; the prior release becomes Deprecated and installs upgrade immediately.
- Console images: logo 100x100 PNG, taskbar icon 24x24 PNG (component), discovery 300x200 PNG, screenshots 1024x768 4:3 under 10 MB.

## Tooling status

The Developer Rig reached end of support (change log 2023-03-15); test with Local Test and Hosted Test on a test channel. The Twitch CLI documents no extension commands.
