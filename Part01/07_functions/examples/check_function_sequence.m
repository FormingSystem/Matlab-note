% 在独立练习会话复算全章调用脚本。7.3 会重置示例函数的持久量。
% 7.6 由 check_debug 独立核对行前状态和断点清理。
% SPDX-License-Identifier: Apache-2.0
check_sequence()

function check_sequence()
    folder = fileparts(mfilename('fullpath'));
    scripts = {'function_calls','argument_calls','scope_calls','handle_calls', ...
        'pass_calls','guard_calls','function_review'};
    assert(~ismember('bookZero73',who('global')),'Book:Busy', ...
        '全局名 bookZero73 已占用。请另开练习会话，原值不动。')
    commands = cell(size(scripts));
    sections = 0;
    for k = 1:numel(scripts)
        file = [scripts{k} '.m'];
        assert(strcmp(which(scripts{k}),fullfile(folder,file)),'请检查 %s 的位置。',file)
        code = fileread(fullfile(folder,file),'Encoding','UTF-8');
        labels = regexp(code,'(?m)^%% 【(\d+)】','tokens');
        assert(~isempty(labels),'%s 没有编号清单。',file)
        for j = 1:numel(labels)
            assert(strcmp(labels{j}{1},sprintf('%02d',j)),'%s 第 %d 段编号不符。',file,j)
        end
        sections = sections + numel(labels);
        commands{k} = sprintf('run(''%s'');',file);
    end

    % 各节单独运行时也保留 %! 注释。只叠加这次真正留下的变量。
    expected = struct();
    outputs = cell(size(scripts));
    for k = 1:numel(scripts)
        [outputs{k},part] = replay(commands{k},scripts{k});
        for name = fieldnames(part).'
            expected.(name{1}) = part.(name{1});
        end
        % 在 7.5、7.7 和章末三个交界处检查，避免后一次赋值掩盖前一处错误。
        if k < 5
            continue
        end
        [out,actual] = replay(strjoin(commands(1:k),newline),scripts{k});
        shown = outputs(1:k);
        assert(strcmp(out,strjoin(shown(~cellfun(@isempty,shown)),newline)), ...
            '连跑到 %s 时，回显与独跑不一致。',scripts{k})
        check_value(actual,expected,scripts{k})
        check_handles(actual,fieldnames(part))
        fprintf('连跑到 %s，回显、工作区和保留的句柄通过检查。\n',scripts{k})
    end
    fprintf('FUNCTION_SEQUENCE_OK scripts=%d sections=%d\n',numel(scripts),sections)
end

function [out,state] = replay(code,label)
    [out,id,state] = function_run(code);
    assert(~ismember('bookZero73',who('global')),'%s 留下全局量 bookZero73。',label)
    assert(isempty(id),'运行到 %s 时出现意外错误 %s。',label,id)
end

function check_value(a,b,label)
    assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)), ...
        '%s 的类型或尺寸改变。',label)
    if isstruct(b)
        keys = fieldnames(b);
        assert(isequal(sort(fieldnames(a)),sort(keys)),'%s 的字段名不符。',label)
        for j = 1:numel(b)
            for key = keys.'
                name = key{1};
                check_value(a(j).(name),b(j).(name),sprintf('%s(%d).%s',label,j,name))
            end
        end
    elseif iscell(b)
        for j = 1:numel(b)
            check_value(a{j},b{j},sprintf('%s{%d}',label,j))
        end
    elseif isa(b,'function_handle')
        assert(strcmp(func2str(a),func2str(b)),'%s 的句柄定义改变。',label)
    else
        assert(isequaln(a,b) && (~isnumeric(b) || isreal(a)==isreal(b)), ...
            '%s 的值或实复属性不符。',label)
    end
end

function check_handles(state,written)
    % 同名句柄可能有不同的捕获值。只试读未被本节覆盖的旧句柄，不调用 copy 或 inc。
    probes = {'read',{},13; 'q',{},3; 'ra',{},-2; 'rb',{},4; ...
              'count',{},2; 'h',{3},7; 'w',{0.02*log(2)},1.65};
    for j = 1:size(probes,1)
        name = probes{j,1};
        if ismember(name,written)
            continue
        end
        args = probes{j,2};
        actual = state.(name)(args{:});
        target = probes{j,3};
        if strcmp(name,'w')
            assert(abs(actual-target)<=32*eps(3.3),'旧电压函数的时间常数改变。')
        else
            check_value(actual,target,name)
        end
    end
end
