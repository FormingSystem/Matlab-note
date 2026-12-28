% 本次试验每秒一帧，原始码 -1 表示读数无效。
% SPDX-License-Identifier: Apache-2.0
folder = fileparts(mfilename('fullpath'));
T = readtable(fullfile(folder,'frames.csv'));
t = T.time_s;
c = T.code;
ok = c ~= -1;
bad_s = t(~ok)
missing_s = setdiff((0:5)',t)
valid = T(ok,:);
valid.current_mA = 0.5*(valid.code-1)
