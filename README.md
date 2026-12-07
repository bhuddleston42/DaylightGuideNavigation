# Daylight Guide Navigation

**Already using this addon?** Update it in place to keep your Daylight settings and window positions. It now shares its navigation code with [Guide Steward](https://www.curseforge.com/wow/addons/guide-steward), the recommended choice for new installations. You only need one. This Daylight package takes priority if both are enabled. Try /gv compact to toggle compact instructions.

![RestedXP instructions under the Daylight minimap](https://media.forgecdn.net/attachments/2316/4/daylight-navigation-png.png)

Follow RestedXP quest steps and find services from a shared Daylight guide window. Optionally use Zygor to plan travel to guide destinations and search detours.

- A Daylight-styled guide window shows active RestedXP steps and useful controls.
- A shared arrow keeps the guide and service-search detours at one on-screen position.
- Boat, zeppelin and flight legs show their transport symbol in the Daylight travel display; walking restores the directional arrow.
- Find vendors, innkeepers, other services and mailboxes without leaving your guide workflow.
- Recipe searches explain confirmed trainer sources and skill requirements when Glowey’s Recipes is installed, instead of looking for a nonexistent recipe item.
- When no matching service is on your continent, compare known overseas destinations using SPF travel estimates, then hand the destination to your selected routing engine.
- Cancel a search detour so the guide can resume.
- Choose native Zygor travel routing when Zygor Guide Viewer is installed. Its own arrow and transport controls guide the journey; RestedXP retains the instructions and quest progress.

## Requirements and controls

For WoW Forever. Requires [Daylight SPF](https://www.curseforge.com/wow/addons/daylight-spf), which uses DaylightUI and Shortest Path Forever. Install RestedXP Guides to use guide-step features. No guide content is included.

Use `/fd`, `/duifind`, or `/spfarrival`. For example, `/fd innkeeper` starts an innkeeper detour and `/fd cancel` returns control to the guide.

## What's a broker?

A broker is a small icon or live readout from an addon. Choose **Forever Guide** to open RestedXP with a left-click or Guide Steward settings with a right-click.

- **Ellesmere UI** — In Data Bars, add a **Broker Plugin** block and choose the source.
- **Daylight** — Pick the broker for a **Data Texts** slot in the Info Panel.
- **Standalone bars** — Try the new [Broker Warden](https://github.com/bhuddleston42/BrokerWarden), Titan Panel or Bazooka. One display is enough.

[Source code](https://github.com/bhuddleston42/DaylightGuideNavigation) · [Report an issue](https://github.com/bhuddleston42/DaylightGuideNavigation/issues)

Use `/fd routing zygor` to select Zygor, `/fd routing spf` to return to the existing navigation, and `/fd routing status` to check. The choice is also under Daylight UI Plugins > Guide Navigation > Guide routing and follows the Daylight profile. Zygor requires its navigation arrow and travel pathfinding enabled. Switching engines clears the current route. A manual Zygor waypoint or SPF journey pauses our guide routing; `/fd routing resume` resumes it. This does not load Zygor automatically or change the guide content.

## Publishing

Push a stable annotated version tag matching the TOC, such as `v1.10.0`, to publish. GitHub Actions validates the source and packages a GitHub release; the connected CurseForge native packager handles the CurseForge Release file through its push webhook. No CurseForge publishing token belongs in this repository or its Actions secrets.

## Feedback

[Report an issue](https://github.com/bhuddleston42/DaylightGuideNavigation/issues) with the addon version, expected behavior and Lua error if available.

## Testing

Release packaging and Lua syntax are checked automatically. Included regression tests use simulated game APIs. Real gameplay and combinations of third-party addons can expose additional issues; please report them.

Search arrival

Open /gv and adjust Search arrival distance. In Daylight, look under Guide routing.
/fd radius shows the arrival distance for this character. The default is 3 yards. Use /fd radius 5 to set a whole number from 1 to 50, or /fd radius reset to restore 3. This affects only search detours. Older SPF versions without held-route and journey-state support use their own arrival setting. Use /fd cancel if a map point is unreachable.
