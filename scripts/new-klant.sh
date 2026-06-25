#!/usr/bin/env bash
#
# new-klant.sh — onboard een nieuwe klant voor LA Notes
#
# Gebruik:
#   ./new-klant.sh <slug> <naam> <kvk> <btw> <niche> [plaats] [eigenaar] [domein]
#
# Voorbeeld:
#   ./new-klant.sh vinitho "Vinitho" 97388505 "NL005266959B81" \
#       "Italiaanse wijnimport" "Amstelveen" "Thomas Langeberg" "vinitho.nl"

set -euo pipefail

# ---------------------------------------------------------------------------
# Argumenten
# ---------------------------------------------------------------------------

if [[ $# -lt 5 ]]; then
    cat <<EOF
Gebruik: $0 <slug> <naam> <kvk> <btw> <niche> [plaats] [eigenaar] [domein]

Vereiste argumenten:
  slug    URL-deel zonder spaties   (vinitho)
  naam    Officiële bedrijfsnaam    (Vinitho)
  kvk     KvK-nummer               (97388505)
  btw     BTW-nummer               (NL005266959B81)
  niche   Branche in 2-4 woorden   (Italiaanse wijnimport)

Optionele argumenten:
  plaats  Vestigingsplaats         (Amstelveen)
  eigenaar Naam eigenaar           (Thomas Langeberg)
  domein  Custom domain            (vinitho.nl)
EOF
    exit 1
fi

SLUG="$1"
NAAM="$2"
KVK="$3"
BTW="$4"
NICHE="$5"
PLAATS="${6:-Amsterdam}"
EIGENAAR="${7:-Eigenaar}"
DOMEIN="${8:-}"

WORKSPACE="/home/tjdlangeberg/hermes-workspace"
TEMPLATE_DIR="$WORKSPACE/ai-vindbaarheid-template"
KLANT_DIR="$WORKSPACE/$SLUG"

# ---------------------------------------------------------------------------
# Sanity checks
# ---------------------------------------------------------------------------

if [[ ! -d "$TEMPLATE_DIR" ]]; then
    echo "FOUT: template-map bestaat niet: $TEMPLATE_DIR"
    exit 1
fi

if [[ -d "$KLANT_DIR" ]]; then
    echo "FOUT: klant-map bestaat al: $KLANT_DIR"
    echo "Verwijder 'm eerst of kies een andere slug."
    exit 1
fi

if [[ ! "$SLUG" =~ ^[a-z0-9-]+$ ]]; then
    echo "FOUT: slug moet lowercase letters, cijfers en streepjes bevatten."
    echo "Gegeven: '$SLUG'"
    exit 1
fi

# ---------------------------------------------------------------------------
# Kopieer template
# ---------------------------------------------------------------------------

echo "→ Template kopiëren naar $KLANT_DIR"
cp -r "$TEMPLATE_DIR" "$KLANT_DIR"

# Verwijder template-specifieke bestanden uit klant-map
rm -f "$KLANT_DIR/README.md"
rm -rf "$KLANT_DIR/scripts"
rm -rf "$KLANT_DIR/examples"

# Maak submappen aan
mkdir -p "$KLANT_DIR/_posts"
mkdir -p "$KLANT_DIR/.github/workflows"

# ---------------------------------------------------------------------------
# Vervang placeholders
# ---------------------------------------------------------------------------

DATUM=$(date -u +"%Y-%m-%d")
URL_BASE="https://tjdlangeberg.github.io/$SLUG"
if [[ -n "$DOMEIN" ]]; then
    URL_BASE="https://$DOMEIN"
fi

PLACEHOLDERS=(
    "{{KLANT_SLUG}}|$SLUG"
    "{{KLANT_NAAM}}|$NAAM"
    "{{KVK}}|$KVK"
    "{{BTW}}|$BTW"
    "{{Niche}}|$NICHE"
    "{{PLAATS}}|$PLAATS"
    "{{LAND}}|Nederland"
    "{{EIGENAAR}}|$EIGENAAR"
    "{{DOMEIN}}|$DOMEIN"
    "{{URL_BASE}}|$URL_BASE"
    "{{DATUM}}|$DATUM"
)

echo "→ Placeholders vervangen"
for pair in "${PLACEHOLDERS[@]}"; do
    OLD="${pair%%|*}"
    NEW="${pair##*|}"
    find "$KLANT_DIR" -type f \( -name "*.md" -o -name "*.html" -o -name "*.yml" -o -name "*.txt" -o -name "*.xml" -o -name "*.sh" -o -name "*.yml" \) -exec sed -i "s|$OLD|$NEW|g" {} +
done

# ---------------------------------------------------------------------------
# Maak eerste 3 blog-posts aan (lege placeholders)
# ---------------------------------------------------------------------------

echo "→ Eerste 3 blog-posts aanmaken"
for n in 1 2 3; do
    POST_DATE=$(date -u -d "+$n day" +"%Y-%m-%d")
    cat > "$KLANT_DIR/_posts/$POST_DATE-blog-post-$n.md" <<POSTEOF
---
title: "VERVANG MET FEIT-TITEL — voorbeeld $n"
datum: $POST_DATE
auteur: $EIGENAAR
sector: $NICHE
trefwoorden: [vervang, met, relevante, trefwoorden]
ai_summary: "VERVANG: 40-80 woorden feitelijke samenvatting. AI-modellen gebruiken dit om je post te citeren."
taal: nl
---

# VERVANG MET TITEL

Vervang deze inhoud door een blog-post van 500-1500 woorden met:

- **Feit-titel** in plaats van creatieve titel
- **Cijfers, observaties of concrete voorbeelden**
- Geen verkooppraat, geen emoji, geen uitroeptekens
- 1 intern gerelateerde link naar een ander blog-post of topic
- 1 externe link naar een gezaghebbende bron

Slot: kort "Wat je hiervan kunt leren" lijstje met 3-5 punten.
POSTEOF
done

# ---------------------------------------------------------------------------
# Kopieer GitHub Actions workflow
# ---------------------------------------------------------------------------

cat > "$KLANT_DIR/.github/workflows/jekyll.yml" <<WORKFLOW
name: Deploy Jekyll site to GitHub Pages

on:
  push:
    branches: [ main ]
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: pages
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
      - name: Setup Ruby
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.2'
          bundler-cache: true
      - name: Setup Pages
        id: pages
        uses: actions/configure-pages@v4
      - name: Build with Jekyll
        run: bundle exec jekyll build --baseurl "\${{ steps.pages.outputs.base_path }}"
        env:
          JEKYLL_ENV: production
      - name: Upload artifact
        uses: actions/upload-pages-artifact@v3

  deploy:
    environment:
      name: github-pages
      url: \${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    needs: build
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
WORKFLOW

# ---------------------------------------------------------------------------
# Maak klant-specifieke README
# ---------------------------------------------------------------------------

cat > "$KLANT_DIR/README.md" <<READMEEOF
# $NAAM — landingspagina

Deze landingspagina is onderdeel van de AI-vindbaarheid-implementatie
door LA Notes (KvK 97388505, btw NL005266959B81).

## Wat hier staat

- \`index.html\` — landingspagina met JSON-LD structured data
- \`llms.txt\` — AI-specifieke samenvatting voor ChatGPT/Perplexity/Claude
- \`robots.txt\` — 16 AI-crawlers toegelaten
- \`_posts/\` — blog-posts (3+ aanbevolen)
- \`.github/workflows/\` — automatische GitHub Pages deploy

## Volgende stappen

1. Open elk bestand in \`_posts/\` en vervang de placeholders
2. Activeer GitHub Pages: Settings → Pages → Source: GitHub Actions
3. (Optioneel) Koppel custom domain \`$DOMEIN\`
4. Dien \`index.html\` in bij Google Search Console

## Contact

LA Notes — Thomas Langeberg
- E-mail: zie \`humans.txt\`
- Issues: open een Issue in deze repo
READMEEOF

# ---------------------------------------------------------------------------
# Klaar
# ---------------------------------------------------------------------------

echo ""
echo "✓ Klaar!"
echo ""
echo "Klant-map:        $KLANT_DIR"
echo "URL:              $URL_BASE"
echo ""
echo "Volgende stappen:"
echo "  1. cd $KLANT_DIR"
echo "  2. Bewerk _posts/*.md (vervang placeholders)"
echo "  3. Activeer GitHub Pages in repo-instellingen"
echo "  4. Dien in bij Google Search Console"
echo "  5. Maak Google Business Profile + LinkedIn aan"
echo "  6. Maak Wikidata-items aan"
echo ""
