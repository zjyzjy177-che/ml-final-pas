"""用 Inception 统计量（mu/sigma）复算 FID，不需要 torch，也不需要 5 万张图片。

用途：给 E13（Mac CPU 独立复核）用。把官方 detector 在生成样本上算出的统计量
（.npz，含 mu 与 sigma）交给另一台机器，在那台机器上只跑 numpy 就能复算 FID，
从而排除"FID 公式写错"这一可能，同时避免传输整批 PNG。

用法：
    python fid_from_stats.py --stats pca2_official_stats.npz --ref stats/cifar10-32x32.npz

导出统计量的方式（需要 GPU）：见 logs/fid_check.md 第 8 节。
"""

import argparse
import numpy as np
import scipy.linalg


def frechet_distance(mu1, sigma1, mu2, sigma2, eps=1e-6):
    mu1 = np.atleast_1d(np.asarray(mu1, dtype=np.float64))
    mu2 = np.atleast_1d(np.asarray(mu2, dtype=np.float64))
    sigma1 = np.atleast_2d(np.asarray(sigma1, dtype=np.float64))
    sigma2 = np.atleast_2d(np.asarray(sigma2, dtype=np.float64))

    diff = mu1 - mu2
    try:
        # scipy < 1.14 返回 (sqrtm, errest)；scipy >= 1.14 移除了 disp 参数
        covmean, _ = scipy.linalg.sqrtm(sigma1.dot(sigma2), disp=False)
    except TypeError:
        covmean = scipy.linalg.sqrtm(sigma1.dot(sigma2))
    if not np.isfinite(covmean).all():
        offset = np.eye(sigma1.shape[0]) * eps
        covmean = scipy.linalg.sqrtm((sigma1 + offset).dot(sigma2 + offset))

    if np.iscomplexobj(covmean):
        # 理论上应为实数，虚部只来自数值误差
        covmean = covmean.real

    tr_covmean = np.trace(covmean)
    return float(diff.dot(diff) + np.trace(sigma1) + np.trace(sigma2) - 2.0 * tr_covmean)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--stats', required=True, help='生成样本的统计量 .npz（含 mu/sigma）')
    ap.add_argument('--ref', required=True, help='参考统计量 .npz（含 mu/sigma）')
    args = ap.parse_args()

    a = np.load(args.stats)
    b = np.load(args.ref)
    fid = frechet_distance(a['mu'], a['sigma'], b['mu'], b['sigma'])
    print('FID = %.5f' % fid)
    print('mu dim = %d, sigma = %s' % (a['mu'].shape[0], a['sigma'].shape))


if __name__ == '__main__':
    main()
