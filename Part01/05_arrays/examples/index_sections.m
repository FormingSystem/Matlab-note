function [parts,labels] = index_sections()
% 以脚本中的分节为准，练习图窗和复算程序读取同一份清单。
% SPDX-License-Identifier: Apache-2.0
    source = fullfile(fileparts(mfilename('fullpath')),'index_arrays.m');
    script = fileread(source,'Encoding','UTF-8');
    [titles,blocks] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(~isempty(titles) && isempty(strtrim(blocks{1})), '请检查清单分节。')
    labels = cellfun(@(s) strtrim(s(4:end)),titles,'UniformOutput',false);
    parts = cellfun(@strtrim,blocks(2:end),'UniformOutput',false);
end
