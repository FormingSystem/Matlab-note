function check_loop_sequence
% 将全章脚本放在同一工作区依次运行，与各段独立执行的结果对照。
% SPDX-License-Identifier: Apache-2.0
    scripts = {'for_loops.m','while_loops.m','compare_loops.m', ...
        'nested_loops.m','jump_loops.m','state_loops.m','loop_review.m'};
    counts = [22 24 24 24 25 25 18];
    folder = fileparts(mfilename('fullpath'));
    expected = struct();
    outputs = cell(1,sum(counts));
    pos = 0;
    for k = 1:numel(scripts)
        parts = loop_sections(scripts{k});
        assert(numel(parts)==counts(k),'请核对 %s 的清单段数。',scripts{k})
        for j = 1:numel(parts)
            pos = pos+1;
            [state,outputs{pos}] = loop_run(parts{j});
            for name = fieldnames(state).'
                expected.(name{1}) = state.(name{1});
            end
        end
    end
    % 使用与逐段复算相同的回显格式，保留各段之间的同名变量。
    paths = strrep(fullfile(folder,scripts),'''','''''');
    commands = cellfun(@(p) ['run(''' p ''');'],paths,'UniformOutput',false);
    [actual,whole] = loop_run(strjoin(commands,newline));
    assert(strcmp(whole,[outputs{:}]),'按章连跑时的回显与分段复算不一致。')
    check_value(actual,expected,'全章工作区')
    fprintf('LOOP_SEQUENCE_OK scripts=%d sections=%d\n',numel(scripts),pos)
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
