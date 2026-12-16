# Day 1 日志 · 张建宇（组长）

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-16 |
| 成员 | 张建宇（24281213） |
| 用时 | 约 4 小时 |

## 工作内容

- 建 Git 仓库并推到 GitHub：<https://github.com/zjyzjy177-che/ml-final-pas>（Private）。
- 建 5 个分支：`feat/qu-method`、`feat/you-core`、`feat/gao-extension`、`feat/wang-visual`、`feat/zhang-summary`。
- 拉组员：3 人已接受，1 人（`youyouyou333555-hash`）待接受邀请。
- 更新分工为 **4 台 RTX 4060 + Mac M4**；把组长的 20% 定为“Mac 复核 + 结果汇总 + 报告整合”。
- 写组长个人精读笔记（放在仓库外：`机器学习I/组长精读笔记.md`，不 push）。
- 检查 Mac 端环境：`torch 2.13.0`，`torch.backends.mps.is_available()=True`。
- 补 `env/setup_notes.md`、`env/environment.yml`、`logs/`、`results/`、`figures/` 占位。

## 遇到的问题与解决

| 问题 | 解决 |
|---|---|
| 本地 `大作业/` 不是 git 仓库 | `git init` + 关联 GitHub 远端 |
| GitHub 远端已有 `LICENSE` 初始 commit | `git fetch` + `git rebase origin/main` 后 push |
| 个人精读笔记差点被 push | 撤销本地 commit，把笔记移到仓库外 |
| 一位组员还没接受 collaborator 邀请 | 已发邀请，明天提醒 |

## 产出 / commit

- 仓库：<https://github.com/zjyzjy177-che/ml-final-pas>
- commit：`28c53a5 docs(zhang): update to 4 GPUs and leader Mac-check role`
- 文件：`env/setup_notes.md`、`env/environment.yml`、`logs/day1_zhang.md`

## 明天（Day 2）计划

- 写 `scripts/summarize.py`（读日志 → CSV → 表）。
- 准备 Mac 端 1k 张复核脚本（E12）。
- 确认 4 位组员的 WSL2/CUDA 环境状态。
