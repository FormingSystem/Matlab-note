% 复测记录。每行依次为输入码、读数（mV）。
% SPDX-License-Identifier: Apache-2.0
D = [4 8.5; 1 3.25; 3 7; 2 5.5];
code = D(:,1);
measured = D(:,2);
delta = measured - (2.*code + 1)
outside = abs(delta) > 0.25;
report = D(outside,:)
assert(isequal(delta,[-0.5;0.25;0;0.5]))
assert(isequal(report,[4 8.5;2 5.5]))
disp('READ_ROWS_OK')
