% 从有故障帧的双通道记录中查找峰值和同时超限的时刻。
% SPDX-License-Identifier: Apache-2.0
D = [0 6 2;1 -1 9;3 8 5;5 8 7;8 2 6];
ok = all(D(:,2:3) ~= -1,2);
id = find(ok);
U = D(ok,2:3);
avg = mean(U,1)
top = max(U(:,1));
rows = id(U(:,1) == top);
peaks = [rows D(rows,1)]
both = all(U >= 7,2);
when = D(id(both),1)
