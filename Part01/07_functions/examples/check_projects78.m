function [blocks,outputs,logText] = check_projects78()
% 无输出时复算整节。只取第一个输出时供图窗读取各段，不执行练习。
% SPDX-License-Identifier: Apache-2.0
    here = fileparts(mfilename('fullpath'));
    restore = projects78_path(); %#ok<NASGU>
    notes = {
        '脚本读 9，写入 y = 18。函数返回 18。外面仍是 5 和 10。'
        '首尾的 1 表示路径配置前、恢复后都找不到公开函数。中间只运行了一份入口脚本。'
        '公开函数能调用私有助手，外部直接调用失败。1.5 次采样无意义。'
        '拒绝 1.5 和 6，输入 3 得 6。末行的 1 表示路径已恢复。'
        '入口把 n 改成 5。调用失败，y 保留本段预设的旧值 8。'
        '两份脚本都改写 y。每次运行后先保存结果，得到的顺序由清单决定。'
    };
    expected = {
        'outside: 5 10 return: 18 outside: 5 10 before: 7 10 after: 7 14'
        '1 src\metrics\slot_total.m n = 5, y = 10 1'
        '1 10 0 2 4 6 8 10 3 MATLAB:UndefinedFunction'
        '0 -> 0 5 -> 10 1.5 -> MATLAB:expectedInteger 6 -> MATLAB:notLessEqual 3 -> 6 1'
        '1 MATLAB:UndefinedFunction n = 5, y = 8'
        'y = 8 y = 12 two=8 three=12'
    };
    [blocks,outputs,logText] = check_data_sections( ...
        fullfile(here,'projects78.m'),notes,expected, ...
        '第一篇 7.8　多文件程序与 MATLAB 工程',nargout~=1,here);
    if nargout ~= 1
        fprintf('PROJECTS78_OK sections=%d\n',numel(blocks))
    end
end
