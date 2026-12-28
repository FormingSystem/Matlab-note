% 订正后，找回指定时刻的有效帧。
% SPDX-License-Identifier: Apache-2.0
D = [1 8; 2 0; 3 9; 3 -1; 5 4];
work = D;
work(2,1) = 3;
code = work(:,2);
valid = (code >= 0) & (code <= 9) & (code == fix(code));
take = (work(:,1) == 3) & valid;
id = find(take);
report = [id work(take,:)]
size(report)
