function check_review_function_lab(folder)
% 逐例检查图窗。指定尚不存在的目录时，另导出运行后的完整图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    cases = review_function_cases();
    check_call_lab(cases,@review_function_lab,'第 7 章　复习',folder);
    fprintf('FUNCTION_REVIEW_LAB_OK sections=%d\n',numel(cases))
end
