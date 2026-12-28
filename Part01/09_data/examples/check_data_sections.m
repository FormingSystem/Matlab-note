function [blocks,outputs,logText] = check_data_sections(path,notes,expected,title,verify,inputFolder)
% 第 9 章的教学图窗只解析清单。复算时比较各节和整跑的内容与顺序。
% SPDX-License-Identifier: Apache-2.0
    src = strrep(fileread(path,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    pieces = regexp(src,'(?m)^%% ','split');
    assert(isempty(pieces{1}) && numel(pieces)==numel(notes)+1)
    for i = 1:numel(notes)
        rows = splitlines(strtrim(pieces{i+1}));
        assert(startsWith(rows{1},sprintf('【%02d】',i)))
        blocks(i) = struct('label',rows{1},'code',strjoin(rows(2:end),newline),'note',notes{i});
    end
    outputs = cell(1,numel(blocks));
    logText = '';
    if ~verify
        return
    end
    if nargin < 6
        inputFolder = '';
    end
    assert(numel(expected)==numel(blocks))
    % 数值相同也可能排错列。让首行和下一行各列占相同的字符位置。
    rows = splitlines(run_record_block('disp([2 5 7;8 0 8])'));
    assert(numel(rows)==2 && isequal(isstrprop(rows{1},'digit'),isstrprop(rows{2},'digit')), ...
        '请检查首行的左侧缩进。')
    [~,base] = fileparts(path);
    logText = sprintf('%s\nMATLAB R%s，%s.m 分节实测\n',title,version('-release'),base);
    for i = 1:numel(blocks)
        outputs{i} = run_record_block(blocks(i).code,inputFolder);
        assert(strcmp(regexprep(strtrim(outputs{i}),'\s+',' '),expected{i}), ...
            '%s 回显异常：%s',blocks(i).label,outputs{i})
        logText = [logText newline blocks(i).label newline outputs{i} newline]; %#ok<AGROW>
    end
    complete = run_record_block(src,inputFolder);
    assert(strcmp(regexprep(strtrim(complete),'\s+',' '),strjoin(expected.',' ')), ...
        '整份执行时的回显与分节不符。')
end
