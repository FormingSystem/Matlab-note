function check_arrange_lab(folder)
% 在独立的图窗中核对本节全部清单。可选参数为新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    count = check_array_lab(@arrange_lab,'arrange_arrays.m',folder);
    fprintf('ARRANGE_LAB_OK sections=%d\n',count)
end
