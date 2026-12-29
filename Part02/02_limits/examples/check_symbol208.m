function [blocks,outputs,logText] = check_symbol208()
% 无输出时复算整节。只取第一个输出时供图窗读取各段，不执行练习。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = limits902_path(); %#ok<NASGU>
    notes = {
        '先看符号导函数，再读两个指定点的斜率。'
    };
    expected = {
        '3*z^2 - 3 -3 9'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'symbol208.m'),notes,expected, ...
        '第二篇 2.8　导函数（符号选读）',nargout~=1,here);
    if nargout ~= 1
        fprintf('SYMBOL208_OK sections=%d\n',numel(blocks))
    end
end
