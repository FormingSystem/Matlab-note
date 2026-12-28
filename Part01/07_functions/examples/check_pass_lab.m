function check_pass_lab(folder)
% 逐例检查图窗。指定尚不存在的目录时，另导出运行后的完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    cases = pass_cases();
    check_call_lab(cases,@pass_lab,'7.5　传入函数',folder);
    fprintf('PASS_LAB_OK sections=%d\n',numel(cases))
end
