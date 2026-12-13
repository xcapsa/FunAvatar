<img src="skills/funavatar/assets/branding/funavatar-logo.png" alt="FunAvatar's lime and coral avatar face" width="148">

# FunAvatar

**Give your avatar a character worth remembering.**

FunAvatar is a public skill for **Codex and Claude Code**. Its primary production route builds editable, rigged and animated characters directly in **Blender and Unity**. It also creates modeling references, tracks optional generator handoffs, and inspects/debugs avatar projects with separate tracking and runtime evidence.

[Visit the website](https://funavatar.mondovr.it) · [Download a release](https://github.com/xcapsa/FunAvatar/releases/latest) · [Share feedback](https://github.com/xcapsa/FunAvatar/issues/new/choose)

## What it does

| Your starting point | What FunAvatar helps produce |
| --- | --- |
| A character idea | An identity brief, signature features and a platform/input plan. |
| A sketch or reference image | A consistent master design and labeled modeling views when an image generator is available. |
| An approved design to build in 3D | Native Blender mesh/UV/material/armature/actions, reviewed export and Unity prefab/controllers when the compatible editor is available. |
| Another generator or an existing 3D export | A provider-neutral handoff and revision ledger; Tripo has a bundled optional API adapter. Other documented exports use manual import unless a real connector is available. |
| A Blender, Unity or VRChat problem | Compact native observations, a bounded reproduction plan, targeted fixes and clearly separated test evidence. |

Start with **one project and one primary chat per avatar**. Keep outfits, transformations and platform variants with the same character. Save shared conventions at project level and the approved design, assets and test evidence with that avatar.

A reference sheet is design guidance. A downloaded model is a 3D asset. A static report is an observation. Rig quality, SDK validation and behavior observed by another VRChat user each need their own checks. FunAvatar keeps these stages distinct and does not certify an avatar from a screenshot or upload it automatically.

## Install or update

Requires Python 3.10+. Installation and the core offline helper use the standard library, with no API key or background service.

```sh
git clone https://github.com/xcapsa/FunAvatar.git
cd FunAvatar
python3 install.py --target both
```

Use `--target codex` or `--target claude` for one host. The installer copies the skill to `~/.agents/skills/funavatar` for Codex and `~/.claude/skills/funavatar` for Claude Code. Invoke **`$funavatar`** in Codex or **`/funavatar`** in Claude Code. Start a new session if discovery needs refreshing.

For an existing unchanged installation:

```sh
git pull --ff-only
python3 install.py --target both --update
```

Updates verify managed file hashes, refuse unrecognized local changes and symlinks, stage both targets before replacement, and retain rollback backups outside skill discovery at `~/.local/share/funavatar/backups`. They do not change application settings. Preserve custom work before upgrading; the installer will not silently discard it.

### Windows workstation

To prepare a Windows PC from scratch (Blender, Unity for VRChat, Creator Companion, the agent CLIs, the Unity MCP server and a per-avatar project), use the [Windows setup](setup/README.md). It reports first, installs only listed free tools and leaves sign-ins, licenses and uploads to you.

### Optional automatic updates

After installing a release with the updater, you can ask FunAvatar to enable automatic updates for Codex, Claude Code or both. For example, from the repository:

```sh
python3 skills/funavatar/scripts/funavatar_update.py enable --target both
```

At the start of each new use, the skill checks for a stable release and updates the selected installations if eligible. It verifies the package, keeps backups and preserves local modifications by deferring the update. Without opt-in it makes no update request. No background service is installed.

Older users need one manual upgrade first. Hosts that only support uploading skill ZIPs still use their own import/update mechanism. See [update commands and limits](skills/funavatar/references/updates.md) for checking, updating once, disabling and handling offline or customized installations.

Discovery follows the [Codex skill guide](https://learn.chatgpt.com/docs/build-skills) and [Claude Code skill guide](https://code.claude.com/docs/en/skills). A portable skill ZIP is available in releases for environments that support manual skill uploads; account support and image tools vary by host.

## Try it

> Use FunAvatar to design a curious robot explorer. Give it a recognizable silhouette, expressive eyes and one useful signature interaction. Plan PC and native Quest versions, then prepare consistent front, back and side references.

> Use FunAvatar to track my existing 3D export without calling a paid service. Preserve the original, record its revision and assess fidelity to the approved design before rigging.

> Use FunAvatar to debug a toggle that works in my mirror but not for another player. Reuse my project and report local, remote and device evidence separately.

Codex uses its built-in image generator when available. Other hosts use an available connected tool; without one, FunAvatar provides a brief and runnable prompts and leaves images pending. It does not install or charge for a provider to hide missing capabilities.

## A clear brief and a demonstrated route

Start from an image, a clear prompt, or both. FunAvatar asks only for material missing decisions, studies relevant authorized avatars, and proves the difficult feature before expanding production. Two attempts without material visual progress trigger a change of method. A requested 5–10% error target needs defined measurements and visual acceptance; it is not a guaranteed similarity score. See [production strategy](skills/funavatar/references/production-strategy.md).

The [avatar-study guide](skills/funavatar/references/avatar-study.md) and offline package inspector trace assets, GUID/fileID dependencies and selected Unity declarations without importing or executing package content. Native observations and original behavior probes remain separate from static inventory and runtime certification.

## Native production and optional generators

Start with [native Blender/Unity production](skills/funavatar/references/native-production.md). The agent uses an available application interface, MCP or focused native `bpy`/C# Editor script to create and read back actual assets; it does not stop at a picture when an animated avatar was requested. A temporary toolchain fixture is only execution proof and is never delivered as the final character.

For a supplied photo, reconstruction now starts with [reference constraints and matched model comparisons](skills/funavatar/references/reference-reconstruction.md). Original images remain authoritative; generic geometry, unapproved redesigns and technical test counts cannot pass the appearance review. The offline fidelity helper checks the current evidence and can guard the next production command, refusing to launch it when the review is incomplete, stale or rejected. It does not judge pixels or guarantee an identical reconstruction.

The [tool catalogue](skills/funavatar/references/production-tools.md) documents Blender, Unity, Meshy, Tripo, Rodin/Hyper3D and suitable local alternatives, with optional Maya/ZBrush/Substance handoffs. Documented file interchange is distinct from an installed or tested automatic connector. Hardware, licensing, materials, rig and animation preservation are checked per route.

For responsive behavior use [tracking and environment requirements](skills/funavatar/references/tracking-environment.md) and the [avatar delivery contract](skills/funavatar/assets/avatar-contract.template.json). Body tracking/weights, hand tracking, FBT, actual animation states and secondary physics need separate evidence. Wind/water response depends on the application or a cooperating world and must have an explicit fallback; it is not automatic in every VRChat world.

The optional workflow helper supports a **manual, offline route** and explicitly authorized **Tripo API operations**. API work requires the user's provider, reference-upload scope, requested operations and numeric credit budget. Use `TRIPO_API_KEY` through the execution environment, never in a command argument or report.

`workflow.json` records input hashes, asset lineage, job/task IDs, reservations, observed charges and revision-specific checks. Submission intent is persisted before a paid request. Interrupted or ambiguous submissions are reconciled instead of automatically resubmitted. Credit reservations are local admission controls; they are not provider-enforced price caps.

Offline ledger commands run on macOS, Linux and native Windows. Online Tripo commands still require **macOS, Linux or WSL** because the safe downloader uses POSIX directory descriptors; on native Windows they refuse before any request. This limitation is separate from an avatar's VRChat target platform.

Read the [3D workflow](skills/funavatar/references/workflow-3d.md) for exact commands, recovery, accounting and current limitations, and the [Tripo profile](skills/funavatar/references/tripo.md) for input quality and reference fidelity.

## Guides and local tools

### Verified Blender, Unity and OSC work

The [agent pipeline](skills/funavatar/references/agent-pipeline.md) compares concrete upstream implementations with native workflows. Its [capability registry](skills/funavatar/assets/mcp-capability-registry.json) records pinned sources, licenses and incomplete/stub paths; an installed or connected tool is checked separately from a successfully executed operation.

- **Facial deformation probe:** inspects stored shape-key deltas against the real relative key inside Blender. Requested missing or empty shapes remain defects even if an upstream generator reports success. A nonzero delta is not an aesthetic or tracking certificate.
- **Measured budget checker:** validates a dated partial Good profile, separate mobile component limits and custom parameter bits. Unknown measurements remain unknown; it does not declare an official SDK rank.
- **OSC planner:** reads an explicit avatar config and prepares typed set/reset packets with identity and hash checks. It sends no packets, chatbox messages or audio; runtime control requires a separately authorized connector and actual client observations.
- **Report and export evidence:** native reports include source/configuration provenance, while the export checker tracks model dependencies and file hashes. Tripo task success remains separate from a materialized, verified download.

These helpers use native Blender or the Python standard library. The addition includes no copied third-party implementation, automatic server installation or avatar upload.

- [Character foundations and distinctive features](skills/funavatar/references/character-design.md)
- [Native authoring and execution checks](skills/funavatar/references/native-production.md)
- [Production tools and provider-neutral handoffs](skills/funavatar/references/production-tools.md)
- [Hand/full-body tracking, animation and environment](skills/funavatar/references/tracking-environment.md)
- [Concept prompts](skills/funavatar/references/prompt-recipes.md) and [visual review](skills/funavatar/references/review-rubric.md)
- [Modeling handoff and fidelity gate](skills/funavatar/references/technical-handoff.md)
- [Blender/Unity project checks](skills/funavatar/references/project-checks.md)
- [Export dependency manifests](skills/funavatar/references/export-bundles.md)
- [Runtime debugging](skills/funavatar/references/runtime-debug.md)
- [Measured performance and parameter budgets](skills/funavatar/references/performance-budgets.md)
- [OSC inspection, plans and runtime boundaries](skills/funavatar/references/osc-runtime.md)

The core helper creates briefs/prompts, checks image headers and hashes, reads compact native reports and prepares unexecuted debug plans. Blender's collector runs inside Blender; Unity's collector requires the user's authorized project and supported editor. Follow the current [VRChat Unity guidance](https://creators.vrchat.com/sdk/upgrade/current-unity-version/) before choosing an editor. Helper tests do not establish deformation, PhysBones, synchronization or native-device behavior for a real avatar.

## Something went wrong, or the result does not feel right?

**Please tell us.** Technical bugs, confusing instructions and subjective avatar feedback all help improve this project.

When you tell FunAvatar that a result does not match your intent, the skill prepares a short sanitized report, shows you exactly what it proposes to share, and asks whether you want to send it. Reporting is optional; your avatar work continues either way. There is no automatic telemetry or background upload.

Reports on GitHub are **public**. Share only the relevant prompt excerpt, expected/actual result, workflow stage and useful version/platform details. Do not include credentials, private URLs, full chats, personal details or avatar files you cannot publish. A report is considered delivered only when its issue URL is returned.

[Report a reproducible bug](https://github.com/xcapsa/FunAvatar/issues/new?template=bug_report.yml) · [Share avatar or skill feedback](https://github.com/xcapsa/FunAvatar/issues/new?template=user_feedback.yml)

Italiano e English sono entrambi benvenuti.

## Example and development

[L'Infissiologo](examples/infissiologo/) is an existing Oculandia human/sloth concept example with sheets, prompts and review notes. It illustrates the concept route; it is not a tested 3D VRChat avatar. Oculandia branding is opt-in and does not apply to unrelated characters.

```sh
python3 -m unittest discover -s tests -v
```

FunAvatar adapts the smallest-complete-intervention principle from Dietrich Gebert's [Ponytail](https://github.com/DietrichGebert/ponytail/blob/main/skills/ponytail/SKILL.md). See [third-party acknowledgements](THIRD_PARTY_NOTICES.md). The repository is publicly accessible; no project-wide open-source license is currently declared.

Independent project. Not affiliated with VRChat, OpenAI, Anthropic or Tripo.
