% 逐段核对 5.5 的配对、运算结果和诊断，再与整份脚本的回显和工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_compute_arrays

function check_book_compute_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'compute_arrays.m');
    [parts,labels] = index_sections('compute_arrays.m');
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
    disp('COMPUTE_ARRAYS_OK sections=18')
end

function check_variants(parts)
    % 第二个分量为零时，两张不同的矩阵也会给出相同的结果。
    s = index_run(strrep(parts{11},'[2;3]','[2;0]'));
    e = reference(11);
    e.x = [2;0];
    e.two = [2 2 2;0 0 0];
    check_state(s,e,'【11】只看第一列')
    fprintf('乘方对照　x = %s　two = %s　M 与 P 相同 = %d\n', ...
        mat2str(s.x),mat2str(s.two),isequal(s.M,s.P))

    s = index_run(strrep(parts{15},'[2;5]','[2;2]'));
    e = reference(15);
    e.z = [2;2];
    e.W = [18 30;19 33];
    e.C = e.W;
    e.check = [30 30];
    check_state(s,e,'【15】两个零点相同')
    fprintf('R1　z = %s　W = %s　C = %s　check = %s\n', ...
        mat2str(s.z),mat2str(s.W),mat2str(s.C),mat2str(s.check))

    s = index_run(strrep(parts{16},'[1 1;0 1]','[1 2;0 1]'));
    e = reference(16);
    e.B = [1 2;0 1];
    e.M = [1 4;0 1];
    e.P = e.M;
    check_state(s,e,'【16】右上角改成 2')
    fprintf('R2　B = %s　M = %s　P = %s\n',mat2str(s.B),mat2str(s.M),mat2str(s.P))

    % 只改第三帧时首帧仍通过。另从原表只改第一帧，回代与已知点给出不同判断。
    for row = [3 1]
        e = reference(17);
        original = mat2str(e.B);
        e.B(row,2) = 8;
        if row==3
            e.X(3,:) = [2 2];
        else
            e.X(1,:) = [-1 3];
            e.known = false;
        end
        s = index_run(strrep(parts{17},original,mat2str(e.B)));
        check_state(s,e,'【17】只改一笔读数')
        fprintf('P1　B(%d,2) = %d　X = %s　ok = %d　known = %d\n', ...
            row,s.B(row,2),mat2str(s.X),s.ok,s.known)
    end

    % 两种顺序都把零向量送到零向量，不能只拿零向量检验顺序。
    trials = {
        [2;3], [1;1], [-1;4], [2 3;3 7]
        [0;0], [0;0], [0;0],  [0 0;0 0]
    };
    for j = 1:size(trials,1)
        e = reference(18);
        [e.b,e.x,e.w,e.test] = trials{j,:};
        s = index_run(strrep(parts{18},'[3;4]',mat2str(e.b)));
        check_state(s,e,'【18】按原顺序验算')
        fprintf('P2　b = %s　x = %s　w = %s　test = %s\n', ...
            mat2str(s.b),mat2str(s.x),mat2str(s.w),mat2str(s.test))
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
    % 逐格列出手算值。解方程时用原方程消元，并单独核对每帧的解和残差。
    readings = [11 24;13 28;16 35];
    byColumn = [1 2;1 3];
    byRow = [1 1;2 3];
    shear = [1 3;0 1];
    errors = cell(0,2);
    switch n
        case 1
            s = struct('A',readings,'z',[1 4],'d',[1;2;3], ...
                'C',[10 20;12 24;15 31],'F',[10 23;11 26;13 32],'T',[10 7;12 9;15 12]);
            errors = {'A - z.''','MATLAB:sizeDimensionsMustMatch'};
        case 2
            s = struct('A',[11 24;13 28],'z',[1 4],'C',[10 20;12 24], ...
                'W',[10 23;9 24],'test',[12 9]);
        case 3
            X = readings;
            X(:,:,2) = [21 34;23 38;26 45];
            p(1,1,1:2) = [1 4];
            Y = [10 23;12 27;15 34];
            Y(:,:,2) = [17 30;19 34;22 41];
            s = struct('A',readings,'X',X,'p',p,'Y',Y,'dims',[3 2 2], ...
                'pair',[27 34],'E',zeros(0,2),'emptySize',[0 2]);
            errors = {'E - [1;4]','MATLAB:sizeDimensionsMustMatch'};
        case 4
            s = struct('A',[1 2;3 4;5 6],'w',[2;3],'P',[2 6;6 12;10 18], ...
                'y',[8;18;28],'one',18);
            errors = {'A*w.''','MATLAB:innerdim'};
        case 5
            s = struct('A',byColumn,'B',[2 1;4 2],'P',[2 2;4 6], ...
                'C',[10 5;14 7],'D',[3 7;6 14]);
        case 6
            B = byColumn;
            B(:,:,2) = [2 3;2 4];
            F = [1 4;1 9];
            F(:,:,2) = [2 6;2 12];
            s = struct('A',byColumn,'B',B,'S',[2 4;2 6],'same',true,'F',F,'page2',[2 6;2 12]);
            errors = {'B*A','MATLAB:mtimes:inputsMustBe2D'};
        case 7
            s = struct('A',byColumn,'B',[8 6 11;11 7 16],'X',[2 4 1;3 1 5], ...
                'R',zeros(2,3),'ok',true);
            errors = {'A\B.''','MATLAB:dimagree'};
        case 8
            s = struct('A',byColumn,'B',[8 6;11 7],'X',[2 4;3 1], ...
                'P',[8 3;11 7/3],'same',true,'test',[8 30]);
        case 9
            s = struct('A',byRow,'B',[8 11;6 7;11 16],'X',[2 3;4 1;1 5], ...
                'R',zeros(3,2),'ok',true,'s',2,'scaled',true);
            errors = {'B.''/A','MATLAB:dimagree'};
        case 10
            s = struct('A',byRow,'B',[8 11;6 7],'X',[2 3;4 1],'W',[18 26;-10 -15], ...
                'P',[8 11;3 7/3],'test',[8 11;6 7;70 96;-40 -55;30 41;23/3 10], ...
                'first',[8 70 30]);
        case 11
            s = struct('A',shear,'x',[2;3],'M',[1 6;0 1],'P',[1 9;0 1],'two',[20 20 29;3 3 3]);
            errors = {'x^2','MATLAB:mpower:notScalarAndSquareMatrix'};
        case 12
            s = struct('A',shear,'x',[2;3],'I',[1 0;0 1],'J',[1 1;1 1],'test',[2 2 5;3 3 5]);
        case 13
            s = struct('A',shear,'x',[2;3],'y',[11;3],'M',[1 -3;0 1], ...
                'P',[1 1/3;Inf 1],'back',[2 2;3 3]);
        case 14
            s = struct('A',[1 2;2 4],'P',[1 1/2;1/2 1/4],'x',[2;1],'v',[0;2], ...
                'pair',[4 4;8 8],'zero',[0;0]);
        case 15
            s = struct('A',[20 32;21 35],'z',[2;5],'W',[18 30;16 30], ...
                'C',[18 27;19 30],'check',[30 27]);
        case 16
            s = struct('A',[1 0;0 1],'B',[1 1;0 1],'same',true,'M',[1 2;0 1],'P',[1 1;0 1]);
        case 17
            s = struct('A',byRow,'B',[5 7;3 3;6 7],'X',[1 2;3 0;4 1], ...
                'R',zeros(3,2),'ok',true,'known',true);
        case 18
            s = struct('A',[1 1;0 1],'H',[1 0;1 1],'b',[3;4],'M',[1 1;1 2], ...
                'x',[2;1],'w',[-1;5],'test',[3 4;4 9]);
        otherwise
            error('缺少清单 %d 的检验值。',n)
    end
end
