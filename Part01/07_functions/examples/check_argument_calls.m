% 复算 7.2。先分段试错，再运行整份清单，最后接在 7.1 后面运行。
% SPDX-License-Identifier: Apache-2.0
check_calls

function check_calls
    folder = fileparts(mfilename('fullpath'));
    for name = {'function_calls','argument_calls'}
        assert(strcmp(which(name{1}),fullfile(folder,[name{1} '.m'])))
    end
    cases = argument_cases();
    [expected,displayed,errors] = reference();
    assert(numel(cases)==36 && nnz(cellfun(@isempty,errors))==28)
    final = struct();
    outputs = cell(size(cases));
    for n = 1:numel(cases)
        item = cases(n);
        [~,name] = fileparts(item.file);
        file = fullfile(folder,item.file);
        assert(strcmp(which(name),file) && contains(item.call,[name '(']), ...
            '%s 调用名与文件名不一致。',item.label)
        code = strrep(fileread(file,'Encoding','UTF-8'),sprintf('\r\n'),newline);
        assert(strcmp(item.source,strtrim(code)) && contains(extractBefore(code,newline),[name '(']))
        [out,id,state] = function_run(item.call);
        assert(strcmp(id,errors{n}) && strcmp(out,displayed{n}), ...
            '%s 的诊断标识、回显或列对齐有变。',item.label)
        check_state(state,expected{n},item.label)
        fprintf('%s\n%s\n\n',item.label,out)
        % 整份运行跳过 %! 行，但【04】在错误调用前仍执行 a = 7。
        final = overlay(final,expected{n});
        if isempty(id), outputs{n} = out; end
    end
    [out,id,state] = function_run('run(''argument_calls.m'')');
    assert(isempty(id) && strcmp(out,strjoin(outputs(cellfun(@isempty,errors)),newline)), ...
        '7.2 整份脚本与各正常段的回显不同。')
    check_state(state,final,'7.2 整份脚本')
    [prior,err,vars] = function_run('run(''function_calls.m'')');
    assert(isempty(err))
    [both,err,varsBoth] = function_run('run(''function_calls.m''); run(''argument_calls.m'')');
    assert(isempty(err) && strcmp(both,[prior newline out]),'7.1 和 7.2 连跑时回显发生了变化。')
    check_state(varsBoth,overlay(vars,final),'7.1 和 7.2 连跑')
    check_variants
    check_limits
    fprintf('ARGUMENT_CALLS_OK sections=%d\n',numel(cases))
end

function result = overlay(result,current)
    % 后一段只覆盖本段写入的名字，其他旧值继续保留。
    for key = fieldnames(current).'
        result.(key{1}) = current.(key{1});
    end
end

function check_state(actual,expected,label)
    assert(isequal(sort(fieldnames(actual)),sort(fieldnames(expected))), ...
        '%s 留在工作区的变量名与预期不同。',label)
    for key = fieldnames(expected).'
        a = actual.(key{1});
        b = expected.(key{1});
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && isequal(a,b), ...
            '%s 的 %s 类型、尺寸或值有变。',label,key{1})
    end
end

function [state,displayed,errors] = reference
    % 每段从空工作区开始。C 是一个元胞数组，外层花括号让 struct 只构造一个结构体。
    state = {
        struct('x',[8 11],'y',[5 8])
        struct('x',5,'d',3)
        struct('y',[2 30])
        struct('a',7)
        struct()
        struct()
        struct()
        struct('y',13)
        struct('a',13,'b',5)
        struct('a',4)
        struct('a',4)
        struct('b',8)
        struct('a',4,'c',12)
        struct('ans',7)
        struct('ans',50)
        struct('k',2)
        struct('k',2)
        struct('r',0)
        struct()
        struct()
        struct('r',0,'ok',true)
        struct()
        struct('C',{{[2 5],4}})
        struct('a',5,'b',5,'d',7)
        struct()
        struct('v',[4 5 7 9],'k',3,'d',2)
        struct('v',[4 5 7 9],'a',1,'b',1,'c',4,'d',2)
        struct('a',2,'b',1,'c',0,'d',0,'e',0,'f',0)
        struct('x',5,'p',3,'q',2)
        struct('C',{{8,[1 4 7]}})
        struct('y',2,'hit',true)
        struct()
        struct()
        struct('a',1,'b',false,'c',2,'d',true,'e',3,'f',false)
        struct('x',[9 7 4 0],'k',3,'d',3,'m',4,'h',4)
        struct('C',{{[2 5],4,[1 4]}},'s',26,'t',26,'u',4,'v',5)
    };
    errors = repmat({''},36,1);
    errors{4} = 'MATLAB:badsubscript';
    errors{6} = 'MATLAB:minrhs';
    errors{7} = 'MATLAB:TooManyInputs';
    errors{32} = 'MATLAB:minrhs';
    for n = [19 20 25 33]
        errors{n} = 'MATLAB:unassignedOutputs';
    end
    displayed = {
        rows([8 11;5 8])
        rows([-5;5])
        [rows([2 30]) newline '   1   0']
        errors{4}
        rows([2;0])
        errors{6}
        errors{7}
        rows([1;9;2;13])
        [rows([3;3]) newline rows([13 5])]
        rows([1;4;3])
        [rows(2) newline '算第二项' newline rows(4)]
        [rows(2) newline '算第二项' newline rows(8)]
        [rows(3) newline '算第二项' newline rows([4 12])]
        [rows(0) newline 'ans =' newline rows([4;0;7])]
        ['只作记录' newline rows([50;5])]
        [rows(2) newline '已回到调用处']
        ['走到循环后' newline rows(2) newline '已回到调用处']
        rows(0)
        errors{19}
        errors{20}
        rows([0 0;0 1])
        [rows(7) newline rows([7 2 1]) newline rows(-2)]
        [rows([7 2]) newline rows([7 2 1]) newline rows([7 3])]
        [rows([5 5 7]) newline rows(-2)]
        errors{25}
        [rows([3 2]) newline rows(7)]
        rows([1 1;4 2])
        rows([2 1;0 0;0 0])
        rows([5 3 2])
        [rows([5 1 3]) newline rows([5 4])]
        rows([2 1])
        errors{32}
        errors{33}
        rows([1 0;2 1;3 0])
        rows([3 3;4 4])
        rows([26 26 4 5])
    };
end

function text = rows(values)
    % short、compact 下这些双精度整数每列占六个字符。
    text = sprintf([repmat('%6d',1,size(values,2)) '\n'],values.');
    text(end) = [];
end

function check_variants
    [out,id,st] = function_run('a = scaleCode(4,[]); b = scaleCode(4,2,[]);');
    assert(isempty(id) && strcmp(out,rows([2;3])) && st.a==9 && isequal(st.b,[]))
    fprintf('变式 09　scaleCode(4,[]) 得 %d，scaleCode(4,2,[]) 得 %s。\n',st.a,mat2str(st.b))
    [out,id,st] = function_run('replyOnly(4);');
    assert(isempty(id) && strcmp(out,'只作记录') && ~isfield(st,'ans'))
    fprintf('变式 15　空工作区执行 replyOnly(4); 显示“%s”，没有生成 ans。\n',out)
    [out,id,st] = function_run('a = leaveNow([4 0]); b = leaveLoop([4 0]);');
    assert(isempty(id) && strcmp(out,['走到循环后' newline '走到循环后']) && st.a==0 && st.b==0)
    fprintf('变式 16、17　[4 0] 中没有负数，两次都显示“走到循环后”，下标为 %s。\n',mat2str([st.a st.b]))
    [~,id,st] = function_run('r = 8; ok = true; [r,ok] = ratioTrial(6,0);');
    assert(strcmp(id,'MATLAB:unassignedOutputs'))
    check_state(st,struct('r',8,'ok',true),'旧值复验')
    fprintf('变式 19　%s，原有 r = %d 和 ok = true 均保留。\n',id,st.r)
    [r,ok] = ratioFlag(1e308,0.1);
    assert(r==Inf && ok && ~isfinite(r))
    fprintf('变式 21　ratioFlag(1e308,0.1) 得 r = %g，ok = %d，isfinite(r) = %d。\n',r,ok,isfinite(r))
    [a,b] = shortList(5);
    assert(isequal([a b],[5 6]))
    fprintf('变式 25　只向 shortList(5) 请求两项，得到 %s。\n',mat2str([a b]))
    for sample = {[4 5 7 9],[8 9]}
        v = sample{1};
        [k,d] = firstOver(v);
        count = sum(v>5);
        assert(count==2 && k==find(v>5,1) && d==v(k)-5)
        fprintf('变式 26　v = %s，firstOver 返回 %s，sum(v > 5) 得 %d 笔。\n', ...
            mat2str(v),mat2str([k d]),count)
    end
    [y,hit] = floorFlag(2,2);
    assert(y==2 && isequal(hit,false))
    fprintf('变式 34　输入等于下限时得到 %s，第二项表示未抬高。\n',mat2str([y hit]))
    for item = {zeros(1,0),8,[4 2 1],[9 6 1]}
        x = item{1};
        [k,drop] = firstDrop(x);
        j = find(diff(x)<=-3,1);
        expected = [0 0];
        if ~isempty(j), expected = [j+1 x(j)-x(j+1)]; end
        assert(isequal([k drop],expected))
        fprintf('变式 35　x = %s，尺寸 %s，得到 %s。\n',mat2str(x),mat2str(size(x)),mat2str([k drop]))
    end
    base = rowTotals(10);
    [s,u] = rowTotals(10,[2 5],zeros(1,0),4);
    [t,a,b,c] = rowTotals(10,[2 5],zeros(1,0),4);
    assert(base==10 && isequal([s u],[21 7]) && isequal([t a b c],[21 7 0 4]))
    fprintf('变式 36　无分组得 %d。三组为 [2 5]、空行、4，接前两项得 %s，接全得 %s。\n', ...
        base,mat2str([s u]),mat2str([t a b c]))
end

function check_limits
    % 用逻辑比较与 find 单独定位首项，核对省略、显式空和指定上限三种调用。
    values = [0 4 5 6];
    count = 0;
    for len = 0:5
        for n = 0:4^len-1
            digits = mod(floor(n ./ (4.^(0:len-1))),4);
            x = reshape(values(digits+1),1,len);
            [k,d] = firstOver(x);
            [i,e] = firstOver(x,[]);
            assert(isequal([k d],[i e]) && firstOver(x)==k)
            for hi = [0 4 5 6]
                j = find(x>hi,1);
                expected = [0 0];
                if ~isempty(j), expected = [j x(j)-hi]; end
                [a,b] = firstOver(x,hi);
                assert(isequal([a b],expected),'核对输入 %s 和上限 %d。',mat2str(x),hi)
                if hi==5, assert(isequal([k d],expected)), end
            end
            count = count+1;
        end
    end
    fprintf('变式 26～28　行长 0～5，每笔取 0、4、5、6，共 %d 行。上限 0、4、5、6 以及缺省和空上限均与参考结果一致。\n',count)
end
