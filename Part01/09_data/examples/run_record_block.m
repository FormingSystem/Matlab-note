function raw = run_record_block(source,inputFolder)
% 只用于随附的已核对清单。每次调用都有新工作区，直接 load 只影响本次调用。
% SPDX-License-Identifier: Apache-2.0
    % 文件导入清单用相对文件名。运行结束或中途报错都要回到读者的目录。
    if nargin > 1 && ~isempty(inputFolder) && ~strcmp(pwd,inputFolder)
        previousFolder = pwd;
        restoreDir = onCleanup(@() cd(previousFolder)); %#ok<NASGU>
        cd(inputFolder)
    end
    oldFormat = format;
    restoreFormat = onCleanup(@() format(oldFormat)); %#ok<NASGU>
    format short
    format loose
    raw = strrep(evalc(source),sprintf('\r\n'),newline);
    % 保留每行的左侧缩进。对整段用 strtrim 会把矩阵首行单独拉向左边。
    raw = regexprep(raw,'[ \t]+(?=\n|$)','');
    raw = regexprep(raw,'^\n+|\n+$','');
end
