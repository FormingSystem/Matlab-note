function check_scope_lab(folder)
% 逐例检查图窗。指定尚不存在的目录时，另导出运行后的完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    cases = scope_cases();
    check_call_lab(cases,@scope_lab,'7.3　工作区',folder);
    fprintf('SCOPE_LAB_OK sections=%d\n',numel(cases))
end
