%PACKET_ROWS 按帧恢复交错排列的时刻和码值，保留原始行号。
% 基础 MATLAB。假定 raw 为已解码、每帧两项的完整数据包。
% SPDX-License-Identifier: Apache-2.0

raw = [0 1 1 3 2 -1 3 5 5 7];    % 秒、码值交替出现
D = reshape(raw,2,[]).';         % 第 1 列为秒，第 2 列为原始码
ok = D(:,2) ~= -1;                % 合法的零码必须保留
validRows = [find(ok) D(ok,:)]   % 原帧号、时刻、原始码
faultRows = [find(~ok) D(~ok,:)]
