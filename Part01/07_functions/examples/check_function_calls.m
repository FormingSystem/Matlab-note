% 复算 7.1。逐段开启试错行，再核对整份调用脚本及改变输入后的结果。
% SPDX-License-Identifier: Apache-2.0
check_calls

function check_calls
    folder = fileparts(mfilename('fullpath'));
    cases = function_cases();
    assert(numel(cases)==27)
    assert(strcmp(which('function_calls'),fullfile(folder,'function_calls.m')))
    [expected,displayed,errors] = reference(folder);
    final = struct();
    outputs = cell(size(cases));
    for n = 1:numel(cases)
        item = cases(n);
        % 左侧文件、查找结果和实际调用使用同一个主函数。
        [~,name] = fileparts(item.file);
        file = fullfile(folder,item.file);
        assert(strcmp(which(name),file) && contains(item.call,{[name '('],['help ' name]}), ...
            '%s 调用名与对应的文件不一致。',item.label)
        code = strrep(fileread(file,'Encoding','UTF-8'),sprintf('\r\n'),newline);
        assert(strcmp(item.source,strtrim(code)) && contains(extractBefore(code,newline),[name '(']))
        [out,id,state] = function_run(item.call);
        assert(strcmp(id,errors{n}) && strcmp(out,displayed{n}), ...
            '%s 的诊断标识、回显或列对齐有变。',item.label)
        check_state(state,expected{n},item.label)
        fprintf('%s\n%s\n\n',item.label,out)
        if isempty(id)
            outputs{n} = out;
            for key = fieldnames(expected{n}).'
                final.(key{1}) = expected{n}.(key{1});
            end
        end
    end
    % 整份脚本保留 %! 注释，四个试错调用不会运行。
    [out,id,state] = function_run('run(''function_calls.m'')');
    assert(isempty(id) && strcmp(out,strjoin(outputs(cellfun(@isempty,errors)),newline)), ...
        '单独运行的正常回显和整份脚本的回显不同。')
    check_state(state,final,'整份脚本')
    check_variants
    check_tables
    fprintf('FUNCTION_CALLS_OK sections=%d\n',numel(cases))
end

function [state,displayed,errors] = reference(folder)
    % 只写各次调用结束后留在调用者工作区中的量。
    A = [3 2 4 3 4;4 3 3 -1 5;3 3 -1 -1 4];
    B = A;
    B(2,2) = 2;
    report = [4 5;2 4;2 3];
    state = {
        struct('a',3,'b',9)
        struct('x',8,'y',12,'b',9)
        struct('a',4)
        struct('a',[2 3 4])
        struct()
        struct()
        struct('w',6,'c',5,'u',6)
        struct('c',-6,'w',5)
        struct('a',2,'b',10)
        struct('ans',16,'b',25)
        struct('a',[-2 0 3])
        struct('A',[1 2;3 4])
        struct('p',fullfile(folder,'squareReading.m'))
        struct()
        struct()
        struct()
        struct()
        struct('A',A,'h',[2 2])
        struct('A',B)
        struct()
        struct('x',9,'d',2,'y',7)
        struct('a',5,'b',6)
        struct()
        struct()
        struct('i',[0 0.5 1],'p',[0 2 8])
        struct('A',A,'out',report)
        struct()
    };
    errors = repmat({''},27,1);
    errors{6} = 'MATLAB:TooManyOutputs';
    errors{15} = 'MATLAB:minrhs';
    errors{16} = 'MATLAB:unassignedOutputs';
    errors{20} = 'MATLAB:TooManyOutputs';
    displayed = {
        ['b =' newline rows([9;3])]
        rows([8 12 9])
        rows([4 16])
        [rows([2 3 4]) newline rows([1 3])]
        rows([9;5])
        errors{6}
        [rows([6 5]) newline rows(6)]
        rows([-6 5])
        [rows([2 10]) newline rows(100)]
        ['ans =' newline rows([9;16]) newline rows([16 25])]
        [rows([4 0 9]) newline rows([4;0;9])]
        [rows(9) newline rows([7 10;15 22;1 4;9 16])]
        [' squareReading 将每个读数平方。' newline newline '   1']
        rows([8;4])
        errors{15}
        errors{16}
        rows([0 0 3])
        rows([2 2;1 2])
        rows([2 3;0 0;0 0])
        errors{20}
        rows([9 2 7])
        rows([5 6])
        rows([3 3])
        rows([3 6])
        [rows([0 2 8]) newline rows([0;2;8])]
        rows(report)
        '开始记录'
    };
end

function text = rows(values)
    % short、compact 下这些整数每列占六个字符。
    text = sprintf([repmat('%6d',1,size(values,2)) '\n'],values.');
    text(end) = [];
end

function check_state(actual,expected,label)
    assert(isequal(sort(fieldnames(actual)),sort(fieldnames(expected))), ...
        '%s 留下的变量名与预期不同。',label)
    for key = fieldnames(expected).'
        a = actual.(key{1});
        b = expected.(key{1});
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && isequal(a,b), ...
            '%s 的 %s 类型、尺寸或数值有变。',label,key{1})
    end
end

function check_variants
    a = squareReading([-3 2 0]);
    b = squareReading(zeros(2,0));
    assert(isequal(a,[9 4 0]) && isequal(size(b),[2 0]))
    fprintf('变式 01　squareReading([-3 2 0]) = %s，输入两行零列时结果尺寸为 %s。\n', ...
        mat2str(a),mat2str(size(b)))
    i = [1 2];
    u = [3 4];
    [~,id] = function_run('p = [1 2] * [3 4];');
    assert(strcmp(id,'MATLAB:innerdim') && isequal(i.*u,[3 8]) && i*u.'==11)
    fprintf('变式 12　[1 2] .* [3 4] 得 %s，改用 * 报 %s，右边转成列后矩阵乘法得 %d。\n', ...
        mat2str(i.*u),id,i*u.')
    [~,id,st] = function_run('b = function_calls(1);');
    assert(strcmp(id,'MATLAB:scriptNotAFunction') && ~isfield(st,'b'))
    fprintf('变式 13　b = function_calls(1);　%s，未创建 b。\n',id)
    [~,id,st] = function_run('y = offsetTrial();');
    assert(isempty(id) && isequal(st.y,3))
    fprintf('变式 15　offsetTrial() 在读取输入前先写入 2，得到 %d。\n',st.y)
    [~,id,st] = function_run('y = 8; y = positiveTrial(0);');
    assert(strcmp(id,'MATLAB:unassignedOutputs') && isequal(st.y,8))
    assert(positiveTrial(3)==3 && positiveValue(0)==0)
    fprintf('变式 16　y = 8; y = positiveTrial(0);　%s，调用处旧 y 仍为 %d。\n',id,st.y)
    separate = [firstTrip(3);firstTrip(3)];
    together = firstTrip([3 3]);
    assert(isequal(separate,zeros(2)) && isequal(together,[2 1]))
    fprintf('变式 18　两帧各为 3，分开调用的两行结果为 %s，拼为一行后首报为 %s。\n', ...
        mat2str(separate),mat2str(together))
    [~,id,st] = function_run('a = 2; b = 6; [a,b] = spanMid(a,b+2);');
    assert(isempty(id) && isequal([st.a st.b],[6 5]))
    fprintf('变式 22　改为 [a,b] 接收，得到 %s。\n',mat2str([st.a st.b]))
    i = 0.5;
    R = 8;
    assert(resistorPower(i,R)==2 && i^2 .* R==2 && i.^2*R==2)
    i = [0 0.5 1];
    [~,id] = function_run('i = [0 0.5 1]; R = 8; p = i^2 .* R;');
    assert(strcmp(id,'MATLAB:mpower:notScalarAndSquareMatrix') && isequal(i.^2*R,[0 2 8]))
    fprintf('变式 25　0.5 A、8 Ω 时三式都得 2 W。换成行向量，i^2 .* R 报 %s，i.^2 * R 得 %s W。\n', ...
        id,mat2str(i.^2*R))
    p = resistorPower([0;0.5;1],8);
    assert(isequal(p,[0;2;8]) && isequal(resistorPower(zeros(1,0),8),zeros(1,0)))
    fprintf('变式 25　电流为列向量时功率为 %s W，空行输入得到一行零列。\n',mat2str(p))
end

function check_tables
    % 检查同帧并列、同一路在故障后重新累计、没有候选及没有帧。
    for item = {[0 3 3;0 4 3;4 -1 3],[3 -1 3;0 3 2],[-1 -1;0 0],zeros(3,0),zeros(0,3)}
        A = item{1};
        [hit,report] = check_one(A);
        fprintf('变式 18、26　A = %s，尺寸 %s，首报 %s，报告 %s，报告尺寸 %s。\n', ...
            mat2str(A),mat2str(size(A)),mat2str(hit),mat2str(report),mat2str(size(report)))
    end
    % 故障、有效零、门限前一格、恰达门限四种值，穷举两路三帧的输入。
    values = [-1 0 2 3];
    count = numel(values)^6;
    for n = 0:count-1
        digits = mod(floor(n ./ (4.^(0:5))),4);
        check_one(reshape(values(digits+1),2,3));
    end
    fprintf('两路三帧，每格取 -1、0、2、3，共 %d 张表。首报、各路首报和有效笔数均一致。\n',count)
end

function [hit,report] = check_one(A)
    % 从每路相邻帧独立生成候选，按列找首个真值，不调用待测函数求期望值。
    valid = A >= 3;
    pairs = valid(:,1:end-1) & valid(:,2:end);
    [r,k] = find(pairs,1);
    first = [0 0];
    if ~isempty(r), first = [k+1 r]; end
    expected = zeros(size(A,1),2);
    for r = 1:size(A,1)
        k = find(pairs(r,:),1);
        if ~isempty(k), expected(r,1) = k+1; end
        expected(r,2) = nnz(A(r,:)>=0);
    end
    hit = firstTrip(A);
    report = tripReport(A);
    assert(isequal(hit,first) && isequal(report,expected),'请复查输入 %s。',mat2str(A))
end
