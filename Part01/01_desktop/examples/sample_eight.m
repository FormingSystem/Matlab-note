t = [0; 1; 2; 3; 8];
c = [1; 3; -1; 5; 7];
D = [t c]
last = D(end,:)

% 基础 MATLAB R2026b，两个 5×1 的 double 列合成 5×2 的原始记录。
% 末次采样移到第 8 秒。每行依次为采样时刻（秒）和原始码。−1 表示故障，仍保留整帧。
% SPDX-License-Identifier: Apache-2.0
