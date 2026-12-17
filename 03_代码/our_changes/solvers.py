# solvers.py — 空占位模块（游政航 / feat/you-core）
#
# 背景：官方仓库 https://github.com/onefly123/PAS 在 commit
# ea6951bf815e30852d564e40399bb60d9b3a2ee3 中缺少 solvers.py，但 5 个入口脚本
# （sample_by_pca.py、sample_by_pca_deis.py、search_by_pca.py、
#   search_by_pca_deis.py、get_tea_traj.py）第 11 行都有 `import solvers`，
# 直接运行会报 ModuleNotFoundError: No module named 'solvers'。
#
# 在 CIFAR-10 的代码路径里，实际使用的是 pas_solvers / tea_solvers / plug_solvers，
# `solvers` 这个名字在入口脚本中未被引用，所以这里提供空模块即可，不需要也不应该
# 放任何算法代码。官方仓库文件保持原样（未修改）。
#
# 用法：由 03_代码/our_changes/run_cifar10.sh 通过 PYTHONPATH 自动加入本目录：
#   cd 03_代码/pas-official && bash ../our_changes/run_cifar10.sh
# 也可以手动：export PYTHONPATH=/path/to/03_代码/our_changes
