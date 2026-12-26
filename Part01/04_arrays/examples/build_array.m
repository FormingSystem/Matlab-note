% 定时器计划与接收表。列依次为时刻（ms）、甲路与乙路（mV）。
% SPDX-License-Identifier: Apache-2.0
t = 2:4:17
u = linspace(2,17,4)
D = [2 0 4; 6 2 3];
received = size(D,1)
B = zeros(numel(t),size(D,2))

% 单独核对时刻、收包记录与下一轮容量。
assert(isequal(t,[2 6 10 14]) && isequal(u,[2 7 12 17]))
assert(isequal(D,[2 0 4;6 2 3]) && received == 2)
assert(isequal(B,zeros(4,3)))
disp('BUILD_ARRAY_OK')
