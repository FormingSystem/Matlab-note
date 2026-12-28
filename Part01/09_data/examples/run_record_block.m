function raw = run_record_block(source)
% 只用于随附的已核对清单。每次调用都有新工作区，直接 load 只影响本次调用。
% SPDX-License-Identifier: Apache-2.0
    oldFormat = format;
    restoreFormat = onCleanup(@() format(oldFormat)); %#ok<NASGU>
    format short
    format loose
    raw = strtrim(strrep(evalc(source),sprintf('\r\n'),newline));
end
