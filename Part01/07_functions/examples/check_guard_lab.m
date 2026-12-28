function check_guard_lab(folder)
% 逐例检查图窗。指定尚不存在的目录时，另导出运行后的完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    cases = guard_cases();
    check_call_lab(cases,@guard_lab,'7.7　输入检查',folder);
    fprintf('GUARD_LAB_OK sections=%d\n',numel(cases))
end
