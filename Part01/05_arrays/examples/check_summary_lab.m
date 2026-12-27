function check_summary_lab(folder)
% 在独立的图窗中核对本节全部清单。可选参数为新的导出目录。
% SPDX-License-Identifier: Apache-2.0
    if nargin==0
        folder = '';
    end
    count = check_array_lab(@summary_lab,'summary_arrays.m',folder);
    fprintf('SUMMARY_LAB_OK sections=%d\n',count)
end
