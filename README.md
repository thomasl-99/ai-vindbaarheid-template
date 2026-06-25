# AI-vindbaarheid-template

Starter-template voor het onboarden van een nieuwe klant bij
LA Notes — AI-vindbaarheid voor eenmanszaken, €70/maand.

## Wat dit template levert

Per klant krijg je:

- **Landingspagina** met `schema.org Organization` + `WebSite` JSON-LD
- **`llms.txt`** — machine-readable site-samenvatting voor AI-modellen
- **`robots.txt`** — 16 AI-crawlers expliciet toegelaten
- **`sitemap.xml`** + **`humans.txt`** — vindbaarheid-manifest
- **GitHub Pages** — automatische HTTPS deploy, gratis
- **Onboarding-script** — vervangt placeholders in 1 commando

Wat het template **niet** doet (jij moet dit zelf):

- Google Business Profile aanmaken — kan alleen klant zelf
- LinkedIn-bedrijfspagina aanmaken — kan alleen klant zelf
- Wikidata-items aanmaken — kan Thomas in 30 min via web UI
- Blog-posts schrijven — Thomas schrijft, jij reviewt

## Hoe gebruiken

### Nieuwe klant onboarden

```bash
cd /home/tjdlangeberg/hermes-workspace/ai-vindbaarheid-template
./scripts/new-klant.sh <klant-slug> <klant-naam> <kvk> <btw> <niche>
```

Voorbeeld:

```bash
./scripts/new-klant.sh vinitho "Vinitho" 97388505 "NL005266959B81" "Italiaanse wijnimport"
```

Dit:

1. Kopieert template naar `/home/tjdlangeberg/hermes-workspace/vinitho/`
2. Vervangt placeholders `{{KLANT}}`, `{{KVK}}`, etc.
3. Maakt eerste 3 blog-posts aan met `ai_summary` placeholders
4. Maakt sitemap + llms.txt klant-specifiek

### Daarna

1. **Open de nieuwe klant-map** — vul aanvullende gegevens in
2. **Schrijf 3 blog-posts** — feit-titels, cijfers, geen verkooppraat
3. **Activeer GitHub Pages** — `Settings → Pages → main branch`
4. **Optioneel custom domain** — `klant.nl` toevoegen in Pages settings + DNS

## Placeholders die vervangen moeten worden

| Placeholder | Betekenis | Voorbeeld |
|---|---|---|
| `{{KLANT_SLUG}}` | URL-deel zonder spaties | `vinitho` |
| `{{KLANT_NAAM}}` | Officiële bedrijfsnaam | `Vinitho` |
| `{{KVK}}` | Kamer van Koophandel-nummer | `97388505` |
| `{{BTW}}` | BTW-identificatienummer | `NL005266959B81` |
| `{{Niche}}` | Branche in 2-4 woorden | `Italiaanse wijnimport` |
| `{{PLAATS}}` | Vestigingsplaats | `Amstelveen` |
| `{{LAND}}` | Land | `Nederland` |
| `{{EIGENAAR}}` | Naam eigenaar | `Thomas Langeberg` |
| `{{EMAIL}}` | Contact-eigenaar | `info@...` |
| `{{DOMEIN}}` | Custom domain | `vinitho.nl` of leeg |

## Bestanden in dit template

```
ai-vindbaarheid-template/
├── README.md                    ← dit bestand
├── _config.yml                  ← Jekyll config (custom domain)
├── index.html                   ← landingspagina-template
├── llms.txt                     ← AI-specifieke samenvatting (template)
├── robots.txt                   ← 16 AI-crawlers toegelaten
├── sitemap.xml                  ← URL-manifest (template)
├── humans.txt                   ← credits + structured-data manifest
├── _posts/                      ← blog-post templates
│   └── _template-post.md        ← kopieer + hernoem voor elke post
├── examples/
│   └── vinitho/                 ← voorbeeld van complete klant-implementatie
└── scripts/
    ├── new-klant.sh             ← onboarding-script
    └── verify.sh                ← post-deploy verificatie
```

## Licentie

Template: MIT. Klant-content: per klant te kiezen (CC BY-SA 4.0 aanbevolen).
