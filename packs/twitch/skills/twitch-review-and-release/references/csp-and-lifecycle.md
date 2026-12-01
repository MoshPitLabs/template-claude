# CSP, guidelines and life cycle

Checked against dev.twitch.tv on 2026-12-01.

## Content Security Policy (https://dev.twitch.tv/docs/extensions/#restrictions-on-content; https://dev.twitch.tv/docs/extensions/life-cycle/#asset-hosting)

- Configured only in the developer console; `<meta>` tags may not set it.
- Console allowlists: "Allowlist for Image Domains", "Allowlist for Media Domains", "Allowlist for URL Fetching Domains". The Capabilities tab also has "Allowlist URLs", "Allowlisted Panel URLs" and "Allowlist Config URLs" (life-cycle/#capabilities).
- Directives documented: `default-src` (extension files and the Helper), `script-src` (extension files, Helper, Google Analytics), `connect-src`, `img-src` (includes the Twitch image CDN `https://static-cdn.jtvnw.net`), `media-src`, `style-src`, `font-src`; Twitch's CSP enforces `block-all-mixed-content` (no insecure HTTP subresources) and disallows `frame-src` (no embedded iframes); the example also sets `frame-ancestors`. The two pages show different example policies (life-cycle uses broader `img-src` and `connect-src`); trust the console's effective policy.
- No inline scripts without a nonce or hash; no iframes; HTTPS or WSS to external sources such as the EBS; fonts and scripts hosted in the extension files except Google Fonts and Google Analytics; with Webpack and local fonts use a file loader.
- Iframe sandbox: `allow-forms allow-scripts allow-same-origin allow-popups allow-popups-to-escape-sandbox`.
- Change log 2026-07-31: updated Google Analytics URLs in `connect-src`, `script-src`, `img-src`; `blob:` added to `connect-src`; Twitch image CDN added to `img-src`.

## Guidelines (https://dev.twitch.tv/docs/extensions/guidelines-and-policies/)

1.1 review channels must be live during review; 1.3 insufficient testing instructions fail review; 2.1 no Flash; 2.2 no iframes; 2.3 no keyboard shortcuts to power functionality; 2.4 audio only with volume controls, muted by default; 2.5 human-readable JavaScript; 2.6 libraries not combined into minified or obfuscated files; 2.7 validate and process dynamic AJAX data before DOM injection; 2.8 all front-end HTML, CSS and JavaScript in the zip; 2.9 Helper first script in all HTML files; 2.10 components must not duplicate frame UI (minimize/close, title bar); 2.11 components must utilize the entire iframe; 2.12 list every URL the front end fetches with each submission; 2.13 public hosted domains must have a unique identifier or use a private domain; 3.2 mobile initial load from the CDN ≤ 1 MB; 3.3 mobile load < 3 s at ~500 Kb/s; 3.4 mobile displays all elements within stream chat viewport in portrait and landscape; 3.5 mobile must comply with §4.7 of the Apple Review Guidelines; 4.2 describe chat interaction; 4.3 no Twitch name, branding, logo, global emotes or Glitch; 4.4 no advertising or sponsorship; 4.6 off-site links may not point to sites replicating Twitch functionality (4.6.1), must have a visible indicator (4.6.2), and may not point to commerce sites except Twitch/Amazon or as allowed in 4.9 (4.6.3); 4.8 no viewer third-party software downloads; 4.9 no product branding except an allowlisted broadcaster's own brand or "powered by X" for the developer/underlying tech; 4.11 no NFTs; 5.2 no exchanging items for money/other commerce instruments (loyalty points or Bits only); 5.4 no commerce instruments for charity donations; 6.2 prohibited Bits uses; 6.4–6.5 banned Bits wording ("cheering", "donation", "support", "purchase", "buy", "spend", "insert"); 7.1 user content only after Twitch ID access; 7.2 broadcasters must be able to review and approve/reject image or audio-visual user content; 7.3 clearly display the submitter's Twitch username; 7.4 broadcasters must be able to remove published user content.

## Life cycle (https://dev.twitch.tv/docs/extensions/life-cycle/)

- Local Test: every version starts here; assets come from the testing base URI (HTTPS, ends with `/`, default `https://localhost:8080/`); visible to the test list.
- Hosted Test: assets uploaded as a `.zip` (Files > Upload Version) to the Twitch CDN, with the files bundled directly at the archive root rather than inside a parent folder (https://dev.twitch.tv/docs/extensions/#package-your-extension); to change version details, return to Local Test. The zip "cannot contain executable formats or files other than assets required to run the Extension" (#files).
- Review: one version at a time, 8–14 days, resubmitting resets the queue place. Moving from Hosted Test to Review requires EULA or Terms of Service URL and Privacy Policy URL (#moving-from-hosted-test-to-review); DSA Schedule 2 (https://legal.twitch.com/legal/developer-agreement/) requires a Support URL or email with 24-hour response and 5 business day resolution targets. Pending Action: fix and resubmit without a new version. Rejected: terminal, client ID permanently revoked. Approved: release any time; returning to test means another full review. Released: live, cannot be updated; the prior release becomes Deprecated and installs upgrade immediately.
- Console images: logo 100x100 PNG, taskbar icon 24x24 PNG (component), discovery 300x200 PNG, screenshots 1024x768 4:3 under 10 MB.

## Tooling status

The Developer Rig reached end of support (change log 2023-03-15); test with Local Test and Hosted Test on a test channel. The Twitch CLI documents no extension commands.
