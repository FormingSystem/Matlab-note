% 每帧按秒、甲码、乙码排列。任一通道为 -1 就是故障帧。
% SPDX-License-Identifier: Apache-2.0
a = [1 0 9 3 8];
b = [7 5 -1 6 8 4 0 9 3];
buf = [a b];
n = 3*floor(numel(buf)/3);
D = reshape(buf(1:n),3,[]).';
tail = buf(n+1:end)
ok = (D(:,2) ~= -1) & (D(:,3) ~= -1);
good = [find(ok) D(ok,:)]
bad = [find(~ok) D(~ok,:)]
