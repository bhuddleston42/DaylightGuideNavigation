## 1.10.3

Final update. All future improvements ship in Guide Steward.

Install [Guide Steward](https://www.curseforge.com/wow/addons/guide-steward) 0.5.0 or later with RestedXP Guides and Shortest Path Forever. Keep Daylight SPF enabled. Leave both guide addons enabled, log in on each character that used Daylight Guide Navigation, then log out normally to save. After each character has imported its settings, remove Daylight Guide Navigation. Keep Guide Steward for future updates.

## 1.10.2

- Set the search arrival distance in settings. Recover blank embedded RestedXP cards after scrolling or resizing while preserving guide progress.

## 1.10.0

- Share navigation with Guide Steward while retaining the existing Daylight folder, saved settings and guide position. Keep this package enabled to continue using your existing profile.
- Add a Guide Steward broker, optional compact instructions, transport symbols and overseas service search. Correct RestedXP coordinates passed to Zygor.

## 1.9.0

- Add optional native Zygor travel for RestedXP destinations and service-search detours. Select it through the Guide routing page or `/fd routing zygor`; existing navigation remains the default.
- Keep Zygor's travel arrow and transport actions, and leave RestedXP guide instructions and progress unchanged. Switching engines clears the current route.
- Pause guide routing for manual navigation, defer route changes during combat, and resume the guide after a search detour ends or is cancelled. `/fd routing resume` returns from manual navigation.

## 1.8.6

- Resolve missing active-card rectangles after docking and mouseover before attempting a new layout. This addresses a gap in the earlier blank-panel recovery.
- Keep native anchors, scroll position and input handlers. Rectangle reads can run during combat; fallback layout writes still wait until combat ends. No polling is added.

## 1.8.5

- Recover an active-card layout after mouse/scroll activity when RXP's container has valid geometry but all shown cards lack screen positions. Ask RXP to perform its own layout after normal rendering settles.
- Preserve healthy and partially clipped cards, intentional folding, scrolling, guide progress and native input handlers. Defer recovery during combat and bound failed attempts without polling.

## 1.8.4

- Explain trainer-taught recipes when a recipe search has no vendor match. “recipe elixir of minor strength” now identifies Alchemy skill 15 instead of claiming there are no known locations.
- Use Glowey’s Recipes' optional public API for the source and skill requirement. Keep real vendor-recipe searches and active navigation unchanged.

## 1.8.3

- Profession searches recognize trainer titles such as Leatherworker, Tailor and Alchemist, including common abbreviations.
- Generic profession searches exclude supplies vendors and specialization-only trainers. Explicit specialization searches remain available.
- Search detours report arrival in local chat, including destinations already nearby, so the return to normal guide navigation is clear.

## 1.8.2

- Published the standalone Daylight Guide Navigation companion for WoW Forever.
- Native active RestedXP steps and targets in a Daylight guide window.
- One shared navigation arrow with manual SPF detours.
- Find vendors, services and mailboxes without leaving the guide workflow.
- Added stable GitHub-tag releases and automated package validation.
