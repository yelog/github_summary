# Repository Guidelines

## 项目结构与模块组织
仓库主体为根目录下的 `github_summary.sh`，这是一个兼容 POSIX `sh` 的脚本，用于统计指定 GitHub 用户的仓库 Star 与 Fork 数。`README.md` 提供快速入门示例，可在本指南基础上扩展，未来若新增模块，请在根目录创建 `scripts/`、`tests/`、`docs/` 等清晰层级，保持职责单一。若需要存放示例响应或缓存数据，请将文件放到 `fixtures/` 或 `.tmp/`，同时在 `.gitignore` 中注明，避免污染仓库。推荐在脚本中封装可复用逻辑为函数（如 `fetch_page()` 或 `print_row()`），在清晰命名的 helper 区域集中维护，以便日后扩展排序或筛选能力。建议在 `README` 的扩展章节维护 architecture diagram 与 task checklist，帮助新贡献者快速理解数据流 data flow overview、依赖装配 dependency setup 与 输出格式 expectations。

## 构建、测试与开发命令
执行 `sh github_summary.sh <github-username>` 会调用 GitHub REST API 并按 Star 数降序输出仓库列表，运行前确认已安装 `curl` 与 `jq`。开发调试时可通过 `GITHUB_TOKEN=<your-token> sh github_summary.sh yelog` 提升 API 速率限制，同时验证凭证读取是否成功。建议使用 `shellcheck github_summary.sh`（ShellCheck static analysis）定位潜在隐患，或使用 `bash -n github_summary.sh` 进行语法校验；如需观察分页循环，可临时设置 `per_page=10` 并结合 `set -x` 调试，但提交前务必还原。

## 编码风格与命名约定
脚本采用两空格缩进与显式 `set -eu`/`set -o pipefail` 来确保失败即停，新增逻辑请延续这种保护式配置。变量命名保持小写下划线风格（如 `total_stars`），外部输入统一通过双引号包裹并使用 `${var}` 取值。输出格式通过 `printf "%-40s %10s %10s\n"` 对齐，若扩展列宽或增加指标，需同步调整格式字符串与表头，避免终端错列。建议在复杂条件或循环前加入轻量注释，说明分页、排序或错误处理的意图，提高未来维护效率。

## 测试指南
目前无自动化测试，提交前请至少针对真实用户名（如 `sh github_summary.sh torvalds`）与无仓库用户做手动验证，确认排序、分页与错误提示信息是否与期望一致。若引入缓存、过滤或输出格式变化，应附带手动测试记录，并优先创建 `tests/smoke.sh` 或类似脚本，将典型调用写成 `assert` 风格的检查（例如 `grep "总计"`）。也可以为 API 响应构造离线 JSON，放入 `tests/fixtures/torvalds.json`，通过 `jq` 模拟解析逻辑，确保分页拼接正确。后续如配置 CI pipeline，可在 GitHub Actions 使用 `ubuntu-latest` 环境运行 `shellcheck` 与 smoke 测试，产出 artifact 供审阅，并在 PR 检查列表中标记通过状态 checks passed。

## 提交与 Pull Request 指南
当前仓库尚无历史提交，建议沿用约定式提交（Conventional Commits）风格，例如 `feat: 支持自定义每页仓库数量`、`fix: 处理 403 速率限制错误`、`docs: 更新使用说明`。提交信息需简述动机与核心改动，并在正文列出影响范围或兼容性备注。发起 Pull Request 时请包含：变更概要、测试方式与结果、潜在风险、回滚策略；如涉及命令输出更新，可附终端截图或片段，方便审核者快速评估。保持 PR 小而集中，优先在描述中链接对应 issue 或任务追踪条目。若讨论中形成关键结论，请在 PR 描述或 review comment 中总结，并在合并前勾选 ready for review checklist，保持协作透明。

## 安全与配置提示
脚本依赖 GitHub 公共 API，频繁调用可能触发 rate limit，建议在本地通过 `export GITHUB_TOKEN=...` 配置个人令牌，并在 `.env.local` 或 `config/local.env` 中维护示例，避免直接写入脚本。提交前请确认未上传真实凭据或缓存数据，必要时使用 `git update-index --skip-worktree` 忽略临时文件。部署或自动化执行时，可在 CI 环境变量中注入令牌，并设置 `User-Agent` 字段反映工具名称，遵守 GitHub API 使用政策。
