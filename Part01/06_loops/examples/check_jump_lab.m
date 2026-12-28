function check_jump_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('jump_loops.m',@jump_lab,folder,25,[],[]);
    disp('JUMP_LAB_OK sections=25')
end
