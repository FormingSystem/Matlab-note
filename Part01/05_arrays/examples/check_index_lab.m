function check_index_lab(folder)
% 在独立的图窗中核对 18 组回调。可选参数为新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    count = check_array_lab(@index_lab,'index_arrays.m',folder);
    assert(count==18,'5.2 应包含 18 段清单。')
    fprintf('INDEX_LAB_OK sections=%d\n',count)
end
