# Agent instructions: Windows workstation setup

Goal: prepare this Windows PC to build VRChat avatars with FunAvatar, at zero
cost. `toolchain.json` is the allowlist; `windows.ps1` does the work. Run
commands from the repository root in PowerShell.

## Order

1. Plan (changes nothing):
   `powershell -NoProfile -ExecutionPolicy Bypass -File setup\windows.ps1 -Json`
   Show the user what is missing.
2. Ask the user once whether they accept the package licenses (winget
   agreements, Unity Android SDK/NDK). Add `-AcceptAgreements` only after a
   clear yes in this session.
3. Install: same command with `-Install` (plus `-AcceptAgreements` if
   accepted). Open a new terminal so PATH updates, then run the plan again.
4. Connect agents: `-ConnectAgents`. This installs the FunAvatar skill
   (`$funavatar` in Codex, also read by Gemini CLI; `/funavatar` in Claude
   Code) and registers the Unity MCP server with telemetry disabled.
5. Avatar workspace: `-Avatar <Name>`, for example `-Avatar Funjamin`. It
   needs Unity Hub signed in once by the user.
6. Verify, do not assume: `codex mcp list`, `claude mcp list`, the plan output,
   and in Unity `Window > MCP for Unity` showing a connected client.
7. Report each item as present, done, failed or waiting for the user, with
   the log path the script prints.

## Stop and hand back to the user

- Every sign-in: ChatGPT/Codex, Claude, Google/Gemini, Kimi (`/login`),
  Unity Hub, VRChat. Never read, type, store or print passwords, API keys,
  tokens or 2FA codes.
- Accepting licenses or terms, including third-party MCP terms.
- Any payment, credit purchase or subscription. The budget is 0 euro.
- Uploading or publishing an avatar.
- Installing anything not listed in `toolchain.json`.

Edit only this repository, `%USERPROFILE%\FunAvatar`, and agent configuration
through each tool's own command (`codex mcp add`, `claude mcp add`) or the
script (`~\.gemini\settings.json`, with a backup).

## Running Codex with automatic review

Prefer Codex's Auto preset with the automatic reviewer, so sandbox
escalations such as `winget install` are reviewed instead of waiting for a
person:

```powershell
codex -c approval_policy=on-request -c approvals_reviewer=auto_review
```

Do not use `--dangerously-bypass-approvals-and-sandbox` or full access for
this setup. A denied step is reported, not retried another way.

## After setup

Use the FunAvatar skill for the avatar itself. Blender work runs through
`blender.exe --background --python <script>`; the official Blender Lab MCP
add-on is optional and installed by the user. Kimi Code and Gemini CLI can
review a plan or a report independently; give them the files, not the chat.
