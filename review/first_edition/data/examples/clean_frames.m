function [valid,bad_s,missing_s] = clean_frames(T)
% 本次唤醒只允许 0 到 5 秒的整数时刻。允许缺帧，拒绝乱序和冲突。
% SPDX-License-Identifier: Apache-2.0
assert(istable(T) && height(T)>0,'frames:Empty','需要至少一行记录')
assert(isequal(T.Properties.VariableNames,{'time_s','code'}), ...
    'frames:Columns','需要按顺序提供 time_s 和 code 两列')
t = T.time_s;
c = T.code;
assert(isa(t,'double') && isreal(t) && iscolumn(t) && ...
    all(isfinite(t) & t==fix(t) & t>=0 & t<=5), ...
    'frames:Time','时间须为 0 到 5 之间的整数秒')
assert(all(diff(t)>0),'frames:Order','时间戳重复或倒序，请核对原始帧')
assert(isa(c,'double') && isreal(c) && iscolumn(c) && ...
    all(c==-1 | (isfinite(c) & c==fix(c) & c>=1 & c<=7)), ...
    'frames:Code','只接受故障码 -1 或 1 至 7 的整数码')

ok = c ~= -1;
bad_s = t(~ok);
missing_s = setdiff((0:5)',t);
valid = T(ok,:);
valid.current_mA = 0.5*(valid.code-1);
end
