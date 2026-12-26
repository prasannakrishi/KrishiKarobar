# Crop Master and Production Cycle Boundary

**Status:** Owner-locked Crop Master planning baseline — 2026-12-26.

## Crop Master scope and fields
Crop Master is master data only. It is not the list of crops currently cultivated and does not own production-cycle data. Core fields are exactly:
- Crop Name (required, case-insensitive unique)
- Category (required)
- Description (optional)
- Image (optional)

Variety belongs to Active Crop / Production Cycle, not Crop Master. Crop Master does not own Site assignment, cycle dates, work logs, harvest, yield or financial records.

## Crop form and list
- Crop image selector is horizontally centered at the top of the form.
- If no image exists, show only a centered camera icon as the image-picker affordance.
- Image source chooser offers Camera and Gallery. Cancelling picker leaves form unchanged. Copy chosen image into app-managed local storage and persist stable local path/reference, not temporary cache path.
- Crop List groups active crops by category; search includes crop name, category and description.
- Categories are expanded by default on first opening; users may independently collapse/expand.
- Row shows crop image or default crop icon, name, category/description and action menu. Tapping the row must not create a cycle.
- Add/Edit uses one form. Cancel with unsaved changes requires confirmation. Save validates required fields and case-insensitive duplicate names.
- Row actions: Add Season (starts a new cycle from this crop; never creates a cycle inside Crop Master), Edit Crop, Archive. If cycle module is not available, Add Season shows a not-yet-connected state, not dummy data.
- Archive requires confirmation and preserves historical references; archived crops are not offered for new cycles by default.

## Base catalogue
Preloaded base crops must be available on first use, each with a default icon/image. Seed is idempotent and must not overwrite user edits, recreate deleted crops or restore archived records. Earlier planning explicitly specified 50 base crops and the following category distribution; confirm this exact catalogue before implementation because the latest lock reaffirmed preloaded base crops but did not restate the count.

| Category | Count |
|---|---:|
| Cereals | 7 |
| Vegetables | 15 |
| Fruits | 12 |
| Pulses | 5 |
| Oilseeds | 3 |
| Cash Crops | 3 |
| Spices | 3 |
| Flowers | 2 |
| **Total** | **50** |

### Earlier proposed 50-crop seed list
- **Cereals:** Rice (धान), Wheat (गहुँ), Maize (मकै), Finger Millet (कोदो), Barley (जौ), Buckwheat (फापर), Foxtail Millet (कागुनो).
- **Vegetables:** Tomato (गोलभेँडा), Potato (आलु), Cauliflower (काउली), Cabbage (बन्दा), Onion (प्याज), Chilli (खुर्सानी), Brinjal (भण्टा), Cucumber (काँक्रो), Pumpkin (फर्सी), Bitter Gourd (करेला), Okra (भिण्डी), Radish (मूला), Carrot (गाजर), Spinach (पालुङ्गो), Bottle Gourd (लौका).
- **Fruits:** Mango (आँप), Banana (केरा), Papaya (मेवा), Litchi (लिची), Orange (सुन्तला), Lemon (कागती), Guava (अम्बा), Apple (स्याउ), Dragon Fruit (ड्रागन फ्रुट), Avocado (एभोकाडो), Jackfruit (कटहर), Pomegranate (अनार).
- **Pulses:** Lentil (मुसुरो), Chickpea (चना), Pea (केराउ), Soybean (भटमास), Black Gram (मास).
- **Oilseeds:** Mustard (तोरी), Groundnut (बदाम), Sesame (तिल).
- **Cash Crops:** Sugarcane (उखु), Jute (पटुवा), Tea (चिया).
- **Spices:** Ginger (अदुवा), Turmeric (बेसार), Garlic (लसुन).
- **Flowers:** Marigold (सयपत्री), Rose (गुलाब).

This is a starting catalogue, not a restriction. Administrators can add crops and categories. Do not seed the 50-count as final until the open decision is resolved.

## Categories
Category is required. Admin can add categories. A category can be deleted only when no crop references it; preloaded categories are not protected merely because seeded. Preserve references and require reassignment before deleting an in-use category.

## My Crops / cycles separation
“My Crops” is the active production-cycle experience. Crop Master only supplies crop definitions. A cycle is linked to a Site and may include variety, start/expected harvest dates, production-specific configuration and lifecycle. A Site may have multiple concurrent cycles. Production completion does not automatically close later sales or financial settlements.

## Offline and persistence
All Crop Master operations work offline using Drift/SQLite. Use stable IDs and restrictive category references. Do not introduce Firebase.
