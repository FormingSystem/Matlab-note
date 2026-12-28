% 复算 7.4。既检查本次的回显，也检查留下的句柄下次能算出什么。
% SPDX-License-Identifier: Apache-2.0
check_calls

function check_calls
    folder = fileparts(mfilename('fullpath'));
    for name = {'function_calls','argument_calls','scope_calls','handle_calls'}
        assert(strcmp(which(name{1}),fullfile(folder,[name{1} '.m'])))
    end
    assert(~ismember('bookZero73',who('global')),'Book:Busy', ...
        '7.3 连跑用的全局名 bookZero73 已占用。请另开练习会话，原值不动。')
    cases = handle_cases();
    [states,outputs,errors] = reference();
    assert(numel(cases)==38 && nnz(~cellfun(@isempty,errors))==8)
    fprintf('各段在独立函数工作区中运行。按清单顺序记录报错前的显示及错误标识。\n\n')
    final = struct();
    for n = 1:numel(cases)
        item = cases(n);
        check_file(folder,item,n)
        [out,id,state] = function_run(item.call);
        assert(strcmp(id,errors{n}) && strcmp(out,outputs{n}), ...
            '%s 的诊断标识、回显或列对齐有变。',item.label)
        check_state(state,states{n},item.label)
        fprintf('%s\n%s\n\n',item.label,out)
        % 这几段在赋值后执行 clear。整份脚本里，旧的同名变量也不再保留。
        switch n
            case 3
                final = rmfield(final,'h');
            case 13
                final = rmfield(final,'k');
            case 17
                final = rmfield(final,'add');
            case 19
                final = rmfield(final,'a');
        end
        final = overlay(final,states{n});
        % 整份脚本只跳过 %! 行。【11、21、35】的正常显示仍然存在。
        if ~isempty(errors{n})
            outputs{n} = erase(outputs{n},errors{n});
            outputs{n} = regexprep(outputs{n},'\n$','');
        end
    end
    [out,id,state] = function_run('run(''handle_calls.m'')');
    assert(isempty(id) && strcmp(out,strjoin(outputs(~cellfun(@isempty,outputs)),newline)), ...
        '7.4 整份脚本的回显与分段核对不符。')
    check_state(state,final,'7.4 整份脚本')
    earlier = 'run(''function_calls.m''); run(''argument_calls.m''); run(''scope_calls.m'');';
    [prior,err,vars] = function_run(earlier);
    assert(isempty(err))
    [both,err,varsBoth] = function_run([earlier ' run(''handle_calls.m'')']);
    assert(isempty(err) && strcmp(both,[prior newline out]),'四节连跑时回显有变。')
    check_state(varsBoth,overlay(vars,final),'7.1～7.4 连跑')
    assert(~ismember('bookZero73',who('global')))
    fprintf('7.4 整跑跳过 8 条试错行，保留 30 段正常回显和【11、21、35】出错前的显示。\n')
    fprintf('再按 7.1、7.2、7.3、7.4 连跑，回显、工作区和句柄调用检查均通过。\n')
    check_shared
    check_arrays
    label = 'abs';
    % 刻意比较 feval 按函数名调用和字符向量的下标读取。
    assert(feval(label,2)==2 && label(2)=='b') %#ok<FVAL>
    fprintf('变式 02　字符向量 abs 按名字调用得到 2，按位置索引得到 b。\n')
    v = [1e200 2e200];
    [p,j] = max(v.^2,[],2);
    [~,k] = max(abs(v),[],2);
    assert(p==Inf && j==1 && k==2)
    fprintf('变式 25　两项平方均溢出，按平方结果取首项为第 1 列，按原值幅度取第 2 列。\n')
    check_charge
    fprintf('HANDLE_CALLS_OK sections=%d\n',numel(cases))
end

function check_file(folder,item,n)
    [~,name] = fileparts(item.file);
    file = fullfile(folder,item.file);
    code = strrep(fileread(file,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    assert(strcmp(which(name),file) && strcmp(item.source,strtrim(code)))
    if n==5
        assert(strcmp(name,'getRule74') && contains(code,'function y = liftCode74('))
        assert(isempty(which('liftCode74')) && contains(item.call,'liftCode74('))
    elseif startsWith(code,'function ')
        assert(contains(item.call,[name '(']) && contains(extractBefore(code,newline),[name '(']))
    else
        assert(strcmp(extractBefore(item.call,newline),name),'%s 没有先运行配套脚本。',item.label)
    end
end

function result = overlay(result,current)
    for key = fieldnames(current).'
        result.(key{1}) = current.(key{1});
    end
end

function check_state(actual,expected,label)
    assert(isequal(sort(fieldnames(actual)),sort(fieldnames(expected))), ...
        '%s 留在工作区的变量名与预期不同。',label)
    for key = fieldnames(expected).'
        check_value(actual.(key{1}),expected.(key{1}),[label ' 的 ' key{1}])
    end
end

function check_value(a,b,label)
    assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)), ...
        '%s 类型或尺寸不符。',label)
    if isa(b,'function_handle')
        % 参考表中的句柄是检验条件。不能靠句柄是否相等来判断捕获的值。
        assert(b(a),'%s 的调用结果或接口不符。',label)
    elseif iscell(b)
        for n = 1:numel(b)
            check_value(a{n},b{n},sprintf('%s{%d}',label,n))
        end
    else
        assert(isequal(a,b),'%s 的值不符。',label)
    end
end

function [states,outputs,errors] = reference
    absH = @(h) strcmp(func2str(h),'abs') && isequal(h([2 -6]),[2 6]);
    noArg = @(h) nargin(h)==0 && h()==42;
    minus = @(h) nargin(h)==2 && h(5,8)==-3;
    doubled = @(h) isequal(h([3;4]),[6;8]);
    % 只读句柄回查状态，更新句柄另用一组独立的实例验证。
    step = @(h) nargin(h)==1 && strcmp(func2str(h),'makeSum74/step');
    push = @(h) nargin(h)==1 && strcmp(func2str(h),'makePeak74/update');
    each = @(h) isequal(h([0 3;-2 1]),[0 9;4 1]);
    whole = @(h) isequal(h([0 3;-2 1]),[-6 3;-2 -5]);
    badPower = 'MATLAB:mpower:notScalarAndSquareMatrix';
    endsOf = @(h) isequal(h([2 5 -3]),[-3 5]);
    lines = @(varargin) strjoin(varargin,newline);
    % 同一时刻比较新旧曲线。电压容差按电源读数 3.3 的双精度间距留余量。
    half = 0.01*log(2);
    tol = 32*eps(3.3);
    old = @(h) nargin(h)==1 && abs(h(half)-1.65)<tol;
    new = @(h) nargin(h)==1 && abs(h(2*half)-1.65)<tol;
    gain = struct('V',3.3,'R',1000,'C',20e-6,'t0',0.01,'tau',0.01,'u',old);
    changed = gain;
    changed.tau = 0.02;
    rebuilt = changed;
    rebuilt.w = new;
    explicit = struct('V',3.3,'R',1000,'T1',0.01,'T2',0.02,'t',[0 0.01 0.02], ...
        'u',@(h) nargin(h)==2 && abs(h(half,0.01)-1.65)<tol && abs(h(2*half,0.02)-1.65)<tol);

    % 每行对应一段的工作区和完整回显。试错行的最后一行必须是错误标识。
    data = {
        struct('v',[-3 2],'h',absH), lines('function_handle','   1','abs',rows([3 2]))
        struct('v',[-3 2],'h',absH), rows([3 2;3 2;3 2])
        struct('v',[-3 2],'g',absH), lines(rows(-1),rows([3 2]))
        struct('h',@(h) h(-1)==1), lines('function_handle',rows(7))
        struct(), 'MATLAB:UndefinedFunction'
        struct('h',noArg), lines('function_handle',rows(42))
        struct('h',@(h) h([3;4])==2), rows([0;3])
        struct('h',minus), rows([5;-5])
        struct('h',minus), 'MATLAB:minrhs'
        struct('h',noArg), 'MATLAB:TooManyInputs'
        struct('pick',@(h) h([3 9 7])==9), lines(rows(3),'MATLAB:badsubscript')
        struct('f',doubled,'k',2,'x',9), lines(rows([9 2 8]),rows([6 10]))
        struct('f',doubled,'x',9), rows([8;8])
        struct('f',@(h) h(6)==30,'g',doubled,'k',5,'x',9), lines('@(x)k.*x','@(x)k.*x',rows([8 20]))
        struct('a',8,'b',20,'k',5,'f',@(h) h(6,-2)==-12), rows([8 20])
        struct('add',step,'read',@(h) h()==13), rows([10;13;13])
        struct('copy',step,'read',@(h) h()==13), rows([13;13])
        struct('a',step,'b',step,'ans',8,'ra',@(h) h()==13,'rb',@(h) h()==8), rows([13 8])
        struct('ans',2,'ra',@(h) h()==13,'rb',@(h) h()==2), rows([13 2])
        struct('A',[1 2;3 4],'each',each,'whole',whole), rows([7 10;15 22;1 4;9 16])
        struct('A',[2 3 4],'each',each,'whole',whole), lines(rows([4 9 16]),badPower)
        struct('x',[8 9 10],'d',[1;3],'y',[7 8 9;5 6 7],'shift',minus), lines(rows([2 3]),rows([7 8 9;5 6 7]))
        struct('r',[1 8],'endsOf',endsOf), rows([1 8;1 2])
        struct('endsOf',endsOf), 'MATLAB:needMoreRhsOutputs'
        struct('p',8,'q',8,'j',2,'v',[4 8 8],'peak',@probe_peak), rows([8 8 2])
        struct('a',3,'b',5,'d',5,'pair',@probe_pair), rows([3 5 5])
        struct('pair',@probe_pair), 'MATLAB:deal:narginNargoutMismatch'
        struct('rules',{{absH,each}},'g',each), lines('cell','function_handle',rows([9 4]))
        gain, lines('    2.0860',rows(10),'    2.0860')
        changed, lines(rows(20),'    2.0860')
        rebuilt, lines('         0         0','    2.0860    1.2984')
        explicit, lines('         0   10.0000   20.0000','         0    2.0860    2.8534','         0    1.2984    2.0860')
        struct('d',8,'f',@(h) h(3)==2,'g',@(h) h(3)==0), rows([5 7])
        struct('a',step,'ans',5,'q',@(h) h()==3,'r',@(h) h()==5), rows([3 5])
        struct('sq',whole), lines(rows(9),badPower)
        struct('sq',each), rows([9;9;16])
        struct('a',-3,'b',4,'c',-5,'d',2,'diffs',@probe_diffs), rows([-3 4;-5 2])
        struct('a',push,'b',push,'ans',-2,'ra',@(h) h()==-2,'rb',@(h) h()==4), lines('   1',rows([-2 4]))
    };
    states = data(:,1);
    outputs = data(:,2);
    errors = cellfun(@(s) regexp(s,'MATLAB:[^\n]+$','match','once'),outputs,'UniformOutput',false);
end

function text = rows(values)
    text = sprintf([repmat('%6d',1,size(values,2)) '\n'],values.');
    text(end) = [];
end

function ok = probe_peak(h)
    v = [-5 0 9 9];
    [p,k] = h(v);
    ok = p==9 && k==3 && h(v)==9;
end

function ok = probe_pair(h)
    [a,b] = h(-3);
    ok = a==-4 && b==-2;
end

function ok = probe_diffs(h)
    [a,b] = h([5 -3 2],1);
    ok = a==-4 && b==4;
end

function check_shared
    [step,read] = makeSum74(8);
    alias = step;
    clear step
    assert(alias(-1)==7 && read()==7)
    [step,next] = makeSum74(8);
    assert(step(2)==10 && alias(4)==11 && next()==10 && read()==11)
    fprintf('变式 16～19　从 8 创建后复制更新句柄，清掉原名，副本减 1。另从 8 创建并加 2，副本再加 4。两组为 %s。\n', ...
        mat2str([read() next()]))
    [push,a] = makePeak74();
    [other,b] = makePeak74();
    push([]);
    assert(isempty(a()) && isempty(b()))
    push([-9 -3]);
    other(-7);
    push([]);
    assert(isequal([a() b()],[-3 -7]))
    fprintf('变式 38　先交空批，再分路交入负读数。第一路再交空批，两路峰值为 %s。\n',mat2str([a() b()]))
end

function check_arrays
    squareRules74
    x = [1 0;2 -1];
    assert(isequal(whole(x),eye(2)) && isequal(each(x),[1 0;4 1]))
    offsets74
    y = shift([1 3],[-1;2;5]);
    assert(isequal(y,[2 4;-1 1;-4 -2]))
    peakRule74
    v = [2 9;7 9;0 8];
    p = peak(v);
    [q,k] = peak(v);
    assert(isequal(p,[7 9]) && isequal(p,q) && isequal(k,[2 1]))
    fprintf('变式 20、22、25　两种平方分别为 %s 和 %s。行减列得到 %s。单输出与双输出的峰值均为 %s，行号为 %s。\n', ...
        mat2str(whole(x)),mat2str(each(x)),mat2str(y),mat2str(q),mat2str(k))
end

function check_charge
    chargeOld74
    frozen = u;
    C = 20e-6;
    tau = R*C;
    rebuilt = @(t) V.*(1-exp(-t./tau));
    chargeByT74
    % 同一组时刻按行、按列逐点对照。取半压时刻和原例之外的时间，单位为秒。
    t = [0 0.005 T1*log(2) T1 T2*log(2) T2 0.03];
    tol = 32*eps(3.3);
    for points = {t,t.'}
        s = points{1};
        old = frozen(s);
        new = rebuilt(s);
        assert(isequal(size(old),size(s),size(new),size(u(s,T1)),size(u(s,T2))))
        assert(all(abs(old-u(s,T1))<=tol) && all(abs(new-u(s,T2))<=tol))
        assert(old(1)==0 && new(1)==0 && all(old(2:end)>new(2:end)))
        assert(abs(old(3)-1.65)<=tol && abs(new(5)-1.65)<=tol)
    end
    fprintf('变式 29～32　行、列各 7 个时刻，旧句柄与 10 ms、重建句柄与 20 ms 的显式传参结果分别相符。\n')
    fprintf('两个时间常数各乘 log(2)，对应电压分别为 %.4f V 和 %.4f V。比较容差 %.3g V。\n', ...
        old(3),new(5),tol)
    % 电容以微法计，乘以伏特得到微库仑。时间点取 10 ms。
    q = [10*old(4) 20*new(4)];
    assert(old(4)>new(4) && q(1)<q(2))
    fprintf('变式 31　10 ms 处旧件和新件的电荷分别为 %.2f μC、%.2f μC。\n',q(1),q(2))
end
