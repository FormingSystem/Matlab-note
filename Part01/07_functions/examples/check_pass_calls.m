% 复算 7.5。先逐段检查实际调用，再核对整份脚本和五节连跑。
% SPDX-License-Identifier: Apache-2.0
check_calls

function check_calls
    folder = fileparts(mfilename('fullpath'));
    for name = {'function_calls','argument_calls','scope_calls','handle_calls','pass_calls','makeTick75'}
        assert(strcmp(which(name{1}),fullfile(folder,[name{1} '.m'])))
    end
    assert(~ismember('bookZero73',who('global')),'Book:Busy', ...
        '7.3 连跑用的全局名 bookZero73 已占用。请另开练习会话，原值不动。')
    cases = pass_cases();
    [states,outputs,errors] = reference();
    assert(numel(cases)==31 && numel(states)==31 && nnz(~cellfun(@isempty,errors))==7)
    fprintf('各段在独立函数工作区中运行。试错时保留出错前的回显，最后一行是错误标识。\n\n')
    final = struct();
    for n = 1:numel(cases)
        item = cases(n);
        check_file(folder,item)
        [out,id,state] = function_run(item.call);
        assert(strcmp(id,errors{n}) && strcmp(out,outputs{n}), ...
            '%s 的诊断标识、回显或列对齐有变。',item.label)
        check_state(state,states{n},item.label)
        fprintf('%s\n%s\n\n',item.label,out)
        % 整份脚本仅跳过 %! 行。保留【04】的 r = 90 和【11、21、25】的正常显示。
        for key = fieldnames(states{n}).'
            final.(key{1}) = states{n}.(key{1});
        end
        if ~isempty(errors{n})
            outputs{n} = regexprep(erase(outputs{n},errors{n}),'\n$','');
        end
    end
    [out,id,state] = function_run('run(''pass_calls.m'')');
    assert(isempty(id) && strcmp(out,strjoin(outputs(~cellfun(@isempty,outputs)),newline)), ...
        '7.5 整份脚本的回显与分段核对不符。')
    check_state(state,final,'7.5 整份脚本')
    fprintf('【04】右侧出错后 r 仍为 90。整跑跳过 7 条试错行，保留 24 段正常回显和【11、21、25】的正常显示。\n')
    check_sequence(out,final)
    assert(~ismember('bookZero73',who('global')))
    check_forwarding
    check_calls_and_shapes
    check_parameters
    check_travel
    check_exercises
    fprintf('PASS_CALLS_OK sections=%d\n',numel(cases))
end

function check_file(folder,item)
    [~,name] = fileparts(item.file);
    file = fullfile(folder,item.file);
    code = strrep(fileread(file,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    assert(strcmp(which(name),file) && strcmp(item.source,strtrim(code)))
    if startsWith(code,'function ')
        assert(contains(item.call,[name '(']) && contains(extractBefore(code,newline),[name '(']), ...
            '%s 的主函数名、文件名与调用不符。',item.label)
    else
        assert(strcmp(extractBefore(item.call,newline),name),'%s 没有先运行配套脚本。',item.label)
    end
end

function check_sequence(out,final)
    earlier = ['run(''function_calls.m''); run(''argument_calls.m''); ' ...
        'run(''scope_calls.m''); run(''handle_calls.m'');'];
    [prior,id,before] = function_run(earlier);
    assert(isempty(id))
    [both,id,after] = function_run([earlier ' run(''pass_calls.m'')']);
    assert(isempty(id) && strcmp(both,[prior newline out]),'五节连跑时回显有变。')
    kept = setdiff(fieldnames(before),fieldnames(final));
    check_state(rmfield(after,kept),final,'7.1～7.5 连跑')
    % 前四节留下的是真实句柄，不能当作 7.5 参考表中的检验条件调用。
    for key = kept.'
        check_kept(after.(key{1}),before.(key{1}),key{1})
    end
    % 只调读取状态的句柄，不调会改变累计值的 copy。另验旧电压函数捕获的时间常数。
    assert(same([after.read() after.q() after.ra() after.rb()],[13 3 -2 4]))
    assert(abs(after.w(0.02*log(2))-1.65)<=32*eps(3.3))
    fprintf('7.1～7.5 连跑的回显、工作区和句柄检查通过。【21】跳过试错行后，r 保留【20】求得的 2。\n')
end

function check_kept(actual,prior,name)
    assert(strcmp(class(actual),class(prior)) && isequal(size(actual),size(prior)), ...
        '连跑后原变量 %s 的类型或尺寸改变。',name)
    if iscell(prior)
        for j = 1:numel(prior)
            check_kept(actual{j},prior{j},sprintf('%s{%d}',name,j))
        end
    elseif isa(prior,'function_handle')
        assert(strcmp(func2str(actual),func2str(prior)),'连跑后原句柄 %s 的定义改变。',name)
    else
        assert(isequaln(actual,prior),'连跑后原变量 %s 的值改变。',name)
    end
end

function check_state(actual,expected,label)
    assert(isequal(sort(fieldnames(actual)),sort(fieldnames(expected))), ...
        '%s 留在工作区的变量名与预期不同。',label)
    for key = fieldnames(expected).'
        a = actual.(key{1});
        b = expected.(key{1});
        if isa(b,'function_handle')
            assert(isa(a,'function_handle') && isscalar(a) && b(a), ...
                '%s 的句柄 %s 调用结果或接口不符。',label,key{1})
        else
            assert(same(a,b),'%s 的 %s 类型、尺寸或值不符。',label,key{1})
        end
    end
end

function ok = same(a,b)
    ok = strcmp(class(a),class(b)) && isequal(size(a),size(b)) && isequaln(a,b);
end

function [states,outputs,errors] = reference
    % 左列逐项核对留下的变量。对句柄另换一组输入，检验接口、捕获的值或共享状态。
    lines = @(varargin) strjoin(varargin,newline);
    absolute = @(h) strcmp(func2str(h),'abs') && same(h([-5;2]),[5;2]);
    step = @(h) nargin(h)==1 && strcmp(func2str(h),'makeTick75/step');
    count = @(h) nargin(h)==0 && same(h(),2);
    sq = @(h) same(h([-2;4]),[4;16]);
    relative = @(h) same(h([1 4 -2]),[0 3 -3]);
    col = @(h) same(h([1i 2]),[1i;2]);
    span = @(h) same(h([1 4 -2]),[-2 4]);
    cal = @(h) nargin(h)==3 && same(h([-2;4],-3,2),[8;-10]);
    alt = @(h) nargin(h)==3 && same(h(-3,2,[-2;4]),[8;-10]);
    fixed = @(h) same(h([-2;4]),[-5;13]);
    swapped = @(h) same(h([-2;4]),[1;7]);
    model = @(h) same(h([-2;4],-3),[-12;-48]);
    first = struct('model',model,'gain',2,'target',18,'r',3,'g',@(h) same(h([0 2]),[-18 -10]));
    next = struct('model',model,'gain',2,'target',8,'r',2,'g',@(h) same(h([0 2]),[-8 0]));
    sample = struct('s',sq,'p',[0 1 4]);
    speed = @(h) same(h([-2;4]),[-4;8]);
    % 【26】随后会改写 t。到整份脚本结尾时，【24】的 pair 仍应使用 [0 1 2]。
    pair = @(h) same(h(@(t) t.^3),[7 1]);
    hit = @(h) same(h([-5 -4 -3 3 4 5]),logical([1 1 0 0 1 1]));
    badIndex = 'MATLAB:badsubscript';
    data = {
        struct('v',[-3 2]), rows([3 2;9 4])
        struct('op',absolute,'a',4,'b',4), lines('function_handle',rows([4 4]))
        struct('x',4), lines('double',rows([4;1]))
        struct('r',90), badIndex
        struct('inc',step,'count',count,'a',3,'b',5), rows([3 0;5 2])
        struct('v',[3 -1 2],'f',sq), rows([9 1 4;9 1 4])
        struct('v',[3 -1 2]), lines(rows(3),rows([3 -1 2]))
        struct('v',[3 -1 2],'f',relative), rows([0 -4 -1;0 0 0])
        struct('col',col,'v',[2 5],'y',[2;5]), lines(rows(0),rows([2 1;0 -3;3 0]))
        struct('v',[2 7 7],'f',@probe_max,'a',7,'b',2), lines(rows(7),rows([7 2]))
        struct('span',span), lines(rows([2 7]),'MATLAB:needMoreRhsOutputs')
        struct('both',@probe_deal,'a',6,'b',4), lines(rows(6),rows([6 4]))
        struct('both',@probe_deal), 'MATLAB:deal:narginNargoutMismatch'
        struct('cal',cal,'v',[2 5]), rows([7 16;10 19])
        struct('cal',cal), 'MATLAB:minrhs'
        struct('cal',cal), 'MATLAB:TooManyInputs'
        struct('cal',cal,'k',3,'b',4,'h',fixed), rows([7 16;10 19])
        struct('alt',alt,'ok',fixed,'bad',swapped), rows([7 16;5 8])
        first, lines(rows([-16 32]),rows([3 18 0]))
        next, lines(rows([-6 42]),rows([2 8 0]))
        struct('g',@(h) same(h([0 2 3]),[4 0 1])), lines(rows([1 0 1]),'MATLAB:fzero:ValuesAtEndPtsSameSign')
        struct('s',sq), lines(rows([1 4]),rows(3))
        sample, lines(rows([0 1 4]),rows([0 1]),rows(1))
        struct('s',sq,'u',speed,'t',[0 1 2],'pair',pair), rows([2 2;3 1])
        sample, lines(rows(1),badIndex)
        struct('t',[1 1 3],'p',[0 1 9]), lines(rows(8),'   1','   1')
        struct('k',3,'h',@(h) same(h([-2 4]),[-3 9])), rows([7;13])
        struct('v',[5 -2 1 -2],'j',2), rows(2)
        struct('f',@(h) same(h([-4 1]),3)), lines(rows([3 3]),rows(0),rows([3 3]))
        struct('g',@(h) same(h([-2 4]),[1 13]),'v',[1 3 6]), rows([-4 0 6;1 5 11])
        struct('limit',4,'hit',hit), lines(rows(2),'   1','   1')
    };
    states = data(:,1);
    outputs = data(:,2);
    errors = cellfun(@(s) regexp(s,'MATLAB:[^\n]+$','match','once'),outputs,'UniformOutput',false);
end

function text = rows(values)
    text = sprintf([repmat('%6d',1,size(values,2)) '\n'],values.');
    text(end) = [];
end

function ok = probe_max(h)
    [p,j] = h([-2 5 5 1]);
    ok = same(p,5) && same(j,2);
end

function ok = probe_deal(h)
    [a,b] = h(-4);
    ok = same(a,-3) && same(b,-5);
end

function check_calls_and_shapes
    [inc,count] = makeTick75();
    assert(same(steps75(inc,8,0),8) && count()==0)
    assert(same(steps75(inc,8,3),11) && count()==3)
    [other,read] = makeTick75();
    x = [2;-4;7];
    assert(same(apply75(other,x),[3;-3;8]) && read()==1)
    assert(same(each75(other,x),[3;-3;8]) && read()==4)
    assert(same(each75(other,zeros(0,2)),zeros(0,2)) && read()==4 && count()==3)
    fprintf('变式 05、06　第一组从 8 起走 0 步和 3 步，累计调用 3 次。第二组整列调用 1 次，再逐项调用 3 次，空表不增加次数。\n')
    v = [2 5 1;7 5 -3];
    assert(same(apply75(@max,v),[7 5 1]) && same(each75(@max,v),v))
    [p,j] = pair75(@max,v);
    assert(same(p,[7 5 1]) && same(j,[2 1 1]) && same(pair75(@max,v),p))
    [~,j] = pair75(@min,v);
    assert(same(j,[1 1 2]))
    fprintf('变式 07、10、28　两行三列，逐列最大值为 %s，首次取得最小值的行号为 %s。\n',mat2str(p),mat2str(j))
end

function check_parameters
    cal = @(u,g,c) g.*u+c;
    k = -3;
    b = 2;
    old = @(x) cal(x,k,b);
    b = 7;
    new = @(x) cal(x,k,b);
    x = [-2;4];
    assert(same(tune75(cal,x,k,2),[8;-10]) && same(apply75(old,x),[8;-10]))
    assert(same(tune75(cal,x,k,b),[13;-5]) && same(apply75(new,x),[13;-5]))
    fprintf('变式 14、17　增益为 -3，偏置由 2 改成 7。旧句柄得到 [8;-10]，新句柄得到 [13;-5]，分别与显式传参相符。\n')
    target75
    target = 4;
    newTarget = @(u) model(u,gain)-target;
    [r,residual] = fzero(newTarget,[1 5]);
    % 与独立求得的正根比较。输入和残差各留 32 个相应量级的双精度间距。
    assert(g(3)==0 && newTarget(3)==14 && r>=1 && r<=5)
    assert(abs(r-sqrt(2))<=32*eps(sqrt(2)) && abs(2*r^2-4)<=32*eps(4))
    assert(residual==newTarget(r) && abs(residual)<=32*eps(4))
    fprintf('变式 19、20　目标改成 4。输入 3 时旧函数值为 0，新函数值为 14。新根 %.16g，代回残差 %.3g。\n',r,residual)
end

function check_travel
    % 三个位置对应 0、1、2 秒。用两段独立给定的位移判断错取的区间。
    matched = 0;
    for left = 1:4
        for right = 1:4
            p = [5 5+left 5+left+right];
            wrong = travel75(p,1,2);
            actual = sample75([0 1 2],p,1,2);
            assert(same(wrong,left) && same(actual,right) && (wrong==actual)==(left==right))
            matched = matched + (wrong==actual);
        end
    end
    assert(matched==4)
    assert(same(travel75(@(t) t.^3,1,2),7) && same(travel75([0 1 8],1,2),1))
    fprintf('变式 22～25　前后两段位移各取 1～4 米。误传采样表后，16 组中 4 组碰巧相同，12 组取错了数值。\n')
    assert(same(sample75([0;2;5],[0;4;25],2,5),21))
    assert(same(sample75([0 2 5],[0 4 4],2,5),0))
    for t = {[0 1 5],[0 2 4],[2 2 5],[2 5 5]}
        assert(same(sample75(t{1},[0 4 25],2,5),[]))
    end
    fprintf('变式 26　列向量按 2 秒与 5 秒查得位移 21 米。两个位置相同返回 0。起点或终点缺失、重复的四组均返回空。\n')
end

function check_forwarding
    % 【04】实际传入的是求值结果。检查上一例的 op 会误判。
    op = @abs;
    arg = abs(-4);
    assert(isa(op,'function_handle') && ~isa(arg,'function_handle'))
    assert(apply75(@abs,-1)==1 && apply75(arg,1)==4)
    fprintf('变式 04　op 是句柄，实际传入的 arg 是数值 4。传入 @abs，输入 -1 得到 1。\n')
    v = [2 7];
    a = forward(@max,v);
    [b,j] = forward(@max,v);
    assert(a==7 && b==7 && j==2)
    % 两个输入的 deal 能区分转交一项与总取两项。
    both = @(x) deal(x+1,x-1);
    [a,b] = forward(both,5);
    assert(a==6 && b==4)
    id = '';
    try
        ignored = forward(both,5); %#ok<NASGU>
    catch err
        id = err.identifier;
    end
    assert(strcmp(id,'MATLAB:deal:narginNargoutMismatch'))
    fprintf('变式 10～13　转交输出时，max 取一项得 7，取两项得 7 和 2。双输入 deal 取两项得 6 和 4，取一项报 %s。\n',id)
end

function varargout = forward(f,x)
    [varargout{1:nargout}] = f(x);
end

function check_exercises
    h = @(x) 2*x+1;
    assert(same(steps75(h,0,3),7))
    f = @(x) abs(sum(x));
    assert(same(apply75(f,[-2;5]),3) && same(each75(f,[-2;5]),[2;5]))
    g = @(x) -3*x+2;
    assert(same(offset75(g,[1;3;-2],1),[0;-6;9]))
    assert(same(offset75(g,[-2 1 3],1),[9 0 -6]))
    fprintf('变式 27、29、30　从 0 连续调用三次得到 7。整列先求和再取绝对值得 3，逐项为 [2;5]。两种方向分别核对校正后的差值。\n')
    % 只记录 test 收到的值。是否另有数组读取须结合 first75 源码检查。
    seen = [];
    assert(same(first75(@test,[1 -4 6]),2) && same(seen,[1 -4]))
    fprintf('【31】位置 2，传给 test 的值为 [%d %d]。\n',seen)
    seen = [];
    assert(same(first75(@test,[]),[]) && isempty(seen))
    assert(same(first75(@test,[0 -3 4 -5]),3) && same(seen,[0 -3 4]))
    seen = [];
    assert(same(first75(@test,[-4;8]),1) && same(seen,-4))
    seen = [];
    assert(same(first75(@test,[1 0 -2]),[]) && same(seen,[1 0 -2]))
    fprintf('变式 31　空输入、第三项命中、首项命中、全未命中，分别调用 test 0、3、1、3 次。\n')

    function yes = test(x)
        seen(end+1) = x;
        yes = abs(x)>=4;
    end
end
