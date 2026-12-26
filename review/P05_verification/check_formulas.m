function check_formulas
%CHECK_FORMULAS 用无量纲的 double 行向量复算两步公式。
% SPDX-License-Identifier: Apache-2.0
    x = [-1 1 3];
    [u, y] = evaluate_formula(x);
    assert(matches_row(u, [-3 0 3]), '中间值应为一行三列的 [-3 0 3]。');
    assert(matches_row(y, [5 4 5]), '结果应为一行三列的 [5 4 5]。');

    % 输入倒序后，平方抹去了符号差异。只查 y 会漏掉顺序错误。
    [u_reverse, y_reverse] = evaluate_formula([3 1 -1]);
    assert(matches_row(u_reverse, [3 0 -3]), '倒序中间值应为 [3 0 -3]。');
    assert(matches_row(y_reverse, y), '三点倒序后距离应保持不变。');

    % 三个相同的结果换成一列，行列相减会得到九个零，掩盖方向错误。
    row = [5 5 5];
    column = [5; 5; 5];
    assert(isequal(column - row, zeros(3, 3)), '行列相减应得到三行三列的零。');
    assert(~matches_row(column, row), '误把列向量当成了行向量。');

    % 加入第四点，打破对称。末项用手算所得根号 52 的十进制近似值。
    [u4, y4] = evaluate_formula([-1 1 3 5]);
    assert(matches_row(u4, [-3 0 3 6]), '四点中间值或尺寸不符。');
    assert(matches_row(y4, [5 4 5 7.211102550927978]), '四点结果或尺寸不符。');
    fprintf('FORMULAS_OK u=%s y=%s y4(end)=%.15g\n', mat2str(u), mat2str(y), y4(end));
end

function [u, y] = evaluate_formula(x)
    u = (3 .* x - 3) ./ 2;
    y = sqrt(u.^2 + 16);
end

function ok = matches_row(actual, expected)
    % 先核对尺寸。仅对本实验个位数大小的结果采用 1e-12 的绝对容差。
    ok = isrow(expected) && isequal(size(actual), size(expected)) && ...
        all(abs(actual - expected) <= 1e-12, 'all');
end
