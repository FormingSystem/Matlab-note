function check_state_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('state_loops.m',@state_lab,folder,25,[],[]);
    disp('STATE_LAB_OK sections=25')
end
