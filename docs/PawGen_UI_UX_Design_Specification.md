# PawGen — UI/UX & Visual Design Specification
**Version:** 1.0  
**Date:** December 30, 2026  
**Product:** PawGen  
**Design direction:** Warm, trustworthy, modern, playful, responsible

## 1. Design vision

Create a polished mobile-first pet matchmaking experience that feels approachable and joyful without making animal breeding feel casual or gamified. The interface can borrow the immediacy of swipe-based apps, but health, transparency, consent, and animal welfare must remain prominent.

**Brand attributes**
- Warm, friendly, and optimistic.
- Trustworthy and evidence-aware.
- Modern and premium, but not clinical.
- Playful through motion and illustration, not through misleading claims.
- Inclusive of different species, breeds, sizes, and mixed-breed pets.

Avoid a visual identity that resembles a veterinary hospital or a dating app for humans too closely. PawGen should feel like a dedicated pet-care and responsible matching product.

## 2. Brand identity

### Working name
**PawGen**

### Tagline options
- Smarter matches. Healthier beginnings.
- Better connections for every paw.
- Match with care.
- Responsible connections start here.

Recommended tagline: **Match with care.**

### Logo direction
Create a simple, recognizable symbol that combines:
- A paw pad or paw-print geometry.
- Two subtly connected shapes to represent pairing.
- A small growth/connection motif, used carefully so it does not imply genetic certification.

The mark should work as a standalone app icon, monochrome stamp, and small navigation icon. Avoid overly detailed paw illustrations, DNA helixes that imply genetic testing, hearts that make the product look like a generic dating app, and thin lines that disappear at small sizes.

### Logo variants
1. Primary horizontal lockup: symbol + PawGen wordmark.
2. App icon: simplified symbol centered in a rounded square.
3. Monochrome: one-color version for documents and low-contrast contexts.
4. Small-size mark: simplified silhouette for navigation and badges.

## 3. Color system

Use a warm neutral base with a deep green trust color and a lively coral accent.

| Token | Suggested value | Usage |
|---|---|---|
| `primary` | `#246B55` | Primary actions, selected states |
| `primary-dark` | `#174B3B` | Dark emphasis, pressed states |
| `primary-soft` | `#E7F2ED` | Soft backgrounds |
| `accent` | `#F28B68` | Likes, highlights, playful accents |
| `accent-soft` | `#FFF0E9` | Accent surfaces |
| `background` | `#FAF8F4` | Main app background |
| `surface` | `#FFFFFF` | Cards and sheets |
| `surface-muted` | `#F1F0EB` | Secondary surfaces |
| `text-primary` | `#252B28` | Main text |
| `text-secondary` | `#68736D` | Supporting text |
| `border` | `#E5E7E2` | Dividers and outlines |
| `success` | `#287A55` | Confirmed positive states |
| `warning` | `#A86A18` | Cautions and missing information |
| `danger` | `#B94343` | Destructive actions and serious alerts |
| `info` | `#376D9A` | Informational states |

Use color with labels and icons; never rely on color alone to convey verification or risk.

### Dark mode
Support dark mode after the core light theme is stable. Use deep green-charcoal surfaces, accessible text contrast, and softened accent colors. Do not simply invert all colors.

## 4. Typography

Use **Inter** or **Manrope** for the interface. Use a consistent type scale:
- Display: 32/38, bold.
- H1: 28/34, bold.
- H2: 22/28, semibold.
- H3: 18/24, semibold.
- Body: 16/24, regular.
- Body small: 14/20, regular.
- Caption: 12/16, medium.
- Button: 15/20, semibold.

Keep paragraphs short and readable. Use sentence case, not all caps. Avoid excessive font weights and tiny metadata.

## 5. Layout and component rules

- Mobile-first, designed around 390 × 844 logical pixels as the initial reference viewport.
- Use an 8-point spacing system.
- Page horizontal padding: 20–24.
- Card radius: 20–24.
- Button radius: 14–16.
- Input radius: 12–14.
- Use subtle elevation only for floating elements; prefer borders and tonal surfaces for ordinary cards.
- Keep primary actions reachable near the lower portion of the screen.
- Respect safe areas, keyboard insets, large text settings, and device text scaling.
- Use skeletons for loading and purposeful empty states.
- Ensure touch targets are at least 44 × 44 logical pixels.

## 6. Navigation architecture

Use a bottom navigation bar with five destinations:
1. Discover
2. Matches
3. Messages
4. My Pets
5. Profile

The selected pet and current discovery mode should remain visible in Discover. Health records and insights can live inside the selected pet's profile rather than adding too many top-level destinations.

### Discover header
- Greeting or short contextual heading.
- Selected pet switcher.
- Mode segmented control: Breeding / Playdate / Companion.
- Filter button.
- Optional profile-completeness or safety reminder.

## 7. Key screens

### 7.1 Welcome and onboarding
Purpose: Explain the product and establish trust.

Elements:
- PawGen logo and tagline.
- Friendly pet photography or custom illustration.
- Short explanation of responsible matching.
- Primary “Get started” action.
- “I already have an account” secondary action.
- Links to privacy, terms, and animal-welfare principles.

Do not lead with “Find a mate tonight” or other casual breeding language.

### 7.2 Authentication
- Email and password.
- Password visibility control.
- Forgot password.
- Email verification state.
- Clear validation and server error messages.
- Social sign-in only if supported securely and consistently.

### 7.3 Owner profile setup
- Display name.
- General location.
- Optional phone verification.
- Profile photo.
- Privacy and location precision explanation.
- Consent checkboxes for terms, privacy, and relevant record processing.

### 7.4 Add a pet
Use a step-based flow with a progress indicator:
1. Photos and name.
2. Species and breed.
3. Age and sex.
4. Size, temperament, and activity.
5. Select discovery modes.
6. Mode-specific details.
7. Health records and profile review.

Allow users to save progress. Explain estimated age and unknown values instead of forcing false precision.

### 7.5 Discover — Breeding mode
This is the signature screen.

**Pet card**
- Large, high-quality pet image.
- Pet name, age, breed, sex, and approximate distance.
- Clear record-status chips.
- Short temperament or profile description.
- “Profile fit” summary, if enough data exists.
- Visible “More information needed” or “Veterinary review recommended” warning when applicable.

**Actions**
- Pass: left-side action.
- Like: right-side action.
- Details: tap card or upward affordance.
- Undo: optional premium or limited action, but do not let it obscure safety.

The card must not show a “genetic compatibility percentage.” A profile-fit indicator is allowed only if its meaning is explained.

### 7.6 Pet detail
Sections:
- Photo gallery.
- Overview.
- Owner introduction.
- Health records summary.
- Pedigree and ancestry information, when supplied.
- Breeding history, when shared.
- Compatibility explanation.
- Missing information and cautions.
- Report profile action.

Sensitive documents are not displayed publicly. Show only owner-approved summaries and verification states.

### 7.7 Compatibility explanation
Use an explanatory panel rather than a dramatic percentage meter.

Example:
- Breed preference: Matches your selected preference.
- Distance: Within your selected radius.
- Health records: Some records supplied; verification pending.
- Pedigree: Not enough information to assess relatedness.
- Next step: Ask the owner for relevant records and consult a veterinarian.

Use explicit labels: “Owner provided,” “Document uploaded,” “Professionally verified,” and “Not provided.”

### 7.8 Mutual match
Use a celebratory but restrained animation:
- Two pet photos slide together.
- Paw mark or linked shapes animate between them.
- Copy: “You and [Pet name]’s owner matched!”
- Actions: “Say hello” and “Keep discovering.”

Include a subtle reminder that a match is an introduction, not breeding clearance.

### 7.9 Matches
- List or grid of mutual matches.
- Pet image, name, mode, last activity.
- Unread indicator.
- Filter by mode.
- Unmatch and report actions in a clear overflow menu.

### 7.10 Messaging
- Familiar chat layout.
- Pet identity remains visible in the conversation header.
- Safety reminder before sharing personal information or arranging meetings.
- Block/report access.
- Message states and retry handling.
- No public exposure of private contact information by default.

### 7.11 My Pets
- Pet cards with photo, name, mode status, profile completeness.
- Add pet action.
- Pause or activate each mode independently.
- Quick access to health records, pedigree, and edit profile.

### 7.12 Health records
- Private-by-default record list.
- Record type, date, issuer, status.
- Upload document flow.
- Verification timeline.
- Clear distinction between uploaded and professionally verified.
- Explain who can see each record.
- No automated diagnosis.

### 7.13 Profile and settings
- Owner profile.
- Verification state.
- Notification settings.
- Location privacy.
- Blocked accounts.
- Privacy/data controls.
- Terms, community guidelines, animal-welfare policy.
- Account deletion.

## 8. Mode-specific visual language

### Breeding
- Deep green as primary.
- Calm, structured cards.
- Record and verification chips.
- More detail and transparency.
- Avoid romantic hearts or excessive confetti.

### Playdate
- Coral accent.
- More expressive photography.
- Energy and activity tags.
- Availability and distance are prominent.

### Companion
- Warm neutral surfaces.
- Friendly, calm illustrations.
- Temperament and socialization details.
- Emphasize gradual introductions and owner supervision.

Keep the overall design system consistent; mode differences should come from accents, content, and filters rather than three unrelated app designs.

## 9. Animation and motion system

Animation is a core part of the product identity, but motion must be purposeful, responsive, and accessible.

### Motion principles
- Fast for direct manipulation.
- Soft and spring-like for joyful moments.
- Calm for health, verification, and safety states.
- No animation should delay an essential action.
- Respect reduced-motion settings.
- Avoid continuous decorative movement that drains battery or distracts.

### Motion tokens

| Token | Duration | Use |
|---|---:|---|
| `instant` | 100 ms | Press feedback |
| `fast` | 160 ms | Chips, toggles |
| `standard` | 240 ms | Dialogs, tabs |
| `emphasized` | 360 ms | Card transitions |
| `celebration` | 600 ms | Match moment |
| `ambient` | 1,200 ms | Small onboarding illustration loops |

Use ease-out for entering elements, ease-in for exits, and a restrained spring for draggable cards.

### Swipe card interaction
- Card follows the user's drag with subtle rotation.
- Like and Pass labels fade in based on horizontal displacement.
- At the commit threshold, animate card out in the chosen direction.
- Reveal the next card with a small scale and fade transition.
- Provide haptic feedback on threshold and successful action.
- Include visible Like and Pass buttons for accessibility and users who do not swipe.
- Support undo where product rules allow.
- Prevent accidental swipe while the user is scrolling or interacting with controls.

### Match animation
- Two profile photos enter from opposite sides.
- A connecting paw/brand mark draws or scales into view.
- A short, optional haptic pulse.
- Provide a “Reduce motion” alternative with a simple fade.

### Profile completion
- Progress ring or checklist animates when a section is completed.
- Do not use a completion animation to imply veterinary approval.

### Loading
- Use image placeholders and restrained shimmer.
- Prefer skeleton cards over indefinite spinners.
- Avoid animated paw prints on every screen.

## 10. Iconography and illustration

- Use a consistent rounded line icon family.
- Paw icon can be the brand motif, not the icon for every action.
- Use familiar symbols for filter, location, health, pedigree, chat, report, and privacy.
- Illustrations should show diverse pets and owners without stereotyping breeds or owners.
- Use real pet photography for profile cards; use illustrations for onboarding, empty states, and educational moments.

## 11. Content and microcopy

Use warm, direct, responsible language.

Preferred:
- “Discover potential matches”
- “Profile fit”
- “Health record uploaded”
- “Verification pending”
- “More information needed”
- “Veterinary review recommended”
- “You matched!”
- “Arrange a supervised introduction”

Avoid:
- “Perfect genetic match”
- “Guaranteed healthy puppies”
- “Approved for breeding” unless a clearly defined professional verification process supports the exact claim.
- “Breed now”
- Any copy that trivializes animal welfare or encourages unsafe breeding.

### Example empty states
**No breeding matches yet**  
“We couldn’t find suitable profiles in your current filters. Try expanding your distance or completing your pet’s records. A veterinarian can advise on the screenings relevant to your pet.”

**No playdate matches yet**  
“No nearby playmates just yet. Try a wider distance or check back later.”

**No messages**  
“Your conversations will appear here after a mutual match.”

## 12. Accessibility

- Maintain WCAG-informed contrast for text and controls.
- Do not communicate status through color alone.
- Support screen readers with meaningful labels.
- Provide button alternatives to swipe gestures.
- Respect text scaling and reduced motion.
- Ensure focus order and keyboard navigation on web/admin surfaces.
- Use descriptive error messages and inline validation.
- Avoid small text on image overlays.

## 13. Responsive admin dashboard

The admin dashboard should be functional and restrained rather than playful.

Primary sections:
- Overview.
- Owner accounts.
- Pet profiles.
- Health-record verification queue.
- Breeder verification queue.
- Reports and moderation.
- Audit logs.
- Configurable breed/species screening guidance.

Use tables with search, filters, pagination, clear status chips, and side panels for review. Require explicit confirmation for sensitive actions. Every verification decision must include a reason and audit record.

## 14. Flutter implementation guidance

Suggested structure:

```text
lib/
  app/
    app.dart
    router/
    theme/
      app_colors.dart
      app_typography.dart
      app_spacing.dart
      app_motion.dart
  core/
    network/
    storage/
    errors/
    widgets/
    accessibility/
  features/
    onboarding/
    authentication/
    owner_profile/
    pets/
    discovery/
    compatibility/
    matches/
    messaging/
    health_records/
    notifications/
    settings/
```

Implementation notes:
- Use BLoC/Cubit for feature state.
- Use a dedicated gesture controller for swipe cards.
- Keep swipe physics and visual rendering separate from API submission.
- Optimistically animate the card, but restore it if the API request fails.
- Use stable keys for card identity.
- Avoid loading all discovery images at once.
- Cache thumbnails and load full-resolution images on detail pages.
- Add widget tests for swipe thresholds, button alternatives, reduced motion, and error recovery.

## 15. Design handoff checklist

- [ ] Logo lockups and app icon.
- [ ] Light theme tokens.
- [ ] Dark theme tokens (later phase).
- [ ] Typography and spacing tokens.
- [ ] Buttons, inputs, chips, cards, sheets, dialogs.
- [ ] Navigation and selected-pet switcher.
- [ ] Onboarding and authentication.
- [ ] Pet creation and editing.
- [ ] Breeding discovery card and detail.
- [ ] Playdate and companion discovery variants.
- [ ] Compatibility explanation.
- [ ] Match animation.
- [ ] Matches and messaging.
- [ ] Health records and verification states.
- [ ] Empty, loading, offline, and error states.
- [ ] Report/block flows.
- [ ] Accessibility and reduced-motion behavior.
- [ ] Admin dashboard review screens.

## 16. Cursor design implementation prompt

Implement the PawGen interface using the existing repository's conventions. If the repository is empty, use Flutter with BLoC and a feature-first structure.

Follow this design specification:
- Warm neutral background, deep green primary, coral accent.
- Inter or Manrope typography.
- Rounded cards and restrained elevation.
- Photo-led pet discovery cards.
- Separate Breeding, Playdate, and Companion modes.
- Breeding mode must emphasize health-record status, pedigree information, missing data, and veterinary review.
- Never show a genetic compatibility percentage or imply that a swipe confirms breeding suitability.
- Build reusable components and design tokens before individual screens.
- Implement accessible swipe gestures with visible Like and Pass buttons.
- Use Rive or Lottie only for selected brand/match moments; use native Flutter animations for gesture-driven interactions.
- Include reduced-motion alternatives.
- Implement polished loading, empty, error, and offline states.
- Use realistic but clearly fictional seed data.
- Do not invent veterinary screening standards or present unverified records as verified.

Before coding, inspect the repository and summarize the proposed screen map, component system, and implementation sequence. Then implement in small, testable phases.
