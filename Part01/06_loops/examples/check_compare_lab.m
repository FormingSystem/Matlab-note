function check_compare_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('compare_loops.m',@compare_lab,folder,24,[8 17 18 19 20 24],[]);
    disp('COMPARE_LAB_OK sections=24')
end
