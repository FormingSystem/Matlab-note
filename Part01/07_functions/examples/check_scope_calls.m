% 复算 7.3。先逐段启用试错行，再检查整份清单与本章三节连跑。
% SPDX-License-Identifier: Apache-2.0
check_calls

function check_calls
    folder = fileparts(mfilename('fullpath'));
    for name = {'function_calls','argument_calls','scope_calls','reserveZero73','peekZero73'}
        assert(strcmp(which(name{1}),fullfile(folder,[name{1} '.m'])))
    end
    assert(~ismember('bookZero73',who('global')),'Book:Busy', ...
        '全局名 bookZero73 已占用。请另开练习会话，原值不动。')
    cases = scope_cases();
    [expected,displayed,errors] = reference();
    assert(numel(cases)==33 && nnz(cellfun(@isempty,errors))==28)
    fprintf('各段在独立函数工作区按编号运行。开始前没有全局量 bookZero73。\n\n')
    final = struct();
    for n = 1:numel(cases)
        item = cases(n);
        check_file(folder,item,n)
        [out,id,state] = function_run(item.call);
        assert(strcmp(id,errors{n}) && strcmp(out,displayed{n}), ...
            '%s 的诊断标识、回显或列对齐有变。',item.label)
        check_state(state,expected{n},item.label)
        assert(~ismember('bookZero73',who('global')),'%s 留下了全局量。',item.label)
        fprintf('%s\n%s\n\n',item.label,out)
        % 整份运行跳过 %! 行，但【03】仍写 level73，【18】会清掉先前的 a。
        if n==18, final = rmfield(final,'a'); end
        final = overlay(final,expected{n});
    end
    [out,id,state] = function_run('run(''scope_calls.m'')');
    assert(isempty(id) && strcmp(out,strjoin(displayed(cellfun(@isempty,errors)),newline)), ...
        '7.3 整份脚本与各正常段的回显不同。')
    check_state(state,final,'7.3 整份脚本')
    earlier = 'run(''function_calls.m''); run(''argument_calls.m'');';
    [prior,err,vars] = function_run(earlier);
    assert(isempty(err))
    [both,err,varsBoth] = function_run([earlier ' run(''scope_calls.m'')']);
    assert(isempty(err) && strcmp(both,[prior newline out]),'三节连跑时回显有变。')
    check_state(varsBoth,overlay(vars,final),'7.1～7.3 连跑')
    fprintf('7.3 整跑保留 28 段正常回显。再按 7.1、7.2、7.3 连跑，回显和工作区均相符。\n')
    check_variants
    % 两个反例在练习规定的数值范围以外，防止把题解推广到无符号数或溢出。
    sat = netPair73(uint8(8),uint8(5),uint8(6));
    [s,n,m] = updateMean73(0,0,[1e308 1e308]);
    assert(isequal(sat,uint8([2 0])) && n==2 && s==Inf && m==Inf)
    fprintf('变式 32、33　uint8 减法得到 [2 0]。两个 1e308 先求和再求均值，二者均为 Inf。\n')
    check_batches
    fprintf('SCOPE_CALLS_OK sections=%d\n',numel(cases))
end

function check_file(folder,item,n)
    [~,name] = fileparts(item.file);
    file = fullfile(folder,item.file);
    code = strrep(fileread(file,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    assert(strcmp(which(name),file) && strcmp(item.source,strtrim(code)))
    if n==1
        assert(strcmp(name,'raiseLevel73') && contains(item.call,name))
    elseif n==10 || n==11
        % 10 运行脚本，11 单独尝试调用同一脚本里的局部函数。
        assert(strcmp(name,'runTrim73') && contains(code,'function t = trimCode73('))
        if n==10
            assert(contains(item.call,name))
        else
            assert(isempty(which('trimCode73')) && contains(item.call,'trimCode73('))
        end
    else
        assert(contains(item.call,[name '(']) && contains(extractBefore(code,newline),[name '(']), ...
            '%s 调用名与文件名不一致。',item.label)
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
        a = actual.(key{1});
        b = expected.(key{1});
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && isequal(a,b), ...
            '%s 的 %s 类型、尺寸或值有变。',label,key{1})
    end
end

function [state,displayed,errors] = reference
    % 每行给出一段的完整工作区和逐字符回显。空结构表示没有留下变量。
    missing = 'MATLAB:UndefinedFunction';
    data = {
        struct('level73',10,'twice73',20), [rows(8) newline rows([10 20])]
        struct('level73',8,'twice73',40,'row',[3 5 10]), [rows([3 5 10]) newline rows([8 40])]
        struct('level73',8), missing
        struct(), rows(1)
        struct(), rows(0)
        struct(), missing
        struct(), rows(3)
        struct(), 'MATLAB:minrhs'
        struct(), rows(4)
        struct('raw73',8,'net73',5), rows([8 5])
        struct(), missing
        struct(), rows(3)
        struct(), rows(9)
        struct('a',[9 4 14],'b',[1 4 14]), rows([9 4 14;1 4 14])
        struct(), 'MATLAB:err_static_workspace_violation'
        struct(), rows(5)
        struct('a',1,'b',1), rows([1 1])
        struct('b',2), rows([1;2])
        struct('a',1,'b',1), rows([1 1])
        struct('a',-1,'b',[],'c',7), rows([-1 1 7])
        struct('r',[1 0 0 5]), [rows([1 0 0 5]) newline '   0']
        struct('r',[1 0 1]), [rows([1 0 1]) newline '   0']
        struct('x',9,'a',4,'b',7), rows([4 7])
        struct('a',2,'b',3), rows([2 3])
        struct('A',2,'B',3), rows([2 3])
        struct('a',3,'b',1), rows([2 1 3;3 1 4])
        struct('a',1,'b',1), rows([3 1;0 1;1 1])
        struct('x',9,'y',5), rows([9 5])
        struct('a',4,'b',3,'c',2), rows([4 3 2])
        struct('a',5,'b',4), rows([5 4])
        struct('a',5,'b',9,'c',9), rows([5 9 9])
        struct('a',[5 2],'b',[2 -1]), rows([5 2;2 -1])
        struct('s',15,'n',3,'m',5), ['   1' newline rows([15 3 5])]
    };
    state = data(:,1);
    displayed = data(:,2);
    errors = displayed;
    errors(~startsWith(displayed,'MATLAB:')) = {''};
end

function text = rows(values)
    % 本节 short、compact 下的双精度整数每列占六个字符。
    text = sprintf([repmat('%6d',1,size(values,2)) '\n'],values.');
    text(end) = [];
end

function check_variants
    [~,id,st] = function_run('level73 = -2; twice73 = 15; y = noInput73();');
    assert(strcmp(id,'MATLAB:UndefinedFunction'))
    check_state(st,struct('level73',-2,'twice73',15),'函数缺输入')
    fprintf('变式 03　外面同时有 level73 和 twice73，仍得 %s。原值 %s 保留。\n', ...
        id,mat2str([st.level73 st.twice73]))
    assert(isequal(inRoom73(-2),[-2 0 0]) && isequal(shareSum73(6),[6 4 14]))
    % 若清单末尾漏掉清理，这里的第一次调用就会取得之前的值。
    assert(tick73()==1 && previous73(9)==-1 && oneCount73([])==0)
    assert(carry73(2)==2 && goodTotal73([])==0)
    clear tick73 previous73 oneCount73 carry73 goodTotal73
    check_collision
    assert(~ismember('bookZero73',who('global')))
    % 故意少传实参。此时全局名已登记，读 drop 出错仍应自动释放。
    [~,id,st] = function_run('r = globalTrial73();');
    assert(strcmp(id,'MATLAB:minrhs') && ~ismember('bookZero73',who('global')))
    check_state(st,struct(),'全局量异常清理')
    fprintf('变式 21、22　空闲后故意少传输入得 %s，退出后未留下全局名。\n',id)
    a = addCount73(0,4);
    b = addCount73(0,[7 6 5]);
    a = addCount73(a,[2 1]);
    assert(isequal([a b],[3 3]))
    b = 0;
    a = addCount73(a,[]);
    b = addCount73(b,9);
    assert(isequal([a b],[3 1]))
    fprintf('变式 26、27　甲、乙、甲依次收到 1、3、2 笔，计数 [3 3]。只复位乙，甲收空批再向乙送一笔，得到 %s。\n',mat2str([a b]))
    x = [3 8 -1];
    y = netPair73(x(1),x(2),x(3));
    assert(isequal(y,[4 9]) && isequal(netPair73(3,8,0),[3 8]))
    fprintf('变式 32　两笔读数 3、8，零点为 -1 时得到 %s。\n',mat2str(y))
end

function check_collision
    % 先确认专名空闲，只有本次创建的试验值才由 guard 负责清理。
    guard = reserveZero73(); %#ok<NASGU>
    global bookZero73
    bookZero73 = 5;
    g = whos('bookZero73');
    local = local_status();
    assert(g.global && bookZero73==5 && isequal(local,[1 1 0 9]))
    fprintf('变式 21、22　全局值 5。另一工作区的全局名单命中、本处存在、全局属性和值为 %s。\n',mat2str(local))
    bookZero73 = [31 17];
    for code = {'r = globalTrial73(false);','r = globalTrial73(true);'}
        [~,id,state] = function_run(code{1});
        assert(strcmp(id,'Book:Busy') && isequal(bookZero73,[31 17]))
        check_state(state,struct(),'同名全局量保护')
    end
    fprintf('变式 21、22　同名占用时两种调用均得 %s。原值 %s 保留。\n',id,mat2str(bookZero73))
end

function local = local_status()
    % 普通局部量与另一工作区的全局量同名，检查存在性和全局关联。
    bookZero73 = 9;
    here = whos('bookZero73');
    local = [ismember('bookZero73',who('global')) exist('bookZero73','var') here.global bookZero73];
end

function check_batches
    % 在两个位置切开一行，允许任一批为空。逐批按原行前缀核对状态。
    count = 0;
    for len = 0:4
        for k = 0:3^len-1
            x = mod(floor(k ./ (3.^(0:len-1))),3)-1;
            for i = 0:len
                for j = i:len
                    s = 0; n = 0; a = 0; start = 1;
                    for last = [i j len]
                        batch = x(start:last);
                        a = addCount73(a,batch);
                        [s,n,m] = updateMean73(s,n,batch);
                        assert(a==last && n==last && s==sum(x(1:last)))
                        if last==0
                            assert(isequal(m,[]))
                        else
                            assert(m==mean(x(1:last)))
                        end
                        start = last+1;
                    end
                    count = count+1;
                end
            end
        end
    end
    assert(count==1549)
    fprintf('变式 26、27、33　行长 0～4，每笔取 -1、0、1，切成三批并允许空批。共 %d 种，逐批核对笔数、总和与均值。\n',count)
end
