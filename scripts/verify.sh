#!/usr/bin/env bash
#
# verify.sh — verifieer AI-vindbaarheid-implementatie na deploy
#
# Gebruik: ./verify.sh <url>
# Voorbeeld: ./verify.sh https://tjdlangeberg.github.io/vinitho

set -euo pipefail

URL="${1:-}"
if [[ -z "$URL" ]]; then
    echo "Gebruik: $0 <url>"
    echo "Voorbeeld: $0 https://tjdlangeberg.github.io/vinitho"
    exit 1
fi

# Voeg trailing slash als die ontbreekt
[[ "$URL" != */ ]] && URL="$URL/"

PASS=0
FAIL=0
WARN=0

check() {
    local name="$1"
    local cmd="$2"
    local expected="$3"

    if eval "$cmd" >/dev/null 2>&1; then
        echo "  ✓ $name"
        PASS=$((PASS + 1))
    else
        echo "  ✗ $name — $expected"
        FAIL=$((FAIL + 1))
    fi
}

warn() {
    local name="$1"
    local detail="$2"
    echo "  ⚠ $name — $detail"
    WARN=$((WARN + 1))
}

echo ""
echo "Verifiëren van: $URL"
echo "================================================"

# ---------------------------------------------------------------------------
# Bereikbaarheid
# ---------------------------------------------------------------------------

echo ""
echo "Bereikbaarheid:"
check "Homepage bereikbaar" \
    "curl -s -o /dev/null -w '%{http_code}' '$URL' | grep -qE '^(200|301|302)'" \
    "HTTP response moet 200/301/302 zijn"
check "HTTPS gebruikt" \
    "[[ '$URL' == https://* ]]" \
    "URL moet met https:// beginnen"

# ---------------------------------------------------------------------------
# llms.txt
# ---------------------------------------------------------------------------

echo ""
echo "AI-specifieke bestanden:"
check "llms.txt bereikbaar" \
    "curl -s -o /dev/null -w '%{http_code}' '$URL'llms.txt | grep -qE '^(200|301)'" \
    "llms.txt moet bereikbaar zijn"
check "llms.txt bevat KvK" \
    "curl -s '$URL'llms.txt | grep -qi 'kamer van koophandel\\|kvk'" \
    "llms.txt moet bedrijfsidentiteit bevatten"
check "llms.txt bevat onderwerpen" \
    "curl -s '$URL'llms.txt | grep -q '## '" \
    "llms.txt moet minimaal 1 onderwerp-sectie hebben"

# ---------------------------------------------------------------------------
# robots.txt
# ---------------------------------------------------------------------------

echo ""
echo "Crawler-toegang:"
check "robots.txt bereikbaar" \
    "curl -s -o /dev/null -w '%{http_code}' '$URL'robots.txt | grep -qE '^(200|301)'" \
    "robots.txt moet bereikbaar zijn"
check "GPTBot toegelaten" \
    "curl -s '$URL'robots.txt | grep -A1 'GPTBot' | grep -q 'Allow'" \
    "GPTBot moet expliciet Allow: / hebben"
check "ClaudeBot toegelaten" \
    "curl -s '$URL'robots.txt | grep -A1 'ClaudeBot' | grep -q 'Allow'" \
    "ClaudeBot moet expliciet Allow: / hebben"
check "PerplexityBot toegelaten" \
    "curl -s '$URL'robots.txt | grep -A1 'PerplexityBot' | grep -q 'Allow'" \
    "PerplexityBot moet expliciet Allow: / hebben"

# ---------------------------------------------------------------------------
# Sitemap
# ---------------------------------------------------------------------------

echo ""
echo "Sitemap:"
check "sitemap.xml bereikbaar" \
    "curl -s -o /dev/null -w '%{http_code}' '$URL'sitemap.xml | grep -qE '^(200|301)'" \
    "sitemap.xml moet bereikbaar zijn"
check "sitemap.xml bevat URLs" \
    "curl -s '$URL'sitemap.xml | grep -qE '<loc>.*</loc>'" \
    "sitemap.xml moet <loc> tags bevatten"

# ---------------------------------------------------------------------------
# JSON-LD structured data
# ---------------------------------------------------------------------------

echo ""
echo "Structured data:"
check "index.html bevat JSON-LD" \
    "curl -s '$URL' | grep -q 'application/ld+json'" \
    "Homepage moet JSON-LD blokken bevatten"
check "Organization schema aanwezig" \
    "curl -s '$URL' | grep -q '\"@type\":\\s*\"Organization\"'" \
    "Organization schema verplicht voor vindbaarheid"
check "WebSite schema aanwezig" \
    "curl -s '$URL' | grep -q '\"@type\":\\s*\"WebSite\"'" \
    "WebSite schema aanwezig"

# ---------------------------------------------------------------------------
# Blog content
# ---------------------------------------------------------------------------

echo ""
echo "Content:"
POSTS=$(curl -s "$URL" 2>/dev/null | grep -c '<article' || echo 0)
if [[ "$POSTS" -ge 1 ]]; then
    echo "  ✓ Blog-posts gevonden: $POSTS"
    PASS=$((PASS + 1))
elif [[ "$POSTS" -eq 0 ]]; then
    warn "Geen blog-posts gevonden" \
        "Minimaal 1 blog-post aanbevolen voor AI-vindbaarheid"
fi

# ---------------------------------------------------------------------------
# Open Graph / social
# ---------------------------------------------------------------------------

echo ""
echo "Social / Open Graph:"
check "Open Graph title" \
    "curl -s '$URL' | grep -q 'og:title'" \
    "og:title meta-tag aanwezig"
check "Open Graph description" \
    "curl -s '$URL' | grep -q 'og:description'" \
    "og:description meta-tag aanwezig"
check "Open Graph type" \
    "curl -s '$URL' | grep -q 'og:type'" \
    "og:type meta-tag aanwezig"

# ---------------------------------------------------------------------------
# Samenvatting
# ---------------------------------------------------------------------------

echo ""
echo "================================================"
echo "Resultaat:"
echo "  ✓ Geslaagd:   $PASS"
echo "  ⚠ Waarschuwing: $WARN"
echo "  ✗ Gefaald:    $FAIL"
echo ""

if [[ $FAIL -eq 0 ]]; then
    echo "✓ Alle kritieke checks geslaagd."
    exit 0
else
    echo "✗ $FAIL kritieke check(s) gefaald — los op voor je klant live gaat."
    exit 1
fi
