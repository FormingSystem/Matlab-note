function Q03
%Q03 检查步长生成的取样点和按位置相除的结果。
% SPDX-License-Identifier: Apache-2.0
    d = [2 5 4];
    x = 2:3:9;
    assert(isequal(x, [2 5 8]), '从 2 开始每次加 3，最后一个点应是 8。');
    y = (x.^2) ./ d;
    assert(isequal(y, [2 5 16]), '每项先平方，再除以对应的除数。');
    fprintf('Q03_OK x=%s y=%s\n', mat2str(x), mat2str(y));
end
