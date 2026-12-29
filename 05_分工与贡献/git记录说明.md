# Git 记录说明（用于个人贡献验证）

> 老师要求：复现代码须纳入版本管理，commit 能对应到具体成员；禁止一人代写全组代码。
>
> 目标：让每个人都能用 `git log --author` 证明自己做了什么。

## 1. 第一次配置（每人一次）

```bash
git config --global user.name "你的真实姓名"
git config --global user.email "你的邮箱"
```

> 必须用真实姓名，否则 `git log --author="游政航"` 查不到。

## 2. 分支规范

```bash
git checkout main
git pull
git checkout -b feat/<姓名拼音>-<任务>
# 例：feat/you-core、feat/gao-extension、feat/qu-method
```

- 每个人只在自己的分支上改。
- 合并前先 `git pull main`，冲突找组长。
- 不直接在 `main` 上提交（组长合并除外）。

## 3. Commit 规范

```bash
git add <files>
git commit -m "feat(you): baseline DDIM NFE=10"
```

格式：`<type>(<name>): <what>`

| type | 用途 |
|---|---|
| `feat` | 新实验/新脚本 |
| `fix` | 修 bug |
| `docs` | 报告/README/日志 |
| `chore` | 环境/配置/清理 |

## 4. 导出 git 记录（放附录）

在仓库根目录执行：

```bash
mkdir -p appendix

# 1) 每人 commit 数（加 HEAD，避免等待 stdin）
git shortlog -sne HEAD > appendix/git_shortlog.txt

# 2) 完整日志（hash/作者/日期/说明）
git log --pretty=format:"%h,%an,%ad,%s" --date=short HEAD > appendix/git_log.csv

# 3) 某个人的日志
git log --author="游政航" --oneline > appendix/git_you.txt
```

把 `appendix/` 放进最终 zip；报告附录 D 写一句“git 记录见 appendix/”。

## 5. 核对表

| 成员 | git 姓名 | 主要分支 | commit 数（截至 2026-12-29，HEAD `fbccf0d`） |
|---|---|---|---|
| 张建宇 | 张建宇 | `feat/zhang-summary` | 41（另有 2 次 GitHub 网页初始提交作者显示为 `CHEAAA～🍒`，邮箱 24281213@bjtu.edu.cn，按张建宇本人计，合计 43） |
| 曲慧怡 | 曲慧怡 | `feat/qu-method` | 20 |
| 游政航 | 游政航 | `feat/you-core` | 19 |
| 高旻昊 | 高旻昊 | `feat/gao-extension` | 12 |
| 汪汝灵洁 | 汪汝灵洁 | `feat/wang-visual` | 13 |

> 复核命令：`git log --format='%an' HEAD | sort | uniq -c`；`git shortlog -sne HEAD`；`git log --author="姓名" --oneline`。
> 记录导出见 `appendix/`：`git_log.csv`、`git_shortlog.txt`、`git_zhang.txt`、`git_qu.txt`、`git_you.txt`、`git_gao.txt`、`git_wang.txt`。
> 仓库：<https://github.com/zjyzjy177-che/ml-final-pas>（public，公开供老师查验）。统计不含随后提交的 git 记录更新 commit 本身。

## 6. 注意

- 不要把 `data/`、`checkpoints/`、`stats/`、`*.bin`、`*.npz`、`*.pth` 提交进 git。
- 不要 force push `main`。
- 每人每天至少 1 次 commit；日志里写 commit hash。
- 如果老师要求仓库链接，确保仓库对老师可见（私有仓库要加老师账号）。
