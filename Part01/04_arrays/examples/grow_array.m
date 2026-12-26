% 测试下标写入时自动补出的元素，第 1 列是时刻，第 2 列是读数。
% SPDX-License-Identifier: Apache-2.0
A = [1 2;3 4;5 6];
A(4,2) = 9;
last = A(end,:)
[peak,idx] = max(A(:,2))
