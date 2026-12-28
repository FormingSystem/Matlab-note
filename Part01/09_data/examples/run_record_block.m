function raw = run_record_block(source)
% 只用于随附的已核对清单。每次调用都有新工作区，直接 load 只影响本次调用。
% SPDX-License-Identifier: Apache-2.0
    oldFormat = format;
    restoreFormat = onCleanup(@() format(oldFormat)); %#ok<NASGU>
    format short
    format loose
    raw = strrep(evalc(source),sprintf('\r\n'),newline);
    % 保留每行的左侧缩进。对整段用 strtrim 会把矩阵首行单独拉向左边。
    raw = regexprep(raw,'[ \t]+(?=\n|$)','');
    raw = regexprep(raw,'^\n+|\n+$','');
end
