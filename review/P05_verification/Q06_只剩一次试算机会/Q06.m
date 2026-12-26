function Q06
%Q06 在本地模拟两种计算过程，不向被测对象追加试算。
% SPDX-License-Identifier: Apache-2.0
    % 第一次指定 [3 5] 时，两种情况都能解释观测记录。
    firstA = ([5 3] - 2).^2;
    firstB = ([3 5] - 6).^2;
    assert(isequal(firstA, firstB, [9 1]), '两种解释都应符合第一次记录。');

    % 指定 [3 6]，甲把输入录反，乙改了减数。
    predA = ([6 3] - 2).^2;
    predB = ([3 6] - 6).^2;
    assert(isequal(predA, [16 1]) && isequal(predB, [9 0]), '两组预测应能区分甲乙。');

    % 反例只在纸上或本地推演。若选 [2 6] 就会再次碰巧相同。
    otherA = ([6 2] - 2).^2;
    otherB = ([2 6] - 6).^2;
    assert(isequal(otherA, otherB, [16 0]), '反例的最终结果应相同。');
    fprintf('Q06_OK predA=%s predB=%s\n', mat2str(predA), mat2str(predB));
end
