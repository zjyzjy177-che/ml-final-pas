# Day 1 任务清单（建库 + 每人第一件事）

> 目标：**今天结束时，仓库建好、5 个人都能 clone、每人至少有 1 个 commit。**
>
> 老师会查“分工表—贡献声明—日志—git—答辩”是否一致；第一天的 commit 就是起点。

---

## 0. 组长先建库（张建宇）

### 0.1 本地初始化

```bash
cd "/Users/zhangjianyu/Desktop/Assignments/机器学习I/大作业"

git init
git add .
git status          # 检查：不要出现 00_作业要求/、论文原文 PDF、stats/、checkpoints/
git commit -m "chore(zhang): init project structure and templates"
git branch -M main
```

### 0.2 建 GitHub 私有仓库

**方式 A：有 `gh` CLI**

```bash
gh repo create ml-final-pas --private --source=. --remote=origin --push
```

**方式 B：网页建**

1. GitHub → New repository → 名字 `ml-final-pas` → **Private** → 不要勾 README。
2. 然后：

```bash
git remote add origin git@github.com:<你的用户名>/ml-final-pas.git
git push -u origin main
```

### 0.3 拉人

GitHub 仓库 → **Settings → Collaborators → Add people**，把另外 4 人拉进来。

> 如果老师/助教要查仓库，最后把老师账号也加进来，或提交时给公开链接。

### 0.4 建分支（可以组长建，也可以各自建）

```bash
git checkout -b feat/qu-method && git push -u origin feat/qu-method
git checkout main
git checkout -b feat/you-core && git push -u origin feat/you-core
git checkout main
git checkout -b feat/gao-extension && git push -u origin feat/gao-extension
git checkout main
git checkout -b feat/wang-visual && git push -u origin feat/wang-visual
git checkout main
git checkout -b feat/zhang-summary && git push -u origin feat/zhang-summary
git checkout main
```

---

## 1. 每个人今天做什么

### 张建宇（组长）

| 项目 | 内容 |
|---|---|
| 分支 | `feat/zhang-summary` |
| 任务 | 建库、拉人、建分支；补 `env/setup_notes.md` 模板；建 `results/`、`figures/` 占位；确认 `.gitignore`；准备 Mac 端 conda/PyTorch 环境（能 `import torch`） |
| 产出 | 仓库链接、`env/setup_notes.md`、`logs/day1_zhang.md`、`README.md` 里的仓库地址 |
| 验收 | 5 个人都能 clone；每人能 push 自己的分支；Mac 能 `import torch` |
| 第一条 commit | `chore(zhang): add env template, folders and mac notes` |

### 曲慧怡

| 项目 | 内容 |
|---|---|
| 分支 | `feat/qu-method` |
| 任务 | 装 WSL2 + CUDA（GPU4：RTX 4060 8GB）；clone PAS；跑 `nvidia-smi` / `torch.cuda.is_available()`；精读论文 3.1–3.3；写 1 页方法笔记；开始写报告引言 |
| 产出 | `logs/day1_qu.md`、`notes/method.md`、`02_报告/sections/01_引言_曲慧怡.md` |
| 验收 | `cuda.is_available()=True`；能用自己的话讲清“为什么 10 个参数够” |
| 第一条 commit | `feat(qu): add WSL2 env notes and method notes` |

### 游政航

| 项目 | 内容 |
|---|---|
| 分支 | `feat/you-core` |
| 任务 | 装 WSL2 + CUDA；clone 官方 PAS 到 `03_代码/pas-official/`；跑 `nvidia-smi`、`torch.cuda.is_available()`；尝试 `bash run.sh` 冒烟 |
| 产出 | `logs/day1_you.md`（版本、命令、报错、解决）；`03_代码/our_changes/run_cifar10.sh`（改好的 run.sh 副本） |
| 验收 | `cuda.is_available()=True`；能启动采样/至少跑通 import |
| 第一条 commit | `feat(you): add WSL2 env notes and run script` |

### 高旻昊

| 项目 | 内容 |
|---|---|
| 分支 | `feat/gao-extension` |
| 任务 | 装 WSL2 + CUDA；写 `.wslconfig`（16GB 机器：memory=8GB、swap=8GB）；clone PAS；跑通 import/冒烟 |
| 产出 | `env/wslconfig_gao.txt`、`logs/day1_gao.md` |
| 验收 | `nvidia-smi` 正常；`cuda.is_available()=True`；机器不卡死 |
| 第一条 commit | `feat(gao): add WSL2 config and env notes` |

### 汪汝灵洁

| 项目 | 内容 |
|---|---|
| 分支 | `feat/wang-visual` |
| 任务 | 装 WSL2 + CUDA（GPU3：RTX 4060 8GB）；clone PAS 到 `03_代码/pas-official/`；跑 `nvidia-smi`、`torch.cuda.is_available()`；读论文 4.1–4.3，整理实验设置表；把 `PPT大纲.md` 复制成 `PPT大纲_草稿.md` |
| 产出 | `logs/day1_wang.md`（版本、命令、报错、解决）、`notes/experiment.md`、`06_PPT与汇报/PPT大纲_草稿.md` |
| 验收 | `cuda.is_available()=True`；实验设置表能对上论文（数据集/NFE/指标/训练配置） |
| 第一条 commit | `feat(wang): add WSL2 env notes and experiment setup` |

---

## 2. 每个人开工前先做

```bash
git config --global user.name "你的真实姓名"
git config --global user.email "你的邮箱"

git clone git@github.com:<组长用户名>/ml-final-pas.git
cd ml-final-pas
git checkout feat/<你的分支>
```

> **必须用真实姓名**，否则老师用 `git log --author` 查不到你。

---

## 3. 今天结束前的验收（组长检查）

- [ ] 5 个人都接受了 collaborator 邀请
- [ ] 5 个人都能 clone
- [ ] 每人至少 1 个 commit（`git log --all --author="姓名"`）
- [ ] 没有把 `00_作业要求/`、论文原文 PDF、`stats/`、`checkpoints/`、`*.bin` 提交进去
- [ ] `README.md` 里有仓库链接
- [ ] 每个人在 `04_实验与日志/附录C_复现日志_模板.md` 里有一行 Day 1 记录

---

## 4. 发群里的一段话（可直接复制）

> 大家好，仓库建好了：`https://github.com/zjyzjy177-che/ml-final-pas`（private，已拉大家）。
>
> 今天每人做三件事：
> 1. 接受邀请，clone 仓库，切到自己的分支（分支名见 `08_过程材料/Day1任务清单.md`）。
> 2. 完成自己那一项 Day 1 任务（张建宇建库/环境模板；曲慧怡、游政航、高旻昊、汪汝灵洁四台 4060 装 WSL2+CUDA；曲慧怡另写方法笔记；汪汝灵洁另做实验设置表+PPT 草稿）。
> 3. 填一行复现日志，提交并 push 自己的分支。
>
> 要求：`git config user.name` 用真实姓名；commit message 格式 `feat(姓名): 做了什么`；今天结束前每人至少 1 个 commit。
>
> 不要提交 `stats/`、`checkpoints/`、`data/`、`*.bin`、`*.npz`、老师 PDF。

---

## 5. 常见问题

| 问题 | 处理 |
|---|---|
| `Permission denied (publickey)` | 配 SSH key，或用 HTTPS clone |
| `git log --author` 查不到自己 | `git config user.name` 改成真实姓名，重新 commit |
| WSL2 装完要重启 | 正常，重启后再 `nvidia-smi` |
| 16GB 机器卡死 | `.wslconfig` 设 `memory=8GB`、`swap=8GB`，关浏览器 |
| 不小心 `git add` 了大文件 | `git restore --staged <file>`，确认 `.gitignore` 生效 |
| `pas-official/` 被提交 | 已加入 `.gitignore`；如果已提交，`git rm -r --cached 03_代码/pas-official` |
