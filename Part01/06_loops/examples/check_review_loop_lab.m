function check_review_loop_lab(folder)
% 逐题核对选择和运行回调。可指定一个尚未使用的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    check_loop_lab('loop_review.m',@review_loop_lab,folder,18,[],[]);
    disp('REVIEW_LOOP_LAB_OK sections=18')
end
