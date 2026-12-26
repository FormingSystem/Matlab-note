function Q08
%Q08 基础 MATLAB R2026b。复现 4×2 的 double 记录中时刻（秒）与原始码错配。
% SPDX-License-Identifier: Apache-2.0
    t = [0; 1; 4; 6];
    c = [8; 7; 2; 9];
    D = [t c];
    c = [8; 2; 7; 9];
    report = D(2:3,:);

    % 末帧和总和都不变，但第 3 行的码仍是旧值。
    before = report;
    assert(isequal(size(D), [4 2]) && isequal(D(end,:), [6 9]), '核对尺寸与末帧。');
    assert(sum(D(:,2)) == 26 && sum(c) == 26, '交换两项不改变本题的和。');
    assert(D(3,2) == 2 && isequal(before, [1 7; 4 2]), '应能重现最初的错配。');

    % 按依赖顺序重算，先更新矩阵，再更新取出的两行。
    D = [t c];
    assert(isequal(report, before), '只更新矩阵时，报告仍是旧值。');
    report = D(2:3,:);
    assert(isequal(D, [0 8; 1 2; 4 7; 6 9]), '矩阵与原件不符。');
    assert(isequal(report, [1 2; 4 7]), '应重新提取中间两帧。');
    fprintf('Q08_OK before=%s after=%s codeAt4s=%d\n', ...
        mat2str(before), mat2str(report), D(3,2));
end
