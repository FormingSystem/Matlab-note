% 两个通道的读数按帧存放，单位为 mV。
% SPDX-License-Identifier: Apache-2.0
raw = [5 7;9 10;3 7];
bias = [1 2];
A = [2 0;1 1];
B = raw - bias;
X = B / A.'
gap = X*A.' - B
estimate = X * [0.5;0.5]
