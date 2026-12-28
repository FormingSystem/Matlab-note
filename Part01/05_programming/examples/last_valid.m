function [row,n] = last_valid(D)
%LAST_VALID 返回最后一条有效的 [秒 原始码] 和有效帧数。
% 输入是 N×2 的 double 矩阵，允许 0×2 空包。-1 表示故障。
% SPDX-License-Identifier: Apache-2.0
    validateattributes(D,{'double'},{'2d','ncols',2,'real','finite'});
    assert(all(diff(D(:,1)) > 0),'时刻必须严格递增');
    c = D(:,2);
    assert(all(c >= -1 & c == fix(c)),'码值必须为 -1 或非负整数');

    rows = D(c ~= -1,:);
    n = size(rows,1);
    if n == 0
        row = zeros(0,2);
    else
        row = rows(end,:);
    end
end
