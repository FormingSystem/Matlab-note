% 分段复算章末十二题，再按书中顺序整份运行。
% SPDX-License-Identifier: Apache-2.0
check_review()

function check_review()
    base = fileparts(mfilename('fullpath'));
    items = review_function_cases();
    % 按手算结果构造预期显示。每个元胞数组对应一段，格内依次是各次 disp 的值。
    shown = {
        {[6 5 8]}
        {4,[4 1],[12 3]}
        {[12 9]}
        {[12 7 9]}
        {[-5 -2],[0 0]}
        {[50 20],[50 20]}
        {[3 3000]}
        {[2 2],[8 4]}
        {[8 4]}
        {0}
        {[0 0],[0 1]}
        {[0 0 0],[8 12 12]}
        {[2 2],[1 0]}
        {[0 NaN],[0 NaN]}
        {[4;10;2]}
        {[-1;1]}
        {[0 .002 .005],[4 3;6 1;8 4]}
        {[0 6]}
        {[0 .002]}
        {[2 1],[.002 0]}
        {[1 2],[0 .002]}
        {1}
    };
    ids = repmat({''},size(shown));
    ids([10 15 16 18 19 22]) = {'MATLAB:unassignedOutputs','MATLAB:expectedScalar', ...
        'MATLAB:expectedFinite','MATLAB:incorrectSize','Log:Order','Log:Order'};
    assert(numel(items)==numel(shown))
    disp('各题独立运行。未处理的错误只列标识，保留报错前已有的显示。')
    expected = cell(size(shown));
    old = format;
    reset = onCleanup(@() format(old)); %#ok<NASGU>
    format short
    format compact
    for j = 1:numel(items)
        item = items(j);
        [~,fn] = fileparts(item.file);
        assert(strcmp(which(fn),fullfile(base,item.file)))
        assert(contains(item.call,[fn '(']) && contains(item.source,[fn '(']))
        [txt,id,s] = function_run(item.call);
        expected{j} = regexprep(evalc('show_values(shown{j})'),'[\r\n]+$','');
        answer = expected{j};
        if ~isempty(ids{j}), answer = [answer newline ids{j}]; end
        assert(strcmp(id,ids{j}) && strcmp(txt,answer),'请复查 %s。',item.label)
        if j==10, assert(s.v==7 && s.k==8), end
        fprintf('\n%s\n%s\n',item.label,txt)
    end
    [txt,id,s] = function_run('run(''function_review.m'')');
    assert(isempty(id) && strcmp(txt,strjoin(expected,newline)))
    assert(isequal(s.k,[1 2]) && isequal(s.s,[0 .002]))
    assert(s.step(0)==9 && s.again(0)==9 && s.old(4)==8 && s.fresh(4)==12)
    assert(isequal(s.A,[10 2 6;12 3 1;15 4 4]) && isequal(s.B,[0 6 2;.002 1 3;.005 4 4]))
    disp('整份执行跳过 6 条 %! 试错行。独跑【10】失败后，v 和 k 仍为 7 和 8。')
    verify_tasks()
    fprintf('FUNCTION_REVIEW_OK sections=%d\n',numel(items))
end

function show_values(values)
    for j = 1:numel(values), disp(values{j}), end
end

function verify_tasks()
    [a,b] = split78(8,2);
    assert(a==-6 && b==5)
    [y,n,g] = slot78(4);
    assert(isequal([y n g],[4 1 1]))
    [y,n,g] = slot78(4,0);
    assert(isequal([y n g],[0 2 0]))
    [v,k] = peak78([-2 -1 -1]);
    assert(v==-1 && k==2)
    assert(isequal([shadow78(2) scale78(2)],[8 4]))
    [v,k] = miss78([8 9]);
    assert(v==9 && k==2)
    [a,b] = apply78(@(x) x-sum(x),3);
    assert(a==0 && b==0)
    [k,s] = hit78([0;2;5],[5;5;6],5);
    assert(k==3 && s==5)
    assert(isequal(col78(@(x) x+1,zeros(0,1)),zeros(0,1)))
    expect(@() col78(@sin,[1 2]),'MATLAB:validators:mustBeColumn');
    expect(@() col78(@(x) single(x),2),'MATLAB:invalidType');
    calls = [];
    expect(@() col78(@observe,[1;2;3]),'MATLAB:expectedFinite');
    assert(isequal(calls,[1 2]))
    fprintf('P2　截至失败前送入的码值 %s。\n',mat2str(calls))
    A = [10 2 6;12 3 1;15 4 4];
    [t,Y] = table78(A,[2 1],.001);
    assert(isequal(t,[0;.002;.005]) && isequal(Y,[4 6;6 1;8 4]))
    expect(@() table78(single(A),[2 1],1),'MATLAB:invalidType');
    expect(@() table78(A,[2;1],1),'MATLAB:incorrectSize');
    expect(@() table78(A(:,1),2,1),'Log:Width');
    expect(@() table78(A,[2 1],0),'Log:Unit');
    expect(@() table78([0 3;1 4],realmax,1),'MATLAB:expectedFinite');
    expect(@() seconds78([-realmax 1;realmax 2],1),'MATLAB:validators:mustBeFinite');
    expect(@() seconds78([-1e20 1;0 2;1 3],1),'Log:Order');
    [t3,Y3] = table78([6 1 5 3;7 3 2 1],[3 1 2],1);
    assert(isequal(t3,[0;1]) && isequal(Y3,[3 5 6;9 2 2]))
    fprintf('P3　换两帧三路后，秒列 %s，毫安表 %s。\n',mat2str(t3),mat2str(Y3))
    [k,s] = alarm78(A,[2 1],.001,6);
    assert(isequal(k,[3 0]) && isequaln(s,[.005 NaN]))
    fprintf('P4　上限 6 mA，帧号 %s，秒数 %s。\n',mat2str(k),mat2str(s))
    [k,s] = alarm78(A,[2 1],1,5);
    assert(isequal(k,[2 1]) && isequal(s,[2 0]))
    [k2,s2] = alarm78(A(:,[1 3 2]),[2 1],.001,5);
    assert(isequal(k2,[1 0]) && isequaln(s2,[0 NaN]))
    fprintf('只改单位系数时秒数 %s。只交换数据列时帧号 %s。\n',mat2str(s),mat2str(k2))
    B = [10 1;12 2;12 3;9 4];
    maps = {1:4,[2 3],[1 4]};
    for j = 1:numel(maps)
        rows = maps{j};
        msg = expect(@() table78(B(rows,:),1,.001),'Log:Order');
        pos = 1+(j==1);
        assert(strcmp(msg,sprintf('第 %d 和 %d 行',pos,pos+1)))
        fprintf('Log:Order　保留 %s，%s，原帧 %s。\n',mat2str(rows),msg,mat2str(rows(pos:pos+1)))
    end
    msg = expect(@() alarm78(B,1,.001,5),'Log:Order');
    assert(strcmp(msg,'第 2 和 3 行'))
    B(3,1) = 13;
    msg = expect(@() table78(B,1,.001),'Log:Order');
    assert(strcmp(msg,'第 3 和 4 行'))
    msg = expect(@() alarm78(B,1,.001,5),'Log:Order');
    assert(strcmp(msg,'第 3 和 4 行'))
    B(4,1) = 14;
    [t,Y] = table78(B,1,.001);
    assert(isequal(t,[0;.002;.003;.004]) && isequal(Y,(1:4).'))
    fprintf('先改第 3 帧后错在%s。再改末帧得 %s 秒。\n',msg,mat2str(t))
    [k,s] = alarm78(B,1,.001,5);
    assert(k==0 && isnan(s))
    fprintf('alarm78　原表错在第 2 和 3 行，只改第 3 帧后错在第 3 和 4 行，两处改完得 %d 和 %g。\n',k,s)
    % 逐个值检查只用于测试遍历次序，不把状态引入标定公式。
    function y = observe(x)
        calls(end+1) = x;
        y = 1/(x-2);
    end
end

function msg = expect(action,id)
    try
        action();
    catch ME
        if ~strcmp(ME.identifier,id), rethrow(ME), end
        msg = ME.message;
        return
    end
    error('Book:ExpectedError','未触发预期的 %s。',id)
end
