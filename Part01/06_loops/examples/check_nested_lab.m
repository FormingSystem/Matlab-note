function check_nested_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('nested_loops.m',@nested_lab,folder,24,17,[]);
    disp('NESTED_LAB_OK sections=24')
end
