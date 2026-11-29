# Daylight Guide Navigation

Follow RestedXP quest steps and take Shortest Path Forever detours from a shared Daylight guide window.

- A Daylight-styled guide window shows active RestedXP steps and useful controls.
- A shared arrow keeps the guide and service-search detours at one on-screen position.
- Find vendors, innkeepers, other services and mailboxes without leaving your guide workflow.
- Recipe searches explain confirmed trainer sources and skill requirements when Glowey’s Recipes is installed, instead of looking for a nonexistent recipe item.
- Cancel a manual detour so the guide can resume.

## Requirements and controls

For WoW Forever. Requires [Daylight SPF](https://www.curseforge.com/wow/addons/daylight-spf), which uses DaylightUI and Shortest Path Forever. Install RestedXP Guides to use guide-step features. No guide content is included.

Use `/fd`, `/duifind`, or `/spfarrival`. For example, `/fd innkeeper` starts an innkeeper detour and `/fd cancel` returns control to the guide.

[Source code](https://github.com/bhuddleston42/DaylightGuideNavigation) · [Report an issue](https://github.com/bhuddleston42/DaylightGuideNavigation/issues)

## Publishing

Push a stable annotated version tag matching the TOC, such as `v1.8.2`, to publish. GitHub Actions validates the source and packages a GitHub release; the connected CurseForge native packager handles the CurseForge Release file through its push webhook. No CurseForge publishing token belongs in this repository or its Actions secrets.

## Feedback

[Report an issue](https://github.com/bhuddleston42/DaylightGuideNavigation/issues) with the addon version, expected behavior and Lua error if available.

## Testing

Release packaging and Lua syntax are checked automatically. Included regression tests use simulated game APIs. Real gameplay and combinations of third-party addons can expose additional issues; please report them.
