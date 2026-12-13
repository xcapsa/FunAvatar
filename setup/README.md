# Windows workstation setup

Prepares a Windows 10/11 PC for FunAvatar work on VRChat avatars: the tools,
the AI agents and one workspace per avatar. Everything listed is free.

| Part | What gets set up |
| --- | --- |
| Tools | Git, Python, uv, Node.js, Blender, Unity Hub, Unity 2022.3.22f1 with Android build support, VRChat Creator Companion, vrc-get |
| Agents | Claude Code, Codex CLI, Gemini CLI, Kimi Code |
| Connections | FunAvatar skill for Codex, Gemini CLI and Claude Code; MCP for Unity server (telemetry off) for Claude Code, Codex and Gemini CLI |
| Per avatar | `%USERPROFILE%\FunAvatar\avatars\<Name>`: delivery contract, 0-credit ledger, VRChat Unity project with SDK, VRCFury, lilToon, d4rkAvatarOptimizer, VRCQuestTools and the MCP for Unity package |

The exact sources are in [toolchain.json](toolchain.json). Unity follows
[VRChat's supported version](https://creators.vrchat.com/sdk/upgrade/current-unity-version/);
the 3.11 SDK betas move to Unity 6 and are not used here.

## Run it

From the repository root in PowerShell:

```powershell
# 1. See what is missing (changes nothing)
powershell -NoProfile -ExecutionPolicy Bypass -File setup\windows.ps1

# 2. Install, after reading the licenses you accept
powershell -NoProfile -ExecutionPolicy Bypass -File setup\windows.ps1 -Install -AcceptAgreements

# 3. In a new terminal: skill and MCP connections, then the avatar workspace
powershell -NoProfile -ExecutionPolicy Bypass -File setup\windows.ps1 -ConnectAgents -Avatar Funjamin
```

Or let an agent do it: open the repository in Codex and ask it to follow
[setup/AGENTS.md](AGENTS.md). With `approvals_reviewer=auto_review`, Codex's
automatic reviewer approves or refuses each install step.

## What stays with you

- Signing in to each app (Codex, Claude Code, Gemini CLI, Kimi Code, Unity
  Hub, VRChat). The script never handles passwords or keys.
- Accepting licenses: `-AcceptAgreements` is your decision.
- Kimi Code: add the `unity` server with `/mcp-config`.
- Optional: the official Blender Lab MCP add-on (Blender 5.1+) for live
  Blender control from Claude. Agents otherwise run Blender scripts directly.
- Uploading the avatar to VRChat.

The script writes a log to `%LOCALAPPDATA%\funavatar\setup-log.txt` and backs
up any JSON configuration it edits as `*.funavatar-backup`. Online Tripo
commands of the FunAvatar ledger need WSL on Windows; the offline ledger works
natively.
