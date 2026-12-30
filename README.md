# دارنگار — DarNegar

**استودیو طراحی نقشه فرش و تحلیل رنگ**  
**Multi-Platform Carpet Pattern Preparation & Color Analysis Studio (Flutter)**

**دارنگار (DarNegar)** — combining *دار* (carpet loom) + *نگار* (pattern/design) — converts any image into loom-ready carpet patterns for **machine-made Jacquard looms**, **hand-knotted / tableau rugs (تابلوفرش)**, and **CNC / tufting devices**, alongside a comprehensive **Color & Yarn Analysis Report**.

---

## Features

### 1. Universal Carpet Device Support
- **Machine-Made Carpet Looms (Van de Wiele / Schönherr / NedGraphics / Booria)**
  - Configures Reed density (**Shaneh / شانه**: 500–1500) and Pick density (**Tarakom / تراکم**: 1000–4500).
  - Exports true **8-bit indexed uncompressed Windows BMP** (1 pixel = 1 knot, exact 256-entry BGRA color table, bottom-up scanlines) and **Loom Knot Matrix CSV**.
- **Hand-Knotted & Tableau Rugs (دستباف و تابلوفرش)**
  - Configures knot fineness (**Raj / رج‌شمار**: 25–70 knots per 7 cm).
  - Exports bottom-to-top **Run-Length Encoded (RLE) Row-by-Row Weave Codes (`TXT`)** for weavers and digital pattern readers (e.g., `Raj 001: C01x14, C04x3...`), plus **Printable Knot Grid Charts (`PNG`)** with 10×10 loom grid lines.
- **CNC & Tufting Machines**
  - Configures stitches per 10 cm.
  - Exports color-grouped **Layered Vector Contours (`SVG`)** with `<g id="yarn_C01">` layers ready for CNC tufting and overhead projectors.

### 2. Perceptual Color Quantization & Loom Cleanup
- **K-Means++ clustering in CIE LAB perceptual color space** (4–32 yarn colors).
- Optional **Traditional Persian Carpet Dye Palette snapping** (24 authentic dyes: لاکی، سرمه‌ای، لاجوردی، فیروزه‌ای، زعفرانی، کرم، یشمی...).
- Selectable dithering (**Sharp Solid**, **Floyd-Steinberg**, **Ordered Bayer**) and **Loom Despeckle Cleanup** to eliminate isolated single-knot noise.
- Interactive **Color Isolation**, **Before/After Split Comparison**, **10×10 Knot Grid Overlay**, **Live Knot Inspector**, and **Yarn Color Editor**.

### 3. Comprehensive Color Analysis Report
- Executive KPIs: Total physical knots, physical carpet size, estimated total yarn weight (g/kg) & yarn length (m), active yarn count, weave complexity score, and color harmony classification.
- Interactive **Color Distribution Donut Chart**, **Warm / Cool / Neutral Temperature Balance**, and **Luminance / Saturation / Contrast** metrics.
- Detailed yarn breakdown with **HEX, RGB, CMYK, CIE LAB**, closest Persian carpet dye match (Delta-E), knot count, percentage share, and estimated yarn consumption.
- Exportable as **PDF Report**, **JSON Specification**, and **Excel-ready CSV Bill of Materials**.

### 4. 8 Built-in Languages (Default: Persian / فارسی)
| Code | Language | Direction |
| :--- | :--- | :--- |
| `fa` | **فارسی (Persian — Default)** | RTL |
| `en` | English | LTR |
| `it` | Italiano | LTR |
| `de` | Deutsch | LTR |
| `fr` | Français | LTR |
| `ru` | Русский | LTR |
| `ar` | العربية | RTL |
| `el` | Ελληνικά | LTR |

---

## Getting Started

```bash
flutter pub get
flutter gen-l10n
flutter test
flutter run -d chrome      # Web
flutter run -d windows     # Windows Desktop (requires Windows Developer Mode for plugins)
flutter run                # Android / iOS
```
