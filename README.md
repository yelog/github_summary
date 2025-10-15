# 🌟 GitHub Summary CLI

> Lightweight shell helper that aggregates GitHub repository stars and forks for any public user.

## 📦 Features
- 🧮 Totals stars and forks across every repository owned by the target user.
- 📊 Prints a tidy, column-aligned table sorted by stargazer count.
- 🔁 Transparently paginates through the GitHub REST API until all repos are processed.
- 🛡️ Gracefully surfaces HTTP errors and missing dependency hints.

## 🚀 Quick Start
```bash
# Clone this repository (adjust the path as needed)
git clone https://github.com/<your-org>/github_summary.git
cd github_summary

# Run against any public GitHub username
sh github_summary.sh yelog
```

### ✅ Requirements
- `curl` for HTTP requests
- `jq` for parsing JSON payloads

> 💡 Tip: Export `GITHUB_TOKEN` to benefit from higher API rate limits during heavy usage.

## 🧰 Command Reference
| Command | Purpose |
| --- | --- |
| `sh github_summary.sh <github-username>` | Fetches repositories, orders them by stars, and prints totals. |
| `GITHUB_TOKEN=<token> sh github_summary.sh torvalds` | Uses an authenticated request to increase rate limits. |
| `shellcheck github_summary.sh` | Runs static analysis to catch common shell pitfalls. |
| `bash -n github_summary.sh` | Performs a quick syntax validation pass. |

## 📄 Sample Output
```text
> sh github_summary.sh yelog
Repository                                    Stars      Forks
hexo-theme-3-hexo                               726        209
layui-soul-table                                553        150
layui-select-multiple                           173        144
layui-table-merge                                89         61
vim-flash                                        54          3
TableGenerator                                   44         11
i18n.nvim                                        38          1
layui-soul-table-java                            26          8
marklive.nvim                                    15          2
yelog.github.io                                  12          2
blog                                              3         10
hexo-theme-yelog                                  3          3
ssm                                               1          1
swing-qq                                          1          2
.config                                           0          0
ant-design-vue                                    0          0
assets                                            0          0
awesome-neovim                                    0          0
ideavim-better-cmd                                0          0
markdown-preview.nvim                             0          0
mini-redis-desktop                                0          0
mysql2postgresql-jdbc-agent                       0          0
rust-redis-desktop                                0          1
vue-soul-ui                                       0          1
vue-sql-editor                                    0          0
website                                           0          0
yelog                                             0          0
总计                                         1738        609
```

## 🧑‍💻 Development Notes
- 🧱 Keep new utilities under `scripts/` and shared fixtures under `fixtures/` if the project expands.
- 📂 Follow the contributor playbook in `AGENTS.md` for coding standards and pull request expectations.
- 🔍 Prefer small, focused commits using Conventional Commit messages (e.g., `feat: support custom page size`).

## 🤝 Contributing
We welcome improvements! Review the guidelines in `AGENTS.md`, run the recommended checks, and include test notes or output snippets in your pull request description.

## 📬 Support
Questions or issues? Open an issue in this repository with reproduction steps and relevant command output so we can help quickly.

