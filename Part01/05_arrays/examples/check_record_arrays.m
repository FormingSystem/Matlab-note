% 逐段核对 5.7 的元胞、字段、帧号和诊断，再与整份脚本的回显和工作区对照。
% SPDX-License-Identifier: Apache-2.0
check_book_record_arrays

function check_book_record_arrays
    source = fullfile(fileparts(mfilename('fullpath')),'record_arrays.m');
    [parts,labels] = index_sections('record_arrays.m');
    assert(numel(parts)==24 && numel(labels)==24)
    finalValues = struct();
    outputs = cell(size(parts));
    states = cell(size(parts));
    for n = 1:numel(parts)
        assert(startsWith(labels{n},sprintf('【%02d】',n)))
        [state,output,issues] = index_run(parts{n});
        [expected,errors] = reference(n);
        check_value(state,expected,labels{n})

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
        states{n} = state;
        outputs{n} = output;
        names = fieldnames(expected);
        for j = 1:numel(names)
            finalValues.(names{j}) = expected.(names{j});
        end
    end
    [actual,whole] = index_run('',source);
    check_value(actual,finalValues,'整份脚本')
    assert(strcmp(regexprep([outputs{:}],'\s+',' '),regexprep(whole,'\s+',' ')), ...
        '逐段运行与整份运行的回显不一致。')
    check_variants(parts,states)
    disp('RECORD_ARRAYS_OK sections=24')
end

function check_value(actual,expected,path)
    % 逐层核对。空结构也要保留字段，元胞内的数字 0 与逻辑假不能混用。
    assert(strcmp(class(actual),class(expected)) && isequal(size(actual),size(expected)), ...
        '%s 的类型或尺寸不符。',path)
    if isstruct(expected)
        keys = fieldnames(expected);
        assert(isequal(sort(fieldnames(actual)),sort(keys)),'%s 的字段名不符。',path)
        for k = 1:numel(expected)
            for j = 1:numel(keys)
                key = keys{j};
                check_value(actual(k).(key),expected(k).(key),sprintf('%s(%d).%s',path,k,key))
            end
        end
    elseif iscell(expected)
        for k = 1:numel(expected)
            check_value(actual{k},expected{k},sprintf('%s{%d}',path,k))
        end
    else
        assert(isequaln(actual,expected),'%s 的值不符。',path)
    end
end

function s = variables(varargin)
    % 单独填写每个字段。即使传入多格元胞，期望工作区也始终只有一份。
    s = struct();
    for j = 1:2:numel(varargin)
        s.(varargin{j}) = varargin{j+1};
    end
end

function s = channel(id,unit,f,v)
    s.id = id;
    s.unit = unit;
    s.f = f;
    s.v = v;
end

function [s,errors] = reference(n)
    % 按清单里的编号、帧序和读数逐项推得，保留每个空数组的形状。
    x = [0 5];
    y = [0 4 4];
    V = {x,y};
    a = channel(11,"mV",[21 31],x);
    b = channel(22,"mA",[21 31 38],y);
    pair = [struct('id',11,'v',x),struct('id',22,'v',y)];
    errors = cell(0,2);
    switch n
        case 1
            s = variables('A',38,'B',[31 38],'flat',[38 31 38], ...
                'C',{38,[31 38]},'outer',[1 2],'counts',[1 2]);
            errors = {'[A;B]','MATLAB:catenate:dimensionMismatch'};
        case 2
            s = variables('C',{11,"mV",x;22,"mA",y},'shape',[2 3], ...
                'tag',22,'unit',"mA",'v',y,'kind','double');
        case 3
            s = variables('C',{0,[],[]},'W',[true true false], ...
                'square',[3 3],'outer',[1 3],'empty',[false true true], ...
                'written',[true true false],'zeroSlots',[1 0]);
        case 4
            s = variables('C',{38,[31 38]},'box',{[31 38]},'v',[31 38], ...
                'type1','cell','type2','double','sizes',[1 1;1 2], ...
                'first',31,'last',38,'short',38);
        case 5
            s = variables('A',{21,[25 38]},'v',[25 38],'id',21, ...
                'B',{{21},[25 38]},'types',[false true],'inside',21);
            errors = {'A(1) = 5;','MATLAB:invalidConversion'};
        case 6
            s = variables('C',{10,[],30},'D',{10,30,[],40},'lengths',[3 2], ...
                'middle',true,'oldThird',[30 30],'gap',[4 1]);
        case 7
            s = variables('A',{11,12;21,22},'B',{21,22;11,12},'one',21, ...
                'a',21,'b',11,'c',22,'d',12,'order',[21 11 22 12], ...
                'grid',[2 2],'row',[1 4]);
            errors = {'[a,b,c,d,e] = A{:};','MATLAB:needMoreRhsOutputs'};
        case 8
            s = variables('C',{[1 4],[3 2]},'joined',[1 4 3 2],'pick',[3 4], ...
                'peak',4,'packed',{[3 2],[1 4]},'first',[3 2]);
        case 9
            s = variables('C',{[],0,[2 3]},'none',{},'singleBox',{[]}, ...
                'kept',{[],0,[2 3]},'flat',[0 2 3],'counts',[0 1], ...
                'inside',true,'sizes',[1 3;1 3]);
        case 10
            s = variables('S',struct('id',11,'unit',"mV",'v',x), ...
                'T',struct('id',11,'unit',"mV",'v',[0 9]), ...
                'before',x,'after',[0 9],'sizes',[1 1;1 2]);
        case 11
            s = variables('S',struct('id',11,'v',x,'note',"test"), ...
                'key',"v",'exists',true,'blank',true,'T',pair(1), ...
                'flags',[true false],'x',5);
        case 12
            pair(1).meta = struct('unit',"mV");
            pair(2).meta = [];
            s = variables('S',pair,'has',true,'blank',true,'x',4,'u',"mV",'other',true);
        case 13
            s = variables('A',struct('id',[11 22]),'B',[struct('id',11),struct('id',22)], ...
                'shapes',[1 1;1 2],'same',true,'counts',[2 1]);
        case 14
            repeated = [struct('id',[11 22],'v',x),struct('id',[11 22],'v',y)];
            s = variables('A',{11,22},'V',V,'S',pair,'T',repeated, ...
                'good',[11 22],'wrong',[11 22 11 22],'second',[11 22]);
            errors = {'struct(''id'',A,''v'',V.'')','MATLAB:StructConversion:DimensionMismatch'};
        case 15
            f = struct('v',[]);
            s = variables('V',V,'E',repmat(f,0,0),'F',f,'S',variables('v',V), ...
                'shapes',[0 0;1 1;1 1],'flags',[true true],'inner',[1 2],'x',4);
        case 16
            s = variables('A',pair,'ids',[11 22],'V',V,'joined',[0 5 0 4 4], ...
                'a',x,'b',y,'x',0,'last',4);
            errors = {'A.v(1)','MATLAB:index:expected_one_output_from_intermediate_indexing'};
        case 17
            s = variables('v',[0 -1],'padded',[0 -1 0],'original',1,'extra',[1 3], ...
                'W',[true true false],'valid',1);
        case 18
            s = variables('F',{[21 31],[21 31 38]},'V',V,'S',[b a], ...
                'ids',[22 11],'k',1,'u',"mA",'v',y,'peak',4,'frames',[31 38]);
        case 19
            b.f = [21 31];
            b.v = [4 0];
            t = [channel(11,"mV",[21 31],[4 0]),channel(22,"mA",[21 31],x)];
            s = variables('S',[a b],'T',t,'fits',true,'a',x,'b',[4 0],'right',31,'wrong',21);
        case 20
            s = variables('S',[a b],'target',22,'k',2,'hit',[31 38], ...
                'm',4,'u',"mA",'v',y,'unit',"mA",'count',2,'result',[4 31 38]);
        case 21
            s = variables('C',{7,9},'a',9,'b',9,'dims',[1 2]);
        case 22
            v = {[3 0],[6 2]};
            p = [struct('id',4,'v',[3 0]),struct('id',4,'v',[6 2])];
            s = variables('V',v,'A',p,'B',variables('id',4,'v',v), ...
                'sizes',[1 2;1 1],'bad',[4 4],'good',4,'last',2);
        case 23
            s = variables('C',{[2 0],[],[7 3 5]},'n',[2 0 3],'flat',[2 0 7 3 5], ...
                'second',zeros(1,0),'third',[7 3 5]);
        case 24
            p = [channel(6,"mA",[],[]),channel(13,"mV",[9 5 7],[2 0 2])];
            s = variables('S',p,'target',13,'k',2,'u',"mV",'v',[2 0 2], ...
                'm',2,'hit',[9 7],'unit',"mV",'peaks',[2 9 7],'counts',[2 1 2]);
    end
end

function check_variants(parts,states)
    % 原例补零后多出一个峰。改成有正峰的输入，位置碰巧不变。
    s = index_run(strrep(parts{17},'[0 -1]','[0 5]'));
    e = reference(17);
    e.v = [0 5];
    e.padded = [0 5 0];
    e.original = 2;
    e.extra = 2;
    e.valid = 2;
    check_value(s,e,'【17】正峰')
    fprintf('补零对照　【17】v = %s　原峰位置 %s　补零后 %s　按标记 %s\n', ...
        mat2str(s.v),mat2str(s.original),mat2str(s.extra),mat2str(s.valid))

    check_swap(parts{19},states{19})

    % 把中间的空批移到末尾。拼接结果没变，分段结果必须跟着变。
    text = strrep(parts{23},'[2 0],[],[7 3 5]','[2 0],[7 3 5],[]');
    s = index_run(text);
    e = reference(23);
    e.C = {[2 0],[7 3 5],[]};
    e.n = [2 3 0];
    e.second = [7 3 5];
    e.third = zeros(1,0);
    check_value(s,e,'【23】末批为空')
    assert(isequal(s.flat,states{23}.flat))
    fprintf('P1　末批为空　n = %s　flat = %s　second = %s　third 为 %d × %d\n', ...
        mat2str(s.n),mat2str(s.flat),mat2str(s.second),size(s.third))

    check_queries(parts{20},20)
    check_queries(parts{24},24)
end

function check_swap(code,original)
    % 乙改成三帧，首峰仍在第一帧。换错读数后，长度检查这次能发现错配。
    text = strrep(code,'[21 31],[21 31]','[21 31],[21 31 38]');
    s = index_run(strrep(text,'[4 0]','[4 0 2]'));
    e = reference(19);
    e.S(2).f = [21 31 38];
    e.S(2).v = [4 0 2];
    e.T(1).v = [4 0 2];
    e.T(2).f = [21 31 38];
    e.b = [4 0 2];
    e.fits = false;
    check_value(s,e,'【19】异长错换')
    fprintf('错换读数　【19】甲乙等长时 fits = %d　异长时 fits = %d　正确峰帧 %d　误报 %d\n', ...
        original.fits,s.fits,s.right,s.wrong)

    % 用原来等长的输入，整条记录换位，再按编号查两路。
    s = index_run([code newline 'T = S([2 1]);']);
    check_value(s.T(2),original.S(1),'【19】甲随整条记录移到第二位')
    check_value(s.T(1),original.S(2),'【19】乙随整条记录移到第一位')
    for id = [11 22]
        item = s.T([s.T.id]==id);
        f = item.f(item.v==max(item.v));
        if id==11
            assert(f==31 && item.unit=="mV")
        else
            assert(f==21 && item.unit=="mA")
        end
        fprintf('整条换序　【19】通道 %d　单位 %s　读数 %s　峰帧 %d\n', ...
            id,item.unit,mat2str(item.v),f)
    end
end

function check_queries(code,n)
    % 每行从一次成功查询接着运行，保留原工作区，防止错误沿用单位、峰值或帧号。
    % 各列依次是情形、输入调整、目标编号、记录数、命中位置、单位、峰值和帧号。
    trials = {
        '查无此号', '', 9, 2, [], "", [], []
        '没有记录', 'S = S([]);', 9, 0, [], "", [], []
    };
    if n==20
        trials(end+1,:) = {'命中空组','S(2).f = []; S(2).v = [];',22,2,2,"",[],[]};
    else
        trials(end+1,:) = {'命中空组','',6,2,1,"mA",[],[]};
        trials(end+1,:) = {'全负读数','S(2).v = [-3 -1 -4];',13,2,2,"mV",-1,5};
    end
    for j = 1:size(trials,1)
        [label,edit,target,records,k,u,m,hit] = trials{j,:};
        changed = regexprep(code,'target\s*=\s*\d+;',sprintf('%s target = %d;',edit,target));
        text = [code newline changed];
        s = index_run(text);
        title = sprintf('【%02d】%s',n,label);
        assert(numel(s.S)==records && isfield(s.S,'id') && s.target==target)
        if isempty(k)
            assert(isempty(s.k))
        else
            check_value(s.k,k,[title ' 命中位置'])
        end
        check_value(s.u,u,[title ' 单位'])
        check_value(s.unit,u,[title ' 单位回显'])
        check_value(s.m,m,[title ' 峰值'])
        check_value(s.hit,hit,[title ' 峰帧'])
        counts = [records numel(k) numel(hit)];
        if n==20
            check_value(s.result,[m hit],[title ' 报告'])
            check_value(s.count,0,[title ' 峰帧数'])
        else
            check_value(s.peaks,[m hit],[title ' 报告'])
            check_value(s.counts,counts,[title ' 计数'])
        end
        fprintf('连续查询　%s　编号 %d　[记录 命中 峰帧] = %s　单位 "%s"　峰值 %s　帧号 %s\n', ...
            title,s.target,mat2str(counts),s.unit,mat2str(s.m),mat2str(s.hit))
        if n==24 && strcmp(label,'命中空组')
            restored = index_run([text newline code]);
            check_value(restored,reference(n),'【24】空组后恢复')
            fprintf('连续查询　【24】恢复原输入　编号 %d　counts = %s　单位 "%s"　peaks = %s\n', ...
                restored.target,mat2str(restored.counts),restored.unit,mat2str(restored.peaks))
        end
    end
end
