function check_array_sequence
%CHECK_ARRAY_SEQUENCE 每段独立复算，再在同一工作区从 5.1 连跑到章末。
% SPDX-License-Identifier: Apache-2.0
    scripts = {'build_arrays.m','index_arrays.m','mask_arrays.m','arrange_arrays.m', ...
        'compute_arrays.m','summary_arrays.m','record_arrays.m','array_review.m'};
    counts = [15 18 22 18 18 20 24 12];
    paths = fullfile(fileparts(mfilename('fullpath')),scripts);
    expected = struct();
    transcripts = cell(size(paths));
    for k = 1:numel(paths)
        code = fileread(paths{k},'Encoding','UTF-8');
        [titles,parts] = regexp(code,'(?m)^%% [^\r\n]*\r?\n','match','split');
        assert(numel(titles)==counts(k) && isempty(strtrim(parts{1})), ...
            '%s 的清单分节不符。',scripts{k})
        outputs = cell(size(titles));
        for j = 1:numel(titles)
            assert(startsWith(titles{j}(4:end),sprintf('【%02d】',j)), ...
                '%s 第 %d 段的序号不符。',scripts{k},j)
            % 试错行保持注释。各节的检查程序另行验证报错，顺读时不执行。
            [values,outputs{j}] = snapshot(parts{j+1});
            names = fieldnames(values);
            for n = 1:numel(names)
                key = names{n};
                expected.(key) = values.(key);
            end
        end
        transcripts{k} = [outputs{:}];
    end
    [actual,whole] = snapshot(paths);
    for k = 1:numel(paths)
        assert(strcmp(regexprep(transcripts{k},'\s+',' '),regexprep(whole{k},'\s+',' ')), ...
            '按章连跑时，%s 的回显与分段复算不一致。',scripts{k})
    end
    % 同名变量以最后一次写入为准，其余变量应保留原值。
    check_value(actual,expected,'全章工作区')
    fprintf('ARRAY_SEQUENCE_OK scripts=%d sections=%d\n',numel(paths),sum(counts))
end

function [seqData,seqOutput] = snapshot(seqInput)
    format short
    format compact
    if iscell(seqInput)
        seqOutput = cell(size(seqInput));
        for seqIndex = 1:numel(seqInput)
            seqOutput{seqIndex} = evalc('run(seqInput{seqIndex})');
        end
    else
        seqOutput = evalc(seqInput);
    end
    % 先收齐变量，再交给外层遍历，避免覆盖清单中的 k 等下标。
    seqNames = setdiff(who,{'seqInput','seqIndex','seqOutput'});
    seqData = cell2struct(eval(['{' strjoin(seqNames,',') '}']),seqNames,2);
end

function check_value(actual,expected,path)
    % 元胞和结构体也要检查到内部，同值的整数、浮点数与逻辑值不能互换。
    assert(strcmp(class(actual),class(expected)) && isequal(size(actual),size(expected)), ...
        '%s 的类型或尺寸不符。',path)
    if isstruct(expected)
        keys = fieldnames(expected);
        assert(isequal(sort(fieldnames(actual)),sort(keys)),'%s 的字段名不符。',path)
        for i = 1:numel(expected)
            for j = 1:numel(keys)
                key = keys{j};
                check_value(actual(i).(key),expected(i).(key),sprintf('%s(%d).%s',path,i,key))
            end
        end
    elseif iscell(expected)
        for i = 1:numel(expected)
            check_value(actual{i},expected{i},sprintf('%s{%d}',path,i))
        end
    else
        assert(isequaln(actual,expected) && (~isnumeric(expected) || isreal(actual)==isreal(expected)), ...
            '%s 的值或实复属性不符。',path)
    end
end
