function Q16
%Q16 同一码值反复出现，能否确定两个参数？基础 MATLAB R2026b，double。
% SPDX-License-Identifier: Apache-2.0
    c = [4; 4; 4];      % 3×1，码值
    I = [1; 1; 1];      % 3×1，参考电流，单位 A
    X = [c ones(size(c))];
    first = [0.25; 0];  % 2×1，第一项 A/码，第二项 A
    second = [0.5; -1];
    assert(rank(X) == 1 && isequal(X*first, I) && isequal(X*second, I));
    nextA = [8 1]*first;
    nextB = [8 1]*second;
    assert(nextA == 2 && nextB == 3);

    % 甲重复同一行，乙带来一个不同的码值。
    repeat = [X; 4 1];
    varied = [X; 8 1];
    assert(rank(repeat) == 1 && rank(varied) == 2);
    theta = varied \ [I; 2];
    assert(all(abs(theta - first) <= 1e-12));

    % 同一码对应不一致的参考值，两条线都可在码值 4 预测均值。
    changedI = [I; 1.25];
    first(2) = 0.0625;
    second(2) = -0.9375;
    assert(isequal(repeat*first, repeat*second) && all(repeat*first == sum(changedI)/4));
    fprintf('Q16_OK rank=[%d %d] at8=[%g %g] a=%.2f\n', ...
        rank(repeat), rank(varied), nextA, nextB, theta(1));
end
