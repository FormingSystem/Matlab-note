function [parts,labels] = loop_sections(filename)
% 图窗和复算程序共用随书脚本，按 %% 【01】标题 读取各段。
% SPDX-License-Identifier: Apache-2.0
    assert(any(strcmp(filename,{'for_loops.m','while_loops.m','compare_loops.m','nested_loops.m','jump_loops.m','state_loops.m','loop_review.m'})),'请选择本章提供的清单脚本。')
    source = fullfile(fileparts(mfilename('fullpath')),filename);
    script = fileread(source,'Encoding','UTF-8');
    [titles,blocks] = regexp(script,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(~isempty(titles) && isempty(strtrim(blocks{1})),'请检查清单分节。')
    labels = cellfun(@(s) strtrim(s(4:end)),titles,'UniformOutput',false);
    parts = cellfun(@strtrim,blocks(2:end),'UniformOutput',false);
    for n = 1:numel(labels)
        assert(startsWith(labels{n},sprintf('【%02d】',n)) && ~isempty(parts{n}), ...
            '请检查第 %d 段的清单号与正文。',n)
    end
end
