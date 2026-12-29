function [blocks,outputs,logText] = check_limits902()
% 无输出时复算整节。只取第一个输出时供图窗读取各段，不执行练习。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = domain901_path(); %#ok<NASGU>
    notes = {
        '首行依次为原分母在 1 处的值、原表达式的极限和约分后表达式的代入值。'
        '从左到右是左极限、右极限和双侧求极限的返回值。'
        '上排是自变量趋向零时的极限。下排是自变量趋向正负无穷时的极限。'
        '首行给出默认变量。随后比较均取默认值、只指定趋近点和完整指定变量及点。'
        '依次为左极限、右极限、双侧结果和正无穷远处的极限。'
    };
    expected = {
        '[0, 2, 2]'
        '[-1, 1, NaN]'
        '[-Inf, Inf, Inf] [1, -1]'
        'x y y + 6 2*x + 3'
        '[-1, 1, NaN, 1]'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'limits902.m'),notes,expected, ...
        '第二篇 P09.02　极限、连续性与离散变化率（符号）',nargout~=1,here);
    if nargout ~= 1
        fprintf('LIMITS902_OK sections=%d\n',numel(blocks))
    end
end
