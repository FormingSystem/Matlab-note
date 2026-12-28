% 逐段核对 5.4 的形状、原位置、读数和诊断，再与整份脚本的回显和工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_arrange_arrays

function check_book_arrange_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'arrange_arrays.m');
    [parts,labels] = index_sections('arrange_arrays.m');
    assert(numel(parts)==18 && numel(labels)==18)
    finalValues = struct();
    outputs = cell(size(parts));
    for n = 1:numel(parts)
        assert(startsWith(labels{n},sprintf('【%02d】',n)))
        [state,output,issues] = index_run(parts{n});
        [expected,errors] = reference(n);
        check_state(state,expected,labels{n})

        fprintf('%s\n%s\n',labels{n},strtrim(output))
        assert(numel(issues)==size(errors,1),'%s 的试错次数不符。',labels{n})
        for j = 1:numel(issues)
            issue = issues(j);
            assert(strcmp(issue.line,errors{j,1}) && ...
                strcmp(issue.identifier,errors{j,2}) && ~isempty(issue.message), ...
                '%s 的第 %d 条试错语句或诊断不符。',labels{n},j)
            fprintf('试错　%s\n%s\n%s\n',issue.line,issue.identifier,issue.message)
        end
        fprintf('\n')
        % 连跑时同名变量只保留最后一次写入的值。试错语句在脚本中是注释。
        outputs{n} = output;
        names = fieldnames(expected);
        for j = 1:numel(names)
            finalValues.(names{j}) = expected.(names{j});
        end
    end
    [actual,whole] = index_run('',source);
    check_state(actual,finalValues,'整份脚本')
    assert(strcmp(regexprep([outputs{:}],'\s+',' '),regexprep(whole,'\s+',' ')), ...
        '逐段运行与整份运行的回显不一致。')
    check_variants(parts)
    disp('ARRANGE_ARRAYS_OK sections=18')
end

function check_variants(parts)
    % 成功配对后再运行一次。行数没有变，但乙缺少 28 帧，不能留下上一次的结果。
    changed = strrep(parts{2},'28 9','29 9');
    s = index_run([parts{2} newline changed]);
    expected = reference(2);
    expected.B(1,1) = 29;
    expected.D(3,1) = 29;
    expected.paired = false;
    expected.out = zeros(0,3);
    check_state(s,expected,'【02】乙缺少 28 帧')
    fprintf('帧号对照　乙的首行帧号改为 29　paired = %d　out 为 %d × %d\n',s.paired,size(s.out))

    % 按帧拆却按通道装回。重复的读数会掩盖一次换位。
    for third = [2 8]
        raw = [1 2 third 3];
        sample = strrep(parts{11},'[11 12 21 22 31 32]',mat2str(raw));
        s = index_run(sample);
        mixed = reshape(s.F,1,[]);
        assert(isequal(s.F,[1 2;third 3]) && isequal(s.a,raw))
        assert(isequal(mixed,[1 third 2 3]) && isequal(mixed,raw)==(third==2))
        fprintf('往返对照　A = %s　F = %s　mixed = %s　相同 = %d\n', ...
            mat2str(raw),mat2str(s.F),mat2str(mixed),isequal(mixed,raw))
    end

    % 不够两帧时不读第 2 行。连一帧也没有时，空表仍有三列，尾项全部保留。
    trials = {
        [4 7 0 2], 3, [4 7 0], 2
        [4 7],     0, zeros(0,3), [4 7]
    };
    for k = 1:size(trials,1)
        samples = trials{k,1};
        s = index_run(strrep(parts{17},'[4 7 0 2 8 3 5]',mat2str(samples)));
        expected = struct('A',samples,'n',numel(samples),'m',trials{k,2}, ...
            'T',trials{k,3},'tail',trials{k,4},'test',[2 8 3],'ok',false,'check',false);
        check_state(s,expected,'【17】不足两帧')
        fprintf('P1　收到 %d 项　T 为 %d × %d　tail = %s　ok = %d　check = %d\n', ...
            s.n,size(s.T),mat2str(s.tail),s.ok,s.check)
    end

    % 接着收到新数据时，先接上保留的两项。
    first = index_run(strrep(parts{17},'[4 7 0 2 8 3 5]','[4 7]'));
    joined = [first.tail 0 2 8 3];
    resumed = index_run(strrep(parts{17},'[4 7 0 2 8 3 5]',mat2str(joined)));
    assert(isequal(resumed.T,[4 7 0;2 8 3]) && isempty(resumed.tail) && resumed.check)
    fprintf('P1　续收后　T = %s　余项数 = %d　check = %d\n', ...
        mat2str(resumed.T),numel(resumed.tail),resumed.check)

    % 原数据里有两个 8。只改第二批第 3 帧甲通道，核对置换前、后及还原后的同一格。
    for value = [8 81]
        s = index_run(strrep(parts{18},'8 3]',sprintf('%d 3]',value)));
        expected = reference(18);
        expected.B(3,1) = value;
        expected.X(3,1,2) = value;
        expected.Y(1,2,3) = value;
        expected.point = value;
        expected.restored(3,1,2) = value;
        check_state(s,expected,'【18】第二批第 3 帧甲通道')
        fprintf('P2　X(3,1,2) = %d　Y(1,2,3) = %d　restored(3,1,2) = %d　ok = %d\n', ...
            s.X(3,1,2),s.Y(1,2,3),s.restored(3,1,2),s.ok)
    end
end

function check_state(actual,expected,label)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 变量名不符。',label)
    for j = 1:numel(names)
        key = names{j};
        a = actual.(key);
        b = expected.(key);
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && ...
            isreal(a)==isreal(b) && isequaln(a,b), ...
            '%s 中 %s 的类型、尺寸或值不符。',label,key)
    end
end

function [s,errors] = reference(n)
    % 按题面的帧、通道和批次逐页手算，分别列出按列重排与按维置换的结果。
    readings = [11 12;21 22;31 32];
    rows = [11 12 13;21 22 23];
    columns = [11 21;12 22;13 23];
    original = [1 4;2 5;3 6];
    original(:,:,2) = [7 10;8 11;9 12];
    byColumn = [1 3 5;2 4 6];
    byColumn(:,:,2) = [7 9 11;8 10 12];
    byBatch = [1 2 3;7 8 9];
    byBatch(:,:,2) = [4 5 6;10 11 12];
    errors = cell(0,2);
    switch n
        case 1
            s = struct('A',[11;21;31],'B',[12;22;32],'H',readings,'V',[11;21;31;12;22;32]);
            errors = {'[A B(1:2)]','MATLAB:catenate:dimensionMismatch'};
        case 2
            s = struct('A',[21 1;24 2;28 3],'B',[28 9;24 8;21 7], ...
                'wrong',[21 1 9;24 2 8;28 3 7],'order',[3 2 1], ...
                'D',[21 7;24 8;28 9],'paired',true,'out',[21 1 7;24 2 8;28 3 9]);
        case 3
            s = struct('A',[1 2;3 4],'B',[5;6],'C',[7 8 9], ...
                'M',[1 2 5;3 4 6;7 8 9],'H',[1 2 5;3 4 6],'same',true);
            errors = {'[A;C]','MATLAB:catenate:dimensionMismatch'};
        case 4
            next = [111 112;121 122;131 132];
            pages = readings;
            pages(:,:,2) = next;
            s = struct('A',readings,'B',next,'V',[11 12;21 22;31 32;111 112;121 122;131 132], ...
                'H',[11 12 111 112;21 22 121 122;31 32 131 132],'X',pages,'Y',pages, ...
                'v',[6 2 1],'h',[3 4 1],'shapes',[6 2 1;3 4 1;3 2 2], ...
                'same',true,'page2',next,'pair',[21 121]);
            errors = {'cat(3,A,B(1:2,:))','MATLAB:catenate:dimensionMismatch'};
        case 5
            D = [1 2];
            D(1,:,1,2) = [11 12];
            s = struct('A',[1 2],'B',[1 2],'C',zeros(0,3),'emptySize',[0 3], ...
                'pages',1,'D',D,'dims',[1 2 1 2],'last',12);
        case 6
            s = struct('A',rows,'part',[12;22],'B',columns,'row',[12 22], ...
                'same',true,'oldSize',[2 3]);
        case 7
            s = struct('A',[1+2i 3-4i],'B',[1+2i;3-4i],'C',[1-2i;3+4i], ...
                'parts',[1 2 -2;3 -4 4],'value',3+4i,'same',true,'back',true);
        case 8
            A = [1 2 3];
            A(:,:,2) = [4 5 6];
            s = struct('A',A,'B',[4;5;6],'dims',[1 3 2]);
            errors = {'A.''','MATLAB:transpose:NDArray'};
        case 9
            s = struct('A',rows,'B',[11 22;21 13;12 23],'C',columns, ...
                'trace',[12 12 12],'same',true,'back',rows);
            errors = {'reshape(A,4,2)','MATLAB:getReshapeDims:notSameNumel'};
        case 10
            s = struct('A',1:12,'B',byColumn,'dims',[2 3 2],'page2',[7 9 11;8 10 12],'target',2);
            errors = {'reshape(A,target)','MATLAB:getReshapeDims:sizeVector'
                      'reshape(A,5,[])','MATLAB:getReshapeDims:notDivisible'};
        case 11
            stream = [11 12 21 22 31 32];
            s = struct('A',stream,'U',[11 21 31;12 22 32],'F',readings,'G',[11 22;12 31;21 32], ...
                'a',stream,'b',stream,'both',true,'check',[21 12]);
        case 12
            s = struct('A',original,'p',[3 1 2],'B',byBatch,'dims',[2 3 2], ...
                'page2',[4 5 6;10 11 12],'trace',[5 5],'C',byColumn,'other',9);
            errors = {'permute(A,[3 1 1])','MATLAB:permute:repeatedIndex'};
        case 13
            B = [1 7;2 8;3 9];
            B(:,:,2) = [4 10;5 11;6 12];
            T = [1 2 3;4 5 6];
            T(:,:,2) = [7 8 9;10 11 12];
            s = struct('A',original,'B',B,'sameSize',true,'check',[5 8 5], ...
                'T',T,'page1',[1 2 3;4 5 6]);
        case 14
            E = [1 7;4 10];
            E(:,:,2) = [2 8;5 11];
            E(:,:,3) = [3 9;6 12];
            s = struct('A',original,'p',[3 1 2],'B',byBatch,'C',original, ...
                'q',[2 3 1],'D',original,'E',E,'dims',[2 2 3],'checks',[true true]);
            errors = {'permute(A,[2 1])','MATLAB:permute:tooFewIndices'};
        case 15
            s = struct('A',[2 8;3 9],'B',[4;7],'wrong',[2 8 4;3 9 7],'right',[2 8;3 9;4 7]);
            errors = {'[A;B]','MATLAB:catenate:dimensionMismatch'};
        case 16
            s = struct('A',[2-3i 4+1i],'B',[2+3i;4-1i],'C',[2-3i;4+1i], ...
                'test',[3 -3;-1 1],'again',true,'ok',true);
        case 17
            s = struct('A',[4 7 0 2 8 3 5],'n',7,'m',6,'T',[4 7 0;2 8 3], ...
                'tail',5,'test',[2 8 3],'ok',true,'check',true);
        case 18
            A = [3 7;4 8;5 9];
            B = [6 1;2 0;8 3];
            X = A;
            X(:,:,2) = B;
            Y = [3 6;7 1];
            Y(:,:,2) = [4 2;8 0];
            Y(:,:,3) = [5 8;9 3];
            s = struct('A',A,'B',B,'X',X,'p',[2 3 1],'Y',Y,'dims',[2 2 3], ...
                'frame2',[4 2;8 0],'point',8,'restored',X,'ok',true);
        otherwise
            error('缺少清单 %d 的检验值。',n)
    end
end
