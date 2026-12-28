function Q09
%Q09 基础 MATLAB R2026b。按时刻（秒）与原始码检查 5×2 的 double 记录。
% SPDX-License-Identifier: Apache-2.0
    prev = [3; -1; 8];
    assert(isequal(prev > 0, prev ~= -1), '上一批无法区分两个条件。');

    t = [0; 1; 3; 4; 6];
    c = [0; -1; 2; 0; -1];
    D = [t c];
    old = (c > 0);
    ok = (c ~= -1);
    valid = D(ok,:);
    fault = D(~ok,:);

    % 比较原始帧位置。漏掉两个零会改变帧数，却不会改变总和。
    assert(isequal(D(old,:), [3 2]), '旧程序只留下 3 秒的记录。');
    assert(isequal(valid, [0 0; 3 2; 4 0]), '有效帧应保留两个零。');
    assert(isequal(fault, [1 -1; 6 -1]), '只有两帧报告故障。');
    assert(sum(c(old)) == sum(c(ok)), '两版的码值之和应相等。');
    assert(sum(old) == 1 && sum(ok) == 3, '两版有效帧数应不同。');
    fprintf('Q09_OK oldCount=%d count=%d valid=%s fault=%s\n', ...
        sum(old), sum(ok), mat2str(valid), mat2str(fault));
end
