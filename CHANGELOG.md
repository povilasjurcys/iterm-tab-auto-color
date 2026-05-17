# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial release of the `iterm-tab-color` zsh plugin.
- Auto-color iTerm2 tabs based on VS Code Peacock `peacock.color` settings.
- Per-project `.iterm-config` support for `ITERM_TAB_COLOR`, `ITERM_TAB_NAME`,
  and `ITERM_TAB_ICON`.
- `chpwd` hook integration via `add-zsh-hook`.
- Manual helpers: `set_iterm_tab_color`, `reset_iterm_tab_color`,
  `set_tab_color_from_project`.

[Unreleased]: https://github.com/povilasjurcys/iterm-tab-auto-color
