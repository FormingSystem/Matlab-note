function check_while_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('while_loops.m',@while_lab,folder,24,[10 11 12 14 17 18 20],[]);
    disp('WHILE_LAB_OK sections=24')
end
