function Q14
%Q14 用三个补点方案验证电荷估计与是否超过门限。
% 基础 MATLAB R2026b。double 列向量，时间用秒，电流用安培，电荷量用库仑。
% SPDX-License-Identifier: Apache-2.0
    t = [0;2;6];
    I = [1;3;1];
    direct = trapz(t, I);
    fullTime = [0;2;4;6];
    low = trapz(fullTime, [1;3;0;1]);
    high = trapz(fullTime, [1;3;4;1]);
    midpoint = trapz(fullTime, [1;3;2;1]);
    assert(isequal([direct low high midpoint], [12 8 16 12]), '分段电荷之和有误。');
    assert(low <= 13 && high > 13, '两种补点应给出不同的复查决定。');
    assert(midpoint == direct, '在原直线上补点应保持总量。');
    fprintf('Q14_OK direct=%g low=%g high=%g midpoint=%g\n', ...
        direct, low, high, midpoint);
end
