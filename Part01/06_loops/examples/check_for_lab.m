function check_for_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('for_loops.m',@for_lab,folder,22,[13 21],5);
    disp('FOR_LAB_OK sections=22')
end
