function Q07
%Q07 基础 MATLAB R2026b。检查 4×2、5×2 的 double 记录，首列单位为秒。
% SPDX-License-Identifier: Apache-2.0
    A = [0 2; 2 4; 3 5; 6 7];
    B = [A; 8 -1];

    % 每次都按当前记录的末行定位。−1 是原始帧中的故障标记。
    tailA = A(end-1:end,:);
    dtA = A(end,1) - A(end-1,1);
    tailB = B(end-1:end,:);
    dtB = B(end,1) - B(end-1,1);
    assert(isequal(tailA, [3 5; 6 7]) && dtA == 3, '第一次应取第 3、4 行。');
    assert(isequal(tailB, [6 7; 8 -1]) && dtB == 2, '第二次应取第 4、5 行。');
    assert(isequal(B(3:4,:), tailA), '固定下标仍然取到旧窗口。');
    fprintf('Q07_OK tailA=%s dtA=%ds tailB=%s dtB=%ds\n', ...
        mat2str(tailA), dtA, mat2str(tailB), dtB);
end
