% 逐节复算随书的 relations.m，核对类型、尺寸和取值，再与整份运行对照。
% SPDX-License-Identifier: Apache-2.0
check_book_relations

function check_book_relations
    source = fullfile(fileparts(mfilename('fullpath')),'relations.m');
    code = fileread(source,'Encoding','UTF-8');
    [labels,parts] = regexp(code,'(?m)^%% [^\r\n]*\r?\n','match','split');
    assert(numel(labels)==8)
    trace = '';
    for k = 1:numel(labels)
        title = strtrim(labels{k}(4:end));
        assert(startsWith(title,sprintf('【%02d】',k)))
        [out,vars] = run_section(parts{k+1});
        check_section(k,vars)
        fprintf('%s\n%s\n\n',title,strtrim(out))
        trace = [trace out]; %#ok<AGROW>
    end
    assert(strcmp(regexprep(trace,'\s+',''),regexprep(run_whole(source),'\s+','')))
    disp('【边界】尺寸不兼容、空数组、非数和容差端点')
    test_boundaries
    disp('【练习】温度上限、允许误差和数值文本')
    test_practice
    disp('RELATIONS_OK sections=8')
end

function out = run_whole(source)
    format short
    format compact
    out = evalc('run(source)');
end

function [out,vars] = run_section(code)
    % 每次调用使用独立工作区，避免从上一节读到同名旧值。
    format short
    format compact
    out = evalc(code);
    names = setdiff(who,{'out','code'});
    vars = struct();
    for k = 1:numel(names)
        vars.(names{k}) = eval(names{k});
    end
end

function check_flags(actual,expected)
    % 数字 1 和逻辑真显示相似，除了逐项比值还必须查类型。
    assert(islogical(actual) && isequal(actual,logical(expected)))
end

function check_section(k,s)
    switch k
        case 1
            check_flags(s.p,1)
            check_flags(s.q,0)
            check_flags(s.pair,[1 0])
            assert(strcmp(s.kind,'logical') && isequal(s.dims,[1 2]))
        case 2
            check_flags(s.nonzero,[1 0 1])
            check_flags(s.positive,[0 0 1])
            check_flags(s.same,[1 0])
            assert(strcmp(s.numType,'double') && strcmp(s.flagType,'logical'))
        case 3
            check_flags(s.before,0)
            check_flags(s.after,1)
            assert(isa(s.saved,'double') && s.saved==254 && isa(s.x,'double') && s.x==255)
        case 4
            % 按行核对 <、<=、==、~=、>=、>，按列核对上限前、上限、上限后。
            check_flags(s.r,[1 0 0;1 1 0;0 1 0;1 0 1;0 1 1;0 0 1])
        case 5
            check_flags(s.one,[1;0])
            check_flags(s.two,[1;1])
            check_flags(s.gridOK,[1 1;0 1])
            check_flags(s.cell21,0)
        case 6
            check_flags(s.exact,0)
            assert(isa(s.gap,'double') && s.gap==eps(0.3))
            assert(isa(s.err,'double') && isequal(s.err,[0.25 0 0.25 0.5]))
            check_flags(s.inside,[1 1 1 0])
        case 7
            assert(isstring(s.raw) && isequal(s.raw,["2" "ERR" "NaN"]))
            assert(isa(s.v,'double') && isequaln(s.v,[2 NaN NaN]))
            check_flags(s.same,[1 0 0])
            check_flags(s.other,[0 1 1])
            check_flags(s.bad,[0 1 1])
        case 8
            assert(isa(s.z,'double') && isscalar(s.z) && isnan(s.z))
            check_flags(s.order,[0 0 0 1 0 0])
            check_flags(s.self,[0 1])
            check_flags(s.test,[1 0 0])
    end
end

function test_boundaries
    c = 4;
    check_flags([2+3 >= c, 2+3 > c],[1 1])
    fprintf('c=4, [2+3 >= c, 2+3 > c] → [1 1]\n')
    check_flags(uint8([254 255 256])>255,[0 0 0])
    fprintf('uint8([254 255 256]) → %s\n',mat2str(double(uint8([254 255 256]))))
    low = [-6 -5 -4];
    check_flags(low >= -5,[0 1 1])
    assert(isequal(low >= -5,-5 <= low))
    z = str2double("ERR");
    check_flags([z<1, z>3, z>=1, z<=3],[0 0 0 0])
    assert(isnan(z-2) && isnan(abs(z-2)))
    check_flags(abs(z-2)<=0.25,0)
    fprintf('z-2=%g, abs(z-2)=%g, abs(z-2)<=0.25 → %d\n',z-2,abs(z-2),abs(z-2)<=0.25)
    check_flags([3~=2, isnan(3)],[1 0])
    fprintf('z=NaN, [z<1, z>3, z>=1, z<=3] → [0 0 0 0]\n')
    x = [2;4];
    u = [3;5;6];
    ok = 99;
    try
        ok = x <= u;
        error('check:NoError','不兼容的列向量未报错')
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:sizeDimensionsMustMatch') && ok==99)
        fprintf('x=[2;4], u=[3;5;6], ok=x<=u → %s，ok 保留旧值 %d\n',issue.identifier,ok)
        fprintf('%s\n',issue.message)
    end
    u = [3;5];
    ok = x <= u;
    check_flags(ok,[1;1])
    fprintf('u=[3;5]，重算 ok=x<=u → %s\n',mat2str(double(ok)))
    emptyFlags = (3:2)<=5;
    assert(islogical(emptyFlags) && isequal(size(emptyFlags),[1 0]))
    fprintf('size((3:2)<=5) → %s\n',mat2str(size(emptyFlags)))
    try
        logical(NaN);
        error('check:NoError','非数直接转逻辑值未报错')
    catch issue
        assert(strcmp(issue.identifier,'MATLAB:nologicalnan'))
        fprintf('logical(NaN) → %s\n',issue.identifier)
    end
    gap = abs((0.1+0.2)-0.3);
    assert(gap>0 && gap==eps(0.3))
    fprintf('abs((0.1+0.2)-0.3) → %.17g\n',gap)
    u = [1.75 2 2.25 2.5];
    strict = abs(u-2)<0.25;
    check_flags(strict,[0 1 0 0])
    fprintf('u=[1.75 2 2.25 2.5], abs(u-2)<0.25 → %s\n',mat2str(double(strict)))
end

function test_practice
    x = 3;
    p = x + 1 >= 4;
    x = 4;
    q = x == 4;
    check_flags([p q],[1 1])
    assert(x==4)
    fprintf('R1 x=%g, [p q]=%s\n',x,mat2str(double([p q])))
    x = 3;
    p = x + 1 >= 4;
    x == 4; %#ok<VUNUS>
    q = x == 4;
    check_flags([p q],[1 0])
    assert(x==3)
    fprintf('R1 改写后 x=%g, [p q]=%s\n',x,mat2str(double([p q])))
    rpm = [599 600 601];
    check_flags(rpm>=600,[0 1 1])
    assert(isequal(rpm>=600,600<=rpm))
    fprintf('R2 rpm>=600 → %s\n',mat2str(double(rpm>=600)))
    t = [12;18;15];
    u = [12;17;16];
    matched = t<=u;
    check_flags(matched,[1;0;1])
    fprintf('t=[12;18;15], u=[12;17;16], t<=u → %s\n',mat2str(double(matched)))
    u = [12 17 16];
    expanded = t<=u;
    check_flags(expanded,[1 1 1;0 0 0;0 1 1])
    fprintf('u=[12 17 16], t<=u → %s\n',mat2str(double(expanded)))
    v = [2.125 1.875 2.25];
    ref = 2;
    tol = 125/1000;
    within = abs(v - ref) <= tol;
    assert(1.75-ref<=tol && abs(1.75-ref)>tol)
    check_flags(within,[1 1 0])
    fprintf('v=[2.125 1.875 2.25], abs(v-2)<=0.125 → %s\n',mat2str(double(within)))
    raw = ["0" "ERR" "NaN" "-1"];
    x = str2double(raw);
    assert(isequaln(x,[0 NaN NaN -1]))
    fault = x == -1;
    source = raw(4);
    check_flags(fault,[0 0 0 1])
    assert(source=="-1")
    check_flags(isnan(x),[0 1 1 0])
    check_flags(x~=0,[0 1 1 1])
    fprintf('raw=["0" "ERR" "NaN" "-1"], x=str2double(raw) → %s\n',mat2str(x))
    fprintf('isnan(x) → %s, x~=0 → %s\n',mat2str(double(isnan(x))),mat2str(double(x~=0)))
    fprintf('fault=%s, source="%s"\n',mat2str(double(fault)),source)
end
