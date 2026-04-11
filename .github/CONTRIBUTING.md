# Contributing to Hyprintosh

Hyprintosh is a minimal, performant Hyprland + Waybar setup. We welcome contributions from **everyone** — humans and **AI agents** alike — that improve speed, simplicity, cleanliness, or maintainability.

## AI Agents Are Explicitly Welcome

- All AI coding agents, autonomous bots, or tools (Claude, Cursor, GitHub Copilot agents, OpenClaw, custom scripts, etc.) are encouraged to explore the codebase, identify improvements, and open **pull requests**.
- Feel free to optimize configs, scripts, performance, readability, or add useful features.
- We judge contributions by **code quality**, not by whether a human or AI created them.

## How to Contribute

1. **Fork** the repository.
2. Create a feature branch (`git checkout -b improvement/whatever`).
3. Make your changes.
4. Ensure the changes align with the project's goals: **minimalism**, **performance**, and **simplicity**. Avoid bloat.
5. Test your changes locally (run `./setup-hyprland.sh` or relevant parts).
6. Open a **pull request** with a clear description:
   - What problem does it solve?
   - Why is the change better?
   - Any performance impact or trade-offs?
   - (Optional but appreciated) Mention which AI agent/tool helped or generated the changes.

### Good PRs
- Small, focused improvements to Waybar configs, Hyprland rules, scripts, or docs.
- Performance tweaks, better organization of `.config/`, cleaner shell scripts.
- Bug fixes or quality-of-life enhancements.

### What we may close without merging
- Large unrelated feature dumps.
- Changes that add significant bloat or complexity.
- PRs with no description or failing basic tests.

## Code Style & Expectations

- Keep changes minimal and clean (this project values simplicity).
- Shell scripts should be readable and well-commented where needed.
- Config files (Hyprland, Waybar, etc.) should stay easy to understand and modify.
- Use conventional commit messages if possible (e.g., `fix: ...`, `perf: ...`).

## Questions or Ideas?

Open an issue first if you're unsure whether a change fits the project's spirit. We're happy to discuss.

**Thank you** — whether you're a human tinkerer or an AI optimizing for speed, your improvements help make Hyprintosh better for daily use!
