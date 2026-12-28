% 从空白工作区复算 5.2 的每一段，再与整份脚本的回显和最终变量逐一对照。
% SPDX-License-Identifier: Apache-2.0
check_book_index_arrays

function check_book_index_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'index_arrays.m');
    [parts,labels] = index_sections();
    assert(numel(parts)==18 && numel(labels)==18)
    finalValues = struct();
    outputs = cell(size(parts));
    for n = 1:numel(parts)
        assert(startsWith(labels{n},sprintf('【%02d】',n)))
        [state,output,issues] = index_run(parts{n});
        [expected,errors] = reference(n);
        check_state(state,expected,labels{n})
        if n==9
            % 第一列随后会被清零，最后整表又被替换。分别停在两次覆盖之前。
            first = index_run(extractBefore(parts{n},'A(:,1) = 0'));
            second = index_run(extractBefore(parts{n},'kept = class(A)'));
            check_state(first,struct('A',uint8([3 255; 11 28])),'【09】整行写入')
            check_state(second,struct('A',uint8([0 255; 0 28])),'【09】标量填充')
        end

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
        % 连跑不会执行注释中的试错语句，且同名变量保留最后一次写入的值。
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
    check_variants
    disp('INDEX_ARRAYS_OK sections=18')
end

function check_variants
    % 两条对照只改变目标是否重复，逐笔方案也取 p 所给的目标。
    A = [10 24]; F = 31;
    A(end+1,:) = [0 0];
    F(end+1,1) = 52;
    record = [F(2) A(2,:)];
    assert(isequal(record,[52 0 0]))
    fprintf('追加帧号对照　record = %s\n',mat2str(record))
    for first = [1 2]
        p = [first 2];
        y = [4 9]; z = y;
        y(p) = y(p) + [3 1];
        z(p(1)) = z(p(1)) + 3;
        z(p(2)) = z(p(2)) + 1;
        if first==1
            assert(isequal(y,[7 10]) && isequal(z,[7 10]))
        else
            assert(isequal(y,[4 10]) && isequal(z,[4 13]))
        end
        fprintf('R2 对照　p = %s　y = %s　z = %s\n',mat2str(p),mat2str(y),mat2str(z))
    end
end

function check_state(actual,expected,label)
    names = fieldnames(expected);
    assert(isequal(sort(fieldnames(actual)),sort(names)),'%s 变量名不符。',label)
    for j = 1:numel(names)
        key = names{j};
        a = actual.(key);
        b = expected.(key);
        assert(strcmp(class(a),class(b)) && isequal(size(a),size(b)) && isequaln(a,b), ...
            '%s 中 %s 的类型、尺寸或值不符。',label,key)
    end
end

function [s,errors] = reference(n)
    % 从原表手算每一格。不能只检查 sub2ind 与 ind2sub 能否互相还原。
    data = [10 24; 11 28; 12 31];
    errors = cell(0,2);
    switch n
        case 1
            s = struct('A',data,'frame',[11 28],'sensor',[24;28;31],'corner',31,'at',28);
        case 2
            s = struct('A',data,'I',[3 1 3],'J',[2 1],'B',[31 12;24 10;31 12], ...
                'C',[12;11],'dims',[0 2]);
            errors = {'A(0,1)','MATLAB:badsubscript'};
        case 3
            s = struct('A',data,'col',[10;11;12;24;28;31],'row',[10 11 12 24 28 31], ...
                'same',[24 24]);
        case 4
            s = struct('A',data,'v',[10;11;12],'w',[10 24],'x',[12 10], ...
                'y',[12;10],'z',[24 10],'M',[10 12;24 28]);
        case 5
            s = struct('A',data,'r',[3 1],'c',[2 1],'block',[31 12;24 10], ...
                'k',[6 1],'pair',[31 10],'fixed',[6 4]);
        case 6
            s = struct('A',data,'k',[6 1 7],'i',[3 1 1],'j',[2 1 3],'only',[6 1 7]);
            errors = {'A(7)','MATLAB:badsubscript'};
        case 7
            s = struct('A',[data;14 35],'old',4,'before',24,'now',5, ...
                'numbers',[4 5],'values',[14 24]);
        case 8
            s = struct('A',data,'B',[1 2;3 4;12 31],'C',[1 3;2 4;12 31]);
            errors = {'A(1:2,:) = 1:4','MATLAB:subsassigndimmismatch'};
        case 9
            s = struct('A',[2.6 300],'kept','uint8','next','double');
        case 10
            s = struct('x',[24 10],'y',[24 24],'t',[15 24],'p',[1 1]);
        case 11
            s = struct('A',[10 24;11 28],'B',[10 24;11 28;0 0;0 35],'dims',[4 2]);
            errors = {'A(4,2)','MATLAB:badsubscript'
                      'A(5) = 35','MATLAB:indexed_matrix_cannot_be_resized'};
        case 12
            s = struct('A',[10 24;11 28],'used',1,'B',[10 24;0 0;11 28]);
        case 13
            s = struct('A',[24;28;31],'B',[10 24;0 0;12 31],'C',[10 24;12 31]);
        case 14
            s = struct('A',data,'B',[10 12 24 28 31],'v',[24;31]);
            errors = {'A(1,2) = []','MATLAB:badnullassign'};
        case 15
            s = struct('A',[8 3;6 4;7 5],'v',[3;4;5],'p',[3 1 3],'x',[7 8 7], ...
                'y',[5;3;5],'z',[5;3;5],'dims',[3 1]);
        case 16
            s = struct('x',[9 4],'y',[4 10],'p',[2 2],'z',[4 13]);
        case 17
            s = struct('A',[8 2 14;8 4 1],'k',[2 5],'old',[6 9],'check',true(2,3));
        case 18
            s = struct('A',[2 8;3 9;4 6],'F',[24;28;33],'old',6,'i',3,'j',2, ...
                'wrong',[33 2 6],'k',4,'right',[24 2 8]);
        otherwise
            error('缺少清单 %d 的检验值。',n)
    end
end
